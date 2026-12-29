import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Responsive Statistics Cards unified with the shared [AppMetricsRow] &
/// [TestMetricCard] engine so Contest matches Home, Tests, Live Tests, Battle
/// and Rewards pixel-for-pixel across mobile, tablet, and desktop.
class TournamentStatsCards extends StatelessWidget {
  final bool isDesktop;
  final int activeCount;
  final int participationCount;
  final String myRank;
  final String totalRewards;

  const TournamentStatsCards({
    super.key,
    required this.isDesktop,
    required this.activeCount,
    required this.participationCount,
    required this.myRank,
    required this.totalRewards,
  });

  @override
  Widget build(BuildContext context) {
    return AppMetricsRow(
      breakpoint: 640,
      spacing: 8,
      cards: [
        TestMetricCard(
          icon: Icons.emoji_events_rounded,
          label: 'Active Contests',
          value: activeCount.toString(),
          accentColor: AppColors.contestCoinAmber,
          backgroundColor: const Color(0xFFFFFBEB),
        ),
        TestMetricCard(
          icon: Icons.people_alt_rounded,
          label: 'My Participation',
          value: participationCount.toString(),
          accentColor: AppColors.contestBlue,
          backgroundColor: const Color(0xFFF0F9FF),
        ),
        TestMetricCard(
          icon: Icons.workspace_premium_rounded,
          label: 'My Rank',
          value: myRank,
          accentColor: AppColors.contestPurple,
          backgroundColor: const Color(0xFFF5F3FF),
        ),
        TestMetricCard(
          icon: Icons.card_giftcard_rounded,
          label: 'Total Rewards',
          value: totalRewards,
          accentColor: AppColors.contestActiveGreen,
          backgroundColor: const Color(0xFFECFDF5),
        ),
      ],
    );
  }
}
