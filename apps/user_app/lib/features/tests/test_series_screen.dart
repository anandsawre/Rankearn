import 'dart:async';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'screens/exam_tests_screen.dart';
import 'screens/all_exams_screen.dart';
import '../live/dialogs/contest_entry_dialog.dart';

class TestSeriesScreen extends StatefulWidget {
  final int userCoins;
  final String? userId;
  final void Function(TestModel test) onStartTest;
  final List<TestModel>? initialTests;
  final VoidCallback? onOpenBattle;
  final VoidCallback? onSpinWheel;
  final VoidCallback? onOpenLive;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onViewLastResult;
  final VoidCallback? onOpenWallet;
  final void Function(int coins)? onCoinDeducted;

  const TestSeriesScreen({
    super.key,
    required this.userCoins,
    this.userId,
    required this.onStartTest,
    this.initialTests,
    this.onOpenBattle,
    this.onSpinWheel,
    this.onOpenLive,
    this.onOpenLeaderboard,
    this.onViewLastResult,
    this.onOpenWallet,
    this.onCoinDeducted,
  });

  @override
  State<TestSeriesScreen> createState() => _TestSeriesScreenState();
}

class _TestSeriesScreenState extends State<TestSeriesScreen> {
  int _selectedTypeIndex =
      0; // 0: All Tests, 1: Daily Test, 2: Mock Tests, 3: PYQ, 4: Chapter Wise, 5: My Tests
  String? _selectedExamId; // null or 'all' = All Exams, or 'bpsc', 'ssc', etc.
  String? _selectedSubject;
  CategoryModel? _selectedCategory;
  String? _selectedTopic;
  final String _searchQuery = '';
  bool _isLoading = false;
  List<TestModel> _tests = [];
  List<TestModel> _upcomingAndLiveTests = [];
  Set<String> _registeredContestIds = {};
  List<ExamCategoryModel> _examCategories = [];
  List<CategoryModel> _allCategories = [];
  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  Timer? _ticker;

  Map<String, dynamic> _userStats = {};
  List<BattlePlayerModel> _topPerformers = [];
  List<BannerModel> _testBanners = [];
  StreamSubscription<List<BannerModel>>? _bannersSub;

  @override
  void initState() {
    super.initState();
    if (widget.initialTests != null && widget.initialTests!.isNotEmpty) {
      _tests = List.from(widget.initialTests!);
      _isLoading = false;
    } else {
      _tests = [];
      _isLoading = true;
    }
    _extractUpcomingTests();
    _loadTests();
    _loadTopPerformers();
    _loadBanners();
    _startCountdownTicker();
  }

  Future<void> _loadTopPerformers() async {
    final res = await BattleRepository().getTopPlayers();
    if (res is Success<List<BattlePlayerModel>> && mounted) {
      setState(() => _topPerformers = res.data);
    }
  }

  Future<void> _loadBanners() async {
    final res = await BannersRepository().getActiveBanners(displayMode: 'test_series');
    if (res is Success<List<BannerModel>> && mounted) {
      setState(() => _testBanners = res.data);
    }
    _bannersSub ??= BannersRepository().streamActiveBanners(displayMode: 'test_series').listen((updated) {
      if (mounted) setState(() => _testBanners = updated);
    }, onError: (_) {});
  }

  Widget _buildTopBanner({required BorderRadius borderRadius}) {
    if (_testBanners.isEmpty) {
      return TestsHeroBanner(
        borderRadius: borderRadius,
        onStartPracticing: () {
          if (_filteredTests.isNotEmpty) {
            widget.onStartTest(_filteredTests.first);
          }
        },
      );
    }
    return BannerCarousel(
      banners: _testBanners.map((b) => BannerItemData(
        id: b.id,
        imageUrl: b.imageUrl,
        title: b.title,
        link: b.link,
        type: b.type,
        spotlightData: b.spotlightData,
      )).toList(),
      borderRadius: borderRadius,
      onBannerTap: (b) => BannersRepository().recordClick(b.id),
      fallbackWidget: TestsHeroBanner(
        borderRadius: borderRadius,
        onStartPracticing: () {
          if (_filteredTests.isNotEmpty) {
            widget.onStartTest(_filteredTests.first);
          }
        },
      ),
    );
  }

