import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Glossy porcelain stat pills for Spin & Win:
/// 1. "Today's Spins" (glossy pink-magenta icon pod)
/// 2. Soft vertical lavender gradient divider
/// 3. "Next Spin In" (glossy purple icon pod)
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 460;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: _buildChip(
                compact: compact,
                accent: const Color(0xFFEC177F),
                iconGradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFF75BB),
                    Color(0xFFEC177F),
                    Color(0xFFB3055B),
                  ],
                ),
                icon: Icons.track_changes_rounded,
                label: "Today's Spins",
                value: '$spinsUsedToday / $maxSpinsPerDay',
              ),
            ),
            Container(
              width: 2.0,
              height: compact ? 34 : 44,
              margin: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFB48CF7).withValues(alpha: 0.0),
                    const Color(0xFF9F6EF5).withValues(alpha: 0.72),
                    const Color(0xFFB48CF7).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            Flexible(
              child: _buildChip(
                compact: compact,
                accent: const Color(0xFF7D22E8),
                iconGradient: AppGlossyGradients.purple,
                icon: Icons.schedule_rounded,
                label: 'Next Spin In',
                value: formattedCooldown,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChip({
    required bool compact,
    required Color accent,
    required Gradient iconGradient,
    required IconData icon,
    required String label,
    required String value,
  }) {
    final radius = compact ? 18.0 : 22.0;

    return Container(
      constraints: const BoxConstraints(maxWidth: 270),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: radius,
        accent: accent,
        borderWidth: 2.0,
        topAlpha: 24,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 2),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.36),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 9 : 11,
              ),
              child: Row(
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: iconGradient,
                    color: accent,
                    size: compact ? 36 : 44,
                    iconSize: compact ? 19 : 23,
                    circle: true,
                  ),
                  SizedBox(width: compact ? 9 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: compact ? 11 : 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppGlossyColors.navyBody,
                            height: 1.15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: compact ? 15.5 : 19.5,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.3,
                            height: 1.1,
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
