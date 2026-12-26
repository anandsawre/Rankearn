import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Glossy emerald porcelain hero banner for the Spin & Win screen:
/// - Soft emerald-tinted porcelain card with crisp white bevel border & sheen
/// - Glossy "LUCKY SPIN" badge pill + gradient "Spin the Wheel" headline
/// - Framed 3D cheering mascot with glossy border & fallback illustration
class SpinHeroBanner extends StatelessWidget {
  const SpinHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF00B96B),
        borderWidth: 2.0,
        topAlpha: 38,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Soft ambient glow orbs
            Positioned(
              top: -36,
              left: -28,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.85),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -44,
              right: 70,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF10B981).withValues(alpha: 0.14),
                      const Color(0xFF10B981).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.34),
            ),

            // Content Row
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
              child: Row(
                children: [
                  // Left: Badge + Headline + Subtitle
                  Expanded(
                    flex: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGlossyGradients.emerald,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.7),
                              width: 1.0,
                            ),
                            boxShadow: AppGlossyShadows.glow(
                              const Color(0xFF19960B),
                              blur: 8,
                              dy: 2,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 11,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'DAILY LUCKY SPIN',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                              height: 1.12,
                            ),
                            children: [
                              TextSpan(
                                text: 'Spin the ',
                                style: TextStyle(
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                              TextSpan(
                                text: 'Wheel',
                                style: TextStyle(color: Color(0xFF009D5B)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Win coins, rewards and more!',
                          style: TextStyle(
                            color: AppGlossyColors.navyBody,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Right: White-beveled Glossy Mascot Frame
                  Container(
                    height: 92,
                    width: 112,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white, width: 2.2),
                      boxShadow: AppGlossyShadows.glow(
                        const Color(0xFF00A86B),
                        blur: 14,
                        dy: 4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/spin_hero_mascot.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildFallbackMascot(),
                          ),
                          const GlossySheenOverlay(
                            heightFraction: 0.36,
                            opacity: 0.22,
                          ),
                        ],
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

  Widget _buildFallbackMascot() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFFE8FDF5), Color(0xFFA7F3D0)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 8,
            left: 10,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGlossyGradients.amber,
              ),
              child: const Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 10,
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(3.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGlossyGradients.amber,
              ),
              child: const Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 10,
              ),
            ),
          ),
          const Positioned(
            top: 8,
            right: 12,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF009D5B),
              size: 13,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const GlossyIconPod(
                icon: Icons.sentiment_very_satisfied_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF00A86B),
                size: 42,
                iconSize: 28,
                circle: true,
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF007E4A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'WINNER!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 8,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
