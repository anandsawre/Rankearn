import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import '../dialogs/tournament_details_dialog.dart';
import '../dialogs/tournament_join_dialog.dart';
import '../dialogs/tournament_leaderboard_dialog.dart';
import '../dialogs/tournament_rules_dialog.dart';
import '../widgets/tournament_card.dart';
import '../widgets/tournament_filter_chips.dart';
import '../widgets/tournament_hero_banner.dart';
import '../widgets/tournament_right_panel.dart';
import '../widgets/tournament_shortcuts.dart';
import '../widgets/tournament_stats_cards.dart';

/// Full-Featured Responsive Tournament Dashboard Screen
/// Strictly matches Desktop and Mobile reference UI designs
class TournamentScreen extends StatefulWidget {
  final UserProfile profile;
  final void Function(TestModel test) onStartTest;
  final VoidCallback? onOpenBattle;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onOpenRewards;
  final void Function(int fee)? onCoinDeducted;

  const TournamentScreen({
    super.key,
    required this.profile,
    required this.onStartTest,
    this.onOpenBattle,
    this.onOpenLeaderboard,
    this.onOpenRewards,
    this.onCoinDeducted,
  });

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  final ContestsRepository _contestsRepo = ContestsRepository();
  final TestsRepository _testsRepo = TestsRepository();

  bool _isLoading = true;
  String? _errorMessage;
  List<TestModel> _allTournaments = [];
  Set<String> _registeredIds = {};
  List<Map<String, dynamic>> _leaderboardUsers = [];
  Map<String, dynamic> _userStats = {};

  String _selectedFilter = 'all'; // all, running, upcoming, completed, free, paid
  String _activeShortcut = 'all'; // all, my, leaderboard, rewards, rules

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final futures = await Future.wait([
        _contestsRepo.getTournaments(),
        _contestsRepo.getUserRegisteredTournamentIds(widget.profile.id),
        _contestsRepo.getLeaderboardUsers(limit: 10),
        _testsRepo.getUserStats(widget.profile.id),
      ]);

      if (!mounted) return;

      final tourneyRes = futures[0] as Result<List<TestModel>>;
      final regIds = futures[1] as Set<String>;
      final leadRes = futures[2] as Result<List<Map<String, dynamic>>>;
      final stats = futures[3] as Map<String, dynamic>;

      List<TestModel> tournaments = [];
      if (tourneyRes case Success(:final data)) {
        tournaments = data;
      }

      List<Map<String, dynamic>> leaderboard = [];
      if (leadRes case Success(:final data)) {
        leaderboard = data;
      }

