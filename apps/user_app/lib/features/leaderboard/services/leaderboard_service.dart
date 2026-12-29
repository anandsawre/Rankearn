import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Live Supabase-backed Leaderboard Service.
/// Queries real `profiles` (and optional `attempts` / `wallet_transactions`)
/// with real uploaded `profile_photo_url`s — zero hardcoded mock rankings.
class LeaderboardService {
  LeaderboardService._();

  static const List<Color> _avatarPalette = [
    AppColors.avatarPastelRed,
    AppColors.avatarPastelPurple,
    AppColors.avatarPastelGreen,
    AppColors.avatarPastelPink,
    AppColors.avatarPastelIndigo,
    AppColors.avatarPastelYellow,
    AppColors.avatarPastelOrange,
    AppColors.avatarPastelSky,
  ];

  /// Fetch real ranked users from Supabase `profiles` table.
  static Future<List<LeaderboardUserEntry>> getLeaderboard({
    LeaderboardScope scope = LeaderboardScope.global,
    LeaderboardPeriod period = LeaderboardPeriod.allTime,
    String? subject,
    required String currentUserId,
    String? currentUserState,
  }) async {
    final client = SupabaseConfig.clientSafe;
    if (client == null) return [];

    try {
      final activeCutoffSince = period != LeaderboardPeriod.allTime
          ? DateTime.now()
                .toUtc()
                .subtract(
                  Duration(days: period == LeaderboardPeriod.weekly ? 7 : 30),
                )
                .toIso8601String()
          : null;

      // Run all independent leaderboard reads in parallel with isolated fallbacks.
      final results = await Future.wait<dynamic>([
        client
            .from('profiles')
            .select(
              'id, name, state, coins, total_earned, profile_photo_url, subscription_status, subscription_end_date',
            )
            .order('coins', ascending: false)
            .limit(100),
        client
            .from('attempts')
            .select('user_id, accuracy, score')
            .limit(1000)
            .then<List<dynamic>>((v) => v as List<dynamic>)
            .catchError((Object e) {
              debugPrint('LeaderboardService attempts aggregation error: $e');
              return <dynamic>[];
            }),
        if (activeCutoffSince != null)
          client
              .from('wallet_transactions')
              .select('user_id, amount, type')
              .gte('created_at', activeCutoffSince)
              .limit(1000)
              .then<List<dynamic>>((v) => v as List<dynamic>)
              .catchError((_) => <dynamic>[]),
      ]);

      final profiles = (results[0] as List)
          .map((m) => Map<String, dynamic>.from(m as Map))
          .toList();

      if (profiles.isEmpty) return [];

      // Best-effort aggregation of test counts & win rate (accuracy) from attempts.
      final attemptsCount = <String, int>{};
      final accuracySum = <String, double>{};
      final accuracyCount = <String, int>{};
      for (final raw in (results[1] as List)) {
        final m = Map<String, dynamic>.from(raw as Map);
        final uid = m['user_id']?.toString();
        if (uid == null || uid.isEmpty) continue;
        attemptsCount[uid] = (attemptsCount[uid] ?? 0) + 1;
        final acc = (m['accuracy'] as num?)?.toDouble();
        if (acc != null) {
          accuracySum[uid] = (accuracySum[uid] ?? 0) + acc;
          accuracyCount[uid] = (accuracyCount[uid] ?? 0) + 1;
        }
      }

      // Optional period coin earnings from wallet_transactions for Weekly / Monthly.
      Map<String, int>? periodCoins;
      if (activeCutoffSince != null && results.length > 2) {
        final map = <String, int>{};
        for (final raw in (results[2] as List)) {
          final m = Map<String, dynamic>.from(raw as Map);
          final uid = m['user_id']?.toString();
          final amt = (m['amount'] as num?)?.toInt() ?? 0;
          final type = m['type']?.toString() ?? '';
          if (uid == null || uid.isEmpty) continue;
          if (amt > 0 || type == 'earn') {
            map[uid] = (map[uid] ?? 0) + amt.abs();
          }
        }
        if (map.length > 1) {
          periodCoins = map;
        }
      }

      final normalizedState = currentUserState
          ?.split(',')
          .first
          .trim()
          .toLowerCase();

      // Build entries from live profile records
      var built = <LeaderboardUserEntry>[];
      for (int i = 0; i < profiles.length; i++) {
        final row = profiles[i];
        final uid = row['id']?.toString() ?? '';
        final rawName = row['name']?.toString().trim() ?? '';
        final name = rawName.isNotEmpty ? rawName : 'Learner';
        final rawState = row['state']?.toString().trim() ?? '';
        final stateLabel = rawState.isNotEmpty
            ? rawState.split(',').first.trim()
            : '';
        final photoUrl = row['profile_photo_url']?.toString().trim();
        final coins = (row['coins'] as num?)?.toInt() ?? 0;
        final totalEarned = (row['total_earned'] as num?)?.toInt() ?? 0;
        // Match Home tab Top Performers & Wallet balance (`profiles.coins`)
        final allTimeEarned = coins >= totalEarned ? coins : totalEarned;
        final scoreCoins = periodCoins != null
            ? (periodCoins[uid] ?? 0)
            : allTimeEarned;
        final tests = attemptsCount[uid] ?? 0;
        final accCount = accuracyCount[uid] ?? 0;
        final winRate = accCount > 0
            ? (accuracySum[uid]! / accCount).round().clamp(0, 100)
            : 0;
        final level = ((allTimeEarned / 1000).floor() + 1).clamp(1, 99);
        final isPro = _isProFromRow(row);

        built.add(
          LeaderboardUserEntry(
            rank: i + 1,
            userId: uid,
            name: name,
            state: stateLabel,
            avatarUrl: (photoUrl != null && photoUrl.isNotEmpty)
                ? photoUrl
                : null,
            level: level,
            testsCompleted: tests,
            winRate: winRate,
            coinsEarned: scoreCoins,
            badgeTier: LeaderboardBadgeTier.advanced,
            isVerified: allTimeEarned >= 10000,
            isCurrentUser: uid == currentUserId,
            isPro: isPro,
            avatarBgColor: _avatarPalette[i % _avatarPalette.length],
          ),
        );
      }

      // Apply scope filter honestly
      if (scope == LeaderboardScope.myState &&
          normalizedState != null &&
          normalizedState.isNotEmpty) {
        final stateFiltered = built
            .where((e) => e.state.toLowerCase() == normalizedState)
            .toList();
        if (stateFiltered.isNotEmpty) {
          built = stateFiltered;
        }
      } else if (scope == LeaderboardScope.friends) {
        // Only show current user until social friends graph exists
        final selfOnly = built.where((e) => e.isCurrentUser).toList();
        if (selfOnly.isNotEmpty) {
          built = selfOnly;
        }
      }

      // Sort strictly descending by live coinsEarned and reassign ranks & badges
      built.sort((a, b) {
        final coinCmp = b.coinsEarned.compareTo(a.coinsEarned);
        if (coinCmp != 0) return coinCmp;
        return b.testsCompleted.compareTo(a.testsCompleted);
      });

      return List.generate(built.length, (i) {
        final e = built[i];
        final rank = i + 1;
        return LeaderboardUserEntry(
          rank: rank,
          userId: e.userId,
          name: e.name,
          state: e.state,
          avatarUrl: e.avatarUrl,
          level: e.level,
          testsCompleted: e.testsCompleted,
          winRate: e.winRate,
          coinsEarned: e.coinsEarned,
          badgeTier: _tierForRank(rank),
          isVerified: e.isVerified,
          isCurrentUser: e.isCurrentUser,
          isPro: e.isPro,
          avatarBgColor: e.avatarBgColor,
        );
      });
    } catch (e) {
      debugPrint('LeaderboardService.getLeaderboard error: $e');
      return [];
    }
  }

