import 'package:flutter/material.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

/// TestPromoCard for the two bottom promotional cards ("Test Series" & "Create Your Own Test")
class TestPromoCard extends StatelessWidget {
  final String title;
  final String description;
  final String ctaText;
  final VoidCallback onCtaPressed;
  final bool
  isDarkPurple; // True for Test Series, false for Create Your Own Test

  const TestPromoCard({
    super.key,
    required this.title,
    required this.description,
    required this.ctaText,
    required this.onCtaPressed,
    this.isDarkPurple = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isDarkPurple) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF26105F), // Deep cosmic purple
              Color(0xFF4C1D95),
              Color(0xFF7C3AED),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.6,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x303B0764),
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.46, opacity: 0.22),
            ),
            // Decorative star sparkles
            Positioned(
              top: 10,
              right: 60,
              child: Icon(
                Icons.auto_awesome,
                size: 14,
                color: Colors.white.withAlpha(120),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 120,
              child: Icon(
                Icons.auto_awesome,
                size: 10,
                color: const Color(0xFFFFD633).withAlpha(140),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  // Golden Crown Icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD633).withAlpha(35),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.military_tech_rounded,
                        color: Color(0xFFFFD633),
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Title and Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withAlpha(210),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Yellow CTA Pill Button ("Explore →")
                  InkWell(
                    onTap: onCtaPressed,
                    borderRadius: AppRadii.borderPill,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD633),
                        borderRadius: AppRadii.borderPill,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ctaText,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF101A3A),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Color(0xFF101A3A),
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
      );
    }

    // Create Your Own Test Banner (Mint Green Theme)
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF0FDF8), Color(0xFFD1FAE5), Color(0xFFE6FFFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF10B981)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.34),
          ),
          // Plus decorations
          Positioned(
            top: 6,
            right: 80,
            child: Icon(
              Icons.add_rounded,
              size: 16,
              color: const Color(0xFF10B981).withAlpha(120),
            ),
          ),
          Positioned(
            bottom: 6,
            right: 18,
            child: Icon(
              Icons.auto_awesome,
              size: 12,
              color: const Color(0xFF10B981).withAlpha(100),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                // Glossy Emerald Document Squircle
                const GlossyIconPod(
                  icon: Icons.note_alt_outlined,
                  gradient: AppGlossyGradients.emerald,
                  color: Color(0xFF10B981),
                  size: 42,
                  iconSize: 22,
                  radius: 13,
                  showShadow: false,
                ),
                const SizedBox(width: 10),

                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // White CTA Pill Button ("Create →")
                InkWell(
                  onTap: onCtaPressed,
                  borderRadius: AppRadii.borderPill,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: AppGlossyDecorations.glossyButton(
                      color: const Color(0xFF10B981),
                      gradient: AppGlossyGradients.emerald,
                      radius: 20,
                      blur: 10,
                      dy: 3,
                      borderOpacity: 0.60,
                    ),
                    child: Text(
                      ctaText,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
