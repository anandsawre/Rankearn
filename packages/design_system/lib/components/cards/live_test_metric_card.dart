import 'package:flutter/material.dart';
import 'app_metric_card.dart';
import 'test_metric_card.dart';

/// Individual statistics metric card for the Live Tests tab.
/// Powered by the unified [AppMetricCard] engine.
class LiveTestMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const LiveTestMetricCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TestMetricCard(
      icon: icon,
      label: label,
      value: value,
      accentColor: iconColor,
      backgroundColor: iconBgColor,
      onTap: onTap,
      showChevron: false,
    );
  }
}

/// 4 Statistics Cards row for Live Tests Tab (Live Now, Participants, Coins, Rank)
class LiveTestMetricsRow extends StatelessWidget {
  final int liveNowCount;
  final String participants;
  final String coinsEarned;
  final String rankPosition;
  final VoidCallback? onLiveNowTap;
  final VoidCallback? onParticipantsTap;
  final VoidCallback? onCoinsTap;
  final VoidCallback? onRankTap;

  const LiveTestMetricsRow({
    super.key,
    this.liveNowCount = 3,
    this.participants = '5.2K',
    this.coinsEarned = '1,250',
    this.rankPosition = '#1256',
    this.onLiveNowTap,
    this.onParticipantsTap,
    this.onCoinsTap,
    this.onRankTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppMetricsRow(
      breakpoint: 640,
      spacing: 8,
      cards: [
        TestMetricCard(
          icon: Icons.sensors_rounded,
          label: 'Live Now',
          value: '$liveNowCount',
          accentColor: const Color(0xFFF43F5E),
          backgroundColor: const Color(0xFFFFF1F2),
          onTap: onLiveNowTap,
        ),
        TestMetricCard(
          icon: Icons.group_rounded,
          label: 'Participants',
          value: participants,
          accentColor: const Color(0xFF0284C7),
          backgroundColor: const Color(0xFFF0F9FF),
          onTap: onParticipantsTap,
        ),
        TestMetricCard(
          icon: Icons.monetization_on_rounded,
          label: 'Coins Earned',
          value: coinsEarned,
          accentColor: const Color(0xFFF59E0B),
          backgroundColor: const Color(0xFFFFFBEB),
          onTap: onCoinsTap,
        ),
        TestMetricCard(
          icon: Icons.workspace_premium_rounded,
          label: 'Rank Position',
          value: rankPosition,
          accentColor: const Color(0xFF8B5CF6),
          backgroundColor: const Color(0xFFF5F3FF),
          onTap: onRankTap,
        ),
      ],
    );
  }
}
