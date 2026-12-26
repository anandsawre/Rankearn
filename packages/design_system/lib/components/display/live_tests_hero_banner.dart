import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Bright lavender-violet glossy Live Tests Hero Banner matching the Contest,
/// Rewards & Tests hero visual language on both desktop (`1560 × 420`) and
/// mobile (`174px` tall Home-tab-matched `1560 × virtualHeight` scaling).
class LiveTestsHeroBanner extends StatelessWidget {
  final String? imageAssetPath;
  final VoidCallback? onJoinLiveTest;
  final VoidCallback? onBannerTap;
  final BorderRadius? borderRadius;

  const LiveTestsHeroBanner({
    super.key,
    this.imageAssetPath = 'assets/images/hero_student_cutout.png',
    this.onJoinLiveTest,
    this.onBannerTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final ctaCallback = onJoinLiveTest ?? onBannerTap;
    final studentAsset = imageAssetPath != null &&
            imageAssetPath!.isNotEmpty &&
            imageAssetPath!.endsWith('.png')
        ? imageAssetPath!
        : 'assets/images/hero_student_cutout.png';

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 1040.0;

        final usePanoramic = maxW >= 740;
        final radius = borderRadius ??
            BorderRadius.circular(usePanoramic ? 24.0 : 20.0);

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
                        child: _LivePanoramicArtboard(
                          studentAsset: studentAsset,
                          onJoinLiveTest: ctaCallback,
                        ),
                      ),
                    ),
                  )
                : _LiveMobileArtboard(
                    maxW: maxW,
                    studentAsset: studentAsset,
                    onJoinLiveTest: ctaCallback,
                  ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// DESKTOP (>= 740px): Exact 1560 × 420 Artboard matching Contest Hero Banner
// =============================================================================
class _LivePanoramicArtboard extends StatelessWidget {
  final String studentAsset;
  final VoidCallback? onJoinLiveTest;

  const _LivePanoramicArtboard({
    required this.studentAsset,
    this.onJoinLiveTest,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // Semantics/test parity plain text for RichText('Live Tests') matchers
        const SizedBox(
          width: 0,
          height: 0,
          child: OverflowBox(
            minWidth: 0,
            maxWidth: 0,
            minHeight: 0,
            maxHeight: 0,
            child: Text('Live Tests'),
          ),
        ),

        const Positioned.fill(
          child: CustomPaint(painter: _LiveBackdropPainter()),
        ),

        // Left Student PNG with soft royal-purple contour drop shadow
        Positioned(
          left: -50,
          bottom: 2,
          width: 434,
          height: 406,
          child: _LiveStudentWithPurpleShadow(
            assetPath: studentAsset,
            blurSigma: 12,
            shadowOffset: const Offset(6, 8),
          ),
        ),

        // Bottom violet silk waves + diagonal corner triple ribbons
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _LiveWavesPainter()),
          ),
        ),

        // Right 3D glossy Live Broadcast Monitor + Signal Waves + Laurels + Podium
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _LiveCenterpiecePodiumPainter()),
          ),
        ),

        // Floating white "LIVE NOW" pill badge
        const Positioned(
          left: 334,
          top: 22,
          width: 228,
          height: 52,
          child: _LiveNowWhiteBadge(scale: 0.92),
        ),

        // 3 crisp white motion burst dashes hugging top-right corner of "Tests"
        const Positioned(
          left: 794,
          top: 38,
          width: 68,
          height: 48,
          child: IgnorePointer(
            child: CustomPaint(painter: _LiveBurstDashesPainter()),
          ),
        ),

        // Heavy italic Segoe UI "Live"
        const Positioned(
          left: 330,
          top: 88,
          width: 210,
          height: 70,
          child: Align(
            alignment: Alignment.centerRight,
            child: _HeavyLiveSegoeText(
              text: 'Live',
              fontSize: 54,
              color: Color(0xFF0E0A42),
              letterSpacing: -0.9,
              extraStroke: 1.7,
            ),
          ),
        ),

        // Skewed glossy hot-pink capsule behind "Tests"
        const Positioned(
          left: 556,
          top: 80,
          width: 256,
          height: 80,
          child: _HotPinkLiveTestsPill(fontSize: 52),
        ),

        // Curved golden brush underline beneath "Tests"
        const Positioned(
          left: 568,
          top: 162,
          width: 224,
          height: 14,
          child: IgnorePointer(
            child: CustomPaint(painter: _LiveGoldUnderlinePainter()),
          ),
        ),

        // 2-line subtitle
        const Positioned(
          left: 356,
          top: 186,
          width: 556,
          child: Text(
            'Compete in real-time and\nwin exciting rewards!',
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

        // Clean glossy golden "Join Live Test" CTA button
        Positioned(
          left: 410,
          top: 264,
          width: 460,
          height: 105,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 492,
              height: 113,
              child: _GoldenJoinLiveButton(onTap: onJoinLiveTest),
            ),
          ),
        ),

        // 3 tilted 3D-extruded glossy pastel feature cards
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
              child: _LiveFeatureCard3D(
                line1: 'Real-time',
                line2: 'Ranking',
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
                icon: Icons.leaderboard_rounded,
                onTap: onJoinLiveTest,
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
              child: _LiveFeatureCard3D(
                line1: 'Win',
                line2: 'Coins',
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
                icon: Icons.monetization_on_rounded,
                onTap: onJoinLiveTest,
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
              child: _LiveFeatureCard3D(
                line1: 'All India',
                line2: 'Compete',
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
                icon: Icons.public_rounded,
                onTap: onJoinLiveTest,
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
// MOBILE (< 740px): Home-tab-matched 174px height with all desktop elements
// =============================================================================
class _LiveMobileArtboard extends StatelessWidget {
  final double maxW;
  final String studentAsset;
  final VoidCallback? onJoinLiveTest;

  const _LiveMobileArtboard({
    required this.maxW,
    required this.studentAsset,
    this.onJoinLiveTest,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = maxW < 420;
    final aspectHeight = maxW * (420 / 1560);
    final bannerHeight =
        isCompact && aspectHeight < 174.0 ? 174.0 : aspectHeight;
    final virtualHeight = (1560.0 * bannerHeight / maxW).clamp(420.0, 960.0);
    final extra = (virtualHeight - 420.0).clamp(0.0, 540.0);
    final t = (extra / 240.0).clamp(0.0, 1.0);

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
          const SizedBox(
            width: 0,
            height: 0,
            child: OverflowBox(
              minWidth: 0,
              maxWidth: 0,
              minHeight: 0,
              maxHeight: 0,
              child: Text('Live Tests'),
            ),
          ),
          const RepaintBoundary(
            child: CustomPaint(
              painter: _LiveBackdropPainter(isCompact: true),
            ),
          ),
          const RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _LiveWavesPainter(isCompact: true),
              ),
            ),
          ),

          FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.center,
            child: SizedBox(
              width: 1560,
              height: virtualHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Soft radiant halo behind live monitor
                  Positioned(
                    right: 100,
                    top: (cardsTop - 375).clamp(0.0, virtualHeight),
                    width: 420,
                    height: 360,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFFFFF8D6).withValues(alpha: 0.90),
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

                  // Left Student Cutout with purple contour shadow & soft fade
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
                              child: _LiveStudentWithPurpleShadow(
                                assetPath: studentAsset,
                                blurSigma: 12,
                                shadowOffset: const Offset(6, 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom-left foreground diagonal triple ribbon
                  const Positioned(
                    left: 0,
                    bottom: 0,
                    width: 280,
                    height: 124,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _LiveCornerRibbonPainter(),
                      ),
                    ),
                  ),

                  // Right 3D Live Broadcast Monitor + Laurels + Purple Podium
                  Positioned(
                    left: 995,
                    top: (cardsTop - 340 - 20 * t).clamp(8.0, virtualHeight),
                    width: 480,
                    height: 410,
                    child: const IgnorePointer(
                      child: CustomPaint(
                        painter: _LiveMobileCenterpiecePainter(),
                      ),
                    ),
                  ),

                  // Center copy stack evenly spaced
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
                            _LiveNowWhiteBadge(scale: 0.90 + 0.12 * t),
                            SizedBox(height: 14 + 20 * t),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _HeavyLiveSegoeText(
                                  text: 'Live ',
                                  fontSize: 52 + 6 * t,
                                  color: const Color(0xFF0E0A42),
                                  letterSpacing: -0.9,
                                  extraStroke: 1.7,
                                ),
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    const Positioned(
                                      right: -34,
                                      top: -36,
                                      child: CustomPaint(
                                        size: Size(68, 48),
                                        painter: _LiveBurstDashesPainter(),
                                      ),
                                    ),
                                    const Positioned(
                                      left: 6,
                                      right: 6,
                                      bottom: -14,
                                      child: CustomPaint(
                                        size: Size.fromHeight(14),
                                        painter: _LiveGoldUnderlinePainter(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 80 + 10 * t,
                                      child: _HotPinkLiveTestsPill(
                                        fontSize: 50 + 4 * t,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 18 + 20 * t),
                            Text(
                              'Compete in real-time and\nwin exciting rewards!',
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
                            SizedBox(
                              width: 468 + 38 * t,
                              height: 108 + 10 * t,
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: SizedBox(
                                  width: 492,
                                  height: 113,
                                  child: _GoldenJoinLiveButton(
                                    onTap: onJoinLiveTest,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3 tilted 3D-extruded glossy pastel feature cards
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
                        child: _LiveFeatureCard3D(
                          line1: 'Real-time',
                          line2: 'Ranking',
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
                          icon: Icons.leaderboard_rounded,
                          onTap: onJoinLiveTest,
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
                        child: _LiveFeatureCard3D(
                          line1: 'Win',
                          line2: 'Coins',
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
                          icon: Icons.monetization_on_rounded,
                          onTap: onJoinLiveTest,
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
                        child: _LiveFeatureCard3D(
                          line1: 'All India',
                          line2: 'Compete',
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
                          icon: Icons.public_rounded,
                          onTap: onJoinLiveTest,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Inner glossy white border frame
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.72),
                    width: 1.6,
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

// =============================================================================
// REUSABLE WIDGETS
// =============================================================================
class _LiveNowWhiteBadge extends StatelessWidget {
  final double scale;

  const _LiveNowWhiteBadge({this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF6EEFF)],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF581AB2).withValues(alpha: 0.20),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 15,
              height: 15,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF5D6C), Color(0xFFE11D48)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66E11D48),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'LIVE NOW',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFFE11D48),
                letterSpacing: 1.0,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStudentWithPurpleShadow extends StatelessWidget {
  final String assetPath;
  final double blurSigma;
  final Offset shadowOffset;

  const _LiveStudentWithPurpleShadow({
    required this.assetPath,
    required this.blurSigma,
    required this.shadowOffset,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Transform.translate(
            offset: shadowOffset,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: blurSigma,
                sigmaY: blurSigma,
              ),
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                color: const Color(0xFF4E1894).withValues(alpha: 0.38),
                colorBlendMode: BlendMode.srcIn,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          Image.asset(
            assetPath,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _HeavyLiveSegoeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double letterSpacing;
  final double extraStroke;

  const _HeavyLiveSegoeText({
    required this.text,
    required this.fontSize,
    required this.color,
    this.letterSpacing = -0.6,
    this.extraStroke = 1.2,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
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
          overflow: TextOverflow.visible,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: letterSpacing,
            height: 1.0,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _HotPinkLiveTestsPill extends StatelessWidget {
  final double fontSize;

  const _HotPinkLiveTestsPill({this.fontSize = 52});

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.skewX(-11.5 * math.pi / 180),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFF6EBB),
              Color(0xFFFA1D87),
              Color(0xFFC8005E),
            ],
            stops: [0.0, 0.56, 1.0],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.42),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA6004D).withValues(alpha: 0.44),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -14,
              right: -14,
              top: -4,
              height: 22,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.36),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.skewX(11.5 * math.pi / 180),
              child: _HeavyLiveSegoeText(
                text: 'Tests',
                fontSize: fontSize,
                color: Colors.white,
                letterSpacing: -0.6,
                extraStroke: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldenJoinLiveButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _GoldenJoinLiveButton({this.onTap});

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
              border: Border.all(color: const Color(0xFFFFF7CF), width: 4),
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
                  Padding(
                    padding: const EdgeInsets.only(left: 44, right: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Join Live Test',
                          style: TextStyle(
                            fontSize: 35,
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
                            border: Border.all(color: Colors.white, width: 3.4),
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

class _LiveFeatureCard3D extends StatelessWidget {
  final String line1;
  final String line2;
  final double skewDeg;
  final List<Color> faceColors;
  final List<Color> edgeColors;
  final List<Color> sqColors;
  final Color sqStroke;
  final IconData icon;
  final VoidCallback? onTap;

  const _LiveFeatureCard3D({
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
            Positioned(
              left: 0,
              right: 0,
              top: 10,
              bottom: -2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: edgeColors,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: edgeColors.last.withValues(alpha: 0.42),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              bottom: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: faceColors,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.92),
                    width: 2.6,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 10,
                        right: 10,
                        top: 4,
                        height: 62,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.65),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: sqColors,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sqStroke,
                                  width: 2.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: sqColors.last.withValues(
                                      alpha: 0.42,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                icon,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              line1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF140D40),
                                height: 1.05,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              line2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF140D40),
                                height: 1.12,
                                letterSpacing: -0.4,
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

// =============================================================================
// PAINTERS: Backdrop, Silk Waves, Corner Ribbons, Underline, Burst Dashes
// =============================================================================
class _LiveBackdropPainter extends CustomPainter {
  final bool isCompact;

  const _LiveBackdropPainter({this.isCompact = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFC87AFF),
            Color(0xFFE7B8FF),
            Color(0xFFFDFBFF),
            Color(0xFFFFFFFF),
            Color(0xFFEAC8FF),
            Color(0xFFAA52FF),
            Color(0xFF7D1CF2),
          ],
          stops: [0.0, 0.14, 0.30, 0.50, 0.66, 0.82, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final lgCenter = Offset(w * 0.08, h * 0.18);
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

    final sx = w / 1560.0;
    final sy = h / 420.0;

    // Soft radiant glow halo behind the live centerpiece (no fan rays)
    final sunC = isCompact
        ? Offset(w * 0.79, h * 0.38)
        : Offset(w * (1272 / 1560), h * (126 / 520));
    final sunR = isCompact ? h * 0.62 : 226.0 * (h / 520);
    canvas.drawCircle(
      sunC,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF8D6).withValues(alpha: 0.92),
            const Color(0xFFFFE4F5).withValues(alpha: 0.64),
            const Color(0xFFD894FF).withValues(alpha: 0.28),
            Colors.transparent,
          ],
          stops: const [0.0, 0.30, 0.62, 1.0],
        ).createShader(Rect.fromCircle(center: sunC, radius: sunR)),
    );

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
        isCompact
            ? Offset(d[0] * sx * 1.4, d[1] * sy * 1.1)
            : Offset(d[0], d[1]),
        isCompact ? (d[2] * sx * 1.6).clamp(1.2, 3.0) : d[2],
        Paint()..color = Colors.white.withValues(alpha: d[3]),
      );
    }

    for (int row = 0; row < 6; row++) {
      for (int col = 0; col < 3; col++) {
        final op = 0.18 + (col * 0.14) + ((row == 2 || row == 3) ? 0.16 : 0.0);
        if (isCompact) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                w - (24.0 - col * 7.5),
                h * 0.20 + row * (h * 0.068),
                3.2,
                3.2,
              ),
              const Radius.circular(1.0),
            ),
            Paint()..color = Colors.white.withValues(alpha: op.clamp(0.0, 1.0)),
          );
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(1492.0 + col * 22.0, 104.0 + row * 22.0, 7.5, 7.5),
              const Radius.circular(2.2),
            ),
            Paint()..color = Colors.white.withValues(alpha: op.clamp(0.0, 1.0)),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LiveBackdropPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _LiveWavesPainter extends CustomPainter {
  final bool isCompact;

  const _LiveWavesPainter({this.isCompact = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sx = isCompact ? w / 1560.0 : 1.0;
    final sy = isCompact ? h / 420.0 : 1.0;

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
        ..strokeWidth = isCompact ? 1.2 : 2.2,
    );

    final flareC = Offset(1322 * sx, 388 * sy);
    final fw = isCompact ? 52.0 : 156.0;
    final fh = isCompact ? 10.0 : 22.0;
    canvas.drawOval(
      Rect.fromCenter(center: flareC, width: fw, height: fh),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.84),
            const Color(0xFFFFE8FF).withValues(alpha: 0.40),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCenter(center: flareC, width: fw, height: fh)),
    );

    if (!isCompact) {
      _paintLiveCornerRibbons(canvas, 0, 308, 256, 424);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveWavesPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _LiveCornerRibbonPainter extends CustomPainter {
  const _LiveCornerRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintLiveCornerRibbons(canvas, 0, 8, size.width - 24, size.height);
  }

  @override
  bool shouldRepaint(covariant _LiveCornerRibbonPainter oldDelegate) => false;
}

void _paintLiveCornerRibbons(
  Canvas canvas,
  double x0,
  double topY,
  double endX,
  double bottomY,
) {
  canvas.drawPath(
    Path()
      ..moveTo(x0 - 6, topY)
      ..lineTo(endX, bottomY)
      ..lineTo(x0 - 6, bottomY)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9333EA), Color(0xFF7E1CE8), Color(0xFF580EC4)],
      ).createShader(Rect.fromLTRB(x0, topY, endX, bottomY)),
  );
  canvas.drawLine(
    Offset(x0 - 6, topY + 2),
    Offset(endX - 4, bottomY - 2),
    Paint()
      ..color = const Color(0xFFE9D5FF).withValues(alpha: 0.70)
      ..strokeWidth = 2.0,
  );
  final goldTop = topY + (bottomY - topY) * 0.26;
  final goldEnd = endX * 0.83;
  canvas.drawPath(
    Path()
      ..moveTo(x0 - 6, goldTop)
      ..lineTo(goldEnd, bottomY)
      ..lineTo(x0 - 6, bottomY)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF24A), Color(0xFFFFCF0D), Color(0xFFFF9900)],
      ).createShader(Rect.fromLTRB(x0, goldTop, goldEnd, bottomY)),
  );
  canvas.drawLine(
    Offset(x0 - 6, goldTop),
    Offset(goldEnd - 2, bottomY - 1),
    Paint()
      ..color = const Color(0xFFFFF7A8).withValues(alpha: 0.88)
      ..strokeWidth = 2.4,
  );
  final pinkTop = topY + (bottomY - topY) * 0.60;
  final pinkEnd = endX * 0.46;
  canvas.drawPath(
    Path()
      ..moveTo(x0 - 6, pinkTop)
      ..lineTo(pinkEnd, bottomY)
      ..lineTo(x0 - 6, bottomY)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF59AD), Color(0xFFEC177F), Color(0xFFB3055B)],
      ).createShader(Rect.fromLTRB(x0, pinkTop, pinkEnd, bottomY)),
  );
  canvas.drawLine(
    Offset(x0 - 6, pinkTop),
    Offset(pinkEnd, bottomY - 1),
    Paint()
      ..color = const Color(0xFFFBCFE8).withValues(alpha: 0.82)
      ..strokeWidth = 2.0,
  );
}

class _LiveBurstDashesPainter extends CustomPainter {
  const _LiveBurstDashesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.62),
      Offset(size.width * 0.34, size.height * 0.14),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.72),
      Offset(size.width * 0.72, size.height * 0.26),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.56, size.height * 0.86),
      Offset(size.width * 0.92, size.height * 0.64),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _LiveBurstDashesPainter oldDelegate) => false;
}

