import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase/supabase_config.dart';

/// Shared Repository for In-App & Push Notifications management.
///
/// Key guarantees:
/// - [fetchNotifications] filters strictly to `user_id = 'global'` or the
///   caller's own [userId] (never leaking another user's private notifications).
/// - [streamIncomingNotifications] listens ONLY to `INSERT` or a scheduled
///   `scheduled -> sent` transition (never firing fake popups when someone else
///   marks a notification read or increments clicks).
/// - [markRead] delegates to the hardened `mark_notification_read` RPC so
///   global broadcasts only update per-user `read_by` (never flipping shared
///   `is_read = true`).
/// - [dispatchNotification] provides a single unified Admin helper that inserts
///   into `notifications` and invokes `send-push` for push broadcasts.
class NotificationsRepository {
  final SupabaseClient? _client;

  NotificationsRepository([this._client]);

  SupabaseClient? get _effectiveClient => _client ?? SupabaseConfig.clientSafe;

  /// Fetch active notifications visible to [userId] (global + personal).
  /// When [clearedAt] is provided, filters server-side so cleared rows are
  /// never transferred over the network.
  Future<List<Map<String, dynamic>>> fetchNotifications({
    int limit = 25,
    bool onlyActive = true,
    String? userId,
    DateTime? clearedAt,
  }) async {
    final client = _effectiveClient;
    if (client == null) return [];

    final effectiveUid = (userId != null && userId.isNotEmpty)
        ? userId
        : client.auth.currentUser?.id;

    try {
      var query = client.from('notifications').select();
      if (effectiveUid != null && effectiveUid.isNotEmpty) {
        query = query.or('user_id.eq.global,user_id.eq.$effectiveUid');
      } else {
        query = query.eq('user_id', 'global');
      }
      if (clearedAt != null) {
        query = query.gt('created_at', clearedAt.toUtc().toIso8601String());
      }
      if (onlyActive) {
        final nowIso = DateTime.now().toUtc().toIso8601String();
        query = query.or(
          'status.eq.sent,and(status.eq.scheduled,scheduled_at.lte.$nowIso)',
        );
      }
      final res = await query.order('created_at', ascending: false).limit(limit);
      return List<Map<String, dynamic>>.from(res as List);
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
      return [];
    }
  }

  /// Fetch the user's cross-device `notifications_cleared_at` timestamp from `profiles`.
  Future<DateTime?> getClearedAt({String? userId}) async {
    final client = _effectiveClient;
    final effectiveUid = (userId != null && userId.isNotEmpty)
        ? userId
        : client?.auth.currentUser?.id;
    if (client == null || effectiveUid == null || effectiveUid.isEmpty) {
      return null;
    }

    try {
      final res = await client
          .from('profiles')
          .select('notifications_cleared_at')
          .eq('id', effectiveUid)
          .maybeSingle();
      final raw = res?['notifications_cleared_at']?.toString();
      return raw != null ? DateTime.tryParse(raw)?.toUtc() : null;
    } catch (e) {
      debugPrint('Error reading notifications_cleared_at: $e');
      return null;
    }
  }

  /// Persist cross-device `Clear All` timestamp via RPC without touching any
  /// rows in `public.notifications` (zero read/click count inflation).
  Future<DateTime?> clearAllNotifications() async {
    final client = _effectiveClient;
    if (client == null) return null;

    try {
      final res = await client.rpc('clear_user_notifications');
      final raw = res?.toString();
      return raw != null ? DateTime.tryParse(raw)?.toUtc() : DateTime.now().toUtc();
    } catch (e) {
      debugPrint('Error clearing notifications: $e');
      return null;
    }
  }

  /// Realtime Stream of genuinely NEW incoming notifications for [userId].
  ///
  /// Ignores routine UPDATE events (e.g. `clicks` or `read_by` updates) so
  /// reading/clicking a notification never triggers duplicate popups for others.
  Stream<Map<String, dynamic>> streamIncomingNotifications({String? userId}) {
    final client = _effectiveClient;
    if (client == null) return const Stream.empty();

    final effectiveUid = (userId != null && userId.isNotEmpty)
        ? userId
        : client.auth.currentUser?.id;

    final controller = StreamController<Map<String, dynamic>>.broadcast();

    void handleRecord(PostgresChangePayload payload, {required bool isInsert}) {
      if (controller.isClosed) return;
      final record = payload.newRecord;
      if (record.isEmpty) return;

      // Strictly filter to global broadcasts or this user's personal rows
      final rowUserId = record['user_id']?.toString() ?? 'global';
      if (rowUserId != 'global' && rowUserId != effectiveUid) {
        return;
      }

      final newStatus = (record['status'] ?? 'sent').toString().toLowerCase();
      if (isInsert) {
        final scheduledAtStr = record['scheduled_at']?.toString();
        final isDue = scheduledAtStr == null ||
            (DateTime.tryParse(scheduledAtStr)?.isBefore(DateTime.now().toUtc()) ?? true);
        if (newStatus == 'sent' || (newStatus == 'scheduled' && isDue) || newStatus.isEmpty) {
          controller.add(Map<String, dynamic>.from(record));
        }
        return;
      }

      // UPDATE: ONLY deliver when a scheduled notification transitions to 'sent'
      final oldStatus = (payload.oldRecord['status'] ?? '').toString().toLowerCase();
      if (oldStatus == 'scheduled' && newStatus == 'sent') {
        controller.add(Map<String, dynamic>.from(record));
      }
    }

    try {
      final channel = client.channel('public:notifications_realtime_${effectiveUid ?? 'anon'}');
      channel
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'notifications',
            callback: (payload) => handleRecord(payload, isInsert: true),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'notifications',
            callback: (payload) => handleRecord(payload, isInsert: false),
          )
          .subscribe((status, [error]) {
        if (status == RealtimeSubscribeStatus.subscribed) {
          debugPrint('Supabase Realtime notifications channel subscribed successfully');
        } else if (error != null) {
          debugPrint('Supabase Realtime notifications subscription notice: $status, $error');
        }
      });

      controller.onCancel = () {
        channel.unsubscribe();
      };
    } catch (e) {
      debugPrint('Realtime notification stream error: $e');
    }

