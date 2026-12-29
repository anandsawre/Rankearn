import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Rankearn Rewards Tab Screen
/// Production-ready, pixel-perfect responsive implementation matching reference design.
class RewardsHubScreen extends StatefulWidget {
  final int userCoins;
  final UserProfile profile;
  final void Function(int deltaCoins)? onCoinUpdate;
  final VoidCallback? onOpenWallet;
  final VoidCallback? onOpenTests;
  final VoidCallback? onOpenBattle;
  final VoidCallback? onOpenSpinWheel;

  const RewardsHubScreen({
    super.key,
    required this.userCoins,
    required this.profile,
    this.onCoinUpdate,
    this.onOpenWallet,
    this.onOpenTests,
    this.onOpenBattle,
    this.onOpenSpinWheel,
  });

  @override
  State<RewardsHubScreen> createState() => _RewardsHubScreenState();
}

class _RewardsHubScreenState extends State<RewardsHubScreen> {
  final RewardRepository _repository = RewardRepository();

  RewardCategoryTab _selectedTab = RewardCategoryTab.all;
  RewardSummaryStatsModel _stats = const RewardSummaryStatsModel();
  List<RewardTaskModel> _dailyTasks = [];
  List<WeeklyRewardTaskModel> _weeklyTasks = [];

  @override
  void initState() {
    super.initState();
    _stats = RewardSummaryStatsModel(
      myCoins: widget.userCoins,
      dailyStreakDays: 0,
      myRank: 0,
      totalEarned: widget.profile.totalEarned,
    );
    _loadRewardsData();
  }

  Future<void> _loadRewardsData() async {
    final results = await Future.wait<dynamic>([
      _repository.getRewardStats(
        userCoins: widget.userCoins,
        totalEarned: widget.profile.totalEarned,
      ),
      _repository.getDailyTasks(),
      _repository.getWeeklyTasks(),
    ]);

    final statsRes = results[0];
    final dailyRes = results[1];
    final weeklyRes = results[2];

    if (!mounted) return;
    setState(() {
      if (statsRes is Success<RewardSummaryStatsModel>) _stats = statsRes.data;
      if (dailyRes is Success<List<RewardTaskModel>>) _dailyTasks = dailyRes.data;
      if (weeklyRes is Success<List<WeeklyRewardTaskModel>>) _weeklyTasks = weeklyRes.data;
    });
  }

