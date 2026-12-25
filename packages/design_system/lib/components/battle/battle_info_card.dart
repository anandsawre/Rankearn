import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Row of 3 Fair Matchmaking Benefit Cards
class MatchmakingFairCardsRow extends StatelessWidget {
  const MatchmakingFairCardsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _MatchInfoCard(
            icon: Icons.bolt_rounded,
            iconColor: Color(0xFF16A34A),
            gradient: AppGlossyGradients.emerald,
            title: '1v1 Battle',
            subtitle: 'Real Players',
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _MatchInfoCard(
            icon: Icons.emoji_events_rounded,
            iconColor: Color(0xFFF59E0B),
            gradient: AppGlossyGradients.amber,
            title: 'Fair Match',
            subtitle: 'Similar Skill',
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _MatchInfoCard(
            icon: Icons.verified_user_rounded,
            iconColor: Color(0xFF0677E8),
            gradient: AppGlossyGradients.blue,
            title: 'No Bots',
            subtitle: '100% Real',
          ),
        ),
      ],
    );
  }
}

class _MatchInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Gradient gradient;
  final String title;
  final String subtitle;

  const _MatchInfoCard({
    required this.icon,
    required this.iconColor,
    required this.gradient,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: iconColor,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.42, opacity: 0.34),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: gradient,
                    color: iconColor,
                    size: 46,
                    iconSize: 24,
                    circle: true,
                  ),
                  const SizedBox(height: 11),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                      fontFamily: 'Inter',
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppGlossyColors.navyBody,
                      fontFamily: 'Inter',
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

/// "Did you know?" Glossy Porcelain Banner Card with glossy coin discs
class BattleTipBanner extends StatelessWidget {
  final String title;
  final String message;

  const BattleTipBanner({
    super.key,
    this.title = 'Did you know?',
    this.message = 'Win battles to earn coins and improve your global rank!',
  });

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF16A34A);

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: emerald,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.36),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Glossy lightbulb badge
                  const GlossyIconPod(
                    icon: Icons.lightbulb_rounded,
                    gradient: AppGlossyGradients.emerald,
                    color: emerald,
                    size: 46,
                    iconSize: 25,
                    circle: true,
                  ),
                  const SizedBox(width: 14),

                  // Message texts
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF047857),
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          message,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                            height: 1.3,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Glossy Vector Gold Coins + Sparkle
                  const SizedBox(
                    width: 60,
                    height: 46,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          left: 4,
                          child: GlossyIconPod(
                            icon: Icons.star_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: Color(0xFFF59E0B),
                            size: 32,
                            iconSize: 17,
                            circle: true,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GlossyIconPod(
                            icon: Icons.attach_money_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: Color(0xFFD97706),
                            size: 27,
                            iconSize: 16,
                            circle: true,
                          ),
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
