import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import 'upcoming_tournament_card.dart';

/// Desktop Right-side Information Panel Tokenized with Centralized Design System
class TournamentRightPanel extends StatelessWidget {
  final List<Map<String, dynamic>> leaderboardUsers;
  final TestModel? upcomingTournament;
  final int streakDays;
  final int completedToday;
  final VoidCallback onViewAllRankers;

  const TournamentRightPanel({
    super.key,
    required this.leaderboardUsers,
    required this.upcomingTournament,
    required this.streakDays,
    required this.completedToday,
    required this.onViewAllRankers,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Today's Goal Card
        _buildTodaysGoalCard(),
        const SizedBox(height: AppSpacing.contestItemGap),

        // 2. Daily Streak Card
        _buildDailyStreakCard(),
        const SizedBox(height: AppSpacing.contestItemGap),

        // 3. Top Contest Rankers Card
        _buildTopRankersCard(context),
        const SizedBox(height: AppSpacing.contestItemGap),

        // 4. Upcoming Contest Card
        if (upcomingTournament != null) ...[
          _buildUpcomingSection(),
        ],
      ],
    );
  }

  Widget _buildTodaysGoalCard() {
    final progress = (completedToday / 5).clamp(0.0, 1.0);

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: const Color(0xFF0677E8),
        borderWidth: 1.8,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.34, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const GlossyIconPod(
                        icon: Icons.flag_rounded,
                        gradient: AppGlossyGradients.blue,
                        color: Color(0xFF0677E8),
                        size: 28,
                        iconSize: 16,
                        radius: 8,
                        showShadow: false,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        "Today's Goal",
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppGlossyColors.navyBody,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppGlossyGradients.tintedPorcelain(
                        const Color(0xFF16A34A),
                        topAlpha: 26,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const GlossyIconPod(
                          icon: Icons.track_changes_rounded,
                          gradient: AppGlossyGradients.crimson,
                          color: Color(0xFFE11D48),
                          size: 40,
                          iconSize: 21,
                          circle: true,
                          showShadow: false,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Today's Goal",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppGlossyColors.navyBody,
                                    ),
                                  ),
                                  Text(
                                    '$completedToday/5 Contests',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Container(
                                  height: 8,
                                  color: const Color(0xFFE5ECF7),
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: progress,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: AppGlossyGradients.emerald,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: const GlossySheenOverlay(
                                        heightFraction: 0.50,
                                        opacity: 0.42,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Complete 5 contests today to earn 50 coins!',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppGlossyColors.navyBody,
                      fontWeight: FontWeight.w600,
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

  Widget _buildDailyStreakCard() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final activeCount = streakDays.clamp(0, 7);

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: const Color(0xFFF97316),
        borderWidth: 1.8,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.36, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const GlossyIconPod(
                        icon: Icons.local_fire_department_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFF97316),
                        size: 28,
                        iconSize: 16,
                        circle: true,
                        showShadow: false,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Daily Streak',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppGlossyColors.navyBody,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$streakDays Days',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(days.length, (index) {
                      final isCompleted = index < activeCount;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isCompleted
                                  ? AppGlossyGradients.emerald
                                  : const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFFFFFF),
                                        Color(0xFFE7EDF7),
                                      ],
                                    ),
                              border: Border.all(
                                color: isCompleted
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : AppGlossyColors.divider,
                                width: 1.1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: isCompleted
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            days[index],
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isCompleted
                                  ? AppGlossyColors.navyHeading
                                  : AppGlossyColors.navyBody
                                      .withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRankersCard(BuildContext context) {
    final top5 = leaderboardUsers.take(5).toList();

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: const Color(0xFFF59E0B),
        borderWidth: 1.8,
        topAlpha: 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.28, opacity: 0.30),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const GlossyIconPod(
                        icon: Icons.military_tech_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFF59E0B),
                        size: 28,
                        iconSize: 16,
                        radius: 8,
                        showShadow: false,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Top Contest Rankers',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onViewAllRankers,
                        child: const Text(
                          'View All >',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0677E8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (top5.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: Text(
                          'No rankers yet. Be the first!',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: top5.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final user = top5[index];
                        final rank = index + 1;
                        final name =
                            (user['name'] ?? user['email'] ?? 'Aspirant')
                                .toString();
                        final coins = (user['coins'] as num?)?.toInt() ?? 0;

                        return Row(
                          children: [
                            // Glossy Rank Indicator
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                gradient: rank <= 3
                                    ? AppGlossyGradients.glossyFromColor(
                                        _getRankBadgeColor(rank),
                                      )
                                    : const LinearGradient(
                                        colors: [
                                          Color(0xFFFFFFFF),
                                          Color(0xFFE7EDF7),
                                        ],
                                      ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: rank <= 3
                                      ? Colors.white.withValues(alpha: 0.7)
                                      : AppGlossyColors.divider,
                                  width: 1.0,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                rank.toString(),
                                style: TextStyle(
                                  color: rank <= 3
                                      ? Colors.white
                                      : AppGlossyColors.navyHeading,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Glossy Avatar
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: AppGlossyGradients.glossyFromColor(
                                  _getAvatarBg(index),
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Name
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                            ),

                            // Coins
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GlossyIconPod(
                                  icon: Icons.monetization_on_rounded,
                                  gradient: AppGlossyGradients.amber,
                                  color: Color(0xFFF59E0B),
                                  size: 16,
                                  iconSize: 10,
                                  circle: true,
                                  showShadow: false,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  coins.toString(),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppGlossyColors.navyHeading,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            GlossyIconPod(
              icon: Icons.calendar_month_rounded,
              gradient: AppGlossyGradients.purple,
              color: AppColors.contestPurple,
              size: 26,
              iconSize: 15,
              radius: 8,
              showShadow: false,
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              'Upcoming Contest',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyHeading,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        UpcomingTournamentCard(
          tournament: upcomingTournament!,
          isDesktop: true,
        ),
      ],
    );
  }

  Color _getRankBadgeColor(int rank) {
    switch (rank) {
      case 1:
        return AppColors.contestCoinAmber;
      case 2:
        return AppColors.contestPurple;
      case 3:
        return AppColors.contestBronze;
      default:
        return AppColors.contestWatermark;
    }
  }

  Color _getAvatarBg(int index) {
    const colors = [
      AppColors.contestBlue,
      Color(0xFFEC4899),
      Color(0xFFF97316),
      AppColors.contestActiveGreen,
      AppColors.contestPurple,
    ];
    return colors[index % colors.length];
  }
}
