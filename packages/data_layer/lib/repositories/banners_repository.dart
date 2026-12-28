import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_core/shared_core.dart';
import '../models/banner_model.dart';
import '../supabase/supabase_config.dart';

class BannersRepository {
  final SupabaseClient? _client;

  // Shared singleton realtime subscription so all tabs reuse ONE WebSocket
  // stream and immediately render the latest cached banners on tab switch.
  static StreamSubscription<List<BannerModel>>? _sharedSub;
  static SupabaseClient? _sharedClient;
  static final StreamController<List<BannerModel>> _sharedController =
      StreamController<List<BannerModel>>.broadcast();
  static List<BannerModel>? _cachedActiveBanners;
  static DateTime? _cachedAt;
  static const Duration _cacheTtl = Duration(seconds: 60);

  BannersRepository({SupabaseClient? client})
      : _client = client ?? SupabaseConfig.clientSafe;

  static List<BannerModel> _filterByMode(
    List<BannerModel> all,
    String? displayMode,
  ) {
    if (displayMode == null) return List<BannerModel>.unmodifiable(all);
    return all.where((b) => b.displayMode == displayMode).toList();
  }

  static void _ensureSharedStream(SupabaseClient client) {
    if (_sharedSub != null && identical(_sharedClient, client)) {
      return;
    }
    _sharedSub?.cancel();
    _sharedSub = null;
    _sharedClient = client;

    try {
      _sharedSub = client
          .from('app_banners')
          .stream(primaryKey: ['id'])
          .eq('is_active', true)
          .order('priority', ascending: true)
          .map((rows) => rows.map((e) => BannerModel.fromJson(e)).toList())
          .listen(
            (all) {
              _cachedActiveBanners = List<BannerModel>.unmodifiable(all);
              _sharedController.add(_cachedActiveBanners!);
            },
            onError: (_) {
              // Silently swallow websocket reconnect errors (e.g. code 1006 on web)
              // and allow a subsequent listener to re-attach cleanly.
              _sharedSub?.cancel();
              _sharedSub = null;
            },
            onDone: () {
              _sharedSub = null;
            },
          );
    } catch (_) {
      _sharedSub = null;
    }
  }

  /// Fetches active promotional banners ordered by priority.
  Future<Result<List<BannerModel>>> getActiveBanners({
    String? displayMode,
    bool forceRefresh = false,
  }) async {
    final client = _client ?? SupabaseConfig.clientSafe;
    if (client == null) {
      return const Failure('Supabase client is not available');
    }

    final cached = _cachedActiveBanners;
    final cachedAt = _cachedAt;
    if (!forceRefresh &&
        cached != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _cacheTtl) {
      return Success(_filterByMode(cached, displayMode));
    }

    try {
      final response = await client
          .from('app_banners')
          .select()
          .eq('is_active', true)
          .order('priority', ascending: true);

      final all = (response as List)
          .map((item) => BannerModel.fromJson(item as Map<String, dynamic>))
          .toList();
      _cachedActiveBanners = List<BannerModel>.unmodifiable(all);
      _cachedAt = DateTime.now();

      return Success(_filterByMode(all, displayMode));
    } catch (e) {
      return Failure('Failed to fetch banners: $e');
    }
  }

  /// Streams active promotional banners in realtime using ONE shared WebSocket
  /// subscription across the entire app (optionally filtered by [displayMode]).
  Stream<List<BannerModel>> streamActiveBanners({String? displayMode}) async* {
    final client = _client ?? SupabaseConfig.clientSafe;
    if (client == null) {
      return;
    }

    _ensureSharedStream(client);

    final cached = _cachedActiveBanners;
    if (cached != null) {
      yield _filterByMode(cached, displayMode);
    }

    yield* _sharedController.stream.map(
      (all) => _filterByMode(all, displayMode),
    );
  }

  /// Increments click count for attribution.
  Future<void> recordClick(String bannerId) async {
    final client = _client ?? SupabaseConfig.clientSafe;
    if (client == null || bannerId.isEmpty) return;

    try {
      await client.rpc('increment_banner_clicks', params: {'banner_id': bannerId});
    } catch (_) {
      try {
        final current = await client.from('app_banners').select('clicks').eq('id', bannerId).maybeSingle();
        final count = (current?['clicks'] as num?)?.toInt() ?? 0;
        await client.from('app_banners').update({'clicks': count + 1}).eq('id', bannerId);
      } catch (_) {}
    }
  }
}
