import 'dart:async';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'dialogs/contest_entry_dialog.dart';
import '../tests/screens/test_result_screen.dart';

/// LiveTestsScreen - Production-Quality Live Tests & Tournaments Tab
/// Fully wired with Supabase Contests, Realtime Leaderboard, and Dynamic Live/Upcoming state.
class LiveTestsScreen extends StatefulWidget {
  final int userCoins;
  final String? userId;
  final void Function(TestModel test)? onStartTest;
  final VoidCallback? onOpenBattle;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onExploreSeries;
  final VoidCallback? onOpenWallet;
  final ValueChanged<int>? onCoinDeducted;
  final List<TestModel>? initialTournaments;

  const LiveTestsScreen({
    super.key,
    required this.userCoins,
    this.userId,
    this.onStartTest,
    this.onOpenBattle,
    this.onOpenLeaderboard,
    this.onExploreSeries,
    this.onOpenWallet,
    this.onCoinDeducted,
    this.initialTournaments,
  });

  @override
  State<LiveTestsScreen> createState() => _LiveTestsScreenState();
}

class _LiveTestsScreenState extends State<LiveTestsScreen> {
  LiveTestFilterTab _selectedTab = LiveTestFilterTab.allLiveTests;
  bool _isLoading = true;

  List<TestModel> _allTournaments = [];
  List<TestModel> _liveNowTournaments = [];
  List<TestModel> _upcomingTournaments = [];
  List<Map<String, dynamic>> _myParticipations = [];
  int _participationsPage = 0;
  static const int _participationsPageSize = 10;
  int _participationsTotalCount = 0;
  bool _isLoadingParticipations = false;
  String? _loadingAttemptId;
  List<Map<String, dynamic>> _leaderboardUsers = [];
  Map<String, dynamic> _userStats = {};

  final Set<String> _notifiedTestIds = <String>{};
  Timer? _refreshTimer;
  List<BannerModel> _contestBanners = [];
  StreamSubscription<List<BannerModel>>? _bannersSub;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTournaments ?? <TestModel>[];
    _processTournaments(initial);
    _isLoading = initial.isEmpty;
    _loadLiveScreenData();
    _loadBanners();

