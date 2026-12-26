import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Pixel-faithful Flutter port of the 1560 × 520 "All-India Mega Contests"
/// pure-vector HTML/SVG banner, fully responsive on both desktop & mobile.
///
/// Desktop (`>= 740px` available width): renders the exact 1560 × 520 (3:1)
/// artboard scaled cleanly via `FittedBox`, guaranteeing zero overflow and
/// identical proportions at every desktop viewport width.
/// Mobile (`< 740px` available width): renders a compact stacked layout using
/// the exact same gradients, waves, skewed hot-pink pill, golden CTA button,
/// vector golden trophy + podium, and 3 tilted 3D-extruded feature cards.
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : (isDesktop ? 1040.0 : 360.0);

        final usePanoramic = maxW >= 740;
        final radiusValue = usePanoramic ? 24.0 : 20.0;
        final radius = BorderRadius.circular(radiusValue);

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x30581AB2),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
              BoxShadow(
                color: Color(0x14581AB2),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: usePanoramic
                ? AspectRatio(
                    aspectRatio: 1560 / 420,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 1560,
                        height: 420,
                        child: _PanoramicArtboard(onExploreTap: onExploreTap),
                      ),
                    ),
                  )
                : _MobileContestBanner(
                    maxW: maxW,
                    onExploreTap: onExploreTap,
                  ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// DESKTOP: Slimmer Locked 1560 × 420 Artboard (Zero Element Shift/Overflow)
// =============================================================================
class _PanoramicArtboard extends StatelessWidget {
  final VoidCallback? onExploreTap;

  const _PanoramicArtboard({this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // Layer 1: Backdrop, light shafts, bokeh, sunburst & halftone dots
        const Positioned.fill(
          child: CustomPaint(
            painter: _BackdropSvgPainter(),
          ),
        ),

        // Layer 2: Left Indian Student Cutout with soft royal-purple contour shadow
        Positioned(
          left: -50,
          bottom: 12,
          width: 434,
          height: 406,
          child: IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Blurred purple alpha-silhouette drop shadow (matches SVG feDropShadow)
                Transform.translate(
                  offset: const Offset(6, 8),
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Image.asset(
                      'assets/images/hero_student_cutout.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      color: const Color(0xFF4E1894).withValues(alpha: 0.38),
                      colorBlendMode: BlendMode.srcIn,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                // Crisp foreground student portrait
                Image.asset(
                  'assets/images/hero_student_cutout.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),

        // Layer 3: Full-width bottom violet silk wave + corner triple ribbons
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _WavesAndRibbonsPainter(),
            ),
          ),
        ),

        // Layer 4: Right Giant 3D Golden Trophy + Laurels + Purple Podium
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _TrophyAndPodiumPainter(),
            ),
          ),
        ),

        // Layer 5: Center Typography Stack (locked inside 1560×420)
        // Floating white "MEGA CONTESTS" pill
        const Positioned(
          left: 334,
          top: 20,
          width: 288,
          height: 55,
          child: _MegaContestsBadge(scale: 0.86),
        ),

        // 3 crisp white motion burst dashes hugging top-right corner of "Contests"
        const Positioned(
          left: 992,
          top: 38,
          width: 68,
          height: 48,
          child: IgnorePointer(
            child: CustomPaint(painter: _BurstDashesPainter()),
          ),
        ),

        // Bold italic deep-navy "All-India Mega"
        const Positioned(
          left: 318,
          top: 88,
          width: 400,
          height: 70,
          child: Align(
            alignment: Alignment.centerRight,
            child: _HeavySegoeText(
              text: 'All-India Mega',
              fontSize: 49,
              color: Color(0xFF0E0A42),
              letterSpacing: -0.9,
              extraStroke: 1.6,
            ),
          ),
        ),

        // Skewed glossy hot-pink capsule behind bold italic white "Contests"
        const Positioned(
          left: 730,
          top: 80,
          width: 300,
          height: 80,
          child: _HotPinkContestsPill(fontSize: 49),
        ),

        // Curved golden-yellow brush underline beneath "Contests"
        const Positioned(
          left: 740,
          top: 162,
          width: 262,
          height: 14,
          child: IgnorePointer(
            child: CustomPaint(painter: _GoldBrushUnderlinePainter()),
          ),
        ),

        // Two-line bold subtitle copy
        const Positioned(
          left: 356,
          top: 186,
          width: 556,
          child: Text(
            'Compete with thousands of students and\nwin coins, prizes & certificates!',
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 22.8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF161042),
              letterSpacing: -0.3,
              height: 1.26,
            ),
          ),
        ),

        // Giant glossy 3D golden CTA Button (uniformly scaled for crisp lock)
        Positioned(
          left: 416,
          top: 264,
          width: 448,
          height: 105,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 480,
              height: 113,
              child: _GoldenExploreButton(
                scale: 1.0,
                onTap: onExploreTap,
              ),
            ),
          ),
        ),

        // Layer 6: Three tilted 3D-extruded glossy feature cards (locked via FittedBox)
        Positioned(
          left: 970,
          top: 198,
          width: 158,
          height: 186,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 170,
              height: 206,
              child: _FeatureCard3D(
                line1: 'Compete',
                line2: 'Live',
                skewDeg: -5.5,
                faceColors: const [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFEEF6),
                  Color(0xFFFFC4DF),
                ],
                edgeColors: const [Color(0xFFFF7AB8), Color(0xFFF22985), Color(0xFFC4085C)],
                sqColors: const [Color(0xFFFF6EB6), Color(0xFFF0147F), Color(0xFFB80458)],
                sqStroke: const Color(0xFFFFAAD4),
                icon: Icons.groups_rounded,
                onTap: onExploreTap,
              ),
            ),
          ),
        ),
        Positioned(
          left: 1152,
          top: 198,
          width: 158,
          height: 186,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 170,
              height: 206,
              child: _FeatureCard3D(
                line1: 'Win',
                line2: 'Rewards',
                skewDeg: -1.4,
                faceColors: const [
                  Color(0xFFFFFFFF),
                  Color(0xFFEAF6FF),
                  Color(0xFFB8DDFF),
                ],
                edgeColors: const [Color(0xFF7EC4FF), Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                sqColors: const [Color(0xFFFFE347), Color(0xFFFF9408), Color(0xFFDB5000)],
                sqStroke: const Color(0xFFFFE880),
                icon: Icons.card_giftcard_rounded,
                onTap: onExploreTap,
              ),
            ),
          ),
        ),
        Positioned(
          left: 1334,
          top: 198,
          width: 162,
          height: 186,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 174,
              height: 206,
              child: _FeatureCard3D(
                line1: 'Get',
                line2: 'Certificates',
                skewDeg: 2.2,
                faceColors: const [
                  Color(0xFFFFFEF5),
                  Color(0xFFFFF4C4),
                  Color(0xFFFFE082),
                ],
                edgeColors: const [Color(0xFFFFD54F), Color(0xFFF59E0B), Color(0xFFC26200)],
                sqColors: const [Color(0xFFFFEA4D), Color(0xFFF79F00), Color(0xFFCF6400)],
                sqStroke: const Color(0xFFFFF09C),
                icon: Icons.card_membership_rounded,
                onTap: onExploreTap,
              ),
            ),
          ),
        ),

        // Crisp glossy inner white frame border
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.72),
                  width: 2.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// MOBILE & NARROW TABLET (< 740px): Exact Same Visual System, Compact & Crisp