      setState(() {
        _allTournaments = tournaments;
        _registeredIds = regIds;
        _leaderboardUsers = leaderboard;
        _userStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load contests. Please check your network.';
        _isLoading = false;
      });
    }
  }

  List<TestModel> get _filteredTournaments {
    if (_activeShortcut == 'my') {
      return _allTournaments
          .where((t) => _registeredIds.contains(t.id))
          .toList();
    }

    switch (_selectedFilter) {
      case 'running':
        return _runningTournaments;
      case 'upcoming':
        return _upcomingTournaments;
      case 'completed':
        return _completedTournaments;
      case 'free':
        return _allTournaments.where((t) => t.entryFeeCoins == 0).toList();
      case 'paid':
        return _allTournaments.where((t) => t.entryFeeCoins > 0).toList();
      default:
        return _allTournaments;
    }
  }

  List<TestModel> get _runningTournaments {
    return _allTournaments
        .where((t) =>
            !t.isUpcoming &&
            !t.isPast &&
            (t.isLive ||
                t.scheduledStartTime == null ||
                DateTime.now().isAfter(t.scheduledStartTime!)))
        .toList();
  }

  List<TestModel> get _upcomingTournaments {
    return _allTournaments.where((t) => t.isUpcoming).toList();
  }

  List<TestModel> get _completedTournaments {
    return _allTournaments
        .where((t) => t.isPast || t.status == 'completed')
        .toList();
  }

  Future<void> _handleParticipate(TestModel tournament) async {
    final isRegistered = _registeredIds.contains(tournament.id);

    // If already registered or joined, start test directly only if currently running
    if (isRegistered) {
      if (tournament.isUpcoming) {
        final startText = tournament.datesFormatted.isNotEmpty
            ? tournament.datesFormatted
            : 'the scheduled date';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You are already registered! Contest starts on $startText.'),
            backgroundColor: AppColors.brandPurple,
          ),
        );
        return;
      }
      widget.onStartTest(tournament);
      return;
    }

    final entryFee = tournament.entryFeeCoins;

    // Show Tokenized Bottom Sheet Confirmation Dialog
    final shouldProceed = await TournamentJoinDialog.show(
      context,
      tournament: tournament,
      userCoins: widget.profile.coins,
    );

    if (shouldProceed != true) return;

    // Show join progress
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.brandGreen),
      ),
    );

    final joinRes = await _contestsRepo.joinTournamentSafe(
      testId: tournament.id,
      userId: widget.profile.id,
      entryFee: entryFee,
    );

    if (!mounted) return;
    Navigator.of(context).pop(); // dismiss loader

    if (joinRes case Success()) {
      setState(() {
        _registeredIds.add(tournament.id);
      });
      widget.onCoinDeducted?.call(entryFee);
      final startText = tournament.datesFormatted.isNotEmpty
          ? tournament.datesFormatted
          : 'scheduled time';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tournament.isUpcoming
                ? 'Successfully registered for ${tournament.title}! Contest starts on $startText.'
                : 'Successfully registered for ${tournament.title}!',
          ),
          backgroundColor: AppColors.brandGreen,
        ),
      );
      if (!tournament.isUpcoming) {
        widget.onStartTest(tournament);
      }
    } else if (joinRes case Failure(:final message)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  void _onShortcutTap(String shortcut) {
    setState(() => _activeShortcut = shortcut);

    switch (shortcut) {
      case 'all':
        setState(() => _selectedFilter = 'all');
        break;
      case 'my':
        // Filter set to my participations
        break;
      case 'leaderboard':
        TournamentLeaderboardDialog.show(
          context,
          leaderboardUsers: _leaderboardUsers,
          currentUserId: widget.profile.id,
        );
        break;
      case 'rewards':
        widget.onOpenRewards?.call();
        break;
      case 'rules':
        TournamentRulesDialog.show(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FF),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brandPurple),
            )
          : _errorMessage != null
              ? _buildErrorView()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >= 990;

                    return RefreshIndicator(
                      onRefresh: _loadData,
                      color: AppColors.brandGreen,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: AppSpacing.pagePadding(context),
                        child: isDesktop
                            ? _buildDesktopLayout()
                            : _buildMobileLayout(),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildDesktopLayout() {
    final running = _runningTournaments;
    final displayTournaments = _filteredTournaments;
    final topUpcoming = _upcomingTournaments.isNotEmpty
        ? _upcomingTournaments.first
        : null;

    final rankStr = _userStats['rank']?.toString() ?? '-';
    final streakDays = (_userStats['streakDays'] as num?)?.toInt() ?? 0;
    final completedToday = (_userStats['completedToday'] as num?)?.toInt() ?? 0;

    // Real total prize pool across all contests
    final totalPrizePool = _allTournaments.fold<int>(
      0,
      (sum, t) => sum + (t.prizePoolInRupees > 0 ? t.prizePoolInRupees.toInt() : (t.prizePoolCoins ~/ 20)),
    );
    final totalRewardsStr = totalPrizePool > 0
        ? '₹${AppFormatters.formatNumber(totalPrizePool)}'
        : '₹0';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Content Section (Hero Banner, Stats, Shortcuts, Contests List)
        Expanded(
          flex: 71,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Purple Hero Banner
              TournamentHeroBanner(
                isDesktop: true,
                onExploreTap: () {
                  setState(() {
                    _activeShortcut = 'all';
                    _selectedFilter = 'all';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.contestItemGap),

              // 2. Four Stats Cards
              TournamentStatsCards(
                isDesktop: true,
                activeCount: running.length,
                participationCount: _registeredIds.length,
                myRank: rankStr,
                totalRewards: totalRewardsStr,
              ),
              const SizedBox(height: AppSpacing.contestItemGap),

              // 3. Quick Navigation Shortcuts
              TournamentShortcuts(
                isDesktop: true,
                activeShortcut: _activeShortcut,
                onShortcutTap: _onShortcutTap,
              ),
              const SizedBox(height: AppSpacing.contestSectionGap),

              // 4. Title & Filter Chips Row
              Row(
                children: [
                  const GlossyIconPod(
                    icon: Icons.flag_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: AppColors.brandPurple,
                    size: 28,
                    iconSize: 16,
                    radius: 8,
                    showShadow: false,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Contests (${displayTournaments.length})',
                    style: AppTypography.contestSectionTitle.copyWith(
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                  const Spacer(),
                  TournamentFilterChips(
                    selectedFilter: _selectedFilter,
                    totalCount: displayTournaments.length,
                    onFilterChanged: (filter) {
                      setState(() {
                        _activeShortcut = 'all';
                        _selectedFilter = filter;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.contestItemGap),

              // 5. Contest Cards List
              if (displayTournaments.isEmpty)
                _buildEmptyState()
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayTournaments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final tourney = displayTournaments[index];
                    final isReg = _registeredIds.contains(tourney.id);

                    return TournamentCard(
                      tournament: tourney,
                      isDesktop: true,
                      isRegistered: isReg,
                      onParticipate: () => _handleParticipate(tourney),
                      onViewDetails: () => TournamentDetailsDialog.show(
                        context,
                        tournament: tourney,
                        isRegistered: isReg,
                        onParticipate: () => _handleParticipate(tourney),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(width: 24),

        // Right Information Panel Column (Starts at the top next to Hero Banner)
        Expanded(
          flex: 29,
          child: TournamentRightPanel(
            leaderboardUsers: _leaderboardUsers,
            upcomingTournament: topUpcoming,
            streakDays: streakDays,
            completedToday: completedToday,
            onViewAllRankers: () => TournamentLeaderboardDialog.show(
              context,
              leaderboardUsers: _leaderboardUsers,
              currentUserId: widget.profile.id,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    final running = _runningTournaments;
    final upcoming = _upcomingTournaments;
    final completed = _completedTournaments;
    final displayTournaments = _filteredTournaments;

    final rankStr = _userStats['rank']?.toString() ?? '-';
    final totalPrizePool = _allTournaments.fold<int>(
      0,
      (sum, t) => sum + (t.prizePoolInRupees > 0 ? t.prizePoolInRupees.toInt() : (t.prizePoolCoins ~/ 20)),
    );
    final totalRewardsStr = totalPrizePool > 0
        ? '₹${AppFormatters.formatNumber(totalPrizePool)}'
        : '₹0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Purple Hero Banner
        TournamentHeroBanner(
          isDesktop: false,
          onExploreTap: () {
            setState(() {
              _activeShortcut = 'all';
              _selectedFilter = 'all';
            });
          },
        ),
        const SizedBox(height: 14),

        // 2. Two Stats Cards
        TournamentStatsCards(
          isDesktop: false,
          activeCount: running.length,
          participationCount: _registeredIds.length,
          myRank: rankStr,
          totalRewards: totalRewardsStr,
        ),
        const SizedBox(height: 14),

        // 3. Four Colored Shortcut Pods
        TournamentShortcuts(
          isDesktop: false,
          activeShortcut: _activeShortcut,
          onShortcutTap: _onShortcutTap,
        ),
        const SizedBox(height: 16),

        // 4. Horizontal Scrolling Filters
        TournamentFilterChips(
          selectedFilter: _selectedFilter,
          totalCount: displayTournaments.length,
          onFilterChanged: (filter) {
            setState(() {
              _activeShortcut = 'all';
              _selectedFilter = filter;
            });
          },
        ),
        const SizedBox(height: 18),

        // 5. Main Contests Section
        if (_selectedFilter == 'all' && _activeShortcut != 'my') ...[
          // Section A: Running Contests
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.play_arrow_rounded,
                gradient: AppGlossyGradients.purple,
                color: AppColors.brandPurple,
                size: 28,
                iconSize: 17,
                circle: true,
                showShadow: false,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Running Contests',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => setState(() => _selectedFilter = 'running'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFFFFF), Color(0xFFEDE9FE)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.brandPurple.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6D28D9),
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 12.5,
                        color: Color(0xFF6D28D9),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Running Cards List (Strictly active running tournaments)
          if (running.isEmpty)
            Container(
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 16,
                accent: AppColors.brandPurple,
                borderWidth: 1.6,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: const Row(
                children: [
                  GlossyIconPod(
                    icon: Icons.info_outline_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: AppColors.brandPurple,
                    size: 32,
                    iconSize: 17,
                    circle: true,
                    showShadow: false,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No active contests running right now. Check upcoming contests below!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: running.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tourney = running[index];
                final isReg = _registeredIds.contains(tourney.id);

                return TournamentCard(
                  tournament: tourney,
                  isDesktop: false,
                  isRegistered: isReg,
                  onParticipate: () => _handleParticipate(tourney),
                  onViewDetails: () => TournamentDetailsDialog.show(
                    context,
                    tournament: tourney,
                    isRegistered: isReg,
                    onParticipate: () => _handleParticipate(tourney),
                  ),
                );
              },
            ),

          const SizedBox(height: 22),

          // Section B: Upcoming Contests
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.calendar_month_rounded,
                gradient: AppGlossyGradients.purple,
                color: AppColors.brandPurple,
                size: 28,
                iconSize: 15,
                circle: true,
                showShadow: false,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Upcoming Contests',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => setState(() => _selectedFilter = 'upcoming'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFFFFF), Color(0xFFEDE9FE)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.brandPurple.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6D28D9),
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 12.5,
                        color: Color(0xFF6D28D9),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (upcoming.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: upcoming.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tourney = upcoming[index];
                final isReg = _registeredIds.contains(tourney.id);

                return TournamentCard(
                  tournament: tourney,
                  isDesktop: false,
                  isRegistered: isReg,
                  onParticipate: () => _handleParticipate(tourney),
                  onViewDetails: () => TournamentDetailsDialog.show(
                    context,
                    tournament: tourney,
                    isRegistered: isReg,
                    onParticipate: () => _handleParticipate(tourney),
                  ),
                );
              },
            )
          else
            Container(
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 16,
                accent: AppColors.contestPurple,
                borderWidth: 1.6,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: const Row(
                children: [
                  GlossyIconPod(
                    icon: Icons.event_available_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: AppColors.contestPurple,
                    size: 32,
                    iconSize: 17,
                    circle: true,
                    showShadow: false,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No upcoming contests right now. Stay tuned for announcements!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (completed.isNotEmpty) ...[
            const SizedBox(height: 22),

            // Section C: Completed Contests
            Row(
              children: [
                const GlossyIconPod(
                  icon: Icons.check_circle_outline_rounded,
                  gradient: AppGlossyGradients.blue,
                  color: Color(0xFF64748B),
                  size: 28,
                  iconSize: 15,
                  circle: true,
                  showShadow: false,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text(
                  'Completed Contests',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => setState(() => _selectedFilter = 'completed'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFEDE9FE)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.brandPurple.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF6D28D9),
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 12.5,
                          color: Color(0xFF6D28D9),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: completed.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tourney = completed[index];
                final isReg = _registeredIds.contains(tourney.id);

                return TournamentCard(
                  tournament: tourney,
                  isDesktop: false,
                  isRegistered: isReg,
                  onParticipate: () => _handleParticipate(tourney),
                  onViewDetails: () => TournamentDetailsDialog.show(
                    context,
                    tournament: tourney,
                    isRegistered: isReg,
                    onParticipate: () => _handleParticipate(tourney),
                  ),
                );
              },
            ),
          ],
        ] else ...[
          // Specific Filter Selected (e.g. 'upcoming', 'running', 'completed', 'free', 'paid')
          Row(
            children: [
              GlossyIconPod(
                icon: _selectedFilter == 'upcoming'
                    ? Icons.calendar_month_rounded
                    : (_selectedFilter == 'completed'
                        ? Icons.check_circle_outline_rounded
                        : Icons.flag_rounded),
                gradient: AppGlossyGradients.purple,
                color: AppColors.brandPurple,
                size: 28,
                iconSize: 15,
                circle: true,
                showShadow: false,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                _selectedFilter == 'running'
                    ? 'Running Contests (${displayTournaments.length})'
                    : (_selectedFilter == 'upcoming'
                        ? 'Upcoming Contests (${displayTournaments.length})'
                        : (_selectedFilter == 'completed'
                            ? 'Completed Contests (${displayTournaments.length})'
                            : (_selectedFilter == 'free'
                                ? 'Free Contests (${displayTournaments.length})'
                                : (_selectedFilter == 'paid'
                                    ? 'Paid Contests (${displayTournaments.length})'
                                    : 'Contests (${displayTournaments.length})')))),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => setState(() => _selectedFilter = 'all'),
                child: const Text(
                  'Show All',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6D28D9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (displayTournaments.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayTournaments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tourney = displayTournaments[index];
                final isReg = _registeredIds.contains(tourney.id);

                return TournamentCard(
                  tournament: tourney,
                  isDesktop: false,
                  isRegistered: isReg,
                  onParticipate: () => _handleParticipate(tourney),
                  onViewDetails: () => TournamentDetailsDialog.show(
                    context,
                    tournament: tourney,
                    isRegistered: isReg,
                    onParticipate: () => _handleParticipate(tourney),
                  ),
                );
              },
            ),
        ],

        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        borderWidth: 1.8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.34, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const GlossyIconPod(
                    icon: Icons.emoji_events_outlined,
                    gradient: AppGlossyGradients.purple,
                    color: AppColors.brandPurple,
                    size: 56,
                    iconSize: 28,
                    circle: true,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No Contests Found',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'No contests match the selected filter category.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppGlossyColors.navyBody,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Show All Contests',
                    onPressed: () {
                      setState(() {
                        _selectedFilter = 'all';
                        _activeShortcut = 'all';
                      });
                    },
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.medium,
                    glossy: true,
                    gradient: AppGlossyGradients.emerald,
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    height: 40,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GlossyIconPod(
              icon: Icons.cloud_off_rounded,
              gradient: AppGlossyGradients.crimson,
              color: Color(0xFFE11D48),
              size: 62,
              iconSize: 30,
              circle: true,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyHeading,
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Retry',
              onPressed: _loadData,
              variant: AppButtonVariant.primary,
              size: AppButtonSize.medium,
              glossy: true,
              gradient: AppGlossyGradients.emerald,
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              height: 42,
              borderRadius: BorderRadius.circular(12),
              leadingIcon: const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
