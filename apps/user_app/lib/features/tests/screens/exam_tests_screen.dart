import 'dart:async';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'test_papers_list_screen.dart';

/// Dedicated Exam Screen: Opens when student taps any Target Exam (e.g. Ctest, BPSC, SSC, Railway).
/// Displays Test Format & Mode cards with equal heights and full-width layout.
/// Tapping any card opens a dedicated TestPapersListScreen where all matching papers can be attempted.
class ExamTestsScreen extends StatefulWidget {
  final ExamCategoryModel exam;
  final int userCoins;
  final void Function(TestModel test) onStartTest;
  final List<TestModel> allTests;
  final List<CategoryModel> allCategories;

  const ExamTestsScreen({
    super.key,
    required this.exam,
    required this.userCoins,
    required this.onStartTest,
    required this.allTests,
    required this.allCategories,
  });

  @override
  State<ExamTestsScreen> createState() => _ExamTestsScreenState();
}

class _ExamTestsScreenState extends State<ExamTestsScreen> {
  List<BannerModel> _categoryBanners = [];
  StreamSubscription<List<BannerModel>>? _bannersSub;

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  @override
  void dispose() {
    _bannersSub?.cancel();
    super.dispose();
  }

  Future<void> _loadBanners() async {
    final res = await BannersRepository().getActiveBanners(displayMode: 'category_header');
    if (res is Success<List<BannerModel>> && mounted) {
      setState(() => _categoryBanners = res.data);
    }
    _bannersSub ??= BannersRepository().streamActiveBanners(displayMode: 'category_header').listen((updated) {
      if (mounted) setState(() => _categoryBanners = updated);
    }, onError: (_) {});
  }

  List<TestModel> get _examTests {
    final examQuery = widget.exam.id.toLowerCase();
    return widget.allTests.where((t) {
      if (examQuery == 'all') return true;
      final matchesExamId = t.examCategoryId != null &&
          (t.examCategoryId!.toLowerCase() == examQuery ||
              t.examCategoryId!.toLowerCase().contains(examQuery) ||
              examQuery.contains(t.examCategoryId!.toLowerCase()));
      final matchesTitle = t.title.toLowerCase().contains(examQuery);
      final matchesCategory =
          t.categoryId != null &&
          t.categoryId!.toLowerCase().contains(examQuery);

      final testCat = widget.allCategories.cast<CategoryModel?>().firstWhere(
        (c) =>
            c != null &&
            (c.id == t.categoryId ||
                c.name.toLowerCase() == t.categoryId?.toLowerCase()),
        orElse: () => null,
      );
      final matchesExamCat =
          testCat != null &&
          testCat.examCategoryId != null &&
          testCat.examCategoryId!.toLowerCase() == examQuery;

      return matchesExamId || matchesTitle || matchesCategory || matchesExamCat;
    }).toList();
  }

  void _openModeTests({
    required String modeKey,
    required String modeTitle,
    required String modeSubtitle,
    required IconData modeIcon,
    required Color accentColor,
    required List<TestModel> tests,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TestPapersListScreen(
          exam: widget.exam,
          modeKey: modeKey,
          modeTitle: modeTitle,
          modeSubtitle: modeSubtitle,
          modeIcon: modeIcon,
          accentColor: accentColor,
          tests: tests,
          allCategories: widget.allCategories,
          userCoins: widget.userCoins,
          onStartTest: widget.onStartTest,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF1E293B),
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.exam.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10F59E0B),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 17,
                  height: 17,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '₹',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '${widget.userCoins}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD97706),
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.2),
          child: Container(color: const Color(0xFFF1F5F9), height: 1.2),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 960;