// =============================================================================
class _MobileContestBanner extends StatelessWidget {
  final double maxW;
  final VoidCallback? onExploreTap;

  const _MobileContestBanner({required this.maxW, this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    // Match Home tab HeroPromoBanner mobile height rule strictly (174px < 420px).
    final isCompact = maxW < 420;
    final aspectHeight = maxW * (420 / 1560);
    final bannerHeight =
        isCompact && aspectHeight < 174.0 ? 174.0 : aspectHeight;
    final virtualHeight = (1560.0 * bannerHeight / maxW).clamp(420.0, 960.0);
    final extra = (virtualHeight - 420.0).clamp(0.0, 540.0);
    final t = (extra / 240.0).clamp(0.0, 1.0);

    // Vertically spread elements evenly across virtualHeight just like Home tab.
    final cardsBottom = virtualHeight * 0.085 + 12 * t;
    final cardsTop = virtualHeight - cardsBottom - 186;
    final studentHeight = (virtualHeight * 0.96).clamp(404.0, 620.0);
    final studentWidth = studentHeight * (1297 / 1213) * 0.88;
    final studentLeft = -42.0 - 18.0 * t;

    return SizedBox(
      height: bannerHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed pastel lavender-to-violet gradient & silk waves
          const RepaintBoundary(
            child: CustomPaint(
              painter: _BackdropSvgPainter(isCompact: true),
            ),
          ),
          const RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WavesAndRibbonsPainter(isCompact: true),
              ),
            ),
          ),