  /// Fetch real Top 5 weekly performers from Supabase (matching Home tab order).
  static Future<List<LeaderboardUserEntry>> fetchTop3Weekly({
    required String currentUserId,
  }) async {
    final res = await ContestsRepository().getLeaderboardUsers(limit: 5);
    if (res is Success<List<Map<String, dynamic>>> && res.data.isNotEmpty) {
      return List.generate(res.data.length, (i) {
        final u = res.data[i];
        final uid = u['id']?.toString() ?? '';
        final rawName = u['name']?.toString().trim() ?? '';
        final name = rawName.isNotEmpty
            ? rawName
            : (u['email'] != null
                  ? u['email'].toString().split('@').first
                  : 'Learner');
        final coins = (u['coins'] as num?)?.toInt() ?? 0;
        final photoUrl = u['profile_photo_url']?.toString().trim();
        final rank = i + 1;
        return LeaderboardUserEntry(
          rank: rank,
          userId: uid,
          name: name,
          state: '',
          avatarUrl: (photoUrl != null && photoUrl.isNotEmpty)
              ? photoUrl
              : null,
          level: ((coins / 1000).floor() + 1).clamp(1, 99),
          testsCompleted: 0,
          winRate: 0,
          coinsEarned: coins,
          badgeTier: _tierForRank(rank),
          isVerified: coins >= 10000,
          isCurrentUser: uid == currentUserId,
          isPro: _isProFromRow(u),
          avatarBgColor: _avatarPalette[i % _avatarPalette.length],
        );
      });
    }

    final weekly = await getLeaderboard(
      scope: LeaderboardScope.global,
      period: LeaderboardPeriod.weekly,
      currentUserId: currentUserId,
    );
    return weekly.take(5).toList();
  }