          return SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 28 : 16,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 0. Dynamic Category Top Header Banner (if published from Admin)
                  if (_categoryBanners.isNotEmpty) ...[
                    BannerCarousel(
                      banners: _categoryBanners.map((b) => BannerItemData(
                        id: b.id,
                        imageUrl: b.imageUrl,
                        title: b.title,
                        link: b.link,
                        type: b.type,
                        spotlightData: b.spotlightData,
                      )).toList(),
                      borderRadius: BorderRadius.circular(12),
                      onBannerTap: (b) => BannersRepository().recordClick(b.id),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 1. Test Format & Mode Selector Cards
                  _buildTestModeCards(isDesktop: isDesktop),
                  const SizedBox(height: 28),

                  // 3. Exam Highlights & Preparation Features
                  _buildExamHighlights(isDesktop: isDesktop),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Test-Type Mode Selector Cards ---
  Widget _buildTestModeCards({required bool isDesktop}) {
    final examTests = _examTests;

    final actualMock = examTests.where((t) => t.testMode == 'mock').length;
    final mockCount = actualMock > 0
        ? actualMock
        : (widget.exam.totalMocks > 0 ? widget.exam.totalMocks : 0);

    final actualSec = examTests
        .where((t) =>
            t.testMode == 'chapter' ||
            t.testMode == 'topic' ||
            t.testMode == 'sectional')
        .length;
    final secCount = actualSec > 0
        ? actualSec
        : (widget.exam.totalSectional > 0 ? widget.exam.totalSectional : 0);

    final pyqCount =
        examTests.where((t) => t.testMode == 'previous-year').length;

    final actualDaily = examTests.where((t) => t.testMode == 'daily').length;
    final dailyCount = actualDaily > 0 ? actualDaily : 1;

    final cardMock = ExamCategoryCard(
      index: 1,
      id: 'mock',
      name: 'MOCK TESTS',
      badgeText: 'FULL LENGTH PAPERS',
      description:
          'Full length mock tests based on latest actual exam patterns with detailed solutions and ranking.',
      icon: Icons.description_outlined,
      stats: [
        ExamStatItem(
          icon: Icons.check_circle_outline_rounded,
          iconColor: ExamCategoryPalette.forIndex(1).accent,
          value: '$mockCount',
          label: 'Tests',
        ),
        const ExamStatItem(
          icon: Icons.lock_open_rounded,
          iconColor: Color(0xFFF59E0B),
          value: 'Free',
          label: '& Paid',
        ),
        const ExamStatItem(
          icon: Icons.analytics_outlined,
          iconColor: Color(0xFF2563EB),
          value: '100%',
          label: 'Solutions',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.assignment_rounded,
          iconColor: Color(0xFFEF4444),
          bgColor: Color(0xFFFFF7ED),
          label: 'Full\nLength',
        ),
        ExamFeatureTile(
          icon: Icons.auto_awesome_rounded,
          iconColor: Color(0xFF0284C7),
          bgColor: Color(0xFFF0F9FF),
          label: 'Latest\nPattern',
        ),
        ExamFeatureTile(
          icon: Icons.lightbulb_outline_rounded,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          label: 'Detailed\nSolutions',
        ),
        ExamFeatureTile(
          icon: Icons.emoji_events_rounded,
          iconColor: Color(0xFFF59E0B),
          bgColor: Color(0xFFFFFBEB),
          label: 'Live\nRanking',
        ),
      ],
      ctaLabel: 'Explore Mock Tests',
      onTap: () {
        final filtered = examTests.where((t) => t.testMode == 'mock').toList();
        _openModeTests(
          modeKey: 'mock',
          modeTitle: 'MOCK TESTS',
          modeSubtitle: 'FULL LENGTH PAPERS',
          modeIcon: Icons.description_outlined,
          accentColor: const Color(0xFF00B67A),
          tests: filtered,
        );
      },
    );

    final cardSectional = ExamCategoryCard(
      index: 2,
      id: 'sectional',
      name: 'SECTIONAL TESTS',
      badgeText: 'SUBJECT & TOPIC WISE',
      description:
          'Subject and Topic-wise practice tests to master specific areas and build a strong foundation.',
      icon: Icons.menu_book_outlined,
      stats: [
        ExamStatItem(
          icon: Icons.layers_outlined,
          iconColor: ExamCategoryPalette.forIndex(2).accent,
          value: '$secCount',
          label: 'Tests',
        ),
        const ExamStatItem(
          icon: Icons.lock_open_rounded,
          iconColor: Color(0xFFF59E0B),
          value: 'Free',
          label: '& Paid',
        ),
        const ExamStatItem(
          icon: Icons.psychology_outlined,
          iconColor: Color(0xFF16A34A),
          value: 'Topic',
          label: 'Focused',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.menu_book_rounded,
          iconColor: Color(0xFF0284C7),
          bgColor: Color(0xFFF0F9FF),
          label: 'Subject\nWise',
        ),
        ExamFeatureTile(
          icon: Icons.layers_rounded,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          label: 'Topic\nPractice',
        ),
        ExamFeatureTile(
          icon: Icons.psychology_rounded,
          iconColor: Color(0xFF16A34A),
          bgColor: Color(0xFFF0FDF4),
          label: 'Concept\nBuilder',
        ),
        ExamFeatureTile(
          icon: Icons.speed_rounded,
          iconColor: Color(0xFFF59E0B),
          bgColor: Color(0xFFFFFBEB),
          label: 'Speed\nDrills',
        ),
      ],
      ctaLabel: 'Explore Sectional Tests',
      onTap: () {
        final filtered = examTests
            .where((t) =>
                t.testMode == 'chapter' ||
                t.testMode == 'topic' ||
                t.testMode == 'sectional')
            .toList();
        _openModeTests(
          modeKey: 'sectional',
          modeTitle: 'SECTIONAL TESTS',
          modeSubtitle: 'SUBJECT & TOPIC WISE',
          modeIcon: Icons.menu_book_outlined,
          accentColor: const Color(0xFF2563EB),
          tests: filtered,
        );
      },
    );

    final cardPyq = ExamCategoryCard(
      index: 3,
      id: 'previous-year',
      name: 'PREVIOUS YEAR',
      badgeText: 'ACTUAL EXAM PAPERS',
      description:
          'Practice with original previous year question papers to understand the real exam difficulty and pattern.',
      icon: Icons.access_time_rounded,
      stats: [
        ExamStatItem(
          icon: Icons.access_time_rounded,
          iconColor: ExamCategoryPalette.forIndex(3).accent,
          value: '$pyqCount',
          label: 'Papers',
        ),
        const ExamStatItem(
          icon: Icons.verified_outlined,
          iconColor: Color(0xFF16A34A),
          value: '100%',
          label: 'Verified',
        ),
        const ExamStatItem(
          icon: Icons.fact_check_outlined,
          iconColor: Color(0xFFF59E0B),
          value: 'Real',
          label: 'Pattern',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.description_rounded,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          label: 'Official\nPapers',
        ),
        ExamFeatureTile(
          icon: Icons.trending_up_rounded,
          iconColor: Color(0xFFEF4444),
          bgColor: Color(0xFFFFF7ED),
          label: 'Real\nDifficulty',
        ),
        ExamFeatureTile(
          icon: Icons.verified_rounded,
          iconColor: Color(0xFF16A34A),
          bgColor: Color(0xFFF0FDF4),
          label: 'Verified\nAnswers',
        ),
        ExamFeatureTile(
          icon: Icons.bar_chart_rounded,
          iconColor: Color(0xFF0284C7),
          bgColor: Color(0xFFF0F9FF),
          label: 'Trend\nAnalysis',
        ),
      ],
      ctaLabel: 'Explore PYQ Tests',
      onTap: () {
        final filtered =
            examTests.where((t) => t.testMode == 'previous-year').toList();
        _openModeTests(
          modeKey: 'previous-year',
          modeTitle: 'PREVIOUS YEAR',
          modeSubtitle: 'ACTUAL EXAM PAPERS',
          modeIcon: Icons.access_time_rounded,
          accentColor: const Color(0xFF9333EA),
          tests: filtered,
        );
      },
    );

    final cardDaily = ExamCategoryCard(
      index: 6,
      id: 'daily',
      name: 'DAILY TEST',
      badgeText: 'DAILY SPEED BOOST',
      description:
          'Daily fresh practice questions to maintain consistency, improve speed, and boost your rank.',
      icon: Icons.local_fire_department_rounded,
      stats: [
        ExamStatItem(
          icon: Icons.local_fire_department_rounded,
          iconColor: ExamCategoryPalette.forIndex(6).accent,
          value: '$dailyCount',
          label: 'Today',
        ),
        const ExamStatItem(
          icon: Icons.monetization_on_outlined,
          iconColor: Color(0xFFF59E0B),
          value: 'Earn',
          label: 'Coins',
        ),
        const ExamStatItem(
          icon: Icons.bolt_rounded,
          iconColor: Color(0xFF16A34A),
          value: 'Daily',
          label: 'Streak',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.bolt_rounded,
          iconColor: Color(0xFFEA580C),
          bgColor: Color(0xFFFFF7ED),
          label: 'Fresh\nQuestions',
        ),
        ExamFeatureTile(
          icon: Icons.local_fire_department_rounded,
          iconColor: Color(0xFFEF4444),
          bgColor: Color(0xFFFEF2F2),
          label: 'Daily\nStreak',
        ),
        ExamFeatureTile(
          icon: Icons.monetization_on_rounded,
          iconColor: Color(0xFFF59E0B),
          bgColor: Color(0xFFFFFBEB),
          label: 'Earn\nCoins',
        ),
        ExamFeatureTile(
          icon: Icons.flash_on_rounded,
          iconColor: Color(0xFF16A34A),
          bgColor: Color(0xFFF0FDF4),
          label: 'Quick\nRevision',
        ),
      ],
      ctaLabel: 'Explore Daily Tests',
      onTap: () {
        final filtered = examTests.where((t) => t.testMode == 'daily').toList();
        _openModeTests(
          modeKey: 'daily',
          modeTitle: 'DAILY TEST',
          modeSubtitle: 'DAILY SPEED BOOST',
          modeIcon: Icons.local_fire_department_rounded,
          accentColor: const Color(0xFFF97316),
          tests: filtered,
        );
      },
    );

    final cardMyTests = ExamCategoryCard(
      index: 5,
      id: 'my-tests',
      name: 'MY TESTS',
      badgeText: 'ATTEMPTED & SAVED',
      description:
          'Review your attempted test papers, detailed answer analysis, and bookmarked questions.',
      icon: Icons.bookmark_border_rounded,
      stats: [
        ExamStatItem(
          icon: Icons.history_rounded,
          iconColor: ExamCategoryPalette.forIndex(5).accent,
          value: 'My',
          label: 'Attempts',
        ),
        const ExamStatItem(
          icon: Icons.bookmark_outline_rounded,
          iconColor: Color(0xFFF59E0B),
          value: 'Saved',
          label: 'Qs',
        ),
        const ExamStatItem(
          icon: Icons.insights_rounded,
          iconColor: Color(0xFF16A34A),
          value: 'Full',
          label: 'Report',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.history_rounded,
          iconColor: Color(0xFF0284C7),
          bgColor: Color(0xFFF0F9FF),
          label: 'Attempted\nHistory',
        ),
        ExamFeatureTile(
          icon: Icons.bookmark_rounded,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          label: 'Saved\nQuestions',
        ),
        ExamFeatureTile(
          icon: Icons.insights_rounded,
          iconColor: Color(0xFF16A34A),
          bgColor: Color(0xFFF0FDF4),
          label: 'Accuracy\nReport',
        ),
        ExamFeatureTile(
          icon: Icons.track_changes_rounded,
          iconColor: Color(0xFFEF4444),
          bgColor: Color(0xFFFFF7ED),
          label: 'Weak\nAreas',
        ),
      ],
      ctaLabel: 'View My Tests',
      onTap: () {
        final filtered = examTests
            .where((t) =>
                !t.isProOnly || widget.userCoins >= t.unlockPriceCoins)
            .toList();
        _openModeTests(
          modeKey: 'my-tests',
          modeTitle: 'MY TESTS',
          modeSubtitle: 'ATTEMPTED & SAVED',
          modeIcon: Icons.bookmark_border_rounded,
          accentColor: const Color(0xFF0EA5E9),
          tests: filtered,
        );
      },
    );

    final cardAll = ExamCategoryCard(
      index: 0,
      id: 'all',
      name: 'ALL TESTS',
      badgeText: 'COMPLETE CATALOG',
      description:
          'Explore the complete repository of mock papers, sectional practice, and official question sets together.',
      icon: Icons.grid_view_rounded,
      stats: [
        ExamStatItem(
          icon: Icons.grid_view_rounded,
          iconColor: const Color(0xFF7C3AED),
          value: '${examTests.length}',
          label: 'Tests',
        ),
        const ExamStatItem(
          icon: Icons.layers_rounded,
          iconColor: Color(0xFF16A34A),
          value: 'All',
          label: 'Modes',
        ),
        const ExamStatItem(
          icon: Icons.verified_rounded,
          iconColor: Color(0xFFF59E0B),
          value: 'Full',
          label: 'Syllabus',
        ),
      ],
      features: const [
        ExamFeatureTile(
          icon: Icons.track_changes_rounded,
          iconColor: Color(0xFFEF4444),
          bgColor: Color(0xFFFFF7ED),
          label: 'Mock\nTests',
        ),
        ExamFeatureTile(
          icon: Icons.layers_rounded,
          iconColor: Color(0xFF0284C7),
          bgColor: Color(0xFFF0F9FF),
          label: 'Sectional\nTests',
        ),
        ExamFeatureTile(
          icon: Icons.description_rounded,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF5F3FF),
          label: 'PYQ\nPapers',
        ),
        ExamFeatureTile(
          icon: Icons.local_fire_department_rounded,
          iconColor: Color(0xFFF59E0B),
          bgColor: Color(0xFFFFFBEB),
          label: 'Daily\nPractice',
        ),
      ],
      ctaLabel: 'Explore All Tests',
      onTap: () {
        _openModeTests(
          modeKey: 'all',
          modeTitle: 'ALL TESTS',
          modeSubtitle: 'COMPLETE CATALOG',
          modeIcon: Icons.grid_view_rounded,
          accentColor: const Color(0xFF6366F1),
          tests: examTests,
        );
      },
    );

    return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cardMock,
              const SizedBox(width: 12),
              cardSectional,
              const SizedBox(width: 12),
              cardPyq,
              const SizedBox(width: 12),
              cardDaily,
              const SizedBox(width: 12),
              cardMyTests,
              const SizedBox(width: 12),
              cardAll,
            ],
          ),
        );
  }

  // --- Exam Preparation Highlights ---
  Widget _buildExamHighlights({required bool isDesktop}) {
    final tiles = [
      _buildHighlightTile(
        title: 'Start with Mock Tests',
        desc:
            'Simulate real exam timings, negative marking, and evaluate your percentile.',
        icon: Icons.timer_rounded,
        color: const Color(0xFF10B981),
      ),
      _buildHighlightTile(
        title: 'Master Weak Sections',
        desc:
            'Take Sectional Tests to drill deep into specific subjects and concepts.',
        icon: Icons.auto_stories_rounded,
        color: const Color(0xFF2563EB),
      ),
      _buildHighlightTile(
        title: 'Solve Official PYQs',
        desc:
            'Get familiar with previous year question papers and repeated question patterns.',
        icon: Icons.history_edu_rounded,
        color: const Color(0xFF9333EA),
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFFF59E0B),
        borderWidth: 2.0,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.36, opacity: 0.24),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      GlossyIconPod(
                        icon: Icons.stars_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFF59E0B),
                        size: 32,
                        iconSize: 18,
                        radius: 10,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'How to Prepare Effectively',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (isDesktop)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: tiles[0]),
                          const SizedBox(width: 14),
                          Expanded(child: tiles[1]),
                          const SizedBox(width: 14),
                          Expanded(child: tiles[2]),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        tiles[0],
                        const SizedBox(height: 12),
                        tiles[1],
                        const SizedBox(height: 12),
                        tiles[2],
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightTile({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(color, topAlpha: 22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x0A182258),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: AppGlossyGradients.glossyFromColor(color),
                    color: color,
                    size: 38,
                    iconSize: 19,
                    radius: 12,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          desc,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppGlossyColors.navyBody,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the corner ribbon
class CornerRibbonPainter extends CustomPainter {
  final Color color;

  CornerRibbonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.35,
        0,
        size.height,
      )
      ..close();

    canvas.drawPath(path, paint);

    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(50)
      ..style = PaintingStyle.fill;

    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.45, 0)
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.2,
        0,
        size.height * 0.45,
      )
      ..close();

    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CornerRibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}