          // Exact desktop composition scaled proportionally across 1560 × virtualHeight
          FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.center,
            child: SizedBox(
              width: 1560,
              height: virtualHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Subtle sunburst halo behind trophy + halftone dots
                  Positioned(
                    right: 100,
                    top: (cardsTop - 385).clamp(0.0, virtualHeight),
                    width: 420,
                    height: 360,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFFFFF8D6).withValues(alpha: 0.92),
                              const Color(0xFFFFE4F5).withValues(alpha: 0.62),
                              const Color(0xFFD894FF).withValues(alpha: 0.24),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.34, 0.66, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Left Student Cutout (Rankearn notebook) with soft purple
                  // contour shadow & gentle right-edge alpha fade (same as Home tab)
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 440 + 24 * t,
                    height: virtualHeight,
                    child: ClipRect(
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white,
                            Colors.white,
                            Color(0x00FFFFFF),
                          ],
                          stops: [0.0, 0.86, 1.0],
                        ).createShader(bounds),
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned(
                              left: studentLeft,
                              bottom: 10 + 14 * t,
                              width: studentWidth,
                              height: studentHeight,
                              child: IgnorePointer(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Transform.translate(
                                      offset: const Offset(6, 8),
                                      child: ImageFiltered(
                                        imageFilter: ui.ImageFilter.blur(
                                          sigmaX: 12,
                                          sigmaY: 12,
                                        ),
                                        child: Image.asset(
                                          'assets/images/hero_student_cutout.png',
                                          fit: BoxFit.contain,
                                          alignment: Alignment.bottomCenter,
                                          color: const Color(0xFF4E1894)
                                              .withValues(alpha: 0.38),
                                          colorBlendMode: BlendMode.srcIn,
                                          errorBuilder: (_, _, _) =>
                                              const SizedBox.shrink(),
                                        ),
                                      ),
                                    ),
                                    Image.asset(
                                      'assets/images/hero_student_cutout.png',
                                      fit: BoxFit.contain,
                                      alignment: Alignment.bottomCenter,
                                      filterQuality: FilterQuality.medium,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Foreground bottom-left diagonal triple ribbons (Purple/Gold/Pink)
                  const Positioned(
                    left: 0,
                    bottom: 0,
                    width: 280,
                    height: 124,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _MobileCornerRibbonPainter(),
                      ),
                    ),
                  ),

                  // 4. Right Giant 3D Golden Trophy + Laurels + Purple Dome Podium
                  Positioned(
                    left: 995,
                    top: (cardsTop - 350 - 20 * t).clamp(8.0, virtualHeight),
                    width: 480,
                    height: 410,
                    child: const IgnorePointer(
                      child: CustomPaint(
                        painter: _MobileSceneTrophyPainter(),
                      ),
                    ),
                  ),

                  // 5. Center Copy Stack (evenly spaced across virtualHeight)
                  Positioned(
                    left: 336,
                    top: 16 + 18 * t,
                    width: 618,
                    bottom: 24 + 34 * t,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 660,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Floating white "MEGA CONTESTS" pill
                            _MegaContestsBadge(scale: 0.86 + 0.14 * t),
                            SizedBox(height: 14 + 20 * t),

                            // Bold italic "All-India Mega" + skewed hot-pink "Contests" pill
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _HeavySegoeText(
                                  text: 'All-India Mega ',
                                  fontSize: 49 + 5 * t,
                                  color: const Color(0xFF0E0A42),
                                  letterSpacing: -0.9,
                                  extraStroke: 1.6,
                                ),
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    const Positioned(
                                      right: -34,
                                      top: -36,
                                      child: CustomPaint(
                                        size: Size(68, 48),
                                        painter: _BurstDashesPainter(),
                                      ),
                                    ),
                                    const Positioned(
                                      left: 6,
                                      right: 6,
                                      bottom: -14,
                                      child: CustomPaint(
                                        size: Size.fromHeight(14),
                                        painter: _GoldBrushUnderlinePainter(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 80 + 10 * t,
                                      child: _HotPinkContestsPill(
                                        fontSize: 49 + 4 * t,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 18 + 20 * t),

                            // Two-line crisp bold subtitle
                            Text(
                              'Compete with thousands of students and\nwin coins, prizes & certificates!',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 23.0 + 6.0 * t,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF161042),
                                letterSpacing: -0.3,
                                height: 1.24,
                              ),
                            ),
                            SizedBox(height: 22 + 24 * t),

                            // Glossy 3D golden CTA button
                            SizedBox(
                              width: 458 + 38 * t,
                              height: 108 + 10 * t,
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: SizedBox(
                                  width: 480,
                                  height: 113,
                                  child: _GoldenExploreButton(
                                    scale: 1.0,
                                    onTap: onExploreTap,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 6. Right 3 Tilted 3D-Extruded Pastel Feature Cards
                  Positioned(
                    left: 970,
                    top: cardsTop,
                    width: 158,
                    height: 186,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 170,
                        height: 206,
                        child: _FeatureCard3D(
                          line1: 'Compete',
                          line2: 'Live',
                          skewDeg: -5.5,
                          faceColors: const [
                            Color(0xFFFFFFFF),
                            Color(0xFFFFEEF6),
                            Color(0xFFFFC4DF),
                          ],
                          edgeColors: const [
                            Color(0xFFFF7AB8),
                            Color(0xFFF22985),
                            Color(0xFFC4085C),
                          ],
                          sqColors: const [
                            Color(0xFFFF6EB6),
                            Color(0xFFF0147F),
                            Color(0xFFB80458),
                          ],
                          sqStroke: const Color(0xFFFFAAD4),
                          icon: Icons.groups_rounded,
                          onTap: onExploreTap,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 1152,
                    top: cardsTop,
                    width: 158,
                    height: 186,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 170,
                        height: 206,
                        child: _FeatureCard3D(
                          line1: 'Win',
                          line2: 'Rewards',
                          skewDeg: -1.4,
                          faceColors: const [
                            Color(0xFFFFFFFF),
                            Color(0xFFEAF6FF),
                            Color(0xFFB8DDFF),
                          ],
                          edgeColors: const [
                            Color(0xFF7EC4FF),
                            Color(0xFF3B82F6),
                            Color(0xFF1D4ED8),
                          ],
                          sqColors: const [
                            Color(0xFFFFE347),
                            Color(0xFFFF9408),
                            Color(0xFFDB5000),
                          ],
                          sqStroke: const Color(0xFFFFE880),
                          icon: Icons.card_giftcard_rounded,
                          onTap: onExploreTap,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 1334,
                    top: cardsTop,
                    width: 162,
                    height: 186,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 174,
                        height: 206,
                        child: _FeatureCard3D(
                          line1: 'Get',
                          line2: 'Certificates',
                          skewDeg: 2.2,
                          faceColors: const [
                            Color(0xFFFFFEF5),
                            Color(0xFFFFF4C4),
                            Color(0xFFFFE082),
                          ],
                          edgeColors: const [
                            Color(0xFFFFD54F),
                            Color(0xFFF59E0B),
                            Color(0xFFC26200),
                          ],
                          sqColors: const [
                            Color(0xFFFFEA4D),
                            Color(0xFFF79F00),
                            Color(0xFFCF6400),
                          ],
                          sqStroke: const Color(0xFFFFF09C),
                          icon: Icons.card_membership_rounded,
                          onTap: onExploreTap,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Crisp inner white glass rim
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.72),
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileCornerRibbonPainter extends CustomPainter {
  const _MobileCornerRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(-4, 0)
        ..lineTo(w, h)
        ..lineTo(-4, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9333EA), Color(0xFF7E1CE8), Color(0xFF580EC4)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, h * 0.28)
        ..lineTo(w * 0.82, h)
        ..lineTo(-4, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF24A), Color(0xFFFFCF0D), Color(0xFFFF9900)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, h * 0.62)
        ..lineTo(w * 0.45, h)
        ..lineTo(-4, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE014E8), Color(0xFFF01092), Color(0xFFBF0662)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _MobileCornerRibbonPainter oldDelegate) => false;
}

class _MobileSceneTrophyPainter extends CustomPainter {
  const _MobileSceneTrophyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.50, size.height * 0.54);
    canvas.scale(1.18);
    canvas.translate(-1272, -138);
    _paintTrophyScene(canvas, 1272, 118, 1.62, showPodium: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MobileSceneTrophyPainter oldDelegate) => false;
}

// =============================================================================
// SHARED UI COMPONENTS (Exact HTML Gradients, Skew, Shadows & Highlights)
// =============================================================================
class _MegaContestsBadge extends StatelessWidget {
  final double scale;

  const _MegaContestsBadge({required this.scale});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      height: 64 * s,
      padding: EdgeInsets.symmetric(horizontal: 20 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32 * s),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.98),
          width: 2 * s,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6622B8).withValues(alpha: 0.16),
            blurRadius: 18 * s,
            offset: Offset(0, 8 * s),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events_rounded,
            size: 32 * s,
            color: const Color(0xFFF5A200),
          ),
          SizedBox(width: 9 * s),
          Text(
            'MEGA CONTESTS',
            style: TextStyle(
              fontSize: 25.5 * s,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF170E4A),
              letterSpacing: -0.2 * s,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeavySegoeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double letterSpacing;
  final double extraStroke;

  const _HeavySegoeText({
    required this.text,
    required this.fontSize,
    required this.color,
    this.letterSpacing = 0,
    this.extraStroke = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: letterSpacing,
            height: 1.0,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = extraStroke
              ..strokeJoin = StrokeJoin.round
              ..color = color,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            color: color,
            letterSpacing: letterSpacing,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

class _HotPinkContestsPill extends StatelessWidget {
  final double fontSize;

  const _HotPinkContestsPill({required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..rotateZ(-1.5 * math.pi / 180)
        ..multiply(Matrix4.skewX(-6.0 * math.pi / 180)),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFF2994),
              Color(0xFFEB0A7C),
              Color(0xFFC90364),
            ],
          ),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: const Color(0xFFFF88CB),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFB8045F).withValues(alpha: 0.34),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(38),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Smooth upper gloss crescent hugging the pill rim
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 36,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.30),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 0, 30, 8),
                child: _HeavySegoeText(
                  text: 'Contests',
                  fontSize: fontSize,
                  color: Colors.white,
                  letterSpacing: -0.8,
                  extraStroke: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldenExploreButton extends StatelessWidget {
  final double scale;
  final VoidCallback? onTap;

  const _GoldenExploreButton({required this.scale, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(52),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(52),
        child: Center(
          child: Container(
            height: 104,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFF55C),
                  Color(0xFFFFD512),
                  Color(0xFFFFA900),
                  Color(0xFFFF8C00),
                ],
                stops: [0.0, 0.30, 0.76, 1.0],
              ),
              borderRadius: BorderRadius.circular(52),
              border: Border.all(
                color: const Color(0xFFFFF7CF),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE07A00).withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(48),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Translucent top specular dome sheen
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 2,
                    height: 36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(36),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.40),
                            Colors.white.withValues(alpha: 0.02),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Label + Right glossy 3D purple circular arrow disc
                  Padding(
                    padding: const EdgeInsets.only(left: 42, right: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Explore Contests',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF120C3A),
                            letterSpacing: -0.7,
                            height: 1.0,
                          ),
                        ),
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFC854FF),
                                Color(0xFF8719EB),
                                Color(0xFF4E04B8),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white,
                              width: 3.4,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x4D4E04B8),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 42,
                            color: Colors.white,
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
      ),
    );
  }
}

