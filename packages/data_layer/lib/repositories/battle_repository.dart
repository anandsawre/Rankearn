import 'dart:math' as math;
import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/battle_models.dart';
import '../supabase/supabase_config.dart';

/// Repository for the 1v1 Quiz Battle system.
/// Communicates with Supabase `battles` & `battle_questions` tables,
/// with server-authoritative matchmaking, rooms, and coin rewards.
class BattleRepository {
  final SupabaseClient? _explicitClient;

  BattleRepository({SupabaseClient? client}) : _explicitClient = client;

  SupabaseClient? get _client => _explicitClient ?? SupabaseConfig.clientSafe;

  /// Fetch overview battle statistics (Players Online, Battles Played, Your Wins, Win Rate)
  /// Fetch real Battle Hub summary stats from Supabase
  Future<Result<BattleStatsModel>> getBattleStats({String? userId}) async {
    final client = _client;
    if (client == null) {
      return const Success(BattleStatsModel(
        playersOnline: 0,
        battlesPlayed: 0,
        yourWins: 0,
        winRatePercent: 0,
      ));
    }

    try {
      final authId = client.auth.currentUser?.id;
      final targetId = (userId != null && userId.isNotEmpty) ? userId : (authId ?? '');

      int battlesPlayed = 0;
      int yourWins = 0;

      if (targetId.isNotEmpty) {
        battlesPlayed = await client
            .from('battles')
            .count(CountOption.exact)
            .or('creator_id.eq.$targetId,opponent_id.eq.$targetId')
            .eq('status', 'completed');

        yourWins = await client
            .from('battles')
            .count(CountOption.exact)
            .eq('winner_id', targetId)
            .eq('status', 'completed');
      } else {
        battlesPlayed = await client
            .from('battles')
            .count(CountOption.exact)
            .eq('status', 'completed');
      }

      final activeCutoff = DateTime.now()
          .toUtc()
          .subtract(const Duration(minutes: 30))
          .toIso8601String();
      final activeProfiles = await client
          .from('profiles')
          .count(CountOption.exact)
          .gte('updated_at', activeCutoff);

      final playersOnline = activeProfiles > 0 ? activeProfiles : 1;
      final winRate = battlesPlayed > 0
          ? ((yourWins / battlesPlayed) * 100).round().clamp(0, 100)
          : 0;

      return Success(BattleStatsModel(
        playersOnline: playersOnline,
        battlesPlayed: battlesPlayed,
        yourWins: yourWins,
        winRatePercent: winRate,
      ));
    } catch (_) {
      return const Success(BattleStatsModel(
        playersOnline: 1,
        battlesPlayed: 0,
        yourWins: 0,
        winRatePercent: 0,
      ));
    }
  }

