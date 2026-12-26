import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Single Weekly Goal Card styled in glossy porcelain in the Rewards tab.
class WeeklyTaskCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String progressString;
  final double progressRatio;
  final int coinsReward;
  final VoidCallback? onTap;

  const WeeklyTaskCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.progressString,
    required this.progressRatio,
    required this.coinsReward,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progressRatio.clamp(0.0, 1.0);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 20,
            accent: iconColor,
            borderWidth: 1.8,
            topAlpha: 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: AppGlossyGradients.glossyFromColor(iconColor),
                    color: iconColor,
                    size: 44,
                    iconSize: 22,
                    radius: 13,
                    showShadow: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          progressString,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        const SizedBox(height: 7),

                        // Glossy gradient progress track
                        Container(
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5ECF7),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 0.8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: clamped,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: clamped > 0
                                      ? AppGlossyGradients.emerald
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFF94A3B8),
                                            Color(0xFFCBD5E1),
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const GlossySheenOverlay(
                                  heightFraction: 0.5,
                                  opacity: 0.35,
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
              const SizedBox(height: 12),

              // Glossy Coin Reward Pill
              Container(
                padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFBEB), Color(0xFFFFF0B8)],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFFFDE68A),
                    width: 1.1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GlossyIconPod(
                      icon: Icons.monetization_on_rounded,
                      gradient: AppGlossyGradients.amber,
                      color: Color(0xFFF59E0B),
                      size: 20,
                      iconSize: 13,
                      circle: true,
                      showShadow: false,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '+$coinsReward',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