class _FeatureCard3D extends StatelessWidget {
  final String line1;
  final String line2;
  final double skewDeg;
  final List<Color> faceColors;
  final List<Color> edgeColors;
  final List<Color> sqColors;
  final Color sqStroke;
  final IconData icon;
  final VoidCallback? onTap;

  const _FeatureCard3D({
    required this.line1,
    required this.line2,
    required this.skewDeg,
    required this.faceColors,
    required this.edgeColors,
    required this.sqColors,
    required this.sqStroke,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.skewX(skewDeg * math.pi / 180),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Thick colored 3D extruded bevel block underneath
            Positioned(
              left: -4,
              right: -4,
              top: 10,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: edgeColors,
                  ),
                  borderRadius: BorderRadius.circular(31),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B0799).withValues(alpha: 0.28),
                      blurRadius: 22,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
              ),
            ),
            // Main glossy pastel rounded front face
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 196,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 18, 10, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: faceColors,
                  ),
                  borderRadius: BorderRadius.circular(29),
                  border: Border.all(
                    color: Colors.white,
                    width: 3.2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Floating Glossy 3D Colored Squircle Icon Box
                    SizedBox(
                      width: 86,
                      height: 92,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 6,
                            bottom: 0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: edgeColors),
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: 86,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: sqColors,
                                ),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: sqStroke,
                                  width: 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1E0B4A)
                                        .withValues(alpha: 0.24),
                                    blurRadius: 12,
                                    offset: const Offset(0, 7),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      left: 6,
                                      right: 6,
                                      top: 3,
                                      height: 30,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.white
                                                  .withValues(alpha: 0.36),
                                              Colors.white
                                                  .withValues(alpha: 0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      icon,
                                      size: 46,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Crisp bold 2-line label
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          line1,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 24.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF120C3A),
                            letterSpacing: -0.5,
                            height: 1.05,
                          ),
                        ),
                        Text(
                          line2,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: line2.length > 10 ? 21.5 : 24.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF120C3A),
                            letterSpacing: -0.5,
                            height: 1.08,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTERS: Exact HTML/SVG Vector Geometry & Gradients
// =============================================================================
class _BackdropSvgPainter extends CustomPainter {
  final bool isCompact;

