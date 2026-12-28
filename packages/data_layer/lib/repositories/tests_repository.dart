import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';
import '../models/test_model.dart';
import '../models/category_model.dart';
import '../models/exam_category_model.dart';
import '../supabase/supabase_config.dart';

/// Test Series & Question Bank Repository
class TestsRepository {
  final SupabaseClient? _explicitClient;

  // Lightweight zero-timer TTL caches (checked only on call — never polls in background).
  static const Duration _cacheTtl = Duration(seconds: 60);
  static final Map<String, ({DateTime at, List<CategoryModel> data})> _categoriesCache = {};
  static ({DateTime at, List<ExamCategoryModel> data})? _examCategoriesCache;
  static final Map<String, ({DateTime at, List<TestModel> data})> _testsCache = {};

  static void invalidateCaches() {
    _categoriesCache.clear();
    _examCategoriesCache = null;
    _testsCache.clear();
  }

  TestsRepository({SupabaseClient? client}) : _explicitClient = client;

  SupabaseClient? get _client => _explicitClient ?? SupabaseConfig.clientSafe;

  /// Fetch All Categories created by Admin (optionally filtered by examCategoryId)
  Future<Result<List<CategoryModel>>> getCategories({
    String? examCategoryId,
    bool onlyActive = true,
    bool forceRefresh = false,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    final cacheKey = '${examCategoryId ?? 'all'}|$onlyActive';
    final cached = _categoriesCache[cacheKey];
    if (!forceRefresh &&
        _explicitClient == null &&
        cached != null &&
        DateTime.now().difference(cached.at) < _cacheTtl) {
      return Success(cached.data);
    }
    try {
      var query = client.from('categories').select();
      if (onlyActive) {
        query = query.neq('status', 'archived');
      }
      if (examCategoryId != null && examCategoryId.isNotEmpty && examCategoryId != 'all') {
        query = query.eq('exam_category_id', examCategoryId);
      }
      final data = await query.order('display_order', ascending: true);
      final categories = (data as List)
          .map((m) => CategoryModel.fromMap(m as Map<String, dynamic>))
          .toList();
      if (_explicitClient == null) {
        _categoriesCache[cacheKey] = (at: DateTime.now(), data: categories);
      }
      return Success(categories);
    } catch (e) {
      return Failure('Error fetching categories: $e', e);
    }
  }

  /// Realtime stream of categories for live updates when Admin creates or updates categories
  Stream<List<CategoryModel>> streamCategories({bool onlyActive = true}) {
    final client = _client;
    if (client == null) return const Stream.empty();
    try {
      return client
          .from('categories')
          .stream(primaryKey: ['id'])
          .order('display_order', ascending: true)
          .handleError((_) {
            // Silently swallow websocket close/reconnect errors (e.g. code 1006 on web)
          })
          .map((rows) {
            final list = rows.map((m) => CategoryModel.fromMap(m)).toList();
            if (onlyActive) {
              return list.where((c) => c.status != 'archived').toList();
            }
            return list;
          });
    } catch (_) {
      return const Stream.empty();
    }
  }

  /// Fetch All Exam Categories as Typed Models with test counts
  Future<Result<List<ExamCategoryModel>>> getExamCategoryList({
    bool forceRefresh = false,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    final cached = _examCategoriesCache;
    if (!forceRefresh &&
        _explicitClient == null &&
        cached != null &&
        DateTime.now().difference(cached.at) < _cacheTtl) {
      return Success(cached.data);
    }
    try {
      final results = await Future.wait<dynamic>([
        client
            .from('exam_categories')
            .select()
            .order('display_order', ascending: true),
        client
            .from('categories')
            .select('id, name, exam_category_id'),
        client
            .from('tests')
            .select('exam_category_id, category_id, test_mode, status, is_tournament')
            .neq('status', 'archived')
            .eq('is_tournament', false),
      ]);

      final data = results[0] as List;
      final catsData = results[1] as List;
      final testsData = results[2] as List;

      final catExamById = <String, String>{};
      final catExamByName = <String, String>{};
      for (final c in catsData) {
        final exId = c['exam_category_id']?.toString() ?? '';
        if (exId.isEmpty) continue;
        final cId = c['id']?.toString() ?? '';
        final cName = c['name']?.toString().toLowerCase() ?? '';
        if (cId.isNotEmpty) catExamById[cId] = exId;
        if (cName.isNotEmpty) catExamByName[cName] = exId;
      }

      final mockCounts = <String, int>{};
      final sectionalCounts = <String, int>{};
      final totalCounts = <String, int>{};

      for (final t in testsData) {
        var examId = t['exam_category_id']?.toString() ?? '';
        if (examId.isEmpty) {
          final catId = t['category_id']?.toString() ?? '';
          examId = catExamById[catId] ??
              catExamByName[catId.toLowerCase()] ??
              '';
        }
        final mode = t['test_mode']?.toString() ?? 'mock';
        if (examId.isNotEmpty) {
          totalCounts[examId] = (totalCounts[examId] ?? 0) + 1;
          if (mode == 'mock') {
            mockCounts[examId] = (mockCounts[examId] ?? 0) + 1;
          } else if (mode == 'sectional' ||
              mode == 'chapter' ||
              mode == 'topic') {
            sectionalCounts[examId] = (sectionalCounts[examId] ?? 0) + 1;
          }
        }
      }

      final list = data.map((m) {
        final id = m['id']?.toString() ?? '';
        return ExamCategoryModel.fromMap(m as Map<String, dynamic>).copyWith(
          totalTests: totalCounts[id] ?? 0,
          totalMocks: mockCounts[id] ?? 0,
          totalSectional: sectionalCounts[id] ?? 0,
        );
      }).toList();

      if (_explicitClient == null) {
        _examCategoriesCache = (at: DateTime.now(), data: list);
      }
      return Success(list);
    } catch (e) {
      return Failure('Error fetching exam categories: $e', e);
    }
  }

  /// Fetch All Exam Categories (SSC, BPSC, UPSC, etc.)
  Future<Result<List<Map<String, dynamic>>>> getExamCategories() async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    try {
      final data = await client
          .from('exam_categories')
          .select()
          .order('display_order', ascending: true);

      return Success(List<Map<String, dynamic>>.from(data));
    } catch (e) {
      return Failure('Error fetching exam categories: $e', e);
    }
  }

  /// Create or update an Exam Category (Target Exam)
  Future<Result<ExamCategoryModel>> upsertExamCategory(ExamCategoryModel examCategory) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final map = examCategory.toMap();
      if ((map['normalized_name'] == null || (map['normalized_name'] as String).isEmpty) &&
          map['name'] != null) {
        map['normalized_name'] = (map['name'] as String).toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
      }
      map['languages'] = map['languages'] ?? 'en,hi';

      await client.from('exam_categories').upsert(map);
      return Success(examCategory);
    } catch (e) {
      return Failure('Error saving exam category: $e', e);
    }
  }

  /// Delete an Exam Category
  Future<Result<bool>> deleteExamCategory(String id) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      await client.from('exam_categories').delete().eq('id', id);
      return const Success(true);
    } catch (e) {
      return Failure('Error deleting exam category: $e', e);
    }
  }

  /// Fetch Tests with filtering
  Future<Result<List<TestModel>>> getTests({
    String? examCategoryId,
    String? categoryId,
    String? testMode,
    bool? isTournament,
    String? searchQuery,
    bool forceRefresh = false,
  }) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    final isCacheable = searchQuery == null || searchQuery.trim().isEmpty;
    final cacheKey =
        '${examCategoryId ?? 'all'}|${categoryId ?? 'all'}|${testMode ?? ''}|${isTournament ?? ''}';
    if (isCacheable && !forceRefresh && _explicitClient == null) {
      final cached = _testsCache[cacheKey];
      if (cached != null && DateTime.now().difference(cached.at) < _cacheTtl) {
        return Success(cached.data);
      }
    }
    try {
      var query = client.from('tests').select().eq('status', 'published');

      if (examCategoryId != null && examCategoryId.isNotEmpty && examCategoryId != 'all') {
        query = query.eq('exam_category_id', examCategoryId);
      }
      if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
        query = query.eq('category_id', categoryId);
      }
      if (testMode != null && testMode.isNotEmpty) {
        query = query.eq('test_mode', testMode);
      }
      if (isTournament != null) {
        if (!isTournament) {
          query = query.or('is_tournament.eq.false,is_tournament.is.null');
        } else {
          query = query.eq('is_tournament', true);
        }
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query = query.ilike('title', '%${searchQuery.trim()}%');
      }

      final data = await query.order('created_at', ascending: false);
      var tests = (data as List).map((m) => TestModel.fromMap(m)).toList();
      if (testMode == null && isTournament == false) {
        tests = tests
            .where((t) =>
                t.testMode != 'live_quiz' &&
                t.testMode != 'live' &&
                !t.id.startsWith('lq-') &&
                (t.scheduledStartTime == null || t.isPast))
            .toList();
      }
      if (isCacheable && _explicitClient == null) {
        _testsCache[cacheKey] = (at: DateTime.now(), data: tests);
      }
      return Success(tests);
    } catch (e) {
      return Failure('Error fetching tests: $e', e);
    }
  }

  /// Fetch Questions for a Test
  Future<Result<List<QuestionModel>>> getQuestions(String testId) async {
    final client = _client;
    if (client == null) {
      return const Success([]);
    }
    try {
      final data = await client
          .from('questions')
          .select()
          .eq('test_id', testId)
          .order('question_number', ascending: true);

      final questions = (data as List).map((m) => QuestionModel.fromMap(m)).toList();
      return Success(questions);
    } catch (e) {
      return Failure('Error fetching questions: $e', e);
    }
  }

  /// Unlock Premium Test with Coins via atomic RPC
  Future<Result<int>> unlockTestWithCoins({
    required String testId,
    required String userId,
  }) async {
    final client = _client;
    if (client == null) {
      return const Failure('Database not connected');
    }
    try {
      final res = await client.rpc('unlock_test_with_coins', params: {
        'p_test_id': testId,
        'p_user_id': userId,
      });

      final newBalance = (res['new_balance'] as num).toInt();
      return Success(newBalance);
    } catch (e) {
      return Failure('Failed to unlock test: $e', e);
    }
  }

  /// Calculates real user attempt statistics, accuracy, speed, and rank directly from Supabase
  Future<Map<String, dynamic>> getUserStats(String? userId) async {
    final client = _client;
    if (client == null || userId == null || userId.isEmpty) {
      return {
        'testsAttempted': 0,
        'accuracy': 0.0,
        'accuracyFormatted': '0%',
        'avgSpeedSeconds': 0,
        'avgSpeedFormatted': '0s',
        'rank': '-',
        'streakDays': 0,
      };
    }

    try {
      final attemptsRes = await client
          .from('attempts')
          .select('id, accuracy, time_taken_seconds, score, created_at')
          .eq('user_id', userId);

      final list = (attemptsRes as List);
      final count = list.length;
      double totalAcc = 0;
      int totalTime = 0;
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      int completedToday = 0;
      for (final a in list) {
        totalAcc += (a['accuracy'] as num?)?.toDouble() ?? 0.0;
        totalTime += (a['time_taken_seconds'] as num?)?.toInt() ?? 0;
        final createdAtStr = a['created_at']?.toString();
        if (createdAtStr != null) {
          final dt = DateTime.tryParse(createdAtStr)?.toLocal();
          if (dt != null && !dt.isBefore(todayStart)) {
            completedToday++;
          }
        }
      }

      final avgAcc = count > 0 ? (totalAcc / count) : 0.0;
      final avgTime = count > 0 ? (totalTime / count).round() : 0;

      // Real user rank calculated from profiles ordered by coins
      String rankStr = '-';
      try {
        final rankRes = await client
            .from('profiles')
            .select('id')
            .order('coins', ascending: false);
        final profiles = (rankRes as List);
        final myIndex = profiles.indexWhere((p) => p['id'] == userId);
        if (myIndex != -1) {
          rankStr = '#${myIndex + 1}';
        }
      } catch (_) {}

      return {
        'testsAttempted': count,
        'completedToday': completedToday,
        'accuracy': avgAcc,
        'accuracyFormatted': count > 0 ? '${avgAcc.toStringAsFixed(1)}%' : '0%',
        'avgSpeedSeconds': avgTime,
        'avgSpeedFormatted': count > 0 ? '${avgTime}s' : '0s',
        'rank': rankStr,
        'streakDays': count > 0 ? (completedToday > 0 ? 1 : 0) : 0,
      };
    } catch (_) {
      return {
        'testsAttempted': 0,
        'completedToday': 0,
        'accuracy': 0.0,
        'accuracyFormatted': '0%',
        'avgSpeedSeconds': 0,
        'avgSpeedFormatted': '0s',
        'rank': '-',
        'streakDays': 0,
      };
    }
  }
}
