import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Two glossy porcelain statistic cards for Spin & Win:
/// 1. Today's Spins (purple glossy icon pod, e.g. 1 / 3)
/// 2. Next Spin In (emerald glossy icon pod, e.g. 14h 25m)
class SpinStatsRow extends StatelessWidget {
  final int spinsUsedToday;
  final int maxSpinsPerDay;
  final String formattedCooldown;

  const SpinStatsRow({
    super.key,
    required this.spinsUsedToday,
    this.maxSpinsPerDay = 5,
    required this.formattedCooldown,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 1. Today's Spins
        Expanded(
          child: _buildStatCard(
            icon: Icons.cyclone_rounded,
            accentColor: const Color(0xFF9333EA),
            iconGradient: AppGlossyGradients.purple,
            label: "Today's Spins",
            value: '$spinsUsedToday / $maxSpinsPerDay',
          ),
        ),
        const SizedBox(width: 12),

        // 2. Next Spin In
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time_filled_rounded,
            accentColor: const Color(0xFF059669),
            iconGradient: AppGlossyGradients.emerald,
            label: 'Next Spin In',
            value: formattedCooldown,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color accentColor,
    required Gradient iconGradient,
    required String label,
    required String value,
  }) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: accentColor,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: iconGradient,
                    color: accentColor,
                    size: 40,
                    iconSize: 21,
                    circle: true,
                    showShadow: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppGlossyColors.navyBody,
                            height: 1.15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2.5),
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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
}
