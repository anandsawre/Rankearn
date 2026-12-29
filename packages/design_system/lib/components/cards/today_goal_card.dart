import 'package:flutter/material.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

/// TodayGoalCard matching the Rankearn reference dashboard
class TodayGoalCard extends StatelessWidget {
  final int completed;
  final int target;
  final String? subtitle;
  final String unitLabel;
  final VoidCallback onTap;

  final Color accentColor;

  const TodayGoalCard({
    super.key,
    required this.completed,
    required this.target,
    this.subtitle,
    this.unitLabel = 'Tests',
    required this.onTap,
    this.accentColor = const Color(0xFF10B981),
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (completed / target).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accentColor,
        borderWidth: 1.8,
        topAlpha: 24,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // 0. Top-half glossy glass dome sheen
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.44,
                opacity: 0.46,
              ),
            ),

            // 1. Soft Halo Glow in Top Right
            Positioned(
              top: -25,
              right: -25,
              child: IgnorePointer(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withAlpha(20),
                  ),
                ),
              ),
            ),

            // 2. Concentric Arc Ring
            Positioned(
              top: -35,
              right: -35,
              child: IgnorePointer(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accentColor.withAlpha(18),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            ),

            // 3. Dot-Matrix Tech Grid
            Positioned(
              right: 28,
              top: 10,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size(40, 24),
                  painter: _CardMiniDotPainter(color: accentColor.withAlpha(35)),
                ),
              ),
            ),

            // 4. Faint Target Bullseye Watermark Icon
            Positioned(
              right: 18,
              bottom: -8,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -0.12,
                  child: Icon(
                    Icons.track_changes_rounded,
                    size: 64,
                    color: accentColor.withAlpha(20),
                  ),
                ),
              ),
            ),

            // 5. Foreground Content
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                hoverColor: accentColor.withValues(alpha: 0.04),
                splashColor: accentColor.withValues(alpha: 0.10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Circular Glossy Icon Pod (matches app-wide icon style)
                      GlossyIconPod(
                        icon: Icons.track_changes_rounded,
                        gradient:
                            AppGlossyGradients.glossyFromColor(accentColor),
                        color: accentColor,
                        size: 52,
                        iconSize: 28,
                        circle: true,
                      ),
                      const SizedBox(width: 12),

                      // Goal Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    "Today's Goal",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppGlossyColors.navyBody,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFFFFFF),
                                        Color(0xFFF1F5FF),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            accentColor.withValues(alpha: 0.18),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: accentColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 18.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppGlossyColors.navyHeading,
                                  letterSpacing: -0.3,
                                  fontFamily: 'Inter',
                                ),
                                children: [
                                  TextSpan(text: '$completed/$target '),
                                  TextSpan(
                                    text: unitLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppGlossyColors.navyBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Glossy 3D Progress Bar
                            Container(
                              height: 10,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.12),
                                borderRadius: AppRadii.borderPill,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 0.9,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x101E293B),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.centerLeft,
                              child: progress > 0
                                  ? FractionallySizedBox(
                                      widthFactor: progress,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: AppGlossyGradients
                                              .glossyFromColor(accentColor),
                                          borderRadius: AppRadii.borderPill,
                                          boxShadow: AppGlossyShadows.glow(
                                            accentColor,
                                            blur: 6,
                                            dy: 0,
                                          ),
                                        ),
                                        child: const GlossySheenOverlay(
                                          heightFraction: 0.50,
                                          opacity: 0.45,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle ??
                                  'Complete $target tests today to earn 50 coins!',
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
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter for rendering subtle dot matrix grid on cards
class _CardMiniDotPainter extends CustomPainter {
  final Color color;

  const _CardMiniDotPainter({required this.color});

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
  bool shouldRepaint(covariant _CardMiniDotPainter oldDelegate) =>
      oldDelegate.color != color;
}