  const _BackdropSvgPainter({this.isCompact = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    // 1. bgBaseGrad
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.0, -0.7),
          end: Alignment(1.0, -0.4),
          colors: [
            Color(0xFFC993FF),
            Color(0xFFE9C8FF),
            Color(0xFFF9F2FF),
            Color(0xFFF6ECFF),
            Color(0xFFC894FF),
            Color(0xFF8724F5),
          ],
          stops: [0.0, 0.18, 0.40, 0.62, 0.79, 1.0],
        ).createShader(rect),
    );

    // 2. bgLeftGlow
    final lgCenter = Offset(w * 0.10, h * 0.22);
    final lgR = w * 0.36;
    canvas.drawCircle(
      lgCenter,
      lgR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFC166FF).withValues(alpha: 0.72),
            const Color(0xFFE1A8FF).withValues(alpha: 0.28),
            Colors.transparent,
          ],
          stops: const [0.0, 0.54, 1.0],
        ).createShader(Rect.fromCircle(center: lgCenter, radius: lgR)),
    );

    // 3. bgCenterAiry
    final caCenter = Offset(w * 0.44, h * 0.40);
    final caR = w * 0.40;
    canvas.drawCircle(
      caCenter,
      caR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.92),
            const Color(0xFFFAF5FF).withValues(alpha: 0.54),
            Colors.transparent,
          ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(Rect.fromCircle(center: caCenter, radius: caR)),
    );

    // 4. bgRightViolet
    final rvCenter = Offset(w * 0.84, h * 0.32);
    final rvR = w * 0.34;
    canvas.drawCircle(
      rvCenter,
      rvR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF9E3AFF).withValues(alpha: 0.78),
            const Color(0xFF7C1CF0).withValues(alpha: 0.46),
            Colors.transparent,
          ],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(Rect.fromCircle(center: rvCenter, radius: rvR)),
    );

    // 5. Sweeping silky white light beams
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.115, 0)
        ..lineTo(w * 0.36, 0)
        ..quadraticBezierTo(w * 0.275, h * 0.42, w * 0.128, h)
        ..lineTo(0, h)
        ..quadraticBezierTo(w * 0.07, h * 0.46, w * 0.115, 0)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.564, 0)
        ..lineTo(w * 0.756, 0)
        ..quadraticBezierTo(w * 0.692, h * 0.40, w * 0.59, h)
        ..lineTo(w * 0.423, h)
        ..quadraticBezierTo(w * 0.506, h * 0.42, w * 0.564, 0)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    if (!isCompact) {
      // 6. Radiant sunburst rays fanning behind giant golden trophy (1272, 126)
      final sunC = Offset(w * (1272 / 1560), h * (126 / 520));
      final sunR = 226.0 * (h / 520);
      canvas.drawCircle(
        sunC,
        sunR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFF8D6).withValues(alpha: 0.96),
              const Color(0xFFFFE4F5).withValues(alpha: 0.72),
              const Color(0xFFD894FF).withValues(alpha: 0.34),
              Colors.transparent,
            ],
            stops: const [0.0, 0.30, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: sunC, radius: sunR)),
      );
      canvas.save();
      canvas.translate(sunC.dx, sunC.dy);
      final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.24);
      const rays = [
        [-92.0, -240.0, -26.0, -240.0],
        [32.0, -240.0, 104.0, -240.0],
        [140.0, -210.0, 215.0, -140.0],
        [240.0, -58.0, 240.0, 14.0],
        [-230.0, -116.0, -170.0, -190.0],
        [-250.0, 20.0, -240.0, -42.0],
      ];
      for (final r in rays) {
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(r[0], r[1])
            ..lineTo(r[2], r[3])
            ..close(),
          rayPaint,
        );
      }
      canvas.restore();

      // 7. Halftone dot sprinkle top-left
      const tlDots = [
        [20.0, 22.0, 4.5, 0.72],
        [44.0, 18.0, 3.2, 0.56],
        [70.0, 24.0, 2.5, 0.42],
        [18.0, 46.0, 3.5, 0.60],
        [42.0, 42.0, 4.8, 0.85],
        [66.0, 48.0, 3.4, 0.55],
        [90.0, 44.0, 2.2, 0.35],
        [26.0, 72.0, 2.8, 0.50],
        [52.0, 68.0, 4.0, 0.68],
        [76.0, 74.0, 2.4, 0.38],
        [34.0, 96.0, 2.2, 0.35],
        [58.0, 94.0, 3.2, 0.52],
      ];
      for (final d in tlDots) {
        canvas.drawCircle(
          Offset(d[0], d[1]),
          d[2],
          Paint()..color = Colors.white.withValues(alpha: d[3]),
        );
      }

      // 8. Right-edge crisp vertical 3x6 translucent white rounded-squares grid
      for (int row = 0; row < 6; row++) {
        for (int col = 0; col < 3; col++) {
          final x = 1492.0 + col * 22.0;
          final y = 104.0 + row * 22.0;
          final op = 0.18 + (col * 0.14) + ((row == 2 || row == 3) ? 0.16 : 0.0);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, 7.5, 7.5),
              const Radius.circular(2.2),
            ),
            Paint()..color = Colors.white.withValues(alpha: op.clamp(0.0, 1.0)),
          );
        }
      }
    } else {
      // Mobile: render identical sunburst rays, top-left sparkle dots,
      // and right-edge 3x6 halftone grid scaled proportionally to mobile size.
      final sx = w / 1560.0;
      final sy = h / 420.0;

      // 6. Radiant sunburst rays fanning behind mobile golden trophy
      final sunC = Offset(w * 0.79, h * 0.38);
      final sunR = h * 0.62;
      canvas.drawCircle(
        sunC,
        sunR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFF8D6).withValues(alpha: 0.90),
              const Color(0xFFFFE4F5).withValues(alpha: 0.62),
              const Color(0xFFD894FF).withValues(alpha: 0.28),
              Colors.transparent,
            ],
            stops: const [0.0, 0.30, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: sunC, radius: sunR)),
      );
      canvas.save();
      canvas.translate(sunC.dx, sunC.dy);
      final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.24);
      const rays = [
        [-92.0, -240.0, -26.0, -240.0],
        [32.0, -240.0, 104.0, -240.0],
        [140.0, -210.0, 215.0, -140.0],
        [240.0, -58.0, 240.0, 14.0],
        [-230.0, -116.0, -170.0, -190.0],
        [-250.0, 20.0, -240.0, -42.0],
      ];
      for (final r in rays) {
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(r[0] * sx * 1.1, r[1] * sy * 0.95)
            ..lineTo(r[2] * sx * 1.1, r[3] * sy * 0.95)
            ..close(),
          rayPaint,
        );
      }
      canvas.restore();

      // 7. Halftone dot sprinkle top-left
      const tlDots = [
        [20.0, 22.0, 4.5, 0.72],
        [44.0, 18.0, 3.2, 0.56],
        [70.0, 24.0, 2.5, 0.42],
        [18.0, 46.0, 3.5, 0.60],
        [42.0, 42.0, 4.8, 0.85],
        [66.0, 48.0, 3.4, 0.55],
        [90.0, 44.0, 2.2, 0.35],
        [26.0, 72.0, 2.8, 0.50],
        [52.0, 68.0, 4.0, 0.68],
        [76.0, 74.0, 2.4, 0.38],
        [34.0, 96.0, 2.2, 0.35],
        [58.0, 94.0, 3.2, 0.52],
      ];
      for (final d in tlDots) {
        canvas.drawCircle(
          Offset(d[0] * sx * 1.4, d[1] * sy * 1.1),
          (d[2] * sx * 1.6).clamp(1.2, 3.0),
          Paint()..color = Colors.white.withValues(alpha: d[3]),
        );
      }

      // 8. Right-edge crisp vertical 3x6 translucent white rounded-squares grid
      for (int row = 0; row < 6; row++) {
        for (int col = 0; col < 3; col++) {
          final x = w - (24.0 - col * 7.5);
          final y = h * 0.20 + row * (h * 0.068);
          final op = 0.18 + (col * 0.14) + ((row == 2 || row == 3) ? 0.16 : 0.0);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, 3.2, 3.2),
              const Radius.circular(1.0),
            ),
            Paint()..color = Colors.white.withValues(alpha: op.clamp(0.0, 1.0)),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropSvgPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _WavesAndRibbonsPainter extends CustomPainter {
  final bool isCompact;

  const _WavesAndRibbonsPainter({this.isCompact = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (isCompact) {
      // Mobile: exact same double-layered undulating violet silk wave, specular
      // crest line, and white flare glint as desktop (corner ribbon is drawn in
      // front of the student inside _MobileContestBanner).
      final sx = w / 1560.0;
      final sy = h / 420.0;

      canvas.drawPath(
        Path()
          ..moveTo(0, 380 * sy)
          ..quadraticBezierTo(170 * sx, 350 * sy, 340 * sx, 383 * sy)
          ..quadraticBezierTo(520 * sx, 416 * sy, 700 * sx, 381 * sy)
          ..quadraticBezierTo(880 * sx, 348 * sy, 1060 * sx, 385 * sy)
          ..quadraticBezierTo(1200 * sx, 405 * sy, 1340 * sx, 374 * sy)
          ..quadraticBezierTo(1450 * sx, 358 * sy, w, 382 * sy)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = const Color(0xFFC084FC).withValues(alpha: 0.34),
      );

      canvas.drawPath(
        Path()
          ..moveTo(0, 392 * sy)
          ..quadraticBezierTo(175 * sx, 366 * sy, 355 * sx, 394 * sy)
          ..quadraticBezierTo(535 * sx, 422 * sy, 720 * sx, 394 * sy)
          ..quadraticBezierTo(900 * sx, 366 * sy, 1075 * sx, 397 * sy)
          ..quadraticBezierTo(1205 * sx, 415 * sy, 1335 * sx, 386 * sy)
          ..quadraticBezierTo(1450 * sx, 372 * sy, w, 396 * sy)
          ..lineTo(w, h + 1)
          ..lineTo(0, h + 1)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            colors: [
              Color(0xFF9E3DF5),
              Color(0xFF8B2CF5),
              Color(0xFFA84CFF),
              Color(0xFF8520F2),
              Color(0xFF6B12DB),
            ],
            stops: [0.0, 0.28, 0.56, 0.82, 1.0],
          ).createShader(Rect.fromLTWH(0, 366 * sy, w, 56 * sy)),
      );

      canvas.drawPath(
        Path()
          ..moveTo(290 * sx, 388 * sy)
          ..quadraticBezierTo(480 * sx, 412 * sy, 720 * sx, 394 * sy)
          ..quadraticBezierTo(900 * sx, 366 * sy, 1075 * sx, 397 * sy)
          ..quadraticBezierTo(1205 * sx, 415 * sy, 1335 * sx, 386 * sy)
          ..quadraticBezierTo(1450 * sx, 372 * sy, w, 396 * sy),
        Paint()
          ..color = const Color(0xFFF5D0FE).withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      final flareC = Offset(1322 * sx, 388 * sy);
      canvas.drawOval(
        Rect.fromCenter(center: flareC, width: 52, height: 10),
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.85),
              const Color(0xFFFFE8FF).withValues(alpha: 0.42),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCenter(center: flareC, width: 52, height: 10)),
      );
      return;
    }

    // Exact 1560×420 bottom undulating royal-purple silk waves
    canvas.drawPath(
      Path()
        ..moveTo(0, 380)
        ..quadraticBezierTo(170, 350, 340, 383)
        ..quadraticBezierTo(520, 416, 700, 381)
        ..quadraticBezierTo(880, 348, 1060, 385)
        ..quadraticBezierTo(1200, 405, 1340, 374)
        ..quadraticBezierTo(1450, 358, 1560, 382)
        ..lineTo(1560, 420)
        ..lineTo(0, 420)
        ..close(),
      Paint()..color = const Color(0xFFC084FC).withValues(alpha: 0.34),
    );

    canvas.drawPath(
      Path()
        ..moveTo(0, 392)
        ..quadraticBezierTo(175, 366, 355, 394)
        ..quadraticBezierTo(535, 422, 720, 394)
        ..quadraticBezierTo(900, 366, 1075, 397)
        ..quadraticBezierTo(1205, 415, 1335, 386)
        ..quadraticBezierTo(1450, 372, 1560, 396)
        ..lineTo(1560, 422)
        ..lineTo(0, 422)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF9E3DF5),
            Color(0xFF8B2CF5),
            Color(0xFFA84CFF),
            Color(0xFF8520F2),
            Color(0xFF6B12DB),
          ],
          stops: [0.0, 0.28, 0.56, 0.82, 1.0],
        ).createShader(const Rect.fromLTWH(0, 366, 1560, 56)),
    );

    // Specular crest highlight
    canvas.drawPath(
      Path()
        ..moveTo(290, 388)
        ..quadraticBezierTo(480, 412, 720, 394)
        ..quadraticBezierTo(900, 366, 1075, 397)
        ..quadraticBezierTo(1205, 415, 1335, 386)
        ..quadraticBezierTo(1450, 372, 1560, 396),
      Paint()
        ..color = const Color(0xFFF5D0FE).withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // White flare glint right on the bottom wave peak (1322, 388)
    final flareC = const Offset(1322, 388);
    canvas.drawOval(
      Rect.fromCenter(center: flareC, width: 156, height: 22),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.82),
            const Color(0xFFFFE8FF).withValues(alpha: 0.40),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCenter(center: flareC, width: 156, height: 22)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1322, 376)
        ..lineTo(1324, 386)
        ..lineTo(1334, 388)
        ..lineTo(1324, 390)
        ..lineTo(1322, 400)
        ..lineTo(1320, 390)
        ..lineTo(1310, 388)
        ..lineTo(1320, 386)
        ..close(),
      Paint()..color = Colors.white,
    );

    // Bold Diagonal Corner Ribbons Overlapping Bottom-Left of Student
    canvas.drawPath(
      Path()
        ..moveTo(-6, 308)
        ..lineTo(256, 424)
        ..lineTo(-6, 424)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9333EA), Color(0xFF7E1CE8), Color(0xFF580EC4)],
        ).createShader(const Rect.fromLTWH(0, 308, 260, 116)),
    );
    canvas.drawLine(
      const Offset(-6, 310),
      const Offset(252, 422),
      Paint()
        ..color = const Color(0xFFE9D5FF).withValues(alpha: 0.70)
        ..strokeWidth = 2.0,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-6, 338)
        ..lineTo(212, 424)
        ..lineTo(-6, 424)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF24A), Color(0xFFFFCF0D), Color(0xFFFF9900)],
        ).createShader(const Rect.fromLTWH(0, 338, 218, 86)),
    );
    canvas.drawLine(
      const Offset(-6, 338),
      const Offset(210, 423),
      Paint()
        ..color = const Color(0xFFFFF7A8).withValues(alpha: 0.88)
        ..strokeWidth = 2.4,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-6, 378)
        ..lineTo(118, 424)
        ..lineTo(-6, 424)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE014E8), Color(0xFFF01092), Color(0xFFBF0662)],
        ).createShader(const Rect.fromLTWH(0, 378, 124, 46)),
    );
  }

  @override
  bool shouldRepaint(covariant _WavesAndRibbonsPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _TrophyAndPodiumPainter extends CustomPainter {
  const _TrophyAndPodiumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Slightly smaller locked trophy + laurel + purple podium for 1560×420
    canvas.save();
    canvas.translate(1254, 42);
    canvas.scale(0.68);
    canvas.translate(-1272, -16);
    _paintTrophyScene(canvas, 1272, 118, 1.68, showPodium: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrophyAndPodiumPainter oldDelegate) => false;
}

void _paintTrophyScene(
  Canvas canvas,
  double cx,
  double cupY,
  double cupScale, {
  required bool showPodium,
}) {
  if (showPodium) {
    // Wide purple cylindrical podium base behind the 3 feature cards
    canvas.drawPath(
      Path()
        ..moveTo(cx - 166, 238)
        ..lineTo(cx - 166, 318)
        ..cubicTo(cx - 166, 356, cx + 166, 356, cx + 166, 318)
        ..lineTo(cx + 166, 238)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF520CA8),
            Color(0xFF7C22E8),
            Color(0xFF5D11C4),
            Color(0xFF38057A),
          ],
          stops: [0.0, 0.26, 0.58, 1.0],
        ).createShader(Rect.fromLTWH(cx - 166, 238, 332, 118)),
    );
    final deckRect = Rect.fromCenter(
      center: Offset(cx, 238),
      width: 332,
      height: 68,
    );
    canvas.drawOval(
      deckRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB86BFF), Color(0xFF8B2CF5), Color(0xFF5D11C4)],
        ).createShader(deckRect),
    );
    canvas.drawOval(
      deckRect,
      Paint()
        ..color = const Color(0xFFD8B4FE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 238), width: 144, height: 30),
      Paint()
        ..color = const Color(0xFF2E086E).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  // Symmetrical flanking golden laurel branches
  _drawLaurelBranch(canvas, cx - 94, 178, mirror: false);
  _drawLaurelBranch(canvas, cx + 94, 178, mirror: true);

  // Giant 3D Golden Trophy Cup
  canvas.save();
  canvas.translate(cx, cupY);
  canvas.scale(cupScale);

  final goldBody = const LinearGradient(
    begin: Alignment(-0.75, -1.0),
    end: Alignment(0.75, 1.0),
    colors: [
      Color(0xFFFFFAB5),
      Color(0xFFFFDE28),
      Color(0xFFF5A200),
      Color(0xFFD46B00),
      Color(0xFF9E4300),
    ],
    stops: [0.0, 0.22, 0.56, 0.84, 1.0],
  ).createShader(const Rect.fromLTWH(-64, -64, 128, 138));

  final goldRim = const LinearGradient(
    colors: [
      Color(0xFFFFCF26),
      Color(0xFFFFFCD4),
      Color(0xFFFFE45C),
      Color(0xFFE59200),
      Color(0xFFBF6000),
    ],
    stops: [0.0, 0.28, 0.54, 0.80, 1.0],
  ).createShader(const Rect.fromLTWH(-52, -62, 104, 132));

  final strokeBronze = Paint()
    ..color = const Color(0xFFA85200)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;

  // Curled handles
  final leftHandle = Path()
    ..moveTo(-42, -42)
    ..cubicTo(-76, -49, -76, -4, -34, 6)
    ..lineTo(-31, -2)
    ..cubicTo(-60, -10, -60, -39, -39, -34)
    ..close();
  canvas.drawPath(leftHandle, Paint()..shader = goldBody);
  canvas.drawPath(leftHandle, strokeBronze);

  final rightHandle = Path()
    ..moveTo(42, -42)
    ..cubicTo(76, -49, 76, -4, 34, 6)
    ..lineTo(31, -2)
    ..cubicTo(60, -10, 60, -39, 39, -34)
    ..close();
  canvas.drawPath(rightHandle, Paint()..shader = goldBody);
  canvas.drawPath(rightHandle, strokeBronze);

  // Sculpted stem & tiered base
  final stem = Path()
    ..moveTo(-13, 10)
    ..lineTo(13, 10)
    ..cubicTo(11, 26, 20, 38, 28, 50)
    ..lineTo(-28, 50)
    ..cubicTo(-20, 38, -11, 26, -13, 10)
    ..close();
  canvas.drawPath(stem, Paint()..shader = goldBody);
  canvas.drawPath(stem, strokeBronze);

  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 23), width: 32, height: 10),
    Paint()..shader = goldRim,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-34, 48, 68, 11),
      const Radius.circular(4),
    ),
    Paint()..shader = goldRim,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, 58, 84, 13),
      const Radius.circular(5),
    ),
    Paint()..shader = goldBody,
  );

  // Gleaming goblet bowl
  final bowl = Path()
    ..moveTo(-48, -56)
    ..lineTo(48, -56)
    ..lineTo(41, -16)
    ..cubicTo(36, 8, 21, 15, 0, 15)
    ..cubicTo(-21, 15, -36, 8, -41, -16)
    ..close();
  canvas.drawPath(bowl, Paint()..shader = goldBody);
  canvas.drawPath(bowl, strokeBronze);

  // Left vertical softbox specular gleam
  canvas.drawPath(
    Path()
      ..moveTo(-34, -48)
      ..lineTo(-18, -48)
      ..lineTo(-21, -12)
      ..cubicTo(-22, -2, -26, 4, -33, 0)
      ..cubicTo(-37, -7, -37, -30, -34, -48)
      ..close(),
    Paint()..color = const Color(0x8FFFFDE0),
  );

  // Right bronze shadow crescent
  canvas.drawPath(
    Path()
      ..moveTo(26, -48)
      ..lineTo(38, -48)
      ..lineTo(32, -10)
      ..cubicTo(30, 0, 26, 6, 20, 8)
      ..lineTo(26, -14)
      ..close(),
    Paint()..color = const Color(0x3D9C4200),
  );

  // Top rim collar
  final rimRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-52, -61, 104, 12),
    const Radius.circular(6),
  );
  canvas.drawRRect(rimRect, Paint()..shader = goldRim);
  canvas.drawRRect(rimRect, strokeBronze);
  canvas.drawLine(
    const Offset(-42, -57),
    const Offset(24, -57),
    Paint()
      ..color = Colors.white.withValues(alpha: 0.80)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round,
  );

  // Raised 3D plump golden 5-point star centered on bowl
  final starShadow = _starPath(22, 10.2).shift(const Offset(1.5, -18.5));
  canvas.drawPath(starShadow, Paint()..color = const Color(0xFFB85C00));
  final starFace = _starPath(22, 10.2).shift(const Offset(0, -20));
  canvas.drawPath(
    starFace,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFBE0), Color(0xFFFFD824), Color(0xFFD97B00)],
      ).createShader(const Rect.fromLTWH(-22, -42, 44, 44)),
  );
  canvas.drawPath(
    starFace,
    Paint()
      ..color = const Color(0xFFFFF5A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeJoin = StrokeJoin.round,
  );

  canvas.restore();

  // Crisp twinkle glint star on top-left rim of trophy
  canvas.save();
  canvas.translate(cx - 68, 24);
  canvas.drawPath(
    Path()
      ..moveTo(0, -11)
      ..lineTo(2, -2)
      ..lineTo(11, 0)
      ..lineTo(2, 2)
      ..lineTo(0, 11)
      ..lineTo(-2, 2)
      ..lineTo(-11, 0)
      ..lineTo(-2, -2)
      ..close(),
    Paint()..color = const Color(0xFFFFFDE0),
  );
  canvas.restore();
}

