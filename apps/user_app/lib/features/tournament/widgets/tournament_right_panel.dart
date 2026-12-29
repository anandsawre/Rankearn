import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import 'upcoming_tournament_card.dart';

/// Desktop Right-side Information Panel reusing centralized Design System cards
/// ([TodayGoalCard], [DailyStreakCard], [WeeklyLeaderboardCard]) so it stays
/// visually unified with Battle, Live, Dashboard, Test Series, and Rewards tabs.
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
    final top5 = leaderboardUsers.take(5).toList();
    const palette = [
      Color(0xFF3B82F6),
      Color(0xFFEC4899),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF8B5CF6),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Today's Goal (Shared Design System Widget)
        const AppSectionHeader(
          title: "Today's Goal",
          icon: Icons.flag_rounded,
          iconColor: Color(0xFF2587F8),
        ),
        const SizedBox(height: 10),
        TodayGoalCard(
          completed: completedToday,
          target: 5,
          unitLabel: 'Contests',
          subtitle: 'Complete 5 contests today to earn 50 coins!',
          onTap: () {},
        ),
        const SizedBox(height: 18),

        // 2. Daily Streak (Shared Design System Widget)
        DailyStreakCard(
          streakDays: streakDays,
          completedDays: streakDays.clamp(0, 7),
        ),
        const SizedBox(height: 18),

        // 3. Top Contest Rankers (Shared WeeklyLeaderboardCard Widget)
        WeeklyLeaderboardCard(
          title: 'Top Contest Rankers',
          topUsers: List.generate(top5.length, (index) {
            final user = top5[index];
            final name =
                (user['name'] ?? user['email'] ?? 'Aspirant').toString().trim();
            final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
            final coins = (user['coins'] as num?)?.toInt() ?? 0;

            return {
              'rank': index + 1,
              'name': name,
              'coins': coins,
              'avatarUrl': user['profile_photo_url']?.toString(),
              'avatarColor': palette[index % palette.length],
              'initial': initial,
              'subscription_status': user['subscription_status'],
              'subscription_end_date': user['subscription_end_date'],
            };
          }),
          onViewAll: onViewAllRankers,
        ),
        const SizedBox(height: 18),

        // 4. Upcoming Contest Card
        if (upcomingTournament != null) ...[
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
      ],
    );
  }
}
