import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

class EarningsSummaryCard extends StatelessWidget {
  final int totalEarned;
  final int totalWithdrawn;
  final VoidCallback? onViewDetails;

  const EarningsSummaryCard({
    super.key,
    required this.totalEarned,
    required this.totalWithdrawn,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final earnedRupees = (totalEarned * 0.10).toStringAsFixed(2);
    final withdrawnRupees = (totalWithdrawn * 0.10).toStringAsFixed(2);

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.warmAmberCard(radius: 22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.40, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header: Glossy Icon Pod + Title + Glossy "View Details" Pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Row(
                          children: [
                            GlossyIconPod(
                              icon: Icons.bar_chart_rounded,
                              gradient: AppGlossyGradients.amber,
                              color: Color(0xFFD97706),
                              size: 32,
                              iconSize: 18,
                              radius: 10,
                            ),
                            SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Your Earnings',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: onViewDetails,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFD97706)
                                    .withValues(alpha: 0.28),
                                width: 1.1,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View Details',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 14,
                                  color: Color(0xFFB45309),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Two stats side by side (or stacked if very narrow)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isVeryNarrow = constraints.maxWidth < 270;
                      if (isVeryNarrow) {
                        return Column(
                          children: [
                            _buildEarnedStat(totalEarned, earnedRupees),
                            const SizedBox(height: 12),
                            _buildWithdrawnStat(
                              totalWithdrawn,
                              withdrawnRupees,
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(
                            child: _buildEarnedStat(totalEarned, earnedRupees),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildWithdrawnStat(
                              totalWithdrawn,
                              withdrawnRupees,
                            ),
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

  Widget _buildEarnedStat(int totalEarned, String earnedRupees) {
    return Row(
      children: [
        const GlossyIconPod(
          icon: Icons.monetization_on_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFD97706),
          size: 36,
          iconSize: 20,
          circle: true,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total Coins Earned',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppGlossyColors.navyBody,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatCoins(totalEarned),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '≈ ₹$earnedRupees',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF008C52),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWithdrawnStat(int totalWithdrawn, String withdrawnRupees) {
    return Row(
      children: [
        const GlossyIconPod(
          icon: Icons.account_balance_wallet_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF059669),
          size: 36,
          iconSize: 19,
          circle: true,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total Withdrawn',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppGlossyColors.navyBody,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatCoins(totalWithdrawn),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '≈ ₹$withdrawnRupees',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF008C52),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatCoins(int amount) {
    if (amount >= 1000) {
      final s = amount.toString();
      final lastThree = s.substring(s.length - 3);
      final remaining = s.substring(0, s.length - 3);
      return '$remaining,$lastThree';
    }
    return amount.toString();
  }
}