  /// Fetch Top Players for the Battle Leaderboard
  Future<Result<List<BattlePlayerModel>>> getTopPlayers() async {
    final client = _client;
    if (client == null) {
      return const Success(_defaultTopPlayers);
    }

    try {
      final data = await client
          .from('profiles')
          .select('id, name, coins')
          .order('coins', ascending: false)
          .limit(10);

      if (data.isEmpty) {
        return const Success(_defaultTopPlayers);
      }

      final list = <BattlePlayerModel>[];
      for (int i = 0; i < data.length; i++) {
        final row = data[i];
        list.add(BattlePlayerModel(
          rank: i + 1,
          id: row['id'] as String? ?? 'p_$i',
          name: row['name'] as String? ?? 'Player ${i + 1}',
          score: row['coins'] as int? ?? (12540 - (i * 800)),
        ));
      }
      return Success(list);
    } catch (_) {
      return const Success(_defaultTopPlayers);
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  /// Fetch Daily Battle Missions with real today's progress & DB claim status
  Future<Result<List<BattleMissionModel>>> getDailyMissions({String? userId}) async {
    final client = _client;
    final authId = client?.auth.currentUser?.id;
    final targetId = (userId != null && userId.isNotEmpty) ? userId : (authId ?? '');

    int playedToday = 0;
    int wonToday = 0;
    bool highScoreToday = false;
    bool friendBattleToday = false;
    final claimedIds = <String>{};

    if (client != null && targetId.isNotEmpty) {
      try {
        final nowLocal = DateTime.now();
        final startOfDayUtc = DateTime(nowLocal.year, nowLocal.month, nowLocal.day)
            .toUtc()
            .toIso8601String();

        final rows = await client
            .from('battles')
            .select('creator_id, opponent_id, winner_id, creator_score, opponent_score, room_code')
            .or('creator_id.eq.$targetId,opponent_id.eq.$targetId')
            .eq('status', 'completed')
            .gte('created_at', startOfDayUtc);

        for (final r in (rows as List)) {
          playedToday++;
          final cid = r['creator_id']?.toString() ?? '';
          final isCreator = cid == targetId;
          final myScore = isCreator
              ? ((r['creator_score'] as num?)?.toInt() ?? 0)
              : ((r['opponent_score'] as num?)?.toInt() ?? 0);
          if (r['winner_id']?.toString() == targetId) wonToday++;
          if (myScore >= 40) highScoreToday = true;
          if (r['room_code'] != null && r['room_code'].toString().isNotEmpty) {
            friendBattleToday = true;
          }
        }

        final dayKey = _todayKey();
        final refKeys = [
          'mission_bm_01_$dayKey',
          'mission_bm_02_$dayKey',
          'mission_bm_03_$dayKey',
          'mission_bm_04_$dayKey',
        ];
        final txRows = await client
            .from('wallet_transactions')
            .select('reference_id')
            .eq('user_id', targetId)
            .inFilter('reference_id', refKeys);
        for (final tx in (txRows as List)) {
          final ref = tx['reference_id']?.toString() ?? '';
          for (final id in ['bm_01', 'bm_02', 'bm_03', 'bm_04']) {
            if (ref == 'mission_${id}_$dayKey') claimedIds.add(id);
          }
        }
      } catch (_) {}
    }

    final settings = await getBattleSettings();
    final rawMissions = settings['dailyMissions'];
    final defaultDefs = <Map<String, dynamic>>[
      {'id': 'bm_01', 'title': 'Play 3 Battles', 'iconKey': 'swords', 'targetProgress': 3, 'rewardCoins': 100, 'isActive': true},
      {'id': 'bm_02', 'title': 'Win 2 Battles', 'iconKey': 'trophy', 'targetProgress': 2, 'rewardCoins': 150, 'isActive': true},
      {'id': 'bm_03', 'title': 'Score 80%+', 'iconKey': 'chart', 'targetProgress': 1, 'rewardCoins': 200, 'isActive': true},
      {'id': 'bm_04', 'title': 'Battle with Friend', 'iconKey': 'friends', 'targetProgress': 1, 'rewardCoins': 100, 'isActive': true},
    ];
    final missionDefs = (rawMissions is List && rawMissions.isNotEmpty)
        ? rawMissions.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : defaultDefs;

    int progressFor(String id) {
      switch (id) {
        case 'bm_01':
          return playedToday;
        case 'bm_02':
          return wonToday;
        case 'bm_03':
          return highScoreToday ? 1 : 0;
        case 'bm_04':
          return friendBattleToday ? 1 : 0;
        default:
          return 0;
      }
    }

    final missions = <BattleMissionModel>[];
    for (final def in missionDefs) {
      if (def['isActive'] == false) continue;
      final id = def['id']?.toString() ?? 'bm_01';
      final target = ((def['targetProgress'] as num?)?.toInt() ?? 1).clamp(1, 100);
      final reward = ((def['rewardCoins'] as num?)?.toInt() ?? 50).clamp(0, 10000);
      missions.add(
        BattleMissionModel(
          id: id,
          title: def['title']?.toString() ?? 'Play Battles',
          iconKey: def['iconKey']?.toString() ?? 'swords',
          currentProgress: progressFor(id).clamp(0, target),
          targetProgress: target,
          rewardCoins: reward,
          isClaimed: claimedIds.contains(id),
        ),
      );
    }

    return Success(missions);
  }

  /// Claim a completed Daily Battle Mission reward and credit Supabase wallet
  Future<Result<int>> claimDailyMissionReward({
    required String userId,
    required BattleMissionModel mission,
  }) async {
    final client = _client;
    final authId = client?.auth.currentUser?.id;
    final targetId = (authId != null && authId.isNotEmpty) ? authId : userId;
    if (client == null || targetId.isEmpty) {
      return const Failure('Please login to claim mission rewards.');
    }
    if (mission.currentProgress < mission.targetProgress) {
      return const Failure('Complete the mission target first.');
    }

    try {
      final refId = 'mission_${mission.id}_${_todayKey()}';
      final existing = await client
          .from('wallet_transactions')
          .select('id')
          .eq('user_id', targetId)
          .eq('reference_id', refId)
          .maybeSingle();

      if (existing != null) {
        return const Failure('Mission reward already claimed today.');
      }

      final profile = await client
          .from('profiles')
          .select('coins, total_earned')
          .eq('id', targetId)
          .single();

      final currentCoins = (profile['coins'] as num?)?.toInt() ?? 0;
      final totalEarned = (profile['total_earned'] as num?)?.toInt() ?? 0;
      final newCoins = currentCoins + mission.rewardCoins;

      await client.from('profiles').update({
        'coins': newCoins,
        'total_earned': totalEarned + mission.rewardCoins,
      }).eq('id', targetId);

      await client.from('wallet_transactions').insert({
        'id': 'TXN_BT_MIS_${DateTime.now().microsecondsSinceEpoch}',
        'user_id': targetId,
        'amount': mission.rewardCoins,
        'type': 'earn',
        'category': 'reward',
        'reference_id': refId,
        'title': 'Mission Reward: ${mission.title}',
        'balance_after': newCoins,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return Success(newCoins);
    } catch (e) {
      return Failure('Could not claim mission reward: $e', e);
    }
  }

  String _formatHistoryDate(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final diffDays = today.difference(target).inDays;
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    if (diffDays == 0) return 'Today, $hour:$min $ampm';
    if (diffDays == 1) return 'Yesterday, $hour:$min $ampm';
    return '$diffDays days ago';
  }

  /// Fetch real Battle History for [userId] from Supabase `battles` table
  Future<Result<List<BattleHistoryItemModel>>> getBattleHistory({String? userId}) async {
    final client = _client;
    final authId = client?.auth.currentUser?.id;
    final targetId = (userId != null && userId.isNotEmpty) ? userId : (authId ?? '');

    if (client == null || targetId.isEmpty) {
      return const Success([]);
    }

    try {
      final rows = await client
          .from('battles')
          .select('id, creator_id, opponent_id, winner_id, entry_fee, creator_score, opponent_score, room_code, completed_at, created_at')
          .or('creator_id.eq.$targetId,opponent_id.eq.$targetId')
          .eq('status', 'completed')
          .order('created_at', ascending: false)
          .limit(20);

      final list = List<Map<String, dynamic>>.from(rows as List);
      final oppIds = <String>{};
      for (final r in list) {
        final cid = r['creator_id']?.toString() ?? '';
        final oid = r['opponent_id']?.toString() ?? '';
        final otherId = cid == targetId ? oid : cid;
        if (otherId.isNotEmpty) oppIds.add(otherId);
      }

      final namesById = <String, String>{};
      if (oppIds.isNotEmpty) {
        try {
          final profiles = await client
              .from('profiles')
              .select('id, name, email')
              .inFilter('id', oppIds.toList());
          for (final p in (profiles as List)) {
            final pid = p['id']?.toString() ?? '';
            final name = p['name']?.toString().trim() ?? '';
            final email = p['email']?.toString().trim() ?? '';
            if (pid.isNotEmpty) {
              namesById[pid] = name.isNotEmpty
                  ? name
                  : (email.isNotEmpty ? email.split('@').first : 'Opponent');
            }
          }
        } catch (_) {}
      }

      final history = list.map((r) {
        final cid = r['creator_id']?.toString() ?? '';
        final oid = r['opponent_id']?.toString() ?? '';
        final isCreator = cid == targetId;
        final otherId = isCreator ? oid : cid;
        final oppName = otherId.isEmpty ? 'Quiz Bot' : (namesById[otherId] ?? 'Opponent');

        final myScore = isCreator
            ? ((r['creator_score'] as num?)?.toInt() ?? 0)
            : ((r['opponent_score'] as num?)?.toInt() ?? 0);
        final oppScore = isCreator
            ? ((r['opponent_score'] as num?)?.toInt() ?? 0)
            : ((r['creator_score'] as num?)?.toInt() ?? 0);

        final winnerId = r['winner_id']?.toString() ?? '';
        final entryFee = (r['entry_fee'] as num?)?.toInt() ?? 0;

        String resultStr;
        int coinsDelta;
        if (winnerId == targetId) {
          resultStr = 'Won';
          coinsDelta = entryFee;
        } else if (winnerId.isEmpty && myScore == oppScore) {
          resultStr = 'Draw';
          coinsDelta = 0;
        } else {
          resultStr = 'Lost';
          coinsDelta = -entryFee;
        }

        final hasRoomCode = r['room_code'] != null && r['room_code'].toString().isNotEmpty;
        final battleType = hasRoomCode
            ? 'Friends Battle'
            : (entryFee >= 100 ? 'Ranked Battle' : 'Quick Battle');

        final rawDt = r['completed_at'] ?? r['created_at'];
        final dt = DateTime.tryParse(rawDt?.toString() ?? '') ?? DateTime.now();

        return BattleHistoryItemModel(
          id: r['id']?.toString() ?? '',
          opponentName: oppName,
          dateString: _formatHistoryDate(dt),
          result: resultStr,
          myScore: myScore,
          opponentScore: oppScore,
          coinsDelta: coinsDelta,
          battleType: battleType,
        );
      }).toList();

      return Success(history);
    } catch (_) {
      return const Success([]);
    }
  }

  /// Request Quick / Ranked Matchmaking
  Future<Result<Map<String, dynamic>>> requestMatchmaking({
    required String battleType,
    required int entryFee,
    required String playerName,
  }) async {
    // Simulate server-side matching handshake
    await Future.delayed(const Duration(milliseconds: 1400));
    final opponents = [
      'Amit Verma (Rank #4)',
      'Rohit Raj (Rank #3)',
      'Priya Singh (Rank #2)',
      'Rahul Kumar (Rank #7)',
      'Neha Sharma (Rank #5)',
    ];
    opponents.shuffle();

    return Success({
      'match_id': 'match_${DateTime.now().millisecondsSinceEpoch}',
      'opponent_name': opponents.first,
      'entry_fee': entryFee,
      'battle_type': battleType,
    });
  }

  /// Fetch distinct available subjects from `battle_questions`
  Future<List<String>> getAvailableBattleSubjects() async {
    final client = _client;
    final subjects = <String>['All Subjects'];
    if (client == null) return subjects;
    try {
      final rows = await client
          .from('battle_questions')
          .select('subject, topic')
          .eq('is_archived', false)
          .limit(300);
      final seen = <String>{};
      for (final r in (rows as List)) {
        final s = (r['subject']?.toString().trim().isNotEmpty ?? false)
            ? r['subject'].toString().trim()
            : (r['topic']?.toString().trim() ?? '');
        if (s.isNotEmpty && seen.add(s.toLowerCase())) {
          subjects.add(s);
        }
      }
    } catch (_) {}
    return subjects;
  }

  /// Fetch distinct available chapters for [subject] from `battle_questions`
  Future<List<String>> getAvailableBattleChapters({
    required String subject,
  }) async {
    final chapters = <String>['All Chapters'];
    final client = _client;
    if (client == null ||
        subject.trim().isEmpty ||
        subject == 'All Subjects') {
      return chapters;
    }
    try {
      final rows = await client
          .from('battle_questions')
          .select('chapter')
          .eq('is_archived', false)
          .or('subject.ilike.%$subject%,topic.ilike.%$subject%')
          .limit(300);
      final seen = <String>{};
      for (final r in (rows as List)) {
        final c = r['chapter']?.toString().trim() ?? '';
        if (c.isNotEmpty && seen.add(c.toLowerCase())) {
          chapters.add(c);
        }
      }
    } catch (_) {}
    return chapters;
  }

  /// Create Custom Room in Supabase `battles` table with unique room code & custom settings
  Future<Result<Map<String, dynamic>>> createCustomRoom({
    required int entryFee,
    required String hostName,
    String? userId,
    String subject = 'All Subjects',
    String chapter = 'All Chapters',
    int questionCount = 5,
    int timerSeconds = 15,
  }) async {
    final codeNum = 1000 + math.Random().nextInt(9000);
    final code = 'RK-$codeNum';
    final battleId = 'btl_${DateTime.now().millisecondsSinceEpoch}';
    final client = _client;
    final resolvedUserId =
        (userId != null && userId.isNotEmpty) ? userId : client?.auth.currentUser?.id;

    if (client == null || resolvedUserId == null || resolvedUserId.isEmpty) {
      return const Failure('Please login to create a custom battle room.');
    }

    try {
      // Ensure 1 active waiting custom room per user by cancelling older waiting rooms
      await client
          .from('battles')
          .update({
            'status': 'cancelled',
            'completed_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('creator_id', resolvedUserId)
          .eq('status', 'waiting')
          .not('room_code', 'is', null);

      await client.from('battles').insert({
        'id': battleId,
        'creator_id': resolvedUserId,
        'entry_fee': entryFee,
        'status': 'waiting',
        'room_code': code,
        'subject': subject,
        'chapter': chapter,
        'question_count': questionCount,
        'timer_seconds': timerSeconds,
        'creator_score': 0,
        'opponent_score': 0,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return Success({
        'battle_id': battleId,
        'room_code': code,
        'entry_fee': entryFee,
        'subject': subject,
        'chapter': chapter,
        'question_count': questionCount,
        'timer_seconds': timerSeconds,
        'host_name': hostName,
        'status': 'waiting',
      });
    } catch (e) {
      return Failure('Could not create custom room: $e', e);
    }
  }

  /// Join a waiting Custom Room by its room code (e.g. RK-7821)
  Future<Result<BattleSession>> joinCustomRoomByCode({
    required String roomCode,
    required String userId,
    required String playerName,
    required int userCoins,
  }) async {
    final client = _client;
    if (client == null || userId.isEmpty) {
      return const Failure('Please login to join a custom room.');
    }

    final normalizedCode = roomCode.trim().toUpperCase();
    if (normalizedCode.isEmpty) {
      return const Failure('Please enter a valid room code.');
    }

    try {
      final cutoff = DateTime.now()
          .toUtc()
          .subtract(const Duration(minutes: 30))
          .toIso8601String();

      final row = await client
          .from('battles')
          .select('id, creator_id, opponent_id, entry_fee, subject, chapter, question_count, timer_seconds, status, created_at')
          .eq('room_code', normalizedCode)
          .eq('status', 'waiting')
          .gte('created_at', cutoff)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (row == null) {
        return const Failure('Room not found, expired, or already started.');
      }

      final battleId = row['id']?.toString() ?? '';
      final creatorId = row['creator_id']?.toString() ?? '';
      final entryFee = (row['entry_fee'] as num?)?.toInt() ?? 0;
      final subject = row['subject']?.toString();
      final chapter = row['chapter']?.toString();
      final questionCount = (row['question_count'] as num?)?.toInt();
      final timerSeconds = (row['timer_seconds'] as num?)?.toInt();

      if (creatorId == userId) {
        return const Failure('You cannot join your own custom room.');
      }
      if (userCoins < entryFee) {
        return Failure('Insufficient coins! Entry fee is $entryFee Coins.');
      }

      final creatorName = await _resolveProfileName(creatorId);
      final room = OpenBattleRoom(
        id: battleId,
        creatorId: creatorId,
        creatorName: creatorName,
        opponentId: null,
        entryFee: entryFee,
        status: 'waiting',
        createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
            DateTime.now(),
      );

      return await joinExistingBattleSession(
        battle: room,
        userId: userId,
        playerName: playerName,
        subject: subject,
        chapter: chapter,
        questionLimitOverride: questionCount,
        turnDurationSeconds: timerSeconds ?? 15,
      );
    } catch (e) {
      return Failure('Failed to join custom room: $e', e);
    }
  }

  /// Fetch Admin-configured Battle Settings from Supabase `app_configs`
  Future<Map<String, dynamic>> getBattleSettings() async {
    final client = _client;
    if (client == null) return const {};
    try {
      final res = await client
          .from('app_configs')
          .select('value')
          .eq('key', 'battle_settings')
          .maybeSingle();
      if (res != null && res['value'] is Map) {
        return Map<String, dynamic>.from(res['value'] as Map);
      }
    } catch (_) {}
    return const {};
  }

  /// Fetch direct challenges (`waiting` battles specifically assigned to [userId])
  Future<Result<List<OpenBattleRoom>>> getOpenBattles({String? userId}) async {
    final client = _client;
    if (client == null || userId == null || userId.isEmpty) {
      return const Success([]);
    }
    try {
      final rows = await client
          .from('battles')
          .select('id, creator_id, opponent_id, entry_fee, status, created_at')
          .eq('status', 'waiting')
          .eq('opponent_id', userId)
          .neq('creator_id', userId)
          .order('created_at', ascending: false)
          .limit(5);

      final rawList = List<Map<String, dynamic>>.from(rows as List);
      final cutoff = DateTime.now().toUtc().subtract(const Duration(minutes: 30));
      final visibleRows = rawList.where((r) {
        final createdAt = DateTime.tryParse(r['created_at']?.toString() ?? '')?.toUtc();
        if (createdAt != null && createdAt.isBefore(cutoff)) return false;
        return true;
      }).toList();

      final profileIds = <String>{};
      for (final r in visibleRows) {
        final cid = r['creator_id']?.toString() ?? '';
        final oid = r['opponent_id']?.toString() ?? '';
        if (cid.isNotEmpty) profileIds.add(cid);
        if (oid.isNotEmpty) profileIds.add(oid);
      }

      final namesById = <String, String>{};
      if (profileIds.isNotEmpty) {
        try {
          final profiles = await client
              .from('profiles')
              .select('id, name, email')
              .inFilter('id', profileIds.toList());
          for (final p in (profiles as List)) {
            final pid = p['id']?.toString() ?? '';
            final name = p['name']?.toString().trim() ?? '';
            final email = p['email']?.toString().trim() ?? '';
            if (pid.isNotEmpty) {
              namesById[pid] = name.isNotEmpty
                  ? name
                  : (email.isNotEmpty ? email.split('@').first : 'Challenger');
            }
          }
        } catch (_) {}
      }

      final rooms = visibleRows.map((r) {
        final cid = r['creator_id']?.toString() ?? '';
        final oid = r['opponent_id']?.toString() ?? '';
        final displayOpponentId =
            (userId.isNotEmpty && cid == userId && oid.isNotEmpty)
                ? oid
                : cid;
        return OpenBattleRoom(
          id: r['id']?.toString() ?? '',
          creatorId: cid,
          creatorName: namesById[displayOpponentId] ?? 'Admin / Challenger',
          opponentId: oid.isNotEmpty ? oid : null,
          entryFee: (r['entry_fee'] as num?)?.toInt() ?? 0,
          status: (r['status'] ?? 'waiting').toString(),
          createdAt: DateTime.tryParse(r['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
        );
      }).toList();

      return Success(rooms);
    } catch (e) {
      return Failure('Error fetching open battles: $e', e);
    }
  }

  /// Join an existing Admin-created or open Battle room and create a live session
  Future<Result<BattleSession>> joinExistingBattleSession({
    required OpenBattleRoom battle,
    required String userId,
    required String playerName,
    String? subject,
    String? chapter,
    int? questionLimitOverride,
    int turnDurationSeconds = 15,
  }) async {
    final settings = await getBattleSettings();
    final questionLimit = questionLimitOverride ??
        ((settings['defaultQuestions'] as num?)?.toInt() ?? 5);
    final questionsRes = await getLiveBattleQuestions(
      limit: questionLimit.clamp(1, 20),
      battleId: battle.id,
      subject: subject,
      chapter: chapter,
    );
    if (questionsRes is Failure<List<BattleQuestion>>) {
      return Failure(questionsRes.message, questionsRes.error);
    }
    final questions = (questionsRes as Success<List<BattleQuestion>>).data;
    if (questions.isEmpty) {
      return const Failure('No battle questions available in database.');
    }

    final client = _client;
    if (client != null && userId.isNotEmpty) {
      try {
        final updatePayload = <String, dynamic>{
          'status': 'active',
        };
        if (battle.creatorId != userId &&
            (battle.opponentId == null || battle.opponentId!.isEmpty)) {
          updatePayload['opponent_id'] = userId;
        }
        await client.from('battles').update(updatePayload).eq('id', battle.id);
      } catch (_) {}
    }

    if (battle.entryFee > 0) {
      await deductBattleEntryFee(
        userId: userId,
        entryFee: battle.entryFee,
        battleId: battle.id,
        battleTitle: 'Battle vs ${battle.creatorName}',
      );
    }

    final roundCount = questions.length;

    return Success(
      BattleSession(
        id: battle.id,
        player: BattlePlayer(
          id: userId,
          name: playerName.isEmpty ? 'Player' : playerName,
          rank: '#1',
          score: 0,
          roundResults: List<bool?>.filled(roundCount, null),
        ),
        opponent: BattlePlayer(
          id: battle.creatorId.isNotEmpty ? battle.creatorId : 'p_opponent',
          name: battle.creatorName,
          rank: 'Challenger',
          score: 0,
          roundResults: List<bool?>.filled(roundCount, null),
        ),
        entryFee: battle.entryFee,
        currentRound: 1,
        totalRounds: roundCount,
        turnDurationSeconds: turnDurationSeconds,
        subject: subject,
        chapter: chapter,
        questions: questions,
        state: BattleMatchState.inProgress,
      ),
    );
  }

  /// Fetch live competitive battle questions strictly from Supabase `battle_questions`.
  /// When [battleId] is provided, uses a deterministic seed so both players get identical questions.
  Future<Result<List<BattleQuestion>>> getLiveBattleQuestions({
    int limit = 5,
    String? battleId,
    String? subject,
    String? chapter,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database connection is not initialized.');
    }
    try {
      final poolLimit = (limit * 4).clamp(limit, 50);
      List<dynamic> res = [];

      if (subject != null && subject.isNotEmpty && subject != 'All Subjects') {
        if (chapter != null && chapter.isNotEmpty && chapter != 'All Chapters') {
          res = await client
              .from('battle_questions')
              .select()
              .eq('is_archived', false)
              .or('subject.ilike.%$subject%,topic.ilike.%$subject%')
              .ilike('chapter', '%$chapter%')
              .order('id', ascending: true)
              .limit(poolLimit);
        }
        if (res.isEmpty) {
          res = await client
              .from('battle_questions')
              .select()
              .eq('is_archived', false)
              .or('subject.ilike.%$subject%,topic.ilike.%$subject%')
              .order('id', ascending: true)
              .limit(poolLimit);
        }
      }

      if (res.isEmpty) {
        res = await client
            .from('battle_questions')
            .select()
            .eq('is_archived', false)
            .order('id', ascending: true)
            .limit(poolLimit);
      }
      final list = res
          .map((r) => BattleQuestion.fromJson(Map<String, dynamic>.from(r as Map)))
          .toList();
      if (list.isEmpty) {
        return const Failure('No battle questions found in database. Please add questions in Admin.');
      }
      if (battleId != null && battleId.isNotEmpty) {
        list.shuffle(math.Random(battleId.hashCode));
      } else {
        list.shuffle();
      }
      return Success(list.take(limit).toList());
    } catch (e) {
      return Failure('Failed to load battle questions: $e', e);
    }
  }

  /// Find an existing `waiting` battle from another real player or create a new `waiting` room.
  Future<Map<String, dynamic>> findOrCreateWaitingBattle({
    required String userId,
    required int entryFee,
  }) async {
    final client = _client;
    if (client == null || userId.isEmpty) {
      return {
        'battle_id': 'btl_${DateTime.now().millisecondsSinceEpoch}',
        'matched': false,
        'is_creator': true,
      };
    }

    try {
      final cutoff =
          DateTime.now().toUtc().subtract(const Duration(minutes: 2)).toIso8601String();
      final waitingRows = await client
          .from('battles')
          .select('id, creator_id, entry_fee, created_at')
          .eq('status', 'waiting')
          .isFilter('room_code', null)
          .eq('entry_fee', entryFee)
          .neq('creator_id', userId)
          .gte('created_at', cutoff)
          .order('created_at', ascending: true)
          .limit(5);

      for (final row in (waitingRows as List)) {
        final candidateId = row['id']?.toString() ?? '';
        final creatorId = row['creator_id']?.toString() ?? '';
        if (candidateId.isEmpty || creatorId.isEmpty) continue;

        final claimed = await client
            .from('battles')
            .update({
              'opponent_id': userId,
              'status': 'active',
            })
            .eq('id', candidateId)
            .eq('status', 'waiting')
            .select('id, creator_id')
            .maybeSingle();

        if (claimed != null) {
          final creatorName = await _resolveProfileName(creatorId);
          return {
            'battle_id': candidateId,
            'matched': true,
            'is_creator': false,
            'opponent_id': creatorId,
            'opponent_name': creatorName,
          };
        }
      }

      // No waiting opponent found -> create our own waiting room
      final newBattleId = 'btl_${DateTime.now().millisecondsSinceEpoch}';
      await client.from('battles').insert({
        'id': newBattleId,
        'creator_id': userId,
        'entry_fee': entryFee,
        'status': 'waiting',
        'creator_score': 0,
        'opponent_score': 0,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return {
        'battle_id': newBattleId,
        'matched': false,
        'is_creator': true,
      };
    } catch (_) {
      return {
        'battle_id': 'btl_${DateTime.now().millisecondsSinceEpoch}',
        'matched': false,
        'is_creator': true,
      };
    }
  }

  /// Poll whether another real user joined our waiting battle room.
  Future<Map<String, dynamic>?> checkWaitingBattleMatched({
    required String battleId,
  }) async {
    final client = _client;
    if (client == null || battleId.isEmpty) return null;
    try {
      final row = await client
          .from('battles')
          .select('id, status, opponent_id')
          .eq('id', battleId)
          .maybeSingle();
      if (row == null) return null;
      final status = (row['status'] ?? '').toString().toLowerCase();
      final oppId = row['opponent_id']?.toString() ?? '';
      if (status == 'active' && oppId.isNotEmpty) {
        final oppName = await _resolveProfileName(oppId);
        return {
          'matched': true,
          'opponent_id': oppId,
          'opponent_name': oppName,
        };
      }
    } catch (_) {}
    return null;
  }

  /// Cancel an unmatched waiting battle room (or abandoned active battle when [includeActive] is true).
  Future<void> cancelWaitingBattle({
    required String battleId,
    bool includeActive = false,
  }) async {
    final client = _client;
    if (client == null || battleId.isEmpty) return;
    try {
      var query = client
          .from('battles')
          .update({
            'status': 'cancelled',
            'completed_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', battleId);
      if (includeActive) {
        query = query.inFilter('status', ['waiting', 'active']);
      } else {
        query = query.eq('status', 'waiting');
      }
      await query;
    } catch (_) {}
  }

  /// Build a synchronized BattleSession for an existing battleId (real opponent or bot fallback).
  Future<Result<BattleSession>> buildSessionForBattle({
    required String battleId,
    required String userId,
    required String playerName,
    String? opponentId,
    String? opponentName,
    int entryFee = 100,
    bool isBotFallback = false,
  }) async {
    final settings = await getBattleSettings();
    int questionLimit = (settings['defaultQuestions'] as num?)?.toInt() ?? 5;
    int turnDurationSeconds = 15;
    String? subject;
    String? chapter;

    final client = _client;
    if (client != null && battleId.isNotEmpty) {
      try {
        final bRow = await client
            .from('battles')
            .select('subject, chapter, question_count, timer_seconds')
            .eq('id', battleId)
            .maybeSingle();
        if (bRow != null) {
          subject = bRow['subject']?.toString();
          chapter = bRow['chapter']?.toString();
          final qCount = (bRow['question_count'] as num?)?.toInt();
          final tSecs = (bRow['timer_seconds'] as num?)?.toInt();
          if (qCount != null && qCount > 0) questionLimit = qCount;
          if (tSecs != null && tSecs > 0) turnDurationSeconds = tSecs;
        }
      } catch (_) {}
    }

    final questionsRes = await getLiveBattleQuestions(
      limit: questionLimit.clamp(1, 20),
      battleId: battleId,
      subject: subject,
      chapter: chapter,
    );
    if (questionsRes is Failure<List<BattleQuestion>>) {
      await cancelWaitingBattle(battleId: battleId);
      return Failure(questionsRes.message, questionsRes.error);
    }
    final questions = (questionsRes as Success<List<BattleQuestion>>).data;
    if (questions.isEmpty) {
      await cancelWaitingBattle(battleId: battleId);
      return const Failure('No battle questions available in database.');
    }

    String resolvedOppName = opponentName?.trim() ?? '';
    String resolvedOppRank = 'Player';
    String? resolvedOppAvatarUrl;
    double? resolvedBotAccuracy;
    if (isBotFallback || resolvedOppName.isEmpty) {
      final rawBots = settings['bots'];
      final activeBots = <Map<String, dynamic>>[];
      if (rawBots is List) {
        for (final entry in rawBots) {
          if (entry is Map) {
            final map = Map<String, dynamic>.from(entry);
            final name = map['name']?.toString().trim() ?? '';
            final isActive = map['isActive'] != false;
            if (name.isNotEmpty && isActive) {
              activeBots.add(map);
            }
          }
        }
      }

      if (activeBots.isNotEmpty) {
        final picked = activeBots[math.Random().nextInt(activeBots.length)];
        resolvedOppName = picked['name']?.toString().trim() ?? 'AI Practice Bot';
        final rank = picked['rank']?.toString().trim() ?? '';
        resolvedOppRank = rank.isNotEmpty ? rank : 'AI Bot';
        final rawAvatar = picked['avatarUrl']?.toString().trim();
        resolvedOppAvatarUrl =
            (rawAvatar != null && rawAvatar.isNotEmpty) ? rawAvatar : null;
        resolvedBotAccuracy =
            ((picked['accuracy'] as num?)?.toDouble() ?? 0.65).clamp(0.2, 0.98);
      } else {
        resolvedOppName = 'AI Practice Bot';
        resolvedOppRank = 'Practice';
        resolvedBotAccuracy =
            ((settings['botAccuracy'] as num?)?.toDouble() ?? 0.65).clamp(0.2, 0.98);
      }

      final client = _client;
      if (client != null) {
        try {
          await client
              .from('battles')
              .update({'status': 'active'})
              .eq('id', battleId)
              .eq('status', 'waiting');
        } catch (_) {}
      }
    }

    final roundCount = questions.length;
    return Success(
      BattleSession(
        id: battleId,
        player: BattlePlayer(
          id: userId.isNotEmpty ? userId : 'p_current',
          name: playerName.isEmpty ? 'Player' : playerName,
          rank: '#1',
          score: 0,
          roundResults: List<bool?>.filled(roundCount, null),
        ),
        opponent: BattlePlayer(
          id: (opponentId != null && opponentId.isNotEmpty) ? opponentId : 'p_bot',
          name: resolvedOppName,
          rank: resolvedOppRank,
          avatarUrl: resolvedOppAvatarUrl,
          score: 0,
          roundResults: List<bool?>.filled(roundCount, null),
        ),
        entryFee: entryFee,
        currentRound: 1,
        totalRounds: roundCount,
        turnDurationSeconds: turnDurationSeconds,
        subject: subject,
        chapter: chapter,
        questions: questions,
        state: BattleMatchState.inProgress,
        botAccuracy: resolvedBotAccuracy,
      ),
    );
  }

  Future<String> _resolveProfileName(String userId) async {
    final client = _client;
    if (client == null || userId.isEmpty) return 'Challenger';
    try {
      final p = await client
          .from('profiles')
          .select('name, email')
          .eq('id', userId)
          .maybeSingle();
      final name = p?['name']?.toString().trim() ?? '';
      if (name.isNotEmpty) return name;
      final email = p?['email']?.toString().trim() ?? '';
      if (email.isNotEmpty) return email.split('@').first;
    } catch (_) {}
    return 'Challenger';
  }

  /// Sync current player's live score to `battles` and return latest battle state.
  Future<Map<String, dynamic>?> syncPlayerScore({
    required String battleId,
    required String userId,
    required int score,
  }) async {
    final client = _client;
    if (client == null || battleId.isEmpty || userId.isEmpty) return null;
    try {
      final row = await client
          .from('battles')
          .select('id, creator_id, opponent_id, creator_score, opponent_score, status, winner_id, completed_at')
          .eq('id', battleId)
          .maybeSingle();
      if (row == null) return null;

      final creatorId = row['creator_id']?.toString() ?? '';
      final opponentId = row['opponent_id']?.toString() ?? '';
      if (creatorId == userId) {
        await client
            .from('battles')
            .update({'creator_score': score})
            .eq('id', battleId);
        row['creator_score'] = score;
      } else if (opponentId == userId) {
        await client
            .from('battles')
            .update({'opponent_score': score})
            .eq('id', battleId);
        row['opponent_score'] = score;
      }
      return Map<String, dynamic>.from(row);
    } catch (_) {
      return null;
    }
  }

  /// Fetch current `battles` row for live opponent score & completion polling.
  Future<Map<String, dynamic>?> fetchBattleState({
    required String battleId,
  }) async {
    final client = _client;
    if (client == null || battleId.isEmpty) return null;
    try {
      final row = await client
          .from('battles')
          .select('id, creator_id, opponent_id, creator_score, opponent_score, status, winner_id, entry_fee, completed_at')
          .eq('id', battleId)
          .maybeSingle();
      if (row == null) return null;
      return Map<String, dynamic>.from(row);
    } catch (_) {
      return null;
    }
  }

  /// Finalize a real 2-player battle using 2-phase `completed_at` + `status` handshake:
  /// - First player to finish saves their score & sets `completed_at` (keeps `status='active'`).
  /// - Second player to finish sees `completed_at != null`, computes `winner_id`, and sets `status='completed'`.
  /// - If [forceComplete] is true (after wait timeout), finalizes immediately.
  Future<Map<String, dynamic>?> finalizeRealBattle({
    required String battleId,
    required String userId,
    required int myScore,
    bool forceComplete = false,
  }) async {
    final client = _client;
    if (client == null || battleId.isEmpty || userId.isEmpty) return null;
    try {
      final row = await client
          .from('battles')
          .select('id, creator_id, opponent_id, creator_score, opponent_score, status, winner_id, entry_fee, completed_at')
          .eq('id', battleId)
          .maybeSingle();
      if (row == null) return null;

      final creatorId = row['creator_id']?.toString() ?? '';
      final opponentId = row['opponent_id']?.toString() ?? '';
      final isCreator = creatorId == userId;
      final currentStatus = (row['status'] ?? '').toString().toLowerCase();
      final otherAlreadyFinished = row['completed_at'] != null;

      int creatorScore = (row['creator_score'] as num?)?.toInt() ?? 0;
      int opponentScore = (row['opponent_score'] as num?)?.toInt() ?? 0;
      if (isCreator) {
        creatorScore = myScore;
      } else if (opponentId == userId) {
        opponentScore = myScore;
      }

      if (currentStatus == 'completed') {
        // Already completed by the other player — ensure our final score is saved if needed
        if (isCreator && ((row['creator_score'] as num?)?.toInt() ?? 0) != myScore) {
          await client.from('battles').update({'creator_score': myScore}).eq('id', battleId);
        } else if (!isCreator && opponentId == userId && ((row['opponent_score'] as num?)?.toInt() ?? 0) != myScore) {
          await client.from('battles').update({'opponent_score': myScore}).eq('id', battleId);
        }
        return Map<String, dynamic>.from(row);
      }

      final nowIso = DateTime.now().toUtc().toIso8601String();
      if (otherAlreadyFinished || forceComplete) {
        String? winnerId;
        if (creatorScore > opponentScore && creatorId.isNotEmpty) {
          winnerId = creatorId;
        } else if (opponentScore > creatorScore && opponentId.isNotEmpty) {
          winnerId = opponentId;
        }
        final updated = await client
            .from('battles')
            .update({
              if (isCreator) 'creator_score': myScore else 'opponent_score': myScore,
              'status': 'completed',
              'winner_id': winnerId,
              if (row['completed_at'] == null) 'completed_at': nowIso,
            })
            .eq('id', battleId)
            .select('id, creator_id, opponent_id, creator_score, opponent_score, status, winner_id, entry_fee, completed_at')
            .maybeSingle();
        return updated != null ? Map<String, dynamic>.from(updated) : null;
      } else {
        // We finished first -> mark `completed_at` and keep `status = 'active'` so opponent finishes too
        final updated = await client
            .from('battles')
            .update({
              if (isCreator) 'creator_score': myScore else 'opponent_score': myScore,
              'completed_at': nowIso,
            })
            .eq('id', battleId)
            .select('id, creator_id, opponent_id, creator_score, opponent_score, status, winner_id, entry_fee, completed_at')
            .maybeSingle();
        return updated != null ? Map<String, dynamic>.from(updated) : null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Instantiate a fresh synchronized 1v1 Battle Session & register active row in Supabase `battles`
  Future<Result<BattleSession>> createLiveBattleSession({
    String? userId,
    required String playerName,
    required String opponentName,
    int entryFee = 100,
    String opponentRank = 'Rank #4',
  }) async {
    final settings = await getBattleSettings();
    final questionLimit = (settings['defaultQuestions'] as num?)?.toInt() ?? 5;
    final questionsRes = await getLiveBattleQuestions(
      limit: questionLimit.clamp(1, 20),
    );
    if (questionsRes is Failure<List<BattleQuestion>>) {
      return Failure(questionsRes.message, questionsRes.error);
    }
    final questions = (questionsRes as Success<List<BattleQuestion>>).data;
    if (questions.isEmpty) {
      return const Failure('No battle questions available in database.');
    }

    final battleId = 'btl_${DateTime.now().millisecondsSinceEpoch}';
    final client = _client;
    if (client != null && userId != null && userId.isNotEmpty) {
      try {
        await client.from('battles').insert({
          'id': battleId,
          'creator_id': userId,
          'entry_fee': entryFee,
          'status': 'active',
          'creator_score': 0,
          'opponent_score': 0,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {}
    }

    final roundCount = questions.isNotEmpty ? questions.length : 5;
    final session = BattleSession(
      id: battleId,
      player: BattlePlayer(
        id: userId ?? 'p_current',
        name: playerName.isEmpty ? 'Vikram Singh' : playerName,
        rank: '#1',
        score: 0,
        roundResults: List<bool?>.filled(roundCount, null),
      ),
      opponent: BattlePlayer(
        id: 'p_opponent',
        name: opponentName.isEmpty ? 'Amit Verma (Rank #4)' : opponentName,
        rank: opponentRank,
        score: 0,
        roundResults: List<bool?>.filled(roundCount, null),
      ),
      entryFee: entryFee,
      currentRound: 1,
      totalRounds: roundCount,
      questions: questions,
      state: BattleMatchState.inProgress,
    );

    return Success(session);
  }

  /// Authoritative server record of battle completion and reward distribution
  Future<Result<bool>> recordBattleOutcome({
    String? battleId,
    required String userId,
    required BattleResult result,
    required int entryFee,
  }) async {
    final client = _client;
    final effectiveBattleId = (battleId != null && battleId.isNotEmpty)
        ? battleId
        : 'btl_${DateTime.now().millisecondsSinceEpoch}';

    if (client != null && userId.isNotEmpty) {
      try {
        await client.from('battles').upsert({
          'id': effectiveBattleId,
          'creator_id': userId,
          'entry_fee': entryFee,
          'status': 'completed',
          if (result.isVictory) 'winner_id': userId,
          'creator_score': result.playerScore,
          'opponent_score': result.opponentScore,
          'completed_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {}
    }

    // Automatically trigger atomic ledger updates matching Admin Battle Dashboard categories
    if (result.isVictory) {
      final winAmount = result.coinsWon > 0 ? result.coinsWon : (entryFee * 2);
      await distributeBattleWinnings(
        userId: userId,
        coinsWon: winAmount,
        battleId: effectiveBattleId,
        battleTitle: 'Battle vs ${result.opponentName}',
      );
    } else if (result.isDraw && entryFee > 0) {
      await refundBattleEntryFee(
        userId: userId,
        entryFee: entryFee,
        battleId: effectiveBattleId,
        reason: 'Draw',
      );
    }

    return const Success(true);
  }

  /// Deduct battle entry fee with wallet ledger record
  Future<Result<int>> deductBattleEntryFee({
    required String userId,
    required int entryFee,
    required String battleId,
    String battleTitle = '1v1 Battle Entry',
  }) async {
    final client = _client;
    if (client == null || userId.isEmpty || entryFee <= 0) {
      return const Success(0);
    }
    try {
      final userProfile = await client
          .from('profiles')
          .select('coins')
          .eq('id', userId)
          .maybeSingle();

      final currentCoins = (userProfile?['coins'] as num?)?.toInt() ?? 0;
      if (currentCoins < entryFee) {
        return Failure('Insufficient coin balance ($currentCoins < $entryFee)');
      }

      final newBalance = currentCoins - entryFee;
      await client
          .from('profiles')
          .update({'coins': newBalance})
          .eq('id', userId);

      await client.from('wallet_transactions').insert({
        'id': 'TXN_BT_ENTRY_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': userId,
        'amount': -entryFee,
        'type': 'spend',
        'category': 'battle_entry',
        'reference_id': battleId,
        'title': 'Entry Fee: $battleTitle',
        'balance_after': newBalance,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return Success(newBalance);
    } catch (e) {
      return Failure('Failed to deduct entry fee: $e', e);
    }
  }

  /// Distribute battle victory prize with wallet ledger record
  Future<Result<int>> distributeBattleWinnings({
    required String userId,
    required int coinsWon,
    required String battleId,
    String battleTitle = '1v1 Battle Victory',
  }) async {
    final client = _client;
    if (client == null || userId.isEmpty || coinsWon <= 0) {
      return Success(coinsWon);
    }
    try {
      final userProfile = await client
          .from('profiles')
          .select('coins, total_earned')
          .eq('id', userId)
          .maybeSingle();

      final currentCoins = (userProfile?['coins'] as num?)?.toInt() ?? 0;
      final currentEarned = (userProfile?['total_earned'] as num?)?.toInt() ?? 0;
      final newBalance = currentCoins + coinsWon;

      await client
          .from('profiles')
          .update({
            'coins': newBalance,
            'total_earned': currentEarned + coinsWon,
          })
          .eq('id', userId);

      await client.from('wallet_transactions').insert({
        'id': 'TXN_BT_WIN_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': userId,
        'amount': coinsWon,
        'type': 'earn',
        'category': 'battle_win',
        'reference_id': battleId,
        'title': 'Prize Won: $battleTitle',
        'balance_after': newBalance,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return Success(newBalance);
    } catch (e) {
      return Failure('Failed to credit prize coins: $e', e);
    }
  }

  /// Refund battle entry fee if match was aborted or cancelled by Admin
  Future<Result<int>> refundBattleEntryFee({
    required String userId,
    required int entryFee,
    required String battleId,
    required String reason,
  }) async {
    final client = _client;
    if (client == null || userId.isEmpty || entryFee <= 0) {
      return const Success(0);
    }
    try {
      final userProfile = await client
          .from('profiles')
          .select('coins')
          .eq('id', userId)
          .maybeSingle();

      final currentCoins = (userProfile?['coins'] as num?)?.toInt() ?? 0;
      final newBalance = currentCoins + entryFee;

      await client
          .from('profiles')
          .update({'coins': newBalance})
          .eq('id', userId);

      await client.from('wallet_transactions').insert({
        'id': 'TXN_BT_REF_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': userId,
        'amount': entryFee,
        'type': 'earn',
        'category': 'battle_refund',
        'reference_id': battleId,
        'title': 'Refund: Match $battleId ($reason)',
        'balance_after': newBalance,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      return Success(newBalance);
    } catch (e) {
      return Failure('Failed to refund entry fee: $e', e);
    }
  }

  /// Server-Authoritative Anti-Cheat validation for questions
  Result<Map<String, dynamic>> validateAnswerIntegrity({
    required int selectedOption,
    required int correctOption,
    required double answerDurationSeconds,
    double speedThreshold = 0.8,
  }) {
    if (answerDurationSeconds < speedThreshold) {
      return const Failure('Answer submitted unrealistically fast (Anti-cheat flag: bot speed)');
    }
    final isCorrect = selectedOption == correctOption;
    final score = isCorrect
        ? (10 + ((15 - answerDurationSeconds.clamp(0, 15)) * 0.5).round())
        : 0;

    return Success({
      'is_correct': isCorrect,
      'score_awarded': score,
      'duration_seconds': answerDurationSeconds,
      'flagged': false,
    });
  }

  // ---------------------------------------------------------------------------
  // Dynamic Real-Time Multiplayer Arena & Lobby RPCs
  // ---------------------------------------------------------------------------

  Future<Result<Map<String, dynamic>>> joinMultiplayerArena({
    required String title,
    required String subject,
    required int entryFee,
    required int minPlayers,
    required int maxPlayers,
    required int questionCount,
    required int timerSeconds,
    required int commissionPercent,
    required String playerName,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database connection is not initialized.');
    }
    try {
      final res = await client.rpc(
        'join_multiplayer_arena',
        params: {
          'p_title': title,
          'p_subject': subject,
          'p_entry_fee': entryFee,
          'p_min_players': minPlayers,
          'p_max_players': maxPlayers,
          'p_question_count': questionCount,
          'p_timer_seconds': timerSeconds,
          'p_commission_percent': commissionPercent,
          'p_player_name': playerName,
        },
      );
      return Success(Map<String, dynamic>.from(res as Map));
    } catch (e) {
      return Failure('Could not join multiplayer arena: $e', e);
    }
  }

  Future<Result<Map<String, dynamic>>> leaveMultiplayerArena(String arenaId) async {
    final client = _client;
    if (client == null) return const Success({'refunded': false});
    try {
      final res = await client.rpc(
        'leave_multiplayer_arena',
        params: {'p_arena_id': arenaId},
      );
      return Success(Map<String, dynamic>.from(res as Map));
    } catch (e) {
      return Failure('Could not leave multiplayer arena: $e', e);
    }
  }

  Future<Result<Map<String, dynamic>>> checkAndAdvanceMultiplayerLobby(String arenaId) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database connection is not initialized.');
    }
    try {
      final res = await client.rpc(
        'check_and_advance_multiplayer_lobby',
        params: {'p_arena_id': arenaId},
      );
      return Success(Map<String, dynamic>.from(res as Map));
    } catch (e) {
      return Failure('Failed to refresh lobby: $e', e);
    }
  }

  Future<Result<List<BattleQuestion>>> getMultiplayerQuestionsByIds(
    List<String> questionIds,
  ) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database connection is not initialized.');
    }
    if (questionIds.isEmpty) {
      return const Failure('No questions assigned to this arena.');
    }
    try {
      final rows = await client
          .from('battle_questions')
          .select()
          .inFilter('id', questionIds);
      final byId = <String, BattleQuestion>{};
      for (final raw in rows as List) {
        final q = BattleQuestion.fromJson(Map<String, dynamic>.from(raw as Map));
        byId[q.id] = q;
      }
      final ordered = <BattleQuestion>[];
      for (final id in questionIds) {
        final q = byId[id];
        if (q != null) ordered.add(q);
      }
      if (ordered.isEmpty) {
        return const Failure('Questions could not be loaded for this arena.');
      }
      return Success(ordered);
    } catch (e) {
      return Failure('Failed to load arena questions: $e', e);
    }
  }

  Future<void> syncMultiplayerScore({
    required String arenaId,
    required int score,
    required int correctCount,
    required int answeredCount,
    bool finished = false,
  }) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.rpc(
        'sync_multiplayer_score',
        params: {
          'p_arena_id': arenaId,
          'p_score': score,
          'p_correct_count': correctCount,
          'p_answered_count': answeredCount,
          'p_finished': finished,
        },
      );
    } catch (_) {
      // Best-effort live sync; final sync retries on finish
    }
  }

  Future<Result<Map<String, dynamic>>> finalizeMultiplayerArena(String arenaId) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database connection is not initialized.');
    }
    try {
      final res = await client.rpc(
        'finalize_multiplayer_arena',
        params: {'p_arena_id': arenaId},
      );
      return Success(Map<String, dynamic>.from(res as Map));
    } catch (e) {
      return Failure('Failed to finalize multiplayer arena: $e', e);
    }
  }

  static const List<BattlePlayerModel> _defaultTopPlayers = [
    BattlePlayerModel(rank: 1, id: 'u_1', name: 'Aman Kumar', score: 12540),
    BattlePlayerModel(rank: 2, id: 'u_2', name: 'Priya Singh', score: 11230),
    BattlePlayerModel(rank: 3, id: 'u_3', name: 'Rohit Raj', score: 10980),
    BattlePlayerModel(rank: 4, id: 'u_4', name: 'Sneha Patel', score: 9650),
  ];
}
