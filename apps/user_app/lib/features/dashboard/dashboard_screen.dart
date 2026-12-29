import 'dart:async';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'widgets/live_poll_card.dart';
import '../tests/screens/all_exams_screen.dart';
import '../tests/screens/exam_tests_screen.dart';

class DashboardScreen extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onStartTest;
  final void Function(TestModel test)? onStartTestModel;
  final void Function(
    TestModel test, {
    List<QuestionModel>? customQuestions,
    Map<String, int>? initialAnswers,
    int? initialSecondsRemaining,
    int? initialIndex,
  })? onResumeTest;
  final VoidCallback onExploreTests;
  final VoidCallback onJoinContest;
  final VoidCallback onSpinWheel;
  final VoidCallback onOpenWallet;
  final VoidCallback? onOpenBattle;
  final VoidCallback? onOpenRefer;
  final VoidCallback? onOpenScoreCard;
  final void Function(String category)? onFilterSubject;
  final VoidCallback? onDailyStreakTap;
  final VoidCallback? onLeaderboardTap;
  final Map<String, bool>? featureFlags;

  const DashboardScreen({
    super.key,
    required this.profile,
    required this.onStartTest,
    this.onStartTestModel,
    this.onResumeTest,
    required this.onExploreTests,
    required this.onJoinContest,
    required this.onSpinWheel,
    required this.onOpenWallet,
    this.onOpenBattle,
    this.onOpenRefer,
    this.onOpenScoreCard,
    this.onFilterSubject,
    this.onDailyStreakTap,
    this.onLeaderboardTap,
    this.featureFlags,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  IncompleteTestModel? _incompleteTest;
  List<TestModel> _popularTests = [];
  List<TestModel> _allTests = [];
  List<ExamCategoryModel> _examCategories = [];
  List<TestModel> _liveTests = [];
  List<CategoryModel> _liveCategories = [];
  List<BannerModel> _activeBanners = [];
  Map<String, dynamic> _userStats = {};
  List<Map<String, dynamic>> _leaderboardUsers = [];
  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<BannerModel>>? _bannersSub;
  StreamSubscription<Map<String, bool>>? _flagsSub;
  Map<String, bool> _localFlags = {};

  bool _isFeatureEnabled(String key) {
    if (widget.featureFlags != null && widget.featureFlags!.containsKey(key)) {
      return widget.featureFlags![key]!;
    }
    if (_localFlags.containsKey(key)) {
      return _localFlags[key]!;
    }
    return FeatureFlagsRepository().isEnabled(key);
  }

  @override
  void initState() {
    super.initState();
    _localFlags = Map<String, bool>.from(FeatureFlagsRepository().currentFlags);
    _flagsSub = FeatureFlagsRepository().flagsStream.listen(
      (flags) {
        if (mounted) setState(() => _localFlags = flags);
      },
      onError: (_) {},
    );
    _loadDashboardData();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadIncompleteTest();
  }

  Future<void> _loadIncompleteTest() async {
    final incomplete =
        await IncompleteTestsRepository().getLatestIncompleteTest();
    if (mounted) {
      setState(() => _incompleteTest = incomplete);
    }
  }

  Future<void> _loadDashboardData() async {
    final testsRepo = TestsRepository();
    final contestsRepo = ContestsRepository();
    final bannersRepo = BannersRepository();

    final results = await Future.wait<dynamic>([
      testsRepo.getTests(),
      contestsRepo.getLiveAndUpcomingTests(),
      testsRepo.getCategories(),
      testsRepo.getExamCategoryList(),
      bannersRepo.getActiveBanners(displayMode: 'home_carousel'),
      testsRepo.getUserStats(widget.profile.id),
      contestsRepo.getLeaderboardUsers(limit: 8),
      IncompleteTestsRepository().getLatestIncompleteTest(),
    ]);

    final testsRes = results[0];
    final liveRes = results[1];
    final catRes = results[2];
    final examRes = results[3];
    final bannersRes = results[4];
    final stats = results[5] as Map<String, dynamic>;
    final lbRes = results[6];
    final incomplete = results[7] as IncompleteTestModel?;

    if (!mounted) return;
    setState(() {
      _userStats = stats;
      _incompleteTest = incomplete;
      if (testsRes is Success<List<TestModel>>) {
        _allTests = testsRes.data;
        // Exclude active / upcoming live tests and tournaments from normal popular tests list
        _popularTests = testsRes.data
            .where(
              (t) =>
                  !t.isTournament &&
                  t.testMode != 'live' &&
                  t.testMode != 'tournament' &&
                  !t.isLive &&
                  !t.isUpcoming,
            )
            .toList();
      }
      if (examRes is Success<List<ExamCategoryModel>> && examRes.data.isNotEmpty) {
        _examCategories = examRes.data;
      }
      if (liveRes is Success<List<TestModel>>) {
        _liveTests = liveRes.data;
      }
      if (catRes is Success<List<CategoryModel>> && catRes.data.isNotEmpty) {
        _liveCategories = catRes.data;
      }
      if (bannersRes is Success<List<BannerModel>>) {
        _activeBanners = bannersRes.data;
      }
      if (lbRes is Success<List<Map<String, dynamic>>>) {
        _leaderboardUsers = lbRes.data;
      }
    });

    _categoriesSub ??= TestsRepository().streamCategories().listen(
      (updated) {
        if (mounted && updated.isNotEmpty) {
          setState(() {
            _liveCategories = updated;
          });
        }
      },
      onError: (_) {
        // Silently ignore channel close/reconnect events
      },
    );

    _bannersSub ??= BannersRepository().streamActiveBanners(displayMode: 'home_carousel').listen(
      (updated) {
        if (mounted) {
          setState(() {
            _activeBanners = updated;
          });
        }
      },
      onError: (_) {},
    );

    // Pop-up Modal on Launch
    try {
      final popupRes = await BannersRepository().getActiveBanners(displayMode: 'popup_modal');
      if (popupRes is Success<List<BannerModel>> && popupRes.data.isNotEmpty && mounted) {
        _showLaunchPopup(popupRes.data.first);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _categoriesSub?.cancel();
    _bannersSub?.cancel();
    _flagsSub?.cancel();
    super.dispose();
  }

  void _resumeTest(IncompleteTestModel incomplete) {
    if (widget.onResumeTest != null) {
      widget.onResumeTest!(
        incomplete.test,
        customQuestions: incomplete.questions,
        initialAnswers: incomplete.userAnswers,
        initialSecondsRemaining: incomplete.secondsRemaining,
        initialIndex: incomplete.currentIndex,
      );
    } else if (widget.onStartTestModel != null) {
      widget.onStartTestModel!(incomplete.test);
    } else {
      widget.onStartTest();
    }
  }

  void _triggerStartTest([TestModel? test]) {
    final target = test ?? (_popularTests.isNotEmpty ? _popularTests.first : null);
    if (widget.onStartTestModel != null && target != null) {
      widget.onStartTestModel!(target);
    } else {
      widget.onStartTest();
    }
  }

  void _openExam(ExamCategoryModel exam) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExamTestsScreen(
          exam: exam,
          allTests: _allTests,
          allCategories: _liveCategories,
          onStartTest: (t) => _triggerStartTest(t),
          userCoins: widget.profile.coins,
        ),
      ),
    );
  }

  void _openAllExams() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AllExamsScreen(
          examCategories: _examCategories,
          allTests: _allTests,
          allCategories: _liveCategories,
          onStartTest: (t) => _triggerStartTest(t),
          userCoins: widget.profile.coins,
        ),
      ),
    );
  }

  static bool _hasShownLaunchPopup = false;

  void _showLaunchPopup(BannerModel banner) {
    if (_hasShownLaunchPopup) return;
    _hasShownLaunchPopup = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    if (banner.imageUrl.isNotEmpty)
                      Image.network(
                        banner.imageUrl,
                        fit: BoxFit.cover,
                        height: 200,
                        width: double.infinity,
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        style: IconButton.styleFrom(backgroundColor: Colors.black45),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),
                  ],
                ),
                if (banner.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      banner.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5636F5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleBannerTap(BannerItemData(
                        id: banner.id,
                        imageUrl: banner.imageUrl,
                        title: banner.title,
                        link: banner.link,
                        type: banner.type,
                      ));
                    },
                    child: const Text('Explore Now', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _handleBannerTap(BannerItemData banner) {
    BannersRepository().recordClick(banner.id);
    final link = banner.link.trim().toLowerCase();
    if (link == '/tests' || link == 'tests') {
      widget.onStartTest();
    } else if (link == '/spin' || link == 'spin' || link.contains('wheel')) {
      widget.onSpinWheel();
    } else if (link == '/wallet' || link == 'wallet') {
      widget.onOpenWallet();
    } else if (link == '/battle' || link == 'battle') {
      widget.onOpenBattle?.call();
    } else if (link == '/leaderboard' || link == 'leaderboard') {
      widget.onLeaderboardTap?.call();
    } else {
      widget.onStartTest();
    }
  }

  Widget _buildTopBanner({required BorderRadius borderRadius}) {
    if (_activeBanners.isEmpty) {
      return HeroPromoBanner(
        onStartLearning: widget.onStartTest,
        borderRadius: borderRadius,
      );
    }

    return BannerCarousel(
      banners: _activeBanners.map((b) => BannerItemData(
        id: b.id,
        imageUrl: b.imageUrl,
        title: b.title,
        link: b.link,
        type: b.type,
        spotlightData: b.spotlightData,
      )).toList(),
      borderRadius: borderRadius,
      onBannerTap: _handleBannerTap,
      fallbackWidget: HeroPromoBanner(
        onStartLearning: widget.onStartTest,
        borderRadius: borderRadius,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 990;

        if (isDesktop) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: AppSpacing.pagePadding(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Primary Learning Feed (Left 70%)
                Expanded(
                  flex: 70,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTopBanner(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      _buildLiveNowDashboardSection(),
                      if (_isFeatureEnabled('live_poll')) ...[
                        const SizedBox(height: 20),
                        LivePollCard(profile: widget.profile),
                      ],
                      _buildUserStatsSection(),
                      const SizedBox(height: 24),
                      _buildContinueLearningOnlySection(),
                      const SizedBox(height: 24),
                      _buildExploreByExamSection(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Dedicated Desktop Sidebar (Right 30%)
                Expanded(
                  flex: 30,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TodayGoalCard(
                        completed: ((_userStats['completedToday'] as num?)?.toInt() ?? 0).clamp(0, 5),
                        target: 5,
                        subtitle: 'Complete 5 tests today to earn 50 coins!',
                        accentColor: const Color(0xFF7C3AED),
                        onTap: widget.onStartTest,
                      ),
                      const SizedBox(height: 16),
                      DailyStreakCard(
                        streakDays: (_userStats['streakDays'] as num?)?.toInt() ?? 0,
                        completedDays: ((_userStats['testsAttempted'] as num?)?.toInt() ?? 0).clamp(0, 7),
                        onTap: widget.onDailyStreakTap ?? () => _showStreakInfo(context),
                      ),
                      const SizedBox(height: 20),
                      _buildDesktopLeaderboardCard(),
                      const SizedBox(height: 20),
                      _buildPromotionalBannersSection(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Standard Mobile & Tablet Layout (Direct reference match to Admin App Dashboard)
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: AppSpacing.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBanner(
                borderRadius: BorderRadius.circular(28),
              ),
              _buildLiveNowDashboardSection(),
              if (_isFeatureEnabled('live_poll')) ...[
                const SizedBox(height: 18),
                LivePollCard(profile: widget.profile),
              ],
              _buildUserStatsSection(),
              const SizedBox(height: 20),
              _buildContinueLearningAndGoalSection(),
              const SizedBox(height: 22),
              _buildExploreByExamSection(),
              const SizedBox(height: 22),
              _buildPromotionalBannersSection(),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // --- 1b. Live Now Section (Above Opinion Poll) ---
  Widget _buildLiveNowDashboardSection() {
    if (!_isFeatureEnabled('live_quiz')) return const SizedBox.shrink();
    final liveNow = _liveTests.where((t) => t.isLive).toList();
    if (liveNow.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        GlossySectionHeader(
          icon: Icons.sensors_rounded,
          gradient: AppGlossyGradients.crimson,
          accentColor: const Color(0xFFE11D48),
          title: 'Live Now',
          actionLabel: 'View All',
          onAction: widget.onJoinContest,
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < liveNow.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          LiveTestCard(
            title: liveNow[i].title,
            subject: liveNow[i].syllabus ?? (liveNow[i].categoryId ?? 'All Subjects'),
            questionsCount: liveNow[i].totalQuestions > 0 ? liveNow[i].totalQuestions : 50,
            durationMinutes: liveNow[i].durationMinutes > 0 ? liveNow[i].durationMinutes : 60,
            participants: '${liveNow[i].totalParticipants}',
            entryFeeCoins: liveNow[i].entryFeeCoins,
            coinsReward: liveNow[i].prizePoolCoins > 0
                ? liveNow[i].prizePoolCoins
                : (liveNow[i].entryFeeCoins > 0 ? liveNow[i].entryFeeCoins * 10 : 100),
            thumbnailBgColor: const Color(0xFFE11D48),
            thumbnailIcon: liveNow[i].isTournament
                ? Icons.emoji_events_rounded
                : Icons.podcasts_rounded,
            endsAt: liveNow[i].scheduledEndTime ??
                liveNow[i].scheduledStartTime?.add(
                  Duration(
                    minutes: liveNow[i].durationMinutes > 0
                        ? liveNow[i].durationMinutes
                        : 60,
                  ),
                ),
            onJoin: widget.onJoinContest,
          ),
        ],
      ],
    );
  }

  // --- 2. User Statistics Cards ---
  Widget _buildUserStatsSection() {
    return AppMetricsRow(
      breakpoint: 640,
      spacing: 8,
      cards: [
        TestMetricCard(
          icon: Icons.monetization_on_rounded,
          label: 'My Coins',
          value: _formatNumber(widget.profile.coins),
          accentColor: const Color(0xFFEF4444),
          backgroundColor: const Color(0xFFFEF2F2),
          onTap: widget.onOpenWallet,
        ),
        TestMetricCard(
          icon: Icons.local_fire_department_rounded,
          label: 'Daily Streak',
          value: (_userStats['streakDays'] ?? 0) > 0 ? '${_userStats['streakDays']} Days' : '0 Days',
          accentColor: const Color(0xFFF97316),
          backgroundColor: const Color(0xFFFFF7ED),
          onTap: widget.onDailyStreakTap ?? () => _showStreakInfo(context),
        ),
        TestMetricCard(
          icon: Icons.track_changes_rounded,
          label: 'Tests Attempted',
          value: '${_userStats['testsAttempted'] ?? 0}',
          accentColor: const Color(0xFF2587F8),
          backgroundColor: const Color(0xFFEFF6FF),
          onTap: widget.onExploreTests,
        ),
        TestMetricCard(
          icon: Icons.military_tech_rounded,
          label: 'My Rank',
          value: '${_userStats['rank'] ?? '-'}',
          accentColor: const Color(0xFF7C3AED),
          backgroundColor: const Color(0xFFFAF5FF),
          onTap: widget.onLeaderboardTap ?? () => _showRankInfo(context),
        ),
      ],
    );
  }

  // --- 4. Continue Learning & Today's Goal ---
  Widget _buildContinueLearningAndGoalSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;

        final hasIncomplete = _incompleteTest != null;
        final activeTitle = hasIncomplete
            ? _incompleteTest!.test.title
            : 'Start a Practice Test';
        final activeSubtitle = hasIncomplete
            ? '${_incompleteTest!.test.categoryId ?? "General"} • ${_incompleteTest!.totalQuestions} Questions (${_incompleteTest!.answeredCount}/${_incompleteTest!.totalQuestions} answered)'
            : 'Pick any mock, chapter or sectional test to begin';
        final activeTag = hasIncomplete
            ? (_incompleteTest!.test.examCategoryId ??
                _incompleteTest!.test.categoryId ??
                'In Progress')
            : 'Practice';
        final double progressVal =
            hasIncomplete ? _incompleteTest!.progress : 0.0;
        final iconData = hasIncomplete
            ? _resolveCategoryIcon(_incompleteTest!.test.categoryId ?? '')
            : Icons.assignment_rounded;

        final continueCard = ContinueLearningCard(
          title: activeTitle,
          subtitle: activeSubtitle,
          progress: progressVal,
          tag: activeTag,
          icon: iconData,
          onContinue: () {
            if (hasIncomplete) {
              _resumeTest(_incompleteTest!);
            } else {
              widget.onExploreTests();
            }
          },
          onViewAll: widget.onExploreTests,
        );

        final goalCard = TodayGoalCard(
          completed: ((_userStats['completedToday'] as num?)?.toInt() ?? 0).clamp(0, 5),
          target: 5,
          accentColor: const Color(0xFF7C3AED),
          onTap: () => _triggerStartTest(),
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 3, child: continueCard),
              const SizedBox(width: 14),
              Expanded(flex: 2, child: goalCard),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            continueCard,
            const SizedBox(height: 12),
            goalCard,
          ],
        );
      },
    );
  }

  IconData _resolveCategoryIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'science':
        return Icons.science_rounded;
      case 'calculate':
        return Icons.calculate_rounded;
      case 'psychology':
        return Icons.psychology_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'newspaper':
        return Icons.newspaper_rounded;
      case 'biotech':
        return Icons.biotech_rounded;
      case 'eco':
        return Icons.eco_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'assignment':
        return Icons.assignment_rounded;
      case 'public':
        return Icons.public_rounded;
      case 'history':
      case 'auto_stories':
        return Icons.auto_stories_rounded;
      case 'code':
        return Icons.code_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  // --- 5. Explore by Exam ---
  Widget _buildExploreByExamSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlossySectionHeader(
          icon: Icons.school_rounded,
          gradient: AppGlossyGradients.blue,
          accentColor: const Color(0xFF0677E8),
          title: 'Explore by Exam',
          actionLabel: 'View All',
          onAction: _openAllExams,
        ),
        const SizedBox(height: 12),
        ExamCategoryCarousel(
          showOnlyAllCard: true,
          categories: _examCategories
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
          onTapAll: _openAllExams,
          onTapCategory: (catData) {
            final match = _examCategories.firstWhere((c) => c.id == catData.id);
            _openExam(match);
          },
        ),
      ],
    );
  }

  // --- 6. Promotional Banners: Daily Challenge, Fortune Wheel, Refer & Earn, Score Card ---
  Widget _buildPromotionalBannersSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;
        final showFortune = _isFeatureEnabled('fortune_wheel');
        final showRefer = _isFeatureEnabled('referral_earn');

        final cards = <Widget>[
          PromoBannerCard.dailyChallenge(
            onPlay: widget.onStartTest,
          ),
          if (showFortune)
            PromoBannerCard.fortuneWheel(
              onSpin: widget.onSpinWheel,
            ),
          if (showRefer)
            PromoBannerCard.referAndEarn(
              onRefer: widget.onOpenRefer ?? widget.onOpenWallet,
            ),
          PromoBannerCard.scoreCard(
            onDownload: widget.onOpenScoreCard ?? widget.onStartTest,
          ),
        ];

        if (isWide) {
          return Column(
            children: [
              for (int i = 0; i < cards.length; i += 2) ...[
                Row(
                  children: [
                    Expanded(child: cards[i]),
                    if (i + 1 < cards.length) ...[
                      const SizedBox(width: 14),
                      Expanded(child: cards[i + 1]),
                    ] else
                      const Spacer(),
                  ],
                ),
                if (i + 2 < cards.length) const SizedBox(height: 14),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              cards[i],
              if (i + 1 < cards.length) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  // --- Desktop Specific Sidebar Components ---
  Widget _buildContinueLearningOnlySection() {
    final hasIncomplete = _incompleteTest != null;
    final activeTitle = hasIncomplete
        ? _incompleteTest!.test.title
        : 'Start a Practice Test';
    final activeSubtitle = hasIncomplete
        ? '${_incompleteTest!.test.categoryId ?? "General"} • ${_incompleteTest!.totalQuestions} Questions (${_incompleteTest!.answeredCount}/${_incompleteTest!.totalQuestions} answered)'
        : 'Pick any mock, chapter or sectional test to begin';
    final activeTag = hasIncomplete
        ? (_incompleteTest!.test.examCategoryId ??
            _incompleteTest!.test.categoryId ??
            'In Progress')
        : 'Practice';
    final double progressVal = hasIncomplete ? _incompleteTest!.progress : 0.0;
    final iconData = hasIncomplete
        ? _resolveCategoryIcon(_incompleteTest!.test.categoryId ?? '')
        : Icons.assignment_rounded;

    return ContinueLearningCard(
      title: activeTitle,
      subtitle: activeSubtitle,
      progress: progressVal,
      tag: activeTag,
      icon: iconData,
      onContinue: () {
        if (hasIncomplete) {
          _resumeTest(_incompleteTest!);
        } else {
          widget.onExploreTests();
        }
      },
      onViewAll: widget.onExploreTests,
    );
  }

  Widget _buildDesktopLeaderboardCard() {
    final topUsers = _leaderboardUsers.take(8).toList();
    return WeeklyLeaderboardCard(
      title: 'Top Performers',
      topUsers: List.generate(topUsers.length, (i) {
        final u = topUsers[i];
        final isUser = u['id'] == widget.profile.id;
        final name = isUser
            ? widget.profile.name
            : (u['name']?.toString() ??
                (u['email'] != null
                    ? u['email'].toString().split('@').first
                    : 'Learner'));
        return {
          'rank': i + 1,
          'name': name,
          'coins': (u['coins'] as num?)?.toInt() ?? 0,
          'avatarUrl': u['profile_photo_url']?.toString(),
          'isCurrentUser': isUser,
          'isPro': isUser ? widget.profile.isPro : null,
          'subscription_status': u['subscription_status'],
          'subscription_end_date': u['subscription_end_date'],
        };
      }),
      onViewAll: widget.onLeaderboardTap ?? () => _showRankInfo(context),
    );
  }

  void _showStreakInfo(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        glossy: true,
        accentColor: const Color(0xFFF97316),
        title: 'Daily Streak: 7 Days!',
        subtitle: 'Daily learning consistency reward',
        leadingIcon: const GlossyIconPod(
          icon: Icons.local_fire_department_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF97316),
          size: 46,
          iconSize: 24,
          radius: 13,
        ),
        showCloseButton: false,
        bottomAction: AppButton(
          label: 'Got it!',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.large,
          glossy: true,
          gradient: AppGlossyGradients.amber,
          backgroundColor: const Color(0xFFF57C08),
          foregroundColor: Colors.white,
          fullWidth: true,
          height: 48,
          borderRadius: BorderRadius.circular(14),
          onPressed: () => Navigator.pop(ctx),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 14,
            accent: const Color(0xFFF97316),
            borderWidth: 1.4,
            topAlpha: 22,
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlossyIconPod(
                icon: Icons.emoji_events_rounded,
                gradient: AppGlossyGradients.amber,
                color: Color(0xFFF59E0B),
                size: 30,
                iconSize: 16,
                circle: true,
                showShadow: false,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Keep your momentum going! Attempt at least 1 mock test or quiz daily to maintain your streak and earn 50 bonus coins every 7 days.',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRankInfo(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        glossy: true,
        accentColor: const Color(0xFF7D22E8),
        title: 'All India Rank #1256',
        subtitle: 'Calculated across tests and live contests',
        leadingIcon: const GlossyIconPod(
          icon: Icons.military_tech_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7D22E8),
          size: 46,
          iconSize: 24,
          radius: 13,
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              flex: 1,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => Navigator.pop(ctx),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppGlossyColors.divider,
                        width: 1.4,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'Practice Now',
                variant: AppButtonVariant.primary,
                size: AppButtonSize.large,
                glossy: true,
                gradient: AppGlossyGradients.purple,
                backgroundColor: const Color(0xFF7D22E8),
                foregroundColor: Colors.white,
                fullWidth: true,
                height: 48,
                borderRadius: BorderRadius.circular(14),
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onStartTest();
                },
              ),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 14,
            accent: const Color(0xFF7D22E8),
            borderWidth: 1.4,
            topAlpha: 22,
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlossyIconPod(
                icon: Icons.trending_up_rounded,
                gradient: AppGlossyGradients.purple,
                color: Color(0xFF7D22E8),
                size: 30,
                iconSize: 16,
                circle: true,
                showShadow: false,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your rank is calculated dynamically across all mock tests and live tournaments. Score above 80% on 3 more tests to break into the Top 500!',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