  // --- How To Earn Informational Modal (Glossy Porcelain) ---
  void _openHowToEarnModal() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'How to Earn Coins?',
        subtitle: 'Complete tasks and challenges to grow your coin wallet',
        leadingIcon: const GlossyIconPod(
          icon: Icons.help_outline_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF10B981),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFF10B981),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHowToEarnItem(
              icon: Icons.assignment_turned_in_rounded,
              iconColor: const Color(0xFF10B981),
              title: 'Attempt Daily Tests',
              subtitle:
                  'Score 70% or more on tests to earn up to +150 bonus coins each day.',
            ),
            _buildHowToEarnItem(
              icon: Icons.sports_esports_rounded,
              iconColor: const Color(0xFF8B5CF6),
              title: 'Win 1v1 Quiz Battles',
              subtitle:
                  'Challenge live students across India and multiply your coin pool with instant victories.',
            ),
            _buildHowToEarnItem(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFF97316),
              title: 'Keep Daily Streaks',
              subtitle:
                  'Practice consistently every day for 7 consecutive days to unlock mega weekly milestone chests.',
            ),
            _buildHowToEarnItem(
              icon: Icons.share_rounded,
              iconColor: const Color(0xFF2587F8),
              title: 'Refer Your Friends',
              subtitle:
                  'Get 100 free coins instantly as soon as your invited friend signs up with your referral code.',
            ),
            const SizedBox(height: 8),
            _buildGlossyEmeraldButton(
              label: 'Got It!',
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowToEarnItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: iconColor,
        borderWidth: 1.5,
        topAlpha: 22,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(iconColor),
            color: iconColor,
            size: 40,
            iconSize: 20,
            radius: 12,
            showShadow: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Invite Friends Modal Flow (Glossy Porcelain) ---
  void _openInviteModal() {
    final referralCode = widget.profile.referralCode ?? 'RANK123';
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Invite Friends & Earn 100 Coins',
        subtitle: 'Both you and your friend receive 100 bonus coins on signup',
        leadingIcon: const GlossyIconPod(
          icon: Icons.share_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF10B981),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFF10B981),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 4),
            const GlossyIconPod(
              icon: Icons.share_rounded,
              gradient: AppGlossyGradients.emerald,
              color: Color(0xFF10B981),
              size: 62,
              iconSize: 30,
              circle: true,
              showShadow: true,
            ),
            const SizedBox(height: 14),
            const Text(
              'Share your unique referral code with classmates and climb the rewards board faster!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppGlossyColors.navyBody,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 16,
                accent: const Color(0xFF10B981),
                borderWidth: 1.6,
                topAlpha: 22,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Referral Code',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        referralCode,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                  _buildGlossyEmeraldButton(
                    label: 'Copy',
                    icon: Icons.copy_rounded,
                    compact: true,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: referralCode));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Referral code copied to clipboard!'),
                          backgroundColor: Color(0xFF00B96B),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  // --- Top Rewards Details Modal (Glossy Porcelain) ---
  void _openRewardsModal() {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Rankearn Rewards Catalog',
        subtitle: 'Unlock coins, badges, certificates, and exclusive prizes',
        leadingIcon: const GlossyIconPod(
          icon: Icons.card_giftcard_rounded,
          gradient: AppGlossyGradients.crimson,
          color: Color(0xFFF43F5E),
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        glossy: true,
        accentColor: const Color(0xFFF43F5E),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHowToEarnItem(
              icon: Icons.monetization_on_rounded,
              iconColor: const Color(0xFFF59E0B),
              title: 'Instant Coins',
              subtitle:
                  'Earn coins directly into your wallet for all completed tasks and victories.',
            ),
            _buildHowToEarnItem(
              icon: Icons.emoji_events_rounded,
              iconColor: const Color(0xFFEAB308),
              title: 'Rank Badges & Titles',
              subtitle:
                  'Unlock prestigious profile badges as you level up your academic ranking.',
            ),
            _buildHowToEarnItem(
              icon: Icons.workspace_premium_rounded,
              iconColor: const Color(0xFF2587F8),
              title: 'Verified Certificates',
              subtitle:
                  'Earn official completion and merit certificates for top performance.',
            ),
            _buildHowToEarnItem(
              icon: Icons.card_giftcard_rounded,
              iconColor: const Color(0xFF8B5CF6),
              title: 'Special Gifts & Tournament Passes',
              subtitle:
                  'Top performers receive special gifts and free entries into prize contests.',
            ),
            const SizedBox(height: 6),
            _buildGlossyEmeraldButton(
              label: 'Close',
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlossyEmeraldButton({
    required String label,
    IconData? icon,
    bool compact = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.emerald,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.78),
              width: 1.3,
            ),
            boxShadow: AppGlossyShadows.glow(
              const Color(0xFF19960B),
              blur: 10,
              dy: 3,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.36,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 16 : 20,
                    vertical: compact ? 10 : 13,
                  ),
                  child: Row(
                    mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: compact ? 13 : 14.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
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
    );
  }

  Widget _buildResetTimerPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
        ),
        borderRadius: AppRadii.borderPill,
        border: Border.all(color: const Color(0xFFD8E2F2), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time_rounded,
            color: AppGlossyColors.navyBody,
            size: 13.5,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppGlossyColors.navyBody,
            ),
          ),
        ],
      ),
    );
  }

  void _handleTaskAction(RewardTaskModel task) {
    if (task.actionType == RewardTaskActionType.goNow) {
      if (task.id == 'daily_1' || task.id == 'daily_2') {
        widget.onOpenTests?.call();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Starting: ${task.title}...'),
            backgroundColor: const Color(0xFF00B96B),
          ),
        );
      }
    } else if (task.actionType == RewardTaskActionType.claim) {
      widget.onCoinUpdate?.call(task.coinsReward);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Claimed +${task.coinsReward} Coins successfully!'),
          backgroundColor: const Color(0xFF00B96B),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 990;
        final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 990;

        // Main Column Content (~70% on desktop)
        final mainContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Banner
            RewardsHeroBanner(
              onHowToEarn: _openHowToEarnModal,
            ),
            const SizedBox(height: 18),

            // 2. Summary Statistics (4 Cards)
            RewardMetricsRow(
              myCoins: '${_stats.myCoins}',
              dailyStreak: '${_stats.dailyStreakDays} Days',
              myRank: '#${_stats.myRank}',
              totalEarned: '${_stats.totalEarned}',
              onMyCoinsTap: widget.onOpenWallet,
              onDailyStreakTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('7-Day Streak active! Keep learning to earn bonus rewards.'),
                    backgroundColor: Color(0xFFF97316),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 3. Category Filter Tabs
            RewardCategoryTabs(
              selectedTab: _selectedTab,
              onTabSelected: (tab) => setState(() => _selectedTab = tab),
            ),
            const SizedBox(height: 20),

            // 4. Daily Tasks Section
            if (_selectedTab == RewardCategoryTab.all || _selectedTab == RewardCategoryTab.daily) ...[
              _buildDailyTasksSection(),
              const SizedBox(height: 24),
            ],

            // 5. Weekly Tasks Section
            if (_selectedTab == RewardCategoryTab.all || _selectedTab == RewardCategoryTab.weekly) ...[
              _buildWeeklyTasksSection(isDesktop, isTablet),
              const SizedBox(height: 24),
            ],

            // 6. Refer & Earn Banner
            ReferEarnCard(
              referralCode: widget.profile.referralCode ?? 'RANK123',
              onInviteNow: _openInviteModal,
            ),
            const SizedBox(height: 24),
          ],
        );

        // Right Sidebar (~30% on desktop)
        final rightSidebar = _buildRightSidebar();

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: AppSpacing.pagePadding(context),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Column (70%)
                    Expanded(
                      flex: 70,
                      child: mainContent,
                    ),
                    const SizedBox(width: 24),
                    // Right Sidebar (30%)
                    Expanded(
                      flex: 30,
                      child: rightSidebar,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    mainContent,
                    const SizedBox(height: 20),
                    rightSidebar,
                  ],
                ),
        );
      },
    );
  }

  // --- Daily Tasks Section ---
  Widget _buildDailyTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glossy Section Header + Frosted Resets Timer Pill
        Row(
          children: [
            const Expanded(
              child: GlossySectionHeader(
                icon: Icons.calendar_today_rounded,
                gradient: AppGlossyGradients.purple,
                accentColor: Color(0xFF7C3AED),
                title: 'Daily Tasks',
              ),
            ),
            const SizedBox(width: 8),
            _buildResetTimerPill('Resets in 14h 25m'),
          ],
        ),
        const SizedBox(height: 12),

        // List of Daily Task Cards
        for (int i = 0; i < _dailyTasks.length; i++) ...[
          DailyTaskCard(
            icon: _dailyTasks[i].icon,
            iconBgColor: _dailyTasks[i].iconBgColor,
            iconColor: _dailyTasks[i].iconColor,
            title: _dailyTasks[i].title,
            description: _dailyTasks[i].description,
            coinsReward: _dailyTasks[i].coinsReward,
            actionType: switch (_dailyTasks[i].actionType) {
              RewardTaskActionType.goNow => DailyTaskActionType.goNow,
              RewardTaskActionType.claim => DailyTaskActionType.claim,
              RewardTaskActionType.completed => DailyTaskActionType.completed,
              RewardTaskActionType.progressPill => DailyTaskActionType.progressPill,
            },
            progressText: _dailyTasks[i].progressText,
            onAction: () => _handleTaskAction(_dailyTasks[i]),
          ),
          if (i < _dailyTasks.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  // --- Weekly Tasks Section ---
  Widget _buildWeeklyTasksSection(bool isDesktop, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glossy Section Header + Frosted Resets Timer Pill
        Row(
          children: [
            const Expanded(
              child: GlossySectionHeader(
                icon: Icons.emoji_events_rounded,
                gradient: AppGlossyGradients.amber,
                accentColor: Color(0xFFF59E0B),
                title: 'Weekly Tasks',
              ),
            ),
            const SizedBox(width: 8),
            _buildResetTimerPill('Resets in 4d 14h'),
          ],
        ),
        const SizedBox(height: 12),

        // Responsive Grid for Weekly Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 620;

            if (isNarrow) {
              return Column(
                children: [
                  for (int i = 0; i < _weeklyTasks.length; i++) ...[
                    WeeklyTaskCard(
                      icon: _weeklyTasks[i].icon,
                      iconBgColor: _weeklyTasks[i].iconBgColor,
                      iconColor: _weeklyTasks[i].iconColor,
                      title: _weeklyTasks[i].title,
                      progressString: _weeklyTasks[i].progressString,
                      progressRatio: _weeklyTasks[i].progressRatio,
                      coinsReward: _weeklyTasks[i].coinsReward,
                      onTap: widget.onOpenTests,
                    ),
                    if (i < _weeklyTasks.length - 1) const SizedBox(height: 10),
                  ],
                ],
              );
            }

            return Row(
              children: [
                for (int i = 0; i < _weeklyTasks.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: WeeklyTaskCard(
                      icon: _weeklyTasks[i].icon,
                      iconBgColor: _weeklyTasks[i].iconBgColor,
                      iconColor: _weeklyTasks[i].iconColor,
                      title: _weeklyTasks[i].title,
                      progressString: _weeklyTasks[i].progressString,
                      progressRatio: _weeklyTasks[i].progressRatio,
                      coinsReward: _weeklyTasks[i].coinsReward,
                      onTap: widget.onOpenTests,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  // --- Right Sidebar (Matching Reference Design) ---
  Widget _buildRightSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Today's Goal
        const GlossySectionHeader(
          icon: Icons.flag_rounded,
          gradient: AppGlossyGradients.blue,
          accentColor: Color(0xFF2587F8),
          title: "Today's Goal",
        ),
        const SizedBox(height: 10),
        TodayGoalCard(
          completed: _dailyTasks
              .where((t) => t.actionType == RewardTaskActionType.completed)
              .length,
          target: _dailyTasks.isNotEmpty ? _dailyTasks.length : 5,
          unitLabel: 'Tasks',
          subtitle: 'Complete daily tasks to earn bonus coins!',
          onTap: widget.onOpenTests ?? () {},
        ),
        const SizedBox(height: 18),

        // 2. Daily Streak
        DailyStreakCard(
          streakDays: 7,
          completedDays: 5,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('7-Day Streak Active! Keep completing daily tasks.'),
                backgroundColor: Color(0xFFF97316),
              ),
            );
          },
        ),
        const SizedBox(height: 18),

        // 3. Quick Actions & Rewards
        QuickActionsRewardsCard(
          onSpinWheel: widget.onOpenSpinWheel,
          onQuizBattle: widget.onOpenBattle,
        ),
        const SizedBox(height: 18),

        // 4. Top Rewards
        BattleTopRewardsCard(
          title: 'Top Rewards',
          subtitle: null,
          onViewAll: _openRewardsModal,
          onRewardTap: (rewardType) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$rewardType available in Rewards Catalog!'),
                backgroundColor: const Color(0xFFF43F5E),
              ),
            );
          },
        ),
      ],
    );
  }
}