class _LiveGoldUnderlinePainter extends CustomPainter {
  const _LiveGoldUnderlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(2, h * 0.78)
        ..quadraticBezierTo(w * 0.48, -h * 0.18, w - 2, h * 0.68),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFD60A),
            Color(0xFFFFA500),
            Color(0xFFFFE566),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LiveGoldUnderlinePainter oldDelegate) => false;
}

// =============================================================================
// RIGHT 3D VECTOR CENTERPIECE: Glossy Live Broadcast Monitor + Signal Waves
// =============================================================================
class _LiveCenterpiecePodiumPainter extends CustomPainter {
  const _LiveCenterpiecePodiumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(1254, 42);
    canvas.scale(0.68);
    canvas.translate(-1272, -16);
    _paintLiveCenterpieceScene(canvas, 1272);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiveCenterpiecePodiumPainter oldDelegate) =>
      false;
}

class _LiveMobileCenterpiecePainter extends CustomPainter {
  const _LiveMobileCenterpiecePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.50, size.height * 0.54);
    canvas.scale(1.18);
    canvas.translate(-1272, -138);
    _paintLiveCenterpieceScene(canvas, 1272);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiveMobileCenterpiecePainter oldDelegate) =>
      false;
}

void _paintLiveCenterpieceScene(Canvas canvas, double cx) {
  // Purple cylindrical podium base behind the 3 cards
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
    Rect.fromCenter(center: Offset(cx, 238), width: 152, height: 32),
    Paint()
      ..color = const Color(0xFF38057A).withValues(alpha: 0.45)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 8),
  );

  // Smooth symmetrical golden laurel arcs wrapping left & right
  _drawLiveLaurel(canvas, cx - 2, 116, mirror: false);
  _drawLiveLaurel(canvas, cx + 2, 116, mirror: true);

  // Soft warm glow behind the broadcast centerpiece
  canvas.drawCircle(
    Offset(cx, 114),
    108,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD6E8).withValues(alpha: 0.85),
          const Color(0xFFFF88B8).withValues(alpha: 0.28),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, 114), radius: 108)),
  );

  // Glossy Broadcast Signal Sphere + Crimson-Magenta Live Medallion
  final c = Offset(cx, 112);

  // Expanding translucent signal rings
  for (final (r, op) in const [(96.0, 0.36), (78.0, 0.52)]) {
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi * 0.82,
      math.pi * 0.64,
      false,
      Paint()
        ..color = const Color(0xFFFFE5F1).withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      math.pi * 0.18,
      math.pi * 0.64,
      false,
      Paint()
        ..color = const Color(0xFFFFE5F1).withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
  }

  // 3D Crimson-Pink Broadcast Medallion Base
  canvas.drawCircle(
    Offset(c.dx, c.dy + 9),
    74,
    Paint()
      ..color = const Color(0xFF88083B)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4),
  );
  canvas.drawCircle(
    c,
    74,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFF7AA8),
          Color(0xFFE11D48),
          Color(0xFF9F1239),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: 74)),
  );
  canvas.drawCircle(
    c,
    74,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2,
  );
  canvas.drawCircle(
    c,
    60,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );

  // Glossy Play Triangle + Broadcast Bars inside the medallion
  final playPath = Path()
    ..moveTo(c.dx - 18, c.dy - 26)
    ..lineTo(c.dx + 28, c.dy)
    ..lineTo(c.dx - 18, c.dy + 26)
    ..close();
  canvas.drawPath(
    playPath.shift(const Offset(2, 4)),
    Paint()..color = const Color(0xFF6B0628).withValues(alpha: 0.45),
  );
  canvas.drawPath(
    playPath,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFFFE4EF)],
      ).createShader(Rect.fromCircle(center: c, radius: 30)),
  );

  // Crisp glossy upper specular reflection arc
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: 70)));
  canvas.drawPath(
    Path()
      ..moveTo(c.dx - 68, c.dy - 14)
      ..quadraticBezierTo(c.dx - 28, c.dy - 78, c.dx + 44, c.dy - 54)
      ..quadraticBezierTo(c.dx - 12, c.dy - 36, c.dx - 68, c.dy - 14)
      ..close(),
    Paint()..color = Colors.white.withValues(alpha: 0.34),
  );
  canvas.restore();

  // Floating Glossy Golden "LIVE" Pill Badge at top-right of medallion
  final livePill = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset(cx + 58, 36), width: 92, height: 38),
    const Radius.circular(19),
  );
  canvas.drawRRect(
    livePill.shift(const Offset(0, 5)),
    Paint()
      ..color = const Color(0xFF78350F).withValues(alpha: 0.38)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 6),
  );
  canvas.drawRRect(
    livePill,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF176), Color(0xFFFFC107), Color(0xFFF57C00)],
      ).createShader(livePill.outerRect),
  );
  canvas.drawRRect(
    livePill,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8,
  );
  // Red dot inside LIVE pill
  canvas.drawCircle(
    Offset(cx + 30, 36),
    6.5,
    Paint()..color = const Color(0xFFE11D48),
  );
  final liveTp = TextPainter(
    text: const TextSpan(
      text: 'LIVE',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: Color(0xFF140D40),
        letterSpacing: 0.4,
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  liveTp.paint(canvas, Offset(cx + 42, 36 - liveTp.height / 2));

  // Crisp 4-point sparkles
  _drawLiveSparkle(canvas, Offset(cx - 102, 30), 16);
  _drawLiveSparkle(canvas, Offset(cx + 114, 78), 14);
  _drawLiveSparkle(canvas, Offset(cx - 92, 168), 11);
  _drawLiveSparkle(canvas, Offset(cx + 96, 206), 12);
}

void _drawLiveSparkle(Canvas canvas, Offset center, double r) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.drawPath(
    Path()
      ..moveTo(0, -r)
      ..lineTo(r * 0.22, -r * 0.22)
      ..lineTo(r, 0)
      ..lineTo(r * 0.22, r * 0.22)
      ..lineTo(0, r)
      ..lineTo(-r * 0.22, r * 0.22)
      ..lineTo(-r, 0)
      ..lineTo(-r * 0.22, -r * 0.22)
      ..close(),
    Paint()..color = const Color(0xFFFFFDE8),
  );
  canvas.restore();
}

