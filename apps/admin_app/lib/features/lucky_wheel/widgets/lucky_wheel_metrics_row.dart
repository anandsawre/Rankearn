import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Lucky Wheel Metrics Row
/// Displays 5 responsive statistics cards powered by the unified [AdminMetricCard]
/// from the Rankearn design system.
class LuckyWheelMetricsRow extends StatelessWidget {
  final int totalCampaigns;
  final int totalParticipants;
  final int totalRewardsGiven;
  final int activeCampaigns;
  final int totalSpins;
  final int spinsThisMonth;
  final List<double> spinsSparkline;

  const LuckyWheelMetricsRow({
    super.key,
    this.totalCampaigns = 0,
    this.totalParticipants = 0,
    this.totalRewardsGiven = 0,
    this.activeCampaigns = 0,
    this.totalSpins = 0,
    this.spinsThisMonth = 0,
    this.spinsSparkline = const [],
  });

  String _formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count == 3 && i != 0) {
        buffer.write(',');
        count = 0;
      }
    }
    return buffer.toString().split('').reversed.join('');
  }

  @override
  Widget build(BuildContext context) {
    final flatLine = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
    final sparkline = spinsSparkline.length >= 2 ? spinsSparkline : flatLine;

    final metrics = [
      (
        title: 'Total Campaigns',
        value: _formatNumber(totalCampaigns),
        growth: '',
        isGrowthPositive: true,
        subtitle: '$activeCampaigns active',
        icon: Icons.track_changes_rounded,
        color: const Color(0xFF3B82F6),
        sparklineData: flatLine,
      ),
      (
        title: 'Total Participants',
        value: _formatNumber(totalParticipants),
        growth: '',
        isGrowthPositive: true,
        subtitle: 'Distinct spinners',
        icon: Icons.group_rounded,
        color: const Color(0xFF10B981),
        sparklineData: sparkline,
      ),
      (
        title: 'Total Rewards Given',
        value: '${_formatNumber(totalRewardsGiven)} Coins',
        growth: '',
        isGrowthPositive: true,
        subtitle: 'Credited via spins',
        icon: Icons.card_giftcard_rounded,
        color: const Color(0xFFF59E0B),
        sparklineData: sparkline,
      ),
      (
        title: 'Active Campaigns',
        value: _formatNumber(activeCampaigns),
        growth: '',
        isGrowthPositive: true,
        subtitle: 'Live on app',
        icon: Icons.play_circle_fill_rounded,
        color: const Color(0xFF8B5CF6),
        sparklineData: flatLine,
      ),
      (
        title: 'Total Spins',
        value: _formatNumber(totalSpins),
        growth: '',
        isGrowthPositive: true,
        subtitle: '+${_formatNumber(spinsThisMonth)} this month',
        icon: Icons.rotate_right_rounded,
        color: const Color(0xFFEF4444),
        sparklineData: sparkline,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth > 1100
            ? (constraints.maxWidth - (16 * 4)) / 5
            : constraints.maxWidth > 700
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: metrics.map((m) {
            return AdminMetricCard(
              width: cardWidth,
              title: m.title,
              value: m.value,
              growth: m.growth,
              isGrowthPositive: m.isGrowthPositive,
              subtitle: m.subtitle,
              icon: m.icon,
              color: m.color,
              sparklineData: m.sparklineData,
            );
          }).toList(),
        );
      },
    );
  }
}