  void _startCountdownTicker() {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return;

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && TickerMode.valuesOf(context).enabled) {
        setState(() {});
      }
    });
  }

  void _extractUpcomingTests([List<TestModel>? additional]) {
    final List<TestModel> candidates = [];
    if (additional != null) {
      candidates.addAll(additional);
    }
    candidates.addAll(
      _tests.where(
        (t) =>
            !t.isTournament &&
            t.testMode != 'tournament' &&
            (t.testMode == 'live' ||
                t.testMode == 'live_quiz' ||
                t.scheduledStartTime != null),
      ),
    );

    final seenIds = <String>{};
    final unique = <TestModel>[];
    for (final t in candidates) {
      if (seenIds.add(t.id)) {
        unique.add(t);
      }
    }

    // Filter out past / ended tests
    final active = unique.where((t) => (t.isLive || t.isUpcoming) && !t.isPast).toList();

    // Sort: Live tests first, then upcoming by start time
    active.sort((a, b) {
      if (a.isLive && !b.isLive) return -1;
      if (!a.isLive && b.isLive) return 1;
      final aTime = a.scheduledStartTime ?? DateTime.now();
      final bTime = b.scheduledStartTime ?? DateTime.now();
      return aTime.compareTo(bTime);
    });

    _upcomingAndLiveTests = active;
  }

  void _openExamScreen(ExamCategoryModel exam) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExamTestsScreen(
          exam: exam,
          userCoins: widget.userCoins,
          onStartTest: widget.onStartTest,
          allTests: _tests,
          allCategories: _allCategories,
        ),
      ),
    );
  }

  void _openAllExamsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AllExamsScreen(
          examCategories: _examCategories,
          allTests: _tests,
          allCategories: _allCategories,
          userCoins: widget.userCoins,
          onStartTest: widget.onStartTest,
        ),
      ),
    );
  }

  Future<void> _loadTests() async {
    final testsRepo = TestsRepository();
    final contestsRepo = ContestsRepository();
    final userId = widget.userId ?? '';

    final results = await Future.wait<dynamic>([
      testsRepo.getTests(isTournament: false),
      testsRepo.getCategories(),
      testsRepo.getExamCategoryList(),
      contestsRepo.getLiveAndUpcomingTests(),
      contestsRepo.getUserRegisteredTournamentIds(userId),
      testsRepo.getUserStats(userId),
    ]);

    final res = results[0];
    final catRes = results[1];
    final examRes = results[2];
    final liveRes = results[3];
    final registered = results[4] as Set<String>;
    final stats = results[5] as Map<String, dynamic>;

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _userStats = stats;
      _registeredContestIds = registered;
      if (res is Success<List<TestModel>>) {
        _tests = res.data;
      }
      if (examRes is Success<List<ExamCategoryModel>>) {
        _examCategories = examRes.data;
      }

      final List<TestModel> extra = [];
      if (liveRes is Success<List<TestModel>>) {
        extra.addAll(liveRes.data);
      }
      _extractUpcomingTests(extra);
    });

    if (catRes is Success<List<CategoryModel>>) {
      _allCategories = catRes.data;
    }

    _categoriesSub ??= testsRepo.streamCategories().listen(
      (updated) {
        if (mounted && updated.isNotEmpty) {
          _allCategories = updated;
        }
      },
      onError: (_) {
        // Silently ignore channel close/reconnect events
      },
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _categoriesSub?.cancel();
    _bannersSub?.cancel();
    super.dispose();
  }

  Future<void> _handleJoinTest(TestModel test) async {
    // If user already pre-registered for this test, enter directly!
    if (_registeredContestIds.contains(test.id)) {
      widget.onStartTest(test);
      return;
    }

    final entryFee = test.entryFeeCoins;

    if (entryFee > 0) {
      final confirm = await showContestEntryDialog(
        context: context,
        test: test,
        userCoins: widget.userCoins,
        isPreRegister: false,
        onOpenWallet: widget.onOpenWallet,
      );

      if (confirm != true || !mounted) return;

      final repo = ContestsRepository();
      final res = await repo.joinTournamentSafe(
        testId: test.id,
        userId: widget.userId ?? '',
        entryFee: entryFee,
      );

      if (res is Failure) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text((res as Failure).message),
          ),
        );
        return;
      }

      widget.onCoinDeducted?.call(entryFee);
    }

    if (mounted) {
      setState(() {
        _registeredContestIds.add(test.id);
      });
    }

    widget.onStartTest(test);
  }

  Future<void> _handlePreRegister(TestModel test) async {
    final entryFee = test.entryFeeCoins;

    if (entryFee > 0) {
      final confirm = await showContestEntryDialog(
        context: context,
        test: test,
        userCoins: widget.userCoins,
        isPreRegister: true,
        onOpenWallet: widget.onOpenWallet,
      );

      if (confirm != true || !mounted) return;

      final repo = ContestsRepository();
      final res = await repo.joinTournamentSafe(
        testId: test.id,
        userId: widget.userId ?? '',
        entryFee: entryFee,
      );

      if (res is Failure) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text((res as Failure).message),
          ),
        );
        return;
      }

      widget.onCoinDeducted?.call(entryFee);
    } else {
      // Free pre-registration
      final repo = ContestsRepository();
      await repo.joinTournamentSafe(
        testId: test.id,
        userId: widget.userId ?? '',
        entryFee: 0,
      );
    }

    if (!mounted) return;
    setState(() {
      _registeredContestIds.add(test.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✓ Successfully pre-registered for ${test.title}! You can enter directly when it goes live.',
        ),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _formatShortDate(DateTime? dt) {
    if (dt == null) return 'Live Now';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'pm' : 'am';
    return '${dt.day} $m, ${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _formatRemainingTime(DateTime? targetTime) {
    if (targetTime == null) return '00:00:00';
    final diff = targetTime.difference(DateTime.now());
    if (diff.isNegative) return '00:00:00';
    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  List<TestModel> get _filteredTests {
    return _tests.where((test) {
      // Exclude active live tests and upcoming tests from the general practice catalog.
      // Active and upcoming live tests belong strictly in the Live tab / Upcoming section.
      // Once a live contest/test has concluded (test.isPast == true), it is archived and can be practiced here.
      if (test.isLive ||
          test.isUpcoming ||
          test.isTournament ||
          test.testMode == 'live' ||
          test.testMode == 'live_quiz' ||
          test.id.startsWith('lq-') ||
          (test.scheduledStartTime != null && !test.isPast)) {
        return false;
      }

      if (_searchQuery.isNotEmpty &&
          !test.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }

      // 1. Exam category filter
      if (_selectedExamId != null && _selectedExamId != 'all') {
        final examQuery = _selectedExamId!.toLowerCase();
        final matchesExamId = test.examCategoryId != null &&
            (test.examCategoryId!.toLowerCase() == examQuery ||
                test.examCategoryId!.toLowerCase().contains(examQuery) ||
                examQuery.contains(test.examCategoryId!.toLowerCase()));
        final matchesTitle = test.title.toLowerCase().contains(examQuery);
        final matchesCategory =
            test.categoryId != null &&
            test.categoryId!.toLowerCase().contains(examQuery);

        final testCat = _allCategories.cast<CategoryModel?>().firstWhere(
          (c) =>
              c != null &&
              (c.id == test.categoryId ||
                  c.name.toLowerCase() == test.categoryId?.toLowerCase()),
          orElse: () => null,
        );
        final matchesExamCat =
            testCat != null &&
            testCat.examCategoryId != null &&
            (testCat.examCategoryId!.toLowerCase() == examQuery ||
                testCat.examCategoryId == _selectedExamId);

        if (!matchesExamId && !matchesTitle && !matchesCategory && !matchesExamCat) {
          return false;
        }
      }

      // 2. Subject filter
      if (_selectedCategory != null) {
        final catName = _selectedCategory!.name.toLowerCase();
        final catId = _selectedCategory!.id.toLowerCase();
        final matchesCat =
            (test.categoryId != null &&
                (test.categoryId!.toLowerCase() == catId ||
                    test.categoryId!.toLowerCase() == catName ||
                    test.categoryId!.toLowerCase().contains(catName) ||
                    catName.contains(test.categoryId!.toLowerCase()))) ||
            test.title.toLowerCase().contains(catName);
        if (!matchesCat) return false;
      } else if (_selectedSubject != null && _selectedSubject != 'All') {
        final subName = _selectedSubject!.replaceAll('\n', ' ').toLowerCase();
        if (!test.title.toLowerCase().contains(subName) &&
            (test.categoryId == null ||
                (!test.categoryId!.toLowerCase().contains(subName) &&
                    !subName.contains(test.categoryId!.toLowerCase())))) {
          return false;
        }
      }

      // 3. Topic filter
      if (_selectedTopic != null && _selectedTopic != 'All') {
        final topicQuery = _selectedTopic!.toLowerCase();
        if (!test.title.toLowerCase().contains(topicQuery) &&
            (test.categoryId == null ||
                !test.categoryId!.toLowerCase().contains(topicQuery))) {
          return false;
        }
      }

      // 4. Test mode filter
      if (_selectedTypeIndex > 0) {
        switch (_selectedTypeIndex) {
          case 1: // Daily Test
            if (test.testMode != 'daily') return false;
            break;
          case 2: // Mock Tests
            if (test.testMode != 'mock') return false;
            break;
          case 3: // Previous Year
            if (test.testMode != 'previous-year') return false;
            break;
          case 4: // Chapter Wise
            if (test.testMode != 'chapter' && test.testMode != 'topic') {
              return false;
            }
            break;
          case 5: // My Tests
            if (test.unlockPriceCoins > 0 && !test.isProOnly) return false;
            break;
        }
      }
      return true;
    }).toList();
  }



  void _showCreateYourOwnTestDialog() {
    String selectedSubject = 'General Science';
    int questionCount = 25;
    String difficulty = 'Medium';
    final isMobile = MediaQuery.sizeOf(context).width < 650;

    const subjects = [
      (name: 'General Science', icon: Icons.science_rounded),
      (name: 'Mathematics', icon: Icons.calculate_rounded),
      (name: 'Reasoning', icon: Icons.psychology_rounded),
      (name: 'Current Affairs', icon: Icons.public_rounded),
      (name: 'Chemistry', icon: Icons.biotech_rounded),
      (name: 'Biology', icon: Icons.eco_rounded),
    ];

    Widget buildSectionLabel(String title, IconData icon, Color accent) {
      return Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(accent),
            color: accent,
            size: 24,
            iconSize: 13.5,
            radius: 7.5,
            showShadow: false,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppGlossyColors.navyHeading,
            ),
          ),
        ],
      );
    }

    Widget buildGlossyChip({
      required String label,
      required bool isSelected,
      required Color accent,
      required VoidCallback onTap,
      IconData? icon,
    }) {
      final radius = BorderRadius.circular(14);
      final chipContent = ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.48,
                opacity: isSelected ? 0.34 : 0.24,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9.5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 14.5,
                        color: isSelected ? Colors.white : accent,
                      ),
                      const SizedBox(width: 5),
                    ] else if (isSelected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 14.5,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: isSelected
                            ? Colors.white
                            : AppGlossyColors.navyHeading,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

      return Container(
        decoration: isSelected
            ? AppGlossyDecorations.glossyButton(
                color: accent,
                gradient: AppGlossyGradients.glossyFromColor(accent),
                radius: 14,
                blur: 10,
                dy: 3,
                borderOpacity: 0.62,
              )
            : BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF3F7F5)],
                ),
                borderRadius: radius,
                border: Border.all(
                  color: accent.withValues(alpha: 0.22),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F182258),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: chipContent,
          ),
        ),
      );
    }

    Color difficultyColor(String d) => switch (d) {
          'Easy' => const Color(0xFF10B981),
          'Hard' => const Color(0xFFEF4444),
          _ => const Color(0xFFF59E0B),
        };

    IconData difficultyIcon(String d) => switch (d) {
          'Easy' => Icons.spa_rounded,
          'Hard' => Icons.local_fire_department_rounded,
          _ => Icons.bolt_rounded,
        };

    Widget buildBody(BuildContext ctx, StateSetter setModalState,
        {required bool asSheet}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (asSheet)
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(20, asSheet ? 10 : 18, 20, 12),
            child: Row(
              children: [
                const GlossyIconPod(
                  icon: Icons.add_task_rounded,
                  gradient: AppGlossyGradients.emerald,
                  color: Color(0xFF10B981),
                  size: 42,
                  iconSize: 22,
                  radius: 13,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Your Own Test',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w900,
                          fontSize: 17.5,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Customize subject, questions & difficulty.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: const Color(0xFF10B981).withValues(alpha: 0.14),
          ),

          // Scrollable Form Controls
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionLabel(
                    'Select Subject',
                    Icons.menu_book_rounded,
                    const Color(0xFF10B981),
                  ),
                  const SizedBox(height: 10),
                  // Balanced 2x3 or 3x2 grid (no orphan chip, no truncation!)
                  for (int i = 0; i < subjects.length; i += (asSheet ? 2 : 3)) ...[
                    Row(
                      children: [
                        for (int j = 0; j < (asSheet ? 2 : 3); j++) ...[
                          Expanded(
                            child: buildGlossyChip(
                              label: subjects[i + j].name,
                              icon: subjects[i + j].icon,
                              isSelected:
                                  selectedSubject == subjects[i + j].name,
                              accent: const Color(0xFF10B981),
                              onTap: () => setModalState(
                                () => selectedSubject = subjects[i + j].name,
                              ),
                            ),
                          ),
                          if (j < (asSheet ? 1 : 2)) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    if (i + (asSheet ? 2 : 3) < subjects.length)
                      const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 18),

                  buildSectionLabel(
                    'Number of Questions',
                    Icons.format_list_numbered_rounded,
                    const Color(0xFF2563EB),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (int i = 0; i < 3; i++) ...[
                        Expanded(
                          child: buildGlossyChip(
                            label: '${const [10, 25, 50][i]} Qs',
                            icon: Icons.quiz_rounded,
                            isSelected:
                                questionCount == const [10, 25, 50][i],
                            accent: const Color(0xFF10B981),
                            onTap: () => setModalState(
                              () => questionCount = const [10, 25, 50][i],
                            ),
                          ),
                        ),
                        if (i < 2) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),

                  buildSectionLabel(
                    'Difficulty Level',
                    Icons.speed_rounded,
                    const Color(0xFFF59E0B),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (int i = 0; i < 3; i++) ...[
                        Expanded(
                          child: buildGlossyChip(
                            label: const ['Easy', 'Medium', 'Hard'][i],
                            icon: difficultyIcon(
                              const ['Easy', 'Medium', 'Hard'][i],
                            ),
                            isSelected:
                                difficulty == const ['Easy', 'Medium', 'Hard'][i],
                            accent: difficultyColor(
                              const ['Easy', 'Medium', 'Hard'][i],
                            ),
                            onTap: () => setModalState(
                              () =>
                                  difficulty = const ['Easy', 'Medium', 'Hard'][i],
                            ),
                          ),
                        ),
                        if (i < 2) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Glossy Footer Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppGlossyGradients.porcelainSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 1.6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x182C3E78),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Navigator.pop(ctx),
                        borderRadius: BorderRadius.circular(14),
                        child: const Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 46,
                    decoration: AppGlossyDecorations.glossyButton(
                      color: const Color(0xFF10B981),
                      gradient: AppGlossyGradients.emerald,
                      radius: 14,
                      blur: 12,
                      dy: 4,
                      borderOpacity: 0.65,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.pop(ctx);
                          final customTest = TestModel(
                            id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                            title:
                                'Custom Practice: $selectedSubject ($difficulty)',
                            categoryId: selectedSubject,
                            durationMinutes: (questionCount * 1.2).toInt(),
                            totalQuestions: questionCount,
                            negativeMarking: 0.25,
                            isProOnly: false,
                            unlockPriceCoins: 0,
                            testMode: 'practice',
                          );
                          widget.onStartTest(customTest);
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: const Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.32,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Generate & Start Test',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (isMobile) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        enableDrag: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.56),
        builder: (ctx) => StatefulBuilder(
          builder: (context, setModalState) => Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF6FCF9),
                  Color(0xFFE9F8F1),
                ],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(
                top: BorderSide(color: Colors.white, width: 2.0),
                left: BorderSide(color: Colors.white, width: 1.5),
                right: BorderSide(color: Colors.white, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x28064E3B),
                  blurRadius: 26,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: buildBody(ctx, setModalState, asSheet: true),
              ),
            ),
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.56),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Container(
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 24,
                accent: const Color(0xFF10B981),
                borderWidth: 2.0,
                topAlpha: 22,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: buildBody(ctx, setModalState, asSheet: false),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatCoinCount(int value) {
    final isNegative = value < 0;
    final digits = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      if (i > 0 && posFromRight % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return isNegative ? '-$buf' : buf.toString();
  }

  void _showPurchaseDialog(TestModel test) {
    final price = test.unlockPriceCoins;
    final balance = widget.userCoins;
    final balanceAfter = balance - price;
    final hasEnough = balanceAfter >= 0;

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Unlock Test Series',
        subtitle: test.title,
        glossy: true,
        accentColor: const Color(0xFFF59E0B),
        leadingIcon: const GlossyIconPod(
          icon: Icons.lock_open_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.porcelainSurface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: const Color(0xFFD6DFEE),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x142C3E78),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => Navigator.pop(ctx),
                    child: const Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.amber,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                    width: 1.1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x52F57C08),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onStartTest(test);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          const Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 20,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x59FFFFFF),
                                      Color(0x00FFFFFF),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_open_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'Unlock & Start',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                    color: Colors.white,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppGlossyGradients.porcelainSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.94),
                width: 1.4,
              ),
              boxShadow: AppGlossyShadows.porcelainCard,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildUnlockSummaryRow(
                  icon: Icons.monetization_on_rounded,
                  accent: const Color(0xFFF59E0B),
                  gradient: AppGlossyGradients.amber,
                  label: 'Price to Unlock',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppGlossyGradients.warmAmberSurface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFFDE68A),
                        width: 1.1,
                      ),
                    ),
                    child: Text(
                      '${_formatCoinCount(price)} Coins',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppGlossyColors.divider),
                _buildUnlockSummaryRow(
                  icon: Icons.account_balance_wallet_rounded,
                  accent: const Color(0xFF16A34A),
                  gradient: AppGlossyGradients.emerald,
                  label: 'Your Wallet',
                  trailing: Text(
                    '${_formatCoinCount(balance)} Coins',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: Color(0xFF047857),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppGlossyColors.divider),
                _buildUnlockSummaryRow(
                  icon: Icons.receipt_long_rounded,
                  accent: hasEnough
                      ? const Color(0xFF64748B)
                      : const Color(0xFFE11D48),
                  gradient: hasEnough
                      ? AppGlossyGradients.glossyFromColor(
                          const Color(0xFF64748B),
                        )
                      : AppGlossyGradients.crimson,
                  label: 'Balance After',
                  trailing: Text(
                    '${_formatCoinCount(balanceAfter)} Coins',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                      color: hasEnough
                          ? AppGlossyColors.navyHeading
                          : const Color(0xFFE11D48),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnlockSummaryRow({
    required IconData icon,
    required Color accent,
    required LinearGradient gradient,
    required String label,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: gradient,
            color: accent,
            size: 32,
            iconSize: 16,
            radius: 10,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.2,
                color: AppGlossyColors.navyHeading,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 960;
        final isTablet =
            constraints.maxWidth >= 600 && constraints.maxWidth < 960;

        if (isDesktop) {
          return RefreshIndicator(
            onRefresh: _loadTests,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: AppSpacing.pagePadding(context),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // Main Content Column (~72%)
                Expanded(
                  flex: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Tests Hero Banner / Dynamic Carousel
                      _buildTopBanner(borderRadius: BorderRadius.circular(22)),
                      const SizedBox(height: 18),

                      // 2. Four User Statistics Cards
                      _buildStatisticsGrid(isDesktop, isTablet),
                      const SizedBox(height: 18),

                      // 3. Exam Category Selector (Level 1 Drill-Down)
                      _buildExamCategorySelector(isDesktop, isTablet),
                      const SizedBox(height: 20),

                      // 4. Filtered Tests Catalog List (Recommended Tests)
                      _buildFilteredCatalogSection(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                const SizedBox(width: 24),

                // Right Sidebar Column (~28%)
                Expanded(
                  flex: 28,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Today's Goal
                      _buildTodaysGoalSection(),
                      const SizedBox(height: 20),

                      // 2. Quick Actions & Rewards
                      _buildQuickActionsCard(),
                      const SizedBox(height: 20),

                      // 3. Upcoming Tests
                      _buildUpcomingTestsSection(),
                      const SizedBox(height: 20),

                      // 4. Top Performers
                      _buildTopPerformersSection(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
          );
        }

        // Mobile & Tablet Layout (Single column stacking)
        return RefreshIndicator(
          onRefresh: _loadTests,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: AppSpacing.pagePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // 1. Tests Hero Banner / Dynamic Carousel
              _buildTopBanner(borderRadius: BorderRadius.circular(22)),
              const SizedBox(height: 18),

              // 2. Four User Statistics Cards
              _buildStatisticsGrid(isDesktop, isTablet),
              const SizedBox(height: 18),

              // 3. Exam Category Selector (Level 1 Drill-Down)
              _buildExamCategorySelector(isDesktop, isTablet),
              const SizedBox(height: 20),

              // 4. Upcoming Tests (Mobile: directly below Hero Section)
              _buildUpcomingTestsSection(),
              const SizedBox(height: 20),

              // 5. Filtered Tests Catalog List (Recommended Tests)
              _buildFilteredCatalogSection(),
              const SizedBox(height: 18),

              // 9. Today's Goal
              _buildTodaysGoalSection(),
              const SizedBox(height: 18),

              // 10. Quick Actions & Rewards
              _buildQuickActionsCard(),
              const SizedBox(height: 18),

              // 11. Top Performers
              _buildTopPerformersSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
        );
      },
    );
  }

  // --- 2. Statistics Grid (4 Metric Cards) ---
  Widget _buildStatisticsGrid(bool isDesktop, bool isTablet) {
    final metrics = [
      (
        icon: Icons.description_rounded,
        label: 'Tests Attempted',
        value: '${_userStats['testsAttempted'] ?? 0}',
        color: const Color(0xFF10B981),
        bg: const Color(0xFFF0FDF4),
      ),
      (
        icon: Icons.track_changes_rounded,
        label: 'Accuracy',
        value: '${_userStats['accuracyFormatted'] ?? '0%'}',
        color: const Color(0xFF8B5CF6),
        bg: const Color(0xFFF5F3FF),
      ),
      (
        icon: Icons.bar_chart_rounded,
        label: 'Rank Position',
        value: '${_userStats['rank'] ?? '-'}',
        color: const Color(0xFFF59E0B),
        bg: const Color(0xFFFFFBEB),
      ),
      (
        icon: Icons.emoji_events_rounded,
        label: 'Coins Earned',
        value: _formatNumber(widget.userCoins),
        color: const Color(0xFFF43F5E),
        bg: const Color(0xFFFFF1F2),
      ),
    ];

    return AppMetricsRow(
      breakpoint: isDesktop ? 600 : 640,
      spacing: isDesktop ? 12 : 8,
      cards: [
        for (final m in metrics)
          TestMetricCard(
            icon: m.icon,
            label: m.label,
            value: m.value,
            accentColor: m.color,
            backgroundColor: m.bg,
          ),
      ],
    );
  }

  // --- Exam Category Selector Bar ---
  Widget _buildExamCategorySelector(bool isDesktop, bool isTablet) {
    final exams = _examCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlossySectionHeader(
          icon: Icons.explore_rounded,
          gradient: AppGlossyGradients.emerald,
          accentColor: const Color(0xFF10B981),
          title: 'Target Exam Category',
          actionLabel: 'View All Exams',
          onAction: _openAllExamsScreen,
        ),
        const SizedBox(height: 12),
        ExamCategoryCarousel(
          categories: exams
              .map(
                (cat) => ExamCategoryCardData(
                  id: cat.id,
                  name: cat.name,
                  totalTests: cat.totalTests,
                  totalMocks: cat.totalMocks,
                  totalSectional: cat.totalSectional,
                ),
              )
              .toList(),
          selectedId: _selectedExamId ?? 'all',
          onTapAll: _openAllExamsScreen,
          onTapCategory: (catData) {
            final match = exams.firstWhere((e) => e.id == catData.id);
            _openExamScreen(match);
          },
        ),
      ],
    );
  }

  // --- Right Sidebar: 1. Today's Goal ---
  Widget _buildTodaysGoalSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF10B981),
        topAlpha: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildDartboardTarget(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Goal",
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text(
                            '3/5 Tests',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF10B981).withAlpha(25),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 6,
                        backgroundColor: Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Complete 5 tests today to earn 50 coins!',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDartboardTarget() {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFEF4444),
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFEF4444),
            ),
          ),
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF2587F8),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Transform.rotate(
              angle: -0.6,
              child: const Icon(
                Icons.navigation_rounded,
                size: 24,
                color: Color(0xFF2587F8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Right Sidebar: 2. Quick Actions & Rewards ---
  Widget _buildQuickActionsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GlossySectionHeader(
          icon: Icons.bolt_rounded,
          gradient: AppGlossyGradients.amber,
          accentColor: Color(0xFFF59E0B),
          title: 'Quick Actions & Rewards',
        ),
        const SizedBox(height: 12),
        // Action 1: Spin Lucky Wheel
        InkWell(
          onTap: () {
            if (widget.onSpinWheel != null) {
              widget.onSpinWheel!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening Spin Lucky Wheel...')),
              );
            }
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: AppGlossyDecorations.warmAmberCard(radius: 18),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Color(0xFFEF4444),
                        Color(0xFFF59E0B),
                        Color(0xFF10B981),
                        Color(0xFF2587F8),
                        Color(0xFF8B5CF6),
                        Color(0xFFEC4899),
                        Color(0xFFEF4444),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Spin Lucky Wheel',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Win up to 500 Coins today',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFD97706),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Action 2: 1v1 Quiz Battle
        InkWell(
          onTap: () {
            if (widget.onOpenBattle != null) {
              widget.onOpenBattle!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Entering 1v1 Quiz Battle Arena...'),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 18,
              accent: const Color(0xFF7C3AED),
              topAlpha: 26,
            ),
            child: Row(
              children: [
                const GlossyIconPod(
                  icon: Icons.sports_esports_rounded,
                  gradient: AppGlossyGradients.purple,
                  color: Color(0xFF7C3AED),
                  size: 40,
                  iconSize: 21,
                  circle: true,
                  showShadow: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '1v1 Quiz Battle',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Challenge live aspirants now',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF7C3AED),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Action 3: Create Your Own Test (moved right below 1v1 Quiz Battle)
        InkWell(
          onTap: _showCreateYourOwnTestDialog,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 18,
              accent: const Color(0xFF10B981),
              topAlpha: 26,
            ),
            child: Row(
              children: [
                const GlossyIconPod(
                  icon: Icons.edit_note_rounded,
                  gradient: AppGlossyGradients.emerald,
                  color: Color(0xFF10B981),
                  size: 40,
                  iconSize: 22,
                  circle: true,
                  showShadow: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Create Your Own Test',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Choose topics, set questions & practice',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF10B981),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Action 4: Latest Test Result (General Science)
        InkWell(
          onTap: () {
            if (widget.onViewLastResult != null) {
              widget.onViewLastResult!();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening Test Result...')),
              );
            }
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 18,
              accent: const Color(0xFF10B981),
              topAlpha: 26,
            ),
            child: Row(
              children: [
                const GlossyIconPod(
                  icon: Icons.emoji_events_rounded,
                  gradient: AppGlossyGradients.emerald,
                  color: Color(0xFF00B96B),
                  size: 40,
                  iconSize: 21,
                  circle: true,
                  showShadow: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'General Science (Score 42/50)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF10194F),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '84% Accuracy • Rank #12 • View Result',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF008C52),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF008C52),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Right Sidebar: 3. Upcoming Tests ---
  Widget _buildUpcomingTestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlossySectionHeader(
          icon: Icons.calendar_month_rounded,
          gradient: AppGlossyGradients.blue,
          accentColor: const Color(0xFF2587F8),
          title: 'Upcoming Tests',
          actionLabel: 'View All',
          onAction: () {
            if (widget.onOpenLive != null) {
              widget.onOpenLive!();
            } else {
              setState(() => _selectedTypeIndex = 1);
            }
          },
        ),
        const SizedBox(height: 12),

        if (_upcomingAndLiveTests.isEmpty)
          Container(
            width: double.infinity,
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 22,
              accent: const Color(0xFF2563EB),
              borderWidth: 2.0,
              topAlpha: 20,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.42,
                      opacity: 0.28,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF2563EB).withValues(
                              alpha: 0.09,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const GlossyIconPod(
                            icon: Icons.event_available_rounded,
                            gradient: AppGlossyGradients.blue,
                            color: Color(0xFF2563EB),
                            size: 52,
                            iconSize: 27,
                            radius: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No Live or Upcoming Tests Right Now',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Scheduled tournaments and live contests will appear here.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppGlossyColors.navyBody,
                            height: 1.35,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final t in _upcomingAndLiveTests.take(2)) ...[
            Builder(
              builder: (context) {
                final isRegistered = _registeredContestIds.contains(t.id);
                final isLive = t.isLive;

                final String effectiveStatusLabel = isLive
                    ? 'LIVE NOW'
                    : (isRegistered ? 'REGISTERED' : 'UPCOMING');

                final String buttonLabel = isLive
                    ? (isRegistered ? 'START TEST NOW' : 'JOIN & WIN COINS')
                    : (isRegistered
                        ? 'REGISTERED'
                        : (t.entryFeeCoins > 0
                            ? 'PRE-REGISTER (${t.entryFeeCoins} COINS)'
                            : 'REGISTER FREE'));

                final Widget? buttonLeadingIcon = isLive
                    ? (isRegistered
                        ? const Icon(
                            Icons.play_arrow_rounded,
                            size: 18,
                            color: Colors.white,
                          )
                        : null)
                    : (isRegistered
                        ? const Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: Colors.white,
                          )
                        : const Icon(
                            Icons.how_to_reg_rounded,
                            size: 15,
                            color: Colors.white,
                          ));

                return Column(
                  children: [
                    LiveContestCard(
                      title: t.title,
                      tagline: t.isTournament
                          ? 'Prize Tournament Challenge!'
                          : (t.categoryId != null && t.categoryId!.isNotEmpty
                              ? 'Live Quiz • ${t.categoryId}'
                              : 'Live Quiz Show'),
                      icon: t.isTournament
                          ? Icons.emoji_events_rounded
                          : Icons.podcasts_rounded,
                      questions: '${t.totalQuestions > 0 ? t.totalQuestions : 10} Qs',
                      duration:
                          '${t.durationMinutes > 0 ? t.durationMinutes : 10} Mins',
                      joined: '${t.totalParticipants} Joined',
                      prizePool: t.prizePoolCoins > 0 ? '${t.prizePoolCoins}' : '0',
                      entryFee: t.entryFeeCoins > 0 ? '${t.entryFeeCoins}' : 'FREE',
                      endsIn: isLive
                          ? _formatRemainingTime(
                              t.scheduledEndTime ??
                                  t.scheduledStartTime?.add(
                                    Duration(
                                      minutes: t.durationMinutes > 0
                                          ? t.durationMinutes
                                          : 60,
                                    ),
                                  ),
                            )
                          : null,
                      countdownTime: !isLive
                          ? _formatRemainingTime(t.scheduledStartTime)
                          : null,
                      countdownLabel: !isLive ? 'STARTS IN' : 'ENDS IN',
                      startsAt: _formatShortDate(t.scheduledStartTime),
                      isLive: isLive,
                      statusLabel: effectiveStatusLabel,
                      // Golden-amber Play Again theme for upcoming tests, Red theme for live tests
                      accentColor: isLive ? null : const Color(0xFFF57C08),
                      accentLightColor: isLive ? null : const Color(0xFFFFFBEB),
                      accentBorderColor: isLive ? null : const Color(0xFFFDE68A),
                      primaryButtonLabel: buttonLabel,
                      primaryButtonLeadingIcon: buttonLeadingIcon,
                      onJoin: () {
                        if (isLive) {
                          _handleJoinTest(t);
                        } else {
                          if (isRegistered) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'You are already registered for ${t.title}! Starts at ${_formatShortDate(t.scheduledStartTime)}.',
                                ),
                                backgroundColor: const Color(0xFFF57C08),
                              ),
                            );
                          } else {
                            _handlePreRegister(t);
                          }
                        }
                      },
                      onShare: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${t.title} link copied! Share with friends.'),
                            backgroundColor: isLive
                                ? const Color(0xFFE5252A)
                                : const Color(0xFFF57C08),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                );
              },
            ),
          ],
      ],
    );
  }

  // --- Right Sidebar: 4. Top Performers ---
  Widget _buildTopPerformersSection() {
    if (_topPerformers.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentUid = widget.userId;
    final performers = _topPerformers.take(10).toList();

    return WeeklyLeaderboardCard(
      title: 'Top Performers',
      topUsers: performers.map((p) {
        final isMe = currentUid != null && p.id == currentUid;
        return {
          'rank': p.rank,
          'name': isMe ? '${p.name} (You)' : p.name,
          'coins': p.score,
          'avatarUrl': p.avatarUrl,
          'isCurrentUser': isMe,
        };
      }).toList(),
      onViewAll: () {
        if (widget.onOpenLeaderboard != null) {
          widget.onOpenLeaderboard!();
        }
      },
    );
  }

  // --- 7. Filtered Tests Catalog ---
  Widget _buildFilteredCatalogSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GlossySectionHeader(
                icon: Icons.auto_awesome_rounded,
                gradient: AppGlossyGradients.emerald,
                accentColor: const Color(0xFF10B981),
                title: 'Recommended Tests (${_filteredTests.length})',
              ),
            ),
            if ((_selectedExamId != null && _selectedExamId != 'all') ||
                _selectedSubject != null ||
                _selectedTopic != null ||
                _selectedTypeIndex > 0)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedExamId = null;
                    _selectedSubject = null;
                    _selectedCategory = null;
                    _selectedTopic = null;
                    _selectedTypeIndex = 0;
                  });
                },
                icon: const Icon(Icons.clear_rounded, size: 14),
                label: const Text('Reset', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_filteredTests.isEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 40,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No tests found matching criteria',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Show All Tests',
                    size: AppButtonSize.small,
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    borderRadius: AppRadii.borderMd,
                    onPressed: () {
                      setState(() {
                        _selectedExamId = null;
                        _selectedSubject = null;
                        _selectedCategory = null;
                        _selectedTopic = null;
                        _selectedTypeIndex = 0;
                      });
                    },
                  ),
                ],
              ),
            ),
          )
        else
          for (int i = 0; i < _filteredTests.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _buildTestCard(_filteredTests[i]),
          ],
      ],
    );
  }

  Widget _buildTestCard(TestModel test) {
    final isFree = !test.isPremium && test.unlockPriceCoins <= 0;

    return TestPaperCard(
      title: test.title,
      testMode: test.testMode,
      categoryLabel: test.categoryId,
      totalQuestions: test.totalQuestions,
      durationMinutes: test.durationMinutes,
      negativeMarking: test.negativeMarking,
      isFree: isFree,
      unlockPriceCoins: test.unlockPriceCoins,
      onTap: () {
        if (!isFree) {
          _showPurchaseDialog(test);
        } else {
          widget.onStartTest(test);
        }
      },
    );
  }

  String _formatNumber(int val) {
    if (val >= 1000) {
      final str = val.toString();
      final regex = RegExp(r'(\d+?)(?=(\d{3})+$)');
      return str.replaceAllMapped(regex, (match) => '${match[1]},');
    }
    return '$val';
  }
}