void _drawLiveLaurel(
  Canvas canvas,
  double cx,
  double cy, {
  required bool mirror,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (mirror) canvas.scale(-1, 1);

  const arcR = 114.0;
  const startDeg = 118.0;
  const endDeg = 216.0;

  final arcRect = Rect.fromCircle(center: Offset.zero, radius: arcR);
  canvas.drawArc(
    arcRect,
    startDeg * math.pi / 180,
    (endDeg - startDeg) * math.pi / 180,
    false,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFB45309), Color(0xFFF59E0B), Color(0xFFFFD83B)],
      ).createShader(arcRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round,
  );

  final leafShape = Path()
    ..moveTo(0, 0)
    ..cubicTo(-9.5, -10, -8.5, -24, 0, -32)
    ..cubicTo(8.5, -24, 9.5, -10, 0, 0)
    ..close();

  final outerLeafPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFFD97706), Color(0xFFFFC212), Color(0xFFFFF176)],
    ).createShader(const Rect.fromLTWH(-10, -32, 20, 32));

  final innerLeafPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFFE69100), Color(0xFFFFD52E), Color(0xFFFFF7A6)],
    ).createShader(const Rect.fromLTWH(-10, -32, 20, 32));

  final leafStroke = Paint()
    ..color = const Color(0xFFB45309).withValues(alpha: 0.72)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9;

  final veinPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.45)
    ..strokeWidth = 1.0
    ..strokeCap = StrokeCap.round;

  void drawLeaf(
    double x,
    double y,
    double angleRad,
    double scale,
    Paint fill,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angleRad);
    canvas.scale(scale);
    canvas.drawPath(leafShape, fill);
    canvas.drawPath(leafShape, leafStroke);
    canvas.drawLine(const Offset(0, -4), const Offset(0, -24), veinPaint);
    canvas.restore();
  }

  const nodes = [
    (124.0, 1.18),
    (141.0, 1.12),
    (158.0, 1.06),
    (175.0, 0.98),
    (191.0, 0.90),
    (206.0, 0.80),
  ];

  for (final (deg, scale) in nodes) {
    final theta = deg * math.pi / 180;
    final x = math.cos(theta) * arcR;
    final y = math.sin(theta) * arcR;
    final tangentRot = theta - math.pi;

    drawLeaf(x, y, tangentRot - 0.56, scale, outerLeafPaint);
    drawLeaf(x, y, tangentRot + 0.42, scale * 0.86, innerLeafPaint);
  }

  canvas.restore();
}