void _drawLaurelBranch(
  Canvas canvas,
  double cx,
  double cy, {
  required bool mirror,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (mirror) canvas.scale(-1, 1);

  canvas.drawPath(
    Path()
      ..moveTo(12, 68)
      ..cubicTo(-46, 38, -74, -16, -68, -86),
    Paint()
      ..color = const Color(0xFFD47C00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round,
  );

  final leafPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [Color(0xFFDF8E00), Color(0xFFFFC514), Color(0xFFFFEA52)],
    ).createShader(const Rect.fromLTWH(-8, -26, 16, 26));
  final leafOutline = Paint()
    ..color = const Color(0xFFC46B00)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.65;

  final leafShape = Path()
    ..moveTo(0, 0)
    ..cubicTo(-6.5, -9, -5.8, -19, 0, -25)
    ..cubicTo(5.8, -19, 6.5, -9, 0, 0)
    ..close();

  const outer = [
    [-8.0, 58.0, -116.0, 1.32],
    [-24.0, 42.0, -128.0, 1.36],
    [-40.0, 24.0, -140.0, 1.34],
    [-53.0, 2.0, -152.0, 1.28],
    [-62.0, -22.0, -164.0, 1.20],
    [-66.0, -48.0, -176.0, 1.10],
    [-68.0, -74.0, 162.0, 0.96],
  ];
  for (final lf in outer) {
    canvas.save();
    canvas.translate(lf[0], lf[1]);
    canvas.rotate(lf[2] * math.pi / 180);
    canvas.scale(lf[3]);
    canvas.drawPath(leafShape, leafPaint);
    canvas.drawPath(leafShape, leafOutline);
    canvas.restore();
  }

  final innerPaint = Paint()..color = const Color(0xFFFFDE38);
  const inner = [
    [-12.0, 48.0, -22.0, 1.04],
    [-30.0, 26.0, -28.0, 1.08],
    [-46.0, 0.0, -34.0, 1.04],
    [-56.0, -28.0, -42.0, 0.96],
    [-62.0, -56.0, -48.0, 0.84],
  ];
  for (final lf in inner) {
    canvas.save();
    canvas.translate(lf[0], lf[1]);
    canvas.rotate(lf[2] * math.pi / 180);
    canvas.scale(lf[3]);
    canvas.drawPath(leafShape, innerPaint);
    canvas.restore();
  }

  canvas.restore();
}

Path _starPath(double rOut, double rIn) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final a = -math.pi / 2 + (i * math.pi) / 5;
    final r = i.isEven ? rOut : rIn;
    final pt = Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}

class _GoldBrushUnderlinePainter extends CustomPainter {
  const _GoldBrushUnderlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.50,
        -size.height * 0.08,
        size.width,
        size.height * 0.45,
      );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFE53D),
            Color(0xFFFFBF00),
            Color(0xFFFF9D00),
          ],
          stops: [0.0, 0.52, 1.0],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.70
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldBrushUnderlinePainter oldDelegate) => false;
}

class _BurstDashesPainter extends CustomPainter {
  const _BurstDashesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..color = Colors.white;

    void drawDash(double cx, double cy, double deg) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(deg * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.12,
            height: h * 0.54,
          ),
          Radius.circular(w * 0.06),
        ),
        p,
      );
      canvas.restore();
    }

    drawDash(w * 0.24, h * 0.36, -6);
    drawDash(w * 0.52, h * 0.40, 26);
    drawDash(w * 0.78, h * 0.72, 60);
  }

  @override
  bool shouldRepaint(covariant _BurstDashesPainter oldDelegate) => false;
}
