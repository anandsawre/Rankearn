import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Purple Tournament Hero Banner tokenized strictly with Centralized Design System
class TournamentHeroBanner extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback? onExploreTap;

  const TournamentHeroBanner({
    super.key,
    required this.isDesktop,
    this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.purple,
        borderRadius: AppRadii.contestHero,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.48),
          width: 1.6,
        ),
        boxShadow: AppGlossyShadows.glow(
          const Color(0xFF7D22E8),
          blur: 20,
          dy: 8,
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.contestHero,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Top glass sheen across hero banner
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.46,
                opacity: 0.28,
              ),
            ),

            // Background decorative circular patterns / glow
            Positioned(
              right: isDesktop ? 60 : 20,
              top: -20,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: isDesktop ? 120 : 50,
              bottom: -30,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.contestHeroGlow.withValues(alpha: 0.14),
                ),
              ),
            ),

            // Main Banner Content
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? AppSpacing.xxxl : 14,
                vertical: isDesktop ? 28 : 16,
              ),
              child: Row(
                children: [
                  // Left Text Section
                  Expanded(
                    flex: isDesktop ? 6 : 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Desktop Glossy Pill Tag
                        if (isDesktop) ...[
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppGlossyGradients.amber,
                              borderRadius: AppRadii.borderPill,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.72),
                                width: 1.2,
                              ),
                              boxShadow: AppGlossyShadows.glow(
                                const Color(0xFFF59E0B),
                                blur: 10,
                                dy: 3,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: AppRadii.borderPill,
                              child: Stack(
                                alignment: Alignment.center,
                                children: const [
                                  Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.50,
                                      opacity: 0.42,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 4.5,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.emoji_events_rounded,
                                          color: Color(0xFF4E2305),
                                          size: 14,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Mega Contests',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF4E2305),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Title
                        Text(
                          isDesktop ? 'All-India Mega Contests' : 'Contests',
                          style: (isDesktop
                                  ? AppTypography.contestHeroTitleDesktop
                                  : AppTypography.contestHeroTitleMobile)
                              .copyWith(
                            shadows: const [
                              Shadow(
                                color: Color(0x40000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),

                        // Subtitle
                        Text(
                          isDesktop
                              ? 'Compete with thousands of students and win cash prizes & certificates!'
                              : 'Compete, participate and win rewards.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isDesktop ? 13.5 : 11.5,
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 1.3,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: isDesktop ? 16 : 10),

                        // Glossy Gold Explore Button (Guaranteed zero overflow)
                        Material(
                          color: Colors.transparent,
                          borderRadius: AppRadii.borderPill,
                          child: InkWell(
                            onTap: onExploreTap,
                            borderRadius: AppRadii.borderPill,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: AppGlossyGradients.amber,
                                borderRadius: AppRadii.borderPill,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  width: 1.2,
                                ),
                                boxShadow: AppGlossyShadows.glow(
                                  const Color(0xFFF59E0B),
                                  blur: 10,
                                  dy: 3,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: AppRadii.borderPill,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Positioned.fill(
                                      child: GlossySheenOverlay(
                                        heightFraction: 0.50,
                                        opacity: 0.44,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isDesktop ? 18 : 13,
                                        vertical: isDesktop ? 9 : 6.5,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              isDesktop
                                                  ? 'Explore Contests'
                                                  : 'Explore',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: isDesktop ? 13 : 11.5,
                                                fontWeight: FontWeight.w900,
                                                color: const Color(0xFF4E2305),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 13.5,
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

                  const SizedBox(width: 10),

                  // Right 3D Trophy Graphic Section
                  Expanded(
                    flex: isDesktop ? 4 : 4,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: isDesktop ? 180 : 105,
                          maxHeight: isDesktop ? 140 : 95,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Soft gold glow behind trophy
                            Container(
                              width: isDesktop ? 110 : 70,
                              height: isDesktop ? 110 : 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.contestGold
                                        .withValues(alpha: 0.42),
                                    blurRadius: 28,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                'assets/images/tournaments_hero_illustration.jpg',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Image.asset(
                                  'assets/images/daily_tasks_trophy.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const GlossyIconPod(
                                    icon: Icons.emoji_events_rounded,
                                    gradient: AppGlossyGradients.amber,
                                    color: Color(0xFFF59E0B),
                                    size: 64,
                                    iconSize: 36,
                                    circle: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