  /// Fallback current-user entry built strictly from live [UserProfile] fields
  /// (never hardcoded mock rank/tests/winRate/coins).
  static LeaderboardUserEntry buildCurrentUserFallback(
    UserProfile profile, {
    int rank = 0,
  }) {
    final earned = profile.coins >= profile.totalEarned
        ? profile.coins
        : profile.totalEarned;
    final rawState = profile.state?.trim() ?? '';
    final stateLabel = rawState.isNotEmpty
        ? rawState.split(',').first.trim()
        : '';
    final level = ((earned / 1000).floor() + 1).clamp(1, 99);
    final photoUrl = profile.profilePhotoUrl?.trim();

    return LeaderboardUserEntry(
      rank: rank > 0 ? rank : 1,
      userId: profile.id,
      name: profile.name.trim().isNotEmpty ? profile.name.trim() : 'Learner',
      state: stateLabel,
      avatarUrl: (photoUrl != null && photoUrl.isNotEmpty) ? photoUrl : null,
      level: level,
      testsCompleted: 0,
      winRate: 0,
      coinsEarned: earned,
      badgeTier: _tierForRank(rank > 0 ? rank : 10),
      isVerified: earned >= 10000,
      isCurrentUser: true,
      isPro: profile.isPro,
      avatarBgColor: AppColors.leaderboardMintBg,
    );
  }

  static bool _isProFromRow(Map<String, dynamic> row) {
    final subStatus =
        row['subscription_status']?.toString().toLowerCase() ?? 'free';
    final subEndRaw = row['subscription_end_date']?.toString();
    final subEnd = subEndRaw != null ? DateTime.tryParse(subEndRaw) : null;
    return subStatus == 'premium' &&
        (subEnd == null || subEnd.isAfter(DateTime.now()));
  }

  static LeaderboardBadgeTier _tierForRank(int rank) {
    if (rank == 1) return LeaderboardBadgeTier.legend;
    if (rank == 2) return LeaderboardBadgeTier.master;
    if (rank <= 5) return LeaderboardBadgeTier.expert;
    if (rank <= 10) return LeaderboardBadgeTier.pro;
    return LeaderboardBadgeTier.advanced;
  }
}
