import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';
import '../models/test_result_model.dart';
import '../supabase/supabase_config.dart';
import 'tests_repository.dart';

/// Contests & Tournaments Repository
class ContestsRepository {
  final SupabaseClient? _explicitClient;

  // Lightweight zero-timer TTL caches (checked only on call — never polls in background).
  static const Duration _cacheTtl = Duration(seconds: 60);
  static ({DateTime at, List<TestModel> data})? _liveTestsCache;
  static final Map<int, ({DateTime at, List<Map<String, dynamic>> data})> _leaderboardCache = {};

  static void invalidateCaches() {
    _liveTestsCache = null;
    _leaderboardCache.clear();
  }

  ContestsRepository({SupabaseClient? client}) : _explicitClient = client;

  SupabaseClient? get _client => _explicitClient ?? SupabaseConfig.clientSafe;

  /// Fetch Tournaments & Live Contests
  Future<Result<List<TestModel>>> getTournaments() async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    try {
      final data = await client
          .from('tests')
          .select()
          .neq('status', 'archived')
          .neq('status', 'draft')
          .or('is_tournament.eq.true,test_mode.eq.tournament')
          .order('created_at', ascending: false);

      final allList = (data as List).map((m) => TestModel.fromMap(m)).toList();
      // Strictly Tournaments / Contests
      final list = allList.where((t) => t.isTournament || t.testMode == 'tournament').toList();
      return Success(list);
    } catch (e) {
      return Failure('Error fetching tournaments: $e', e);
    }
  }

  /// Fetch Live and Scheduled Upcoming Tests (strictly live tests, excludes pure tournaments)
  Future<Result<List<TestModel>>> getLiveAndUpcomingTests({
    bool forceRefresh = false,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    final cached = _liveTestsCache;
    if (!forceRefresh &&
        _explicitClient == null &&
        cached != null &&
        DateTime.now().difference(cached.at) < _cacheTtl) {
      return Success(cached.data);
    }
    try {
      final data = await client
          .from('tests')
          .select()
          .eq('status', 'published')
          .not('scheduled_start_time', 'is', null)
          .order('scheduled_start_time', ascending: true);

      final allList = (data as List).map((m) => TestModel.fromMap(m)).toList();
      // Live Tests only: excludes pure tournaments so they stay in Contests tab
      final list = allList
          .where((t) => (!t.isTournament || t.testMode == 'live' || t.testMode == 'live_quiz') && t.testMode != 'tournament')
          .toList();
      if (_explicitClient == null) {
        _liveTestsCache = (at: DateTime.now(), data: list);
      }
      return Success(list);
    } catch (e) {
      return Failure('Error fetching live tests: $e', e);
    }
  }

  /// Fetch Top Leaderboard Candidates
  Future<Result<List<Map<String, dynamic>>>> getLeaderboardUsers({
    int limit = 10,
    bool forceRefresh = false,
  }) async {
    final client = _client;
    if (client == null) return const Success([]);
    final cached = _leaderboardCache[limit];
    if (!forceRefresh &&
        _explicitClient == null &&
        cached != null &&
        DateTime.now().difference(cached.at) < _cacheTtl) {
      return Success(cached.data);
    }
    try {
      final data = await client
          .from('profiles')
          .select(
            'id, name, email, coins, profile_photo_url, subscription_status, subscription_end_date',
          )
          .order('coins', ascending: false)
          .limit(limit);

      final list = (data as List).map((m) => Map<String, dynamic>.from(m as Map)).toList();
      if (_explicitClient == null) {
        _leaderboardCache[limit] = (at: DateTime.now(), data: list);
      }
      return Success(list);
    } catch (e) {
      return Failure('Error fetching leaderboard: $e', e);
    }
  }

  /// Fetch User Live Test Participations & Attempts with optional pagination & test titles
  Future<Result<List<Map<String, dynamic>>>> getUserParticipations(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final client = _client;
    if (client == null) return const Success([]);
    try {
      final authId = client.auth.currentUser?.id;
      final targetId = (authId != null && authId.isNotEmpty) ? authId : userId;

      final data = await client
          .from('attempts')
          .select('id, test_id, score, accuracy, is_tournament, created_at')
          .or('user_id.eq.$targetId,user_id.eq.$userId')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final list =
          (data as List).map((m) => Map<String, dynamic>.from(m as Map)).toList();

      // Enrich with test titles & metadata from tests table
      final testIds = list
          .map((e) => e['test_id']?.toString())
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      if (testIds.isNotEmpty) {
        try {
          final testsData = await client
              .from('tests')
              .select('id, title, total_questions, test_mode')
              .inFilter('id', testIds);
          final testMap = <String, Map<String, dynamic>>{};
          for (final row in (testsData as List)) {
            final m = Map<String, dynamic>.from(row as Map);
            final id = m['id']?.toString();
            if (id != null) testMap[id] = m;
          }
          for (final item in list) {
            final tid = item['test_id']?.toString();
            final tInfo = tid != null ? testMap[tid] : null;
            if (tInfo != null) {
              item['test_title'] = tInfo['title'];
              item['total_questions'] = tInfo['total_questions'];
              item['test_mode'] = tInfo['test_mode'];
            }
          }
        } catch (_) {
          // Non-fatal: fallback to friendly label in UI
        }
      }

      return Success(list);
    } catch (e) {
      return Failure('Error fetching user participations: $e', e);
    }
  }

  /// Fetch paginated participations + total count for My Participations tab
  Future<Result<Map<String, dynamic>>> getUserParticipationsPaged(
    String userId, {
    int page = 0,
    int pageSize = 10,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success({'items': <Map<String, dynamic>>[], 'totalCount': 0});
    }
    try {
      final authId = client.auth.currentUser?.id;
      final targetId = (authId != null && authId.isNotEmpty) ? authId : userId;

      final countRes = await client
          .from('attempts')
          .select('id')
          .or('user_id.eq.$targetId,user_id.eq.$userId')
          .count(CountOption.exact);

      final res = await getUserParticipations(
        userId,
        limit: pageSize,
        offset: page * pageSize,
      );
      if (res is Failure<List<Map<String, dynamic>>>) {
        return Failure(res.message, res.error);
      }
      final items = (res as Success<List<Map<String, dynamic>>>).data;
      return Success({
        'items': items,
        'totalCount': countRes.count,
      });
    } catch (e) {
      return Failure('Error fetching paginated participations: $e', e);
    }
  }

  /// Build full TestResultModel for a past attempt to display in TestResultScreen
  Future<Result<TestResultModel>> getAttemptResultDetail({
    required String attemptId,
    required String testId,
    String? fallbackTitle,
  }) async {
    final client = _client;
    if (client == null) return const Failure('Database not connected');
    try {
      final attemptRow = await client
          .from('attempts')
          .select('id, test_id, answers, time_taken_seconds, score, accuracy, is_tournament, created_at')
          .eq('id', attemptId)
          .maybeSingle();

      if (attemptRow == null) {
        return const Failure('Attempt details not found');
      }

      final testRow = await client
          .from('tests')
          .select()
          .eq('id', testId)
          .maybeSingle();

      final testModel = testRow != null
          ? TestModel.fromMap(Map<String, dynamic>.from(testRow))
          : TestModel(
              id: testId,
              title: fallbackTitle ?? 'Live Test',
              testMode: attemptRow['is_tournament'] == true ? 'tournament' : 'live_quiz',
              durationMinutes: 20,
              totalQuestions: 0,
              isTournament: attemptRow['is_tournament'] == true,
            );

      final qRes = await TestsRepository(client: client).getQuestions(testId);
      final questions = qRes is Success<List<QuestionModel>>
          ? qRes.data
          : <QuestionModel>[];

      final rawAnswers = attemptRow['answers'];
      final parsedAnswers = <String, int?>{};
      if (rawAnswers is Map) {
        rawAnswers.forEach((key, value) {
          parsedAnswers[key.toString()] = (value as num?)?.toInt();
        });
      }

      final timeTakenSeconds =
          (attemptRow['time_taken_seconds'] as num?)?.toInt() ?? 0;

      if (questions.isNotEmpty) {
        return Success(
          TestResultModel.fromSubmission(
            test: testModel,
            questions: questions,
            userAnswers: parsedAnswers,
            timeTakenSeconds: timeTakenSeconds,
            attemptId: attemptId,
          ),
        );
      }

      final scoreVal = (attemptRow['score'] as num?)?.toDouble() ?? 0.0;
      final accVal = (attemptRow['accuracy'] as num?)?.toDouble() ?? 0.0;
      final totalQ = testModel.totalQuestions > 0
          ? testModel.totalQuestions
          : parsedAnswers.length;
      final attemptedCount = parsedAnswers.values.where((v) => v != null).length;
      final correctCount = scoreVal.round().clamp(0, totalQ > 0 ? totalQ : 999);
      final incorrectCount = (attemptedCount - correctCount).clamp(0, totalQ > 0 ? totalQ : 999);
      final unattemptedCount = (totalQ - attemptedCount).clamp(0, totalQ);

      return Success(
        TestResultModel(
          attemptId: attemptId,
          testId: testId,
          testTitle: testModel.title,
          testSubtitle: testModel.isTournament ? 'Live Tournament' : 'Live Quiz',
          studentName: 'Student',
          completedAt: DateTime.tryParse(attemptRow['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
          score: scoreVal,
          maxScore: (totalQ > 0 ? totalQ : 1).toDouble(),
          accuracy: accVal,
          timeTakenSeconds: timeTakenSeconds,
          totalDurationSeconds: (testModel.durationMinutes > 0 ? testModel.durationMinutes : 20) * 60,
          correctCount: correctCount,
          incorrectCount: incorrectCount,
          unattemptedCount: unattemptedCount,
          totalQuestions: totalQ,
          subjectPerformances: const [],
          questionItems: const [],
          insights: const ['Completed live test attempt.'],
        ),
      );
    } catch (e) {
      return Failure('Error loading result details: $e', e);
    }
  }

  /// Register and Join Tournament with Entry Fee Handling
  Future<Result<bool>> joinTournamentSafe({
    required String testId,
    required String userId,
    required int entryFee,
  }) async {
    final client = _client;
    if (client == null) return const Failure('Database not connected');
    try {
      final authId = client.auth.currentUser?.id;
      final targetUserId = (authId != null && authId.isNotEmpty) ? authId : userId;

      final res = await client.rpc(
        'join_tournament',
        params: {'p_test_id': testId, 'p_user_id': targetUserId},
      );
      if (res != null) return const Success(true);
      return const Failure('Unable to join contest. Please try again.');
    } catch (e) {
      return Failure('Failed to join contest: $e', e);
    }
  }

  /// Check registered tournament IDs for a user
  Future<Set<String>> getUserRegisteredTournamentIds(String userId) async {
    final client = _client;
    if (client == null) return {};
    try {
      final authId = client.auth.currentUser?.id;
      final targetId = (authId != null && authId.isNotEmpty) ? authId : userId;
      if (targetId.isEmpty) return {};

      final Set<String> registered = {};

      // 1. Check tournament_participants table
      try {
        final tp = await client
            .from('tournament_participants')
            .select('test_id')
            .eq('user_id', targetId);
        for (final p in (tp as List)) {
          final tid = p['test_id']?.toString();
          if (tid != null && tid.isNotEmpty) {
            registered.add(tid);
          }
        }
      } catch (_) {}

      // 2. Check wallet_transactions
      final txns = await client
          .from('wallet_transactions')
          .select('reference_id')
          .eq('user_id', targetId)
          .eq('category', 'contest_entry');
      for (final t in (txns as List)) {
        final ref = t['reference_id']?.toString();
        if (ref != null && ref.isNotEmpty) {
          registered.add(ref);
        }
      }

      // 3. Check attempts
      final attempts = await client
          .from('attempts')
          .select('test_id')
          .eq('user_id', targetId);
      for (final a in (attempts as List)) {
        final tid = a['test_id']?.toString();
        if (tid != null && tid.isNotEmpty) {
          registered.add(tid);
        }
      }

      return registered;
    } catch (_) {
      return {};
    }
  }

  /// Join Tournament via atomic RPC
  Future<Result<Map<String, dynamic>>> joinTournament({
    required String testId,
    required String userId,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final res = await client.rpc(
        'join_tournament',
        params: {'p_test_id': testId, 'p_user_id': userId},
      );

      return Success(Map<String, dynamic>.from(res));
    } catch (e) {
      return Failure('Failed to join contest: $e', e);
    }
  }

  /// Submit Quiz / Test Attempt via server-authoritative `submit-quiz` Edge Function
  Future<Result<String>> submitAttempt({
    required String testId,
    required String userId,
    required Map<String, int?> answers,
    required DateTime startTime,
    required DateTime endTime,
    required int timeTakenSeconds,
    required double score,
    required double accuracy,
    bool isTournament = false,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final isUuid = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(userId);

      if (!isUuid || client.auth.currentUser == null) {
        return const Failure('Authenticated session required to submit attempt');
      }

      // Ensure we always send a fresh, non-expired JWT access token
      var session = client.auth.currentSession;
      if (session == null || session.isExpired) {
        try {
          final refreshed = await client.auth
              .refreshSession()
              .timeout(const Duration(seconds: 8));
          session = refreshed.session ?? client.auth.currentSession;
        } catch (_) {
          session = client.auth.currentSession;
        }
      }
      if (session == null || session.accessToken.isEmpty) {
        return const Failure('Session expired. Please sign in again.');
      }

      final payload = {
        'testId': testId,
        'answers': answers,
        'timeTakenSeconds': timeTakenSeconds,
        'startTime': startTime.toUtc().toIso8601String(),
        'endTime': endTime.toUtc().toIso8601String(),
        'isTournament': isTournament,
      };

      Future<FunctionResponse> invokeWithToken(String token) {
        return client.functions.invoke(
          'submit-quiz',
          headers: {'Authorization': 'Bearer $token'},
          body: payload,
        );
      }

      FunctionResponse response;
      try {
        response = await invokeWithToken(session.accessToken);
      } on FunctionException catch (fe) {
        // Retry once after refreshing session if the edge gateway returned 401
        if (fe.status == 401) {
          final refreshed = await client.auth
              .refreshSession()
              .timeout(const Duration(seconds: 8));
          final newToken = refreshed.session?.accessToken;
          if (newToken != null && newToken.isNotEmpty) {
            response = await invokeWithToken(newToken);
          } else {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      final data = response.data;
      if (response.status >= 200 &&
          response.status < 300 &&
          data is Map &&
          data['success'] == true) {
        final attemptId = data['attemptId']?.toString() ??
            'ATT_${DateTime.now().millisecondsSinceEpoch}';
        return Success(attemptId);
      }

      final errMsg = (data is Map ? data['error']?.toString() : null) ??
          'Server quiz submission failed (${response.status})';
      return Failure(errMsg);
    } on FunctionException catch (fe) {
      final details = fe.details is Map ? fe.details['error']?.toString() : null;
      return Failure(
        details ?? 'Quiz submission rejected (${fe.status}): ${fe.reasonPhrase ?? 'Unauthorized'}',
        fe,
      );
    } catch (e) {
      return Failure('Failed to record attempt: $e', e);
    }
  }
}