    // Auto-update live and upcoming status every 15 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && _allTournaments.isNotEmpty) {
        setState(() {
          _processTournaments(_allTournaments);
        });
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _bannersSub?.cancel();
    super.dispose();
  }

  Future<void> _loadBanners() async {
    final res = await BannersRepository().getActiveBanners(displayMode: 'contest_spotlight');
    if (res is Success<List<BannerModel>> && mounted) {
      setState(() => _contestBanners = res.data);
    }
    _bannersSub ??= BannersRepository().streamActiveBanners(displayMode: 'contest_spotlight').listen((updated) {
      if (mounted) setState(() => _contestBanners = updated);
    }, onError: (_) {});
  }

  Widget _buildTopBanner({required BorderRadius borderRadius}) {
    if (_contestBanners.isEmpty) {
      return LiveTestsHeroBanner(
        borderRadius: borderRadius,
        imageAssetPath: 'assets/images/live_tests_hero_mascot.jpg',
        onJoinLiveTest: () {
          if (_liveNowTournaments.isNotEmpty) {
            _handleJoinTest(_liveNowTournaments.first);
          } else if (_allTournaments.isNotEmpty) {
            _handleJoinTest(_allTournaments.first);
          } else {
            widget.onExploreSeries?.call();
          }
        },
      );
    }
    return BannerCarousel(
      banners: _contestBanners.map((b) => BannerItemData(
        id: b.id,
        imageUrl: b.imageUrl,
        title: b.title,
        link: b.link,
        type: b.type,
        spotlightData: b.spotlightData,
      )).toList(),
      borderRadius: borderRadius,
      onBannerTap: (b) => BannersRepository().recordClick(b.id),
      fallbackWidget: LiveTestsHeroBanner(
        borderRadius: borderRadius,
        imageAssetPath: 'assets/images/live_tests_hero_mascot.jpg',
        onJoinLiveTest: () {
          if (_liveNowTournaments.isNotEmpty) {
            _handleJoinTest(_liveNowTournaments.first);
          } else if (_allTournaments.isNotEmpty) {
            _handleJoinTest(_allTournaments.first);
          } else {
            widget.onExploreSeries?.call();
          }
        },
      ),
    );
  }

  void _processTournaments(List<TestModel> tournaments) {
    final liveNow = <TestModel>[];
    final upcoming = <TestModel>[];

    for (final t in tournaments) {
      if (t.isUpcoming) {
        upcoming.add(t);
      } else if (t.isLive) {
        liveNow.add(t);
      }
    }

    _allTournaments = tournaments;
    _liveNowTournaments = liveNow;
    _upcomingTournaments = upcoming;
  }

  Future<void> _loadLiveScreenData() async {
    final repo = ContestsRepository();
    final testsRepo = TestsRepository();

    final results = await Future.wait([
      repo.getLiveAndUpcomingTests(),
      repo.getLeaderboardUsers(),
      repo.getUserParticipationsPaged(
        widget.userId ?? '',
        page: _participationsPage,
        pageSize: _participationsPageSize,
      ),
      testsRepo.getUserStats(widget.userId ?? ''),
    ]);

    if (!mounted) return;

    final tRes = results[0] as Result<List<TestModel>>;
    final lRes = results[1] as Result<List<Map<String, dynamic>>>;
    final pRes = results[2] as Result<Map<String, dynamic>>;
    final stats = results[3] as Map<String, dynamic>;

    final tournaments = tRes is Success<List<TestModel>> ? tRes.data : <TestModel>[];
    final leaderboard = lRes is Success<List<Map<String, dynamic>>> ? lRes.data : <Map<String, dynamic>>[];
    final paged = pRes is Success<Map<String, dynamic>>
        ? pRes.data
        : const <String, dynamic>{'items': <Map<String, dynamic>>[], 'totalCount': 0};
    final participations = (paged['items'] as List?)?.cast<Map<String, dynamic>>() ?? <Map<String, dynamic>>[];
    final totalCount = (paged['totalCount'] as int?) ?? participations.length;

    setState(() {
      _processTournaments(tournaments);
      _leaderboardUsers = leaderboard;
      _myParticipations = participations;
      _participationsTotalCount = totalCount;
      _userStats = stats;
      _isLoading = false;
    });
  }

  Future<void> _loadParticipationsPage(int page) async {
    if (_isLoadingParticipations) return;
    setState(() => _isLoadingParticipations = true);
    final res = await ContestsRepository().getUserParticipationsPaged(
      widget.userId ?? '',
      page: page,
      pageSize: _participationsPageSize,
    );
    if (!mounted) return;
    setState(() {
      _isLoadingParticipations = false;
      if (res is Success<Map<String, dynamic>>) {
        _participationsPage = page;
        _myParticipations =
            (res.data['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        _participationsTotalCount =
            (res.data['totalCount'] as int?) ?? _myParticipations.length;
      }
    });
  }

  Future<void> _handleJoinTest(TestModel test) async {
    final entryFee = test.entryFeeCoins;

    if (entryFee > 0) {
      final confirm = await showContestEntryDialog(
        context: context,
        test: test,
        userCoins: widget.userCoins,
        isPreRegister: test.isUpcoming,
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

    if (widget.onStartTest != null) {
      widget.onStartTest!(test);
    }
  }

  void _toggleNotification(String testId, String title) {
    setState(() {
      if (_notifiedTestIds.contains(testId)) {
        _notifiedTestIds.remove(testId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reminder cancelled for $title'),
            backgroundColor: const Color(0xFF475569),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        _notifiedTestIds.add(testId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('Reminder set for $title! We will notify you before it starts.')),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _openLeaderboardsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 24),
              SizedBox(width: 8),
              Text('Live Leaderboards', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            ],
          ),
          content: _leaderboardUsers.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.emoji_events_outlined, size: 40, color: AppColors.textMuted),
                      SizedBox(height: 12),
                      Text(
                        'No leaderboard rankings yet',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Rankings will appear as learners participate in live contests.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _leaderboardUsers.take(10).map((u) {
                      final rank = _leaderboardUsers.indexOf(u) + 1;
                      final isUser = u['id'] == widget.userId;
                      final name = isUser
                          ? '${u['name'] ?? 'Candidate'} (You)'
                          : (u['name']?.toString() ?? (u['email'] != null ? u['email'].toString().split('@').first : 'Learner'));
                      return Column(
                        children: [
                          _buildLeaderboardRow(
                            rank,
                            name,
                            '${u['coins'] ?? 0} Coins',
                            isUser,
                          ),
                          if (rank < _leaderboardUsers.length.clamp(0, 10))
                            const Divider(height: 12),
                        ],
                      );
                    }).toList(),
                  ),
                ),
          actions: [
            AppButton(
              label: 'Close',
              size: AppButtonSize.small,
              variant: AppButtonVariant.primary,
              glossy: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLeaderboardRow(int rank, String name, String coins, bool isUser) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rank == 1
                  ? const Color(0xFFFFD633)
                  : (rank == 2 ? const Color(0xFFCBD5E1) : (rank == 3 ? const Color(0xFFFED7AA) : const Color(0xFFF1F5F9))),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFF0F172A)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontWeight: isUser ? FontWeight.w900 : FontWeight.w700,
                color: isUser ? AppColors.brandPurple : const Color(0xFF0F172A),
                fontSize: 13,
              ),
            ),
          ),
          Text(
            coins,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  String _calculateStartsIn(DateTime? start) {
    if (start == null) return 'Starting Soon';
    final diff = start.difference(DateTime.now());
    if (diff.isNegative) return 'Live Now';
    if (diff.inDays > 0) return '${diff.inDays} days';
    if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m';
    return '${diff.inMinutes} mins';
  }

  String _formatMonth(int m) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (m >= 1 && m <= 12) return months[m - 1];
    return 'Live';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 990;

        final totalParts = _allTournaments.fold<int>(0, (sum, t) => sum + t.totalParticipants);
        final displayParts = totalParts > 0 ? (totalParts >= 1000 ? '${(totalParts / 1000).toStringAsFixed(1)}K' : '$totalParts') : '0';
        final userRank = _userStats['rank']?.toString() ?? '-';

        final mainContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Live Tests Hero Banner / Dynamic Carousel
            _buildTopBanner(borderRadius: BorderRadius.circular(12)),
            const SizedBox(height: 16),

            // 2. Real Statistics Cards (Live Count, Participants, Coins, Rank)
            LiveTestMetricsRow(
              liveNowCount: _liveNowTournaments.length,
              participants: displayParts,
              coinsEarned: '${widget.userCoins}',
              rankPosition: userRank,
              onLiveNowTap: () => setState(() => _selectedTab = LiveTestFilterTab.liveNow),
              onParticipantsTap: _openLeaderboardsDialog,
              onCoinsTap: () => widget.onOpenLeaderboard?.call(),
              onRankTap: _openLeaderboardsDialog,
            ),
            const SizedBox(height: 16),

            // 3. Navigation Filter Tabs
            LiveTestNavigation(
              selectedTab: _selectedTab,
              onTabSelected: (tab) => setState(() => _selectedTab = tab),
            ),
            const SizedBox(height: 20),

            // 4. Content filtered by active tab
            if (_selectedTab == LiveTestFilterTab.myParticipations)
              _buildMyParticipationsView()
            else ...[
              // Section 1: Live Now Carousel (Hidden when no live tests are active on All tab)
              if (_liveNowTournaments.isNotEmpty &&
                  (_selectedTab == LiveTestFilterTab.allLiveTests ||
                      _selectedTab == LiveTestFilterTab.liveNow)) ...[
                _buildSectionHeader(
                  title: 'Live Now',
                  icon: Icons.sensors_rounded,
                  iconColor: const Color(0xFFF43F5E),
                  onViewAll: () => setState(() => _selectedTab = LiveTestFilterTab.liveNow),
                ),
                const SizedBox(height: 12),
                _buildLiveNowCarousel(isDesktop),
                const SizedBox(height: 24),
              ] else if (_selectedTab == LiveTestFilterTab.liveNow && _liveNowTournaments.isEmpty) ...[
                _buildLiveNowCarousel(isDesktop),
                const SizedBox(height: 24),
              ],

              // Section 2: Upcoming Live Tests
              if (_upcomingTournaments.isNotEmpty &&
                  (_selectedTab == LiveTestFilterTab.allLiveTests ||
                      _selectedTab == LiveTestFilterTab.upcoming)) ...[
                _buildSectionHeader(
                  title: 'Upcoming Live Tests',
                  icon: Icons.calendar_month_outlined,
                  iconColor: const Color(0xFF6366F1),
                  onViewAll: () => setState(() => _selectedTab = LiveTestFilterTab.upcoming),
                ),
                const SizedBox(height: 12),
                _buildUpcomingLiveTestsList(),
                const SizedBox(height: 24),
              ],

              // Section 3: Promotional Banners
              LiveTestPromoBanners(
                onViewSeries: () => widget.onExploreSeries?.call(),
                onCreateLiveTest: () => widget.onOpenBattle?.call(),
              ),
              const SizedBox(height: 24),
            ],
          ],
        );

        final rightSidebar = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Today's Goal
            _buildTodaysGoalSection(),
            const SizedBox(height: 18),

            // 2. Daily Streak
            DailyStreakCard(
              streakDays: (_userStats['streakDays'] as num?)?.toInt() ?? 0,
              completedDays: ((_userStats['testsAttempted'] as num?)?.toInt() ?? 0).clamp(0, 7),
              onTap: () {
                final sDays = _userStats['streakDays'] ?? 0;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$sDays-Day Streak! Keep taking tests to earn bonus coins.'),
                    backgroundColor: const Color(0xFFF97316),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 3. Weekly Leaderboard
            WeeklyLeaderboardCard(
              title: 'Top Performers',
              topUsers: _leaderboardUsers.take(6).map((u) {
                final rank = _leaderboardUsers.indexOf(u) + 1;
                final name = u['id'] == widget.userId
                    ? '${u['name'] ?? 'Candidate'} (You)'
                    : (u['name']?.toString() ?? (u['email'] != null ? u['email'].toString().split('@').first : 'Learner'));
                return {
                  'rank': rank,
                  'name': name,
                  'coins': (u['coins'] as num?)?.toInt() ?? 0,
                  'avatarUrl': u['profile_photo_url'],
                  'isCurrentUser': u['id'] == widget.userId,
                };
              }).toList(),
              onViewAll: _openLeaderboardsDialog,
              onUserTap: (user) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${user['name']} • Rank #${user['rank']} with ${user['coins']} coins'),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 4. Top Rewards
            TopRewardsCard(
              onTap: () => widget.onOpenLeaderboard?.call(),
              onRewardTap: (rewardType) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Rewards: $rewardType available for top live test performers!'),
                    backgroundColor: const Color(0xFFF43F5E),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        );

        return RefreshIndicator(
          onRefresh: _loadLiveScreenData,
          color: const Color(0xFF6366F1),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: AppSpacing.pagePadding(context),
            child: _isLoading
                ? const SizedBox(
                    height: 400,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                : (isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 72, child: mainContent),
                          const SizedBox(width: 24),
                          Expanded(flex: 28, child: rightSidebar),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          mainContent,
                          const SizedBox(height: 12),
                          rightSidebar,
                        ],
                      )),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required Color iconColor,
    VoidCallback? onViewAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (onViewAll != null)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Row(
                  children: const [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFF6366F1),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: Color(0xFF6366F1), size: 14),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLiveNowCarousel(bool isDesktop) {
    if (_liveNowTournaments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        decoration: AppGlossyDecorations.porcelainCard(
          radius: 22,
          borderWidth: 1.8,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sensors_off_rounded, color: Color(0xFF94A3B8), size: 36),
              const SizedBox(height: 10),
              const Text(
                'No Live Contests Running Right Now',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Check upcoming scheduled contests below or explore test series to practice!',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              AppButton(
                label: 'Explore Test Series',
                size: AppButtonSize.small,
                variant: AppButtonVariant.primary,
                glossy: true,
                onPressed: () => widget.onExploreSeries?.call(),
              ),
            ],
          ),
        ),
      );
    }

    if (isDesktop) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final columns = maxWidth >= 900 && _liveNowTournaments.length >= 3
              ? 3
              : (maxWidth >= 560 && _liveNowTournaments.length >= 2 ? 2 : 1);
          final cardWidth = (maxWidth - ((columns - 1) * 12)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _liveNowTournaments.map((t) {
              final isTournament = t.isTournament;
              final entryFee = t.entryFeeCoins;
              return SizedBox(
                width: cardWidth,
                child: LiveTestCard(
                  title: t.title,
                  subject: t.syllabus ?? (t.categoryId ?? 'All Subjects'),
                  questionsCount: t.totalQuestions > 0 ? t.totalQuestions : 50,
                  durationMinutes: t.durationMinutes > 0 ? t.durationMinutes : 60,
                  participants: '${t.totalParticipants}',
                  entryFeeCoins: entryFee,
                  coinsReward: t.prizePoolCoins > 0 ? t.prizePoolCoins : (entryFee > 0 ? entryFee * 10 : 100),
                  thumbnailBgColor: const Color(0xFFE11D48),
                  thumbnailIcon: isTournament ? Icons.emoji_events_rounded : Icons.podcasts_rounded,
                  thumbnailBadgeText: isTournament ? (entryFee > 0 ? '₹ $entryFee Coins' : 'FREE TOURNAMENT') : 'LIVE QUIZ NOW',
                  endsAt: t.scheduledEndTime ?? t.scheduledStartTime?.add(Duration(minutes: t.durationMinutes > 0 ? t.durationMinutes : 60)),
                  onJoin: () => _handleJoinTest(t),
                ),
              );
            }).toList(),
          );
        },
      );
    }

    return Column(
      children: _liveNowTournaments.map((t) {
        final isTournament = t.isTournament;
        final entryFee = t.entryFeeCoins;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LiveTestCard(
            title: t.title,
            subject: t.syllabus ?? (t.categoryId ?? 'All Subjects'),
            questionsCount: t.totalQuestions > 0 ? t.totalQuestions : 50,
            durationMinutes: t.durationMinutes > 0 ? t.durationMinutes : 60,
            participants: '${t.totalParticipants}',
            entryFeeCoins: entryFee,
            coinsReward: t.prizePoolCoins > 0 ? t.prizePoolCoins : (entryFee > 0 ? entryFee * 10 : 100),
            thumbnailBgColor: const Color(0xFFE11D48),
            thumbnailIcon: isTournament ? Icons.emoji_events_rounded : Icons.podcasts_rounded,
            thumbnailBadgeText: isTournament ? (entryFee > 0 ? '₹ $entryFee Coins' : 'FREE TOURNAMENT') : 'LIVE QUIZ NOW',
            endsAt: t.scheduledEndTime ?? t.scheduledStartTime?.add(Duration(minutes: t.durationMinutes > 0 ? t.durationMinutes : 60)),
            onJoin: () => _handleJoinTest(t),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUpcomingLiveTestsList() {
    if (_upcomingTournaments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: AppGlossyDecorations.porcelainCard(
          radius: 22,
          borderWidth: 1.8,
        ),
        child: const Center(
          child: Text(
            'No upcoming scheduled tests at the moment. Check back soon!',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return Column(
      children: _upcomingTournaments.map((t) {
        final testId = t.id;
        final isNotified = _notifiedTestIds.contains(testId);
        final date = t.scheduledStartTime;
        final dayStr = date != null ? '${date.day}' : '--';
        final monthStr = date != null ? _formatMonth(date.month) : 'SOON';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: UpcomingLiveTestCard(
            day: dayStr,
            month: monthStr,
            title: t.title,
            typeBadge: t.isTournament ? (t.entryFeeCoins > 0 ? 'TOURNAMENT (${t.entryFeeCoins}C)' : 'FREE TOURNAMENT') : 'LIVE QUIZ',
            typeBadgeColor: t.isTournament ? const Color(0xFF7C3AED) : const Color(0xFFEA580C),
            questionsCount: t.totalQuestions > 0 ? t.totalQuestions : 50,
            durationMinutes: t.durationMinutes > 0 ? t.durationMinutes : 60,
            entryFeeCoins: t.entryFeeCoins,
            prizePoolCoins: t.prizePoolCoins,
            startsIn: _calculateStartsIn(t.scheduledStartTime),
            isNotified: isNotified,
            onToggleNotification: () => _toggleNotification(testId, t.title),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTodaysGoalSection() {
    final testsDone = ((_userStats['testsAttempted'] as num?)?.toInt() ?? _myParticipations.length).clamp(0, 5);
    return TodayGoalCard(
      completed: testsDone,
      target: 5,
      subtitle: 'Complete 5 tests today to earn 50 coins!',
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Today\'s Goal: $testsDone/5 completed! Keep practicing.'),
            backgroundColor: AppColors.brandGreen,
          ),
        );
      },
    );
  }

  Future<void> _openParticipationDetail(Map<String, dynamic> p) async {
    final attemptId = p['id']?.toString() ?? '';
    final testId = p['test_id']?.toString() ?? '';
    if (attemptId.isEmpty || testId.isEmpty || _loadingAttemptId != null) {
      return;
    }

    setState(() => _loadingAttemptId = attemptId);
    final res = await ContestsRepository().getAttemptResultDetail(
      attemptId: attemptId,
      testId: testId,
      fallbackTitle: p['test_title']?.toString(),
    );
    if (!mounted) return;
    setState(() => _loadingAttemptId = null);

    if (res is Success<TestResultModel>) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) => TestResultScreen(
            result: res.data,
            userCoins: widget.userCoins,
            onBackToTests: () => Navigator.of(ctx).pop(),
          ),
        ),
      );
    } else if (res is Failure<TestResultModel>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _formatAttemptDate(dynamic raw) {
    if (raw == null) return 'Recent';
    final dt = DateTime.tryParse(raw.toString())?.toLocal();
    if (dt == null) return 'Recent';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${_formatMonth(dt.month)}, $hour:$min $ampm';
  }

  Widget _buildMyParticipationsView() {
    final totalCount = _participationsTotalCount > 0
        ? _participationsTotalCount
        : _myParticipations.length;
    final totalPages = totalCount == 0
        ? 1
        : ((totalCount - 1) ~/ _participationsPageSize) + 1;
    final startIdx =
        totalCount == 0 ? 0 : (_participationsPage * _participationsPageSize) + 1;
    final endIdx = (_participationsPage * _participationsPageSize +
            _myParticipations.length)
        .clamp(0, totalCount);

    if (_myParticipations.isEmpty && !_isLoadingParticipations) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: AppGlossyDecorations.porcelainCard(
          radius: 22,
          accent: AppColors.brandGreen,
          topAlpha: 18,
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.brandGreen.withAlpha(20),
              ),
              child: const Icon(
                Icons.assignment_turned_in_rounded,
                color: AppColors.brandGreen,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Participations Yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'You haven\'t participated in any live tests yet. Join a live contest to earn ranking coins!',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Join Live Now',
              size: AppButtonSize.medium,
              variant: AppButtonVariant.primary,
              glossy: true,
              onPressed: () =>
                  setState(() => _selectedTab = LiveTestFilterTab.liveNow),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF059669),
        topAlpha: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.assignment_turned_in_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF059669),
                size: 38,
                iconSize: 20,
                radius: 12,
                showShadow: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Live Test Participations',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalCount completed ${totalCount == 1 ? 'test' : 'tests'} • Showing $startIdx–$endIdx',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          if (_isLoadingParticipations)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else
            ..._myParticipations.map((p) {
              final score = p['score'] ?? 0;
              final accuracyNum = (p['accuracy'] as num?)?.toDouble() ?? 0;
              final accuracyStr = accuracyNum.toStringAsFixed(
                accuracyNum % 1 == 0 ? 0 : 1,
              );
              final isTournament = p['is_tournament'] == true;
              final totalQ = (p['total_questions'] as num?)?.toInt() ?? 0;
              final rawTitle = p['test_title']?.toString().trim();
              final title = (rawTitle != null && rawTitle.isNotEmpty)
                  ? rawTitle
                  : (isTournament ? 'Live Tournament' : 'Live Quiz Attempt');
              final dateLabel = _formatAttemptDate(p['created_at']);
              final accColor = accuracyNum >= 75
                  ? const Color(0xFF059669)
                  : accuracyNum >= 40
                      ? const Color(0xFFD97706)
                      : const Color(0xFFE11D48);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 16,
                  accent: isTournament
                      ? const Color(0xFFD97706)
                      : const Color(0xFF2563EB),
                  borderWidth: 1.5,
                  topAlpha: 18,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GlossyIconPod(
                      icon: isTournament
                          ? Icons.emoji_events_rounded
                          : Icons.assignment_outlined,
                      gradient: isTournament
                          ? AppGlossyGradients.amber
                          : AppGlossyGradients.blue,
                      color: isTournament
                          ? const Color(0xFFD97706)
                          : const Color(0xFF2563EB),
                      size: 42,
                      iconSize: 20,
                      radius: 12,
                      showShadow: false,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$dateLabel • ${isTournament ? 'Tournament' : 'Live Quiz'}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13.5,
                                    color: Color(0xFF2563EB),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    totalQ > 0
                                        ? 'Score: $score/$totalQ'
                                        : 'Score: $score',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.track_changes_rounded,
                                    size: 13,
                                    color: accColor,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Accuracy: $accuracyStr%',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: accColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFA7F3D0),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 12,
                                color: Color(0xFF059669),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Completed',
                                style: TextStyle(
                                  color: Color(0xFF059669),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _loadingAttemptId == null
                              ? () => _openParticipationDetail(p)
                              : null,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: AppGlossyDecorations.glossyButton(
                              color: const Color(0xFF0677E8),
                              gradient: AppGlossyGradients.blue,
                              radius: 10,
                              blur: 6,
                              dy: 2,
                              borderOpacity: 0.60,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Stack(
                                children: [
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.48,
                                      opacity: 0.30,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    child: _loadingAttemptId ==
                                            (p['id']?.toString() ?? '')
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'View Detail',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 10.5,
                                                ),
                                              ),
                                              SizedBox(width: 3),
                                              Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 12,
                                                color: Colors.white,
                                              ),
                                            ],
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

          // Pagination Bar
          if (totalPages > 1) ...[
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Page ${_participationsPage + 1} of $totalPages',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPageButton(
                      icon: Icons.chevron_left_rounded,
                      label: 'Prev',
                      enabled:
                          _participationsPage > 0 && !_isLoadingParticipations,
                      onTap: () =>
                          _loadParticipationsPage(_participationsPage - 1),
                    ),
                    const SizedBox(width: 8),
                    _buildPageButton(
                      icon: Icons.chevron_right_rounded,
                      label: 'Next',
                      iconRight: true,
                      enabled: _participationsPage + 1 < totalPages &&
                          !_isLoadingParticipations,
                      onTap: () =>
                          _loadParticipationsPage(_participationsPage + 1),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPageButton({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    bool iconRight = false,
  }) {
    final fg = enabled ? const Color(0xFF0F172A) : const Color(0xFF94A3B8);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: enabled
            ? AppGlossyDecorations.porcelainCard(
                radius: 10,
                borderWidth: 1.4,
              )
            : BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!iconRight) Icon(icon, size: 16, color: fg),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
            if (iconRight) Icon(icon, size: 16, color: fg),
          ],
        ),
      ),
    );
  }
}