    return controller.stream;
  }

  /// Mark a notification as read using the hardened RPC (per-user `read_by` for global rows).
  Future<void> markRead(String notificationId, {String? userId}) async {
    final client = _effectiveClient;
    if (client == null || notificationId.isEmpty) return;

    try {
      await client.rpc('mark_notification_read', params: {
        'p_notification_id': notificationId,
        'p_user_id': userId ?? client.auth.currentUser?.id,
      });
    } catch (e) {
      debugPrint('Error marking notification read: $e');
    }
  }

  /// Record a CTA click on a notification.
  Future<void> recordClick(String notificationId) async {
    final client = _effectiveClient;
    if (client == null || notificationId.isEmpty) return;

    try {
      await client.rpc('increment_notification_clicks', params: {
        'p_notification_id': notificationId,
      });
    } catch (e) {
      debugPrint('Error recording notification click: $e');
    }
  }

  /// Unified helper for Admin App dialogs to persist a notification row and
  /// optionally trigger FCM HTTP v1 push delivery via `send-push`.
  ///
  /// Throws on DB insert failure so callers never show a fake success toast.
  Future<({String id, bool fcmDispatched})> dispatchNotification({
    String? id,
    String userId = 'global',
    required String title,
    required String message,
    String type = 'alert',
    String channel = 'push',
    String targetSegment = 'all',
    String? imageUrl,
    String? actionUrl,
    String? actionLabel,
    bool isScheduled = false,
    DateTime? scheduledAt,
    List<String>? targetTokens,
  }) async {
    final client = _effectiveClient;
    if (client == null) {
      throw StateError('Database connection is not initialized.');
    }

    final notifId = (id != null && id.isNotEmpty)
        ? id
        : 'notif-${DateTime.now().millisecondsSinceEpoch}';
    final effectiveUserId = userId.trim().isNotEmpty ? userId.trim() : 'global';

    await client.from('notifications').insert({
      'id': notifId,
      'user_id': effectiveUserId,
      'title': title,
      'message': message,
      'image_url': imageUrl,
      'type': type,
      'channel': channel,
      'target_segment': targetSegment,
      'action_url': actionUrl,
      'action_label': actionLabel,
      'is_read': false,
      'status': isScheduled ? 'scheduled' : 'sent',
      'scheduled_at': isScheduled && scheduledAt != null
          ? scheduledAt.toUtc().toIso8601String()
          : null,
    });

    bool fcmDispatched = false;
    if (!isScheduled && channel == 'push') {
      try {
        List<String> resolvedTokens = targetTokens ?? const [];
        if (resolvedTokens.isEmpty && effectiveUserId != 'global') {
          final tokenRes = await client
              .from('user_device_tokens')
              .select('token')
              .eq('user_id', effectiveUserId);
          resolvedTokens = (tokenRes as List)
              .map((r) => r['token']?.toString() ?? '')
              .where((t) => t.isNotEmpty)
              .toList();
        }

        final funcRes = await client.functions.invoke(
          'send-push',
          body: {
            'title': title.isNotEmpty ? title : 'Announcement',
            'body': message,
            'imageUrl': imageUrl,
            'userId': effectiveUserId,
            'targetTopic': targetSegment == 'all' ? 'all_users' : targetSegment,
            'targetSegment': targetSegment,
            'targetTokens': resolvedTokens.isNotEmpty ? resolvedTokens : null,
            'actionUrl': (actionUrl != null && actionUrl.isNotEmpty) ? actionUrl : '/tests',
            'actionLabel': (actionLabel != null && actionLabel.isNotEmpty) ? actionLabel : 'Open',
            'notificationId': notifId,
            'channel': channel,
            'data': {
              'type': type,
              'channel': channel,
              'action_label': actionLabel ?? '',
            },
          },
        );
        if (funcRes.status == 200) {
          final data = funcRes.data;
          fcmDispatched = data is Map ? (data['fcmDispatched'] == true) : true;
        }
      } catch (e) {
        debugPrint('FCM send-push dispatch notice: $e');
      }
    }

    return (id: notifId, fcmDispatched: fcmDispatched);
  }
}
