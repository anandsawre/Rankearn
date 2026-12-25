import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

/// ContinueLearningCard matching the Rankearn reference dashboard
class ContinueLearningCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress; // 0.0 to 1.0
  final String tag;
  final IconData? icon;
  final VoidCallback onContinue;
  final VoidCallback? onViewAll;

  const ContinueLearningCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.progress,
    this.tag = 'RRB Technician',
    this.icon,
    required this.onContinue,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glossy Section Header
        GlossySectionHeader(
          icon: Icons.play_arrow_rounded,
          gradient: AppGlossyGradients.purple,
          accentColor: AppColors.brandPurple,
          title: 'Continue Learning',
          actionLabel: onViewAll != null ? 'View All' : null,
          onAction: onViewAll,
        ),
        const SizedBox(height: 10),

        // Glossy Porcelain Card Container
        Container(
          width: double.infinity,
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 22,
            accent: const Color(0xFF10B981),
            topAlpha: 22,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // 1. Soft Halo Glow in Top Right
                Positioned(
                  top: -25,
                  right: -25,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF10B981).withAlpha(18),
                    ),
                  ),
                ),

                // 2. Concentric Arc Ring
                Positioned(
                  top: -35,
                  right: -35,
                  child: Container(
                    width: 115,
                    height: 115,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10B981).withAlpha(16),
                        width: 1.0,
                      ),
                    ),
                  ),
                ),

                // 3. Tech Dot-Matrix Grid
                Positioned(
                  right: 65,
                  top: 10,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(40, 24),
                      painter: _ContinueDotPainter(
                        color: const Color(0xFF10B981).withAlpha(30),
                      ),
                    ),
                  ),
                ),

                // 4. Faint Book/Play Watermark Icon in background
                Positioned(
                  right: 18,
                  bottom: -8,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.12,
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 64,
                        color: Color(0x2010B981),
                      ),
                    ),
                  ),
                ),

                // 5. Foreground Content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      // Glossy Emerald Thumbnail Box (matching play button)
                      Container(
                        width: 72,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.borderMd,
                          gradient: AppGlossyGradients.emerald,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.60),
                            width: 1.3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: AppRadii.borderMd,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.34,
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon ?? Icons.assignment_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x52052E16),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      tag,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title, Subtitle, Progress Bar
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
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppGlossyColors.navyBody,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: AppRadii.borderPill,
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: const Color(0xFFDFF4DB),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF32BF11),
                                      ),
                                      minHeight: 8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$percent%',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppGlossyColors.navyHeading,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Glossy Gradient Play Button
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onContinue,
                          customBorder: const CircleBorder(),
                          child: ClipOval(
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGlossyGradients.emerald,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.60),
                                  width: 1.4,
                                ),
                                boxShadow: AppGlossyShadows.glow(
                                  const Color(0xFF16870A),
                                  blur: 10,
                                  dy: 4,
                                ),
                              ),
                              child: const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(
                                    child: GlossySheenOverlay(opacity: 0.40),
                                  ),
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 28,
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
        ),
      ],
    );
  }
}

/// CustomPainter for rendering subtle dot matrix grid on Continue Learning card
class _ContinueDotPainter extends CustomPainter {
  final Color color;

  const _ContinueDotPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 8.0;
    const dotRadius = 1.0;
    const cols = 5;
    const rows = 3;
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawCircle(
          Offset(c * spacing, r * spacing),
          dotRadius,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ContinueDotPainter oldDelegate) =>
      oldDelegate.color != color;
}
