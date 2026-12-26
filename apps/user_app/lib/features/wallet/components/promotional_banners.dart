import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Glossy Trophy Icon Pod for Daily Tasks Banner
class TrophyIllustration extends StatelessWidget {
  final double size;

  const TrophyIllustration({super.key, this.size = 48.0});

  @override
  Widget build(BuildContext context) {
    return GlossyIconPod(
      icon: Icons.emoji_events_rounded,
      gradient: AppGlossyGradients.amber,
      color: const Color(0xFFD97706),
      size: size,
      iconSize: size * 0.52,
      radius: size * 0.30,
      showShadow: true,
    );
  }
}

/// Glossy Gift Icon Pod for Refer & Earn Banner
class GiftBoxIllustration extends StatelessWidget {
  final double size;

  const GiftBoxIllustration({super.key, this.size = 48.0});

  @override
  Widget build(BuildContext context) {
    return GlossyIconPod(
      icon: Icons.card_giftcard_rounded,
      gradient: AppGlossyGradients.purple,
      color: const Color(0xFF7D22E8),
      size: size,
      iconSize: size * 0.52,
      radius: size * 0.30,
      showShadow: true,
    );
  }
}

/// "Complete Daily Tasks" Glossy Porcelain Banner
class DailyTasksBanner extends StatelessWidget {
  final VoidCallback onViewTasks;

  const DailyTasksBanner({super.key, required this.onViewTasks});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: const Color(0xFF059669),
        borderWidth: 1.8,
        topAlpha: 28,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const TrophyIllustration(size: 48),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Complete Daily Tasks',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                        SizedBox(height: 2.5),
                        Text(
                          'Earn more coins by playing tests, battles and spin wheel.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onViewTasks,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: AppGlossyDecorations.glossyButton(
                          color: const Color(0xFFD97706),
                          gradient: AppGlossyGradients.amber,
                          radius: 12,
                          blur: 10,
                          dy: 3,
                          borderOpacity: 0.72,
                        ),
                        child: const ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(11)),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.32,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'View Tasks',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF4E2305),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: Color(0xFF4E2305),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
    );
  }
}

/// "Refer & Earn" Glossy Porcelain Banner
class ReferEarnBanner extends StatelessWidget {
  final VoidCallback onReferNow;

  const ReferEarnBanner({super.key, required this.onReferNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: const Color(0xFF7D22E8),
        borderWidth: 1.8,
        topAlpha: 28,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.32),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const GiftBoxIllustration(size: 48),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Refer & Earn',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                        SizedBox(height: 2.5),
                        Text(
                          'Invite your friends and earn 200 coins per referral.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onReferNow,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: AppGlossyDecorations.glossyButton(
                          color: const Color(0xFF7D22E8),
                          gradient: AppGlossyGradients.purple,
                          radius: 12,
                          blur: 10,
                          dy: 3,
                          borderOpacity: 0.65,
                        ),
                        child: const ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(11)),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.30,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Refer Now',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
    );
  }
}

/// Dual Promotional Banners side-by-side for Desktop, stacked for Tablet/Mobile
class DesktopPromotionalBannersSection extends StatelessWidget {
  final VoidCallback onViewTasks;
  final VoidCallback onReferNow;

  const DesktopPromotionalBannersSection({
    super.key,
    required this.onViewTasks,
    required this.onReferNow,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 740;

        if (isSmall) {
          return Column(
            children: [
              DailyTasksBanner(onViewTasks: onViewTasks),
              const SizedBox(height: 14),
              ReferEarnBanner(onReferNow: onReferNow),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: DailyTasksBanner(onViewTasks: onViewTasks)),
            const SizedBox(width: 20),
            Expanded(child: ReferEarnBanner(onReferNow: onReferNow)),
          ],
        );
      },
    );
  }
}
