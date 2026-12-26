import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Bright lavender-violet glossy Rewards Hero Banner matching the Contest tab
/// hero visual language on both desktop (`1560 × 420`) and mobile (`174px` tall
/// Home-tab-matched `1560 × virtualHeight` scaling).
class RewardsHeroBanner extends StatelessWidget {
  final String? imageAssetPath;
  final VoidCallback? onHowToEarn;
  final VoidCallback? onBannerTap;
  final BorderRadius? borderRadius;

  const RewardsHeroBanner({
    super.key,
    this.imageAssetPath = 'assets/images/hero_student_cutout.png',
    this.onHowToEarn,
    this.onBannerTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final ctaCallback = onHowToEarn ?? onBannerTap;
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
                        child: _RewardsPanoramicArtboard(
                          studentAsset: studentAsset,
                          onHowToEarn: ctaCallback,
                        ),
                      ),
                    ),
                  )
                : _RewardsMobileArtboard(
                    maxW: maxW,
                    studentAsset: studentAsset,
                    onHowToEarn: ctaCallback,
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
class _RewardsPanoramicArtboard extends StatelessWidget {
  final String studentAsset;
  final VoidCallback? onHowToEarn;

  const _RewardsPanoramicArtboard({
    required this.studentAsset,
    this.onHowToEarn,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: _RewardsBackdropPainter()),
        ),

        // Left Student PNG with soft royal-purple contour drop shadow
        Positioned(
          left: -50,
          bottom: 2,
          width: 434,
          height: 406,
          child: _StudentWithPurpleShadow(
            assetPath: studentAsset,
            blurSigma: 12,
            shadowOffset: const Offset(6, 8),
          ),
        ),

        // Bottom violet silk waves + diagonal corner triple ribbons
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _RewardsWavesPainter()),
          ),
        ),

        // Right 3D golden trophy gift scene + purple dome pedestal
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _RewardsGiftPodiumPainter()),
          ),
        ),

        // 3 crisp white motion burst dashes hugging top-right corner of "Rewards"
        const Positioned(
          left: 904,
          top: 22,
          width: 68,
          height: 48,
          child: IgnorePointer(
            child: CustomPaint(painter: _RewardsBurstDashesPainter()),
          ),
        ),

        // Heavy italic Segoe UI "Earn More"
        const Positioned(
          left: 234,
          top: 72,
          width: 398,
          height: 70,
          child: Align(
            alignment: Alignment.centerRight,
            child: _HeavyRewardsSegoeText(
              text: 'Earn More',
              fontSize: 50,
              color: Color(0xFF0E0A42),
              letterSpacing: -0.9,
              extraStroke: 1.6,
            ),
          ),
        ),

        // Skewed glossy hot-pink capsule behind "Rewards"
        const Positioned(
          left: 646,
          top: 64,
          width: 298,
          height: 80,
          child: _HotPinkRewardsPill(fontSize: 48),
        ),

        // Curved golden brush underline beneath "Rewards"
        const Positioned(
          left: 656,
          top: 146,
          width: 262,
          height: 14,
          child: IgnorePointer(
            child: CustomPaint(painter: _RewardsGoldUnderlinePainter()),
          ),
        ),

        // 2-line subtitle
        const Positioned(
          left: 356,
          top: 174,
          width: 556,
          child: Text(
            'Complete tasks, play tests and\nrefer friends to earn bonus coins!',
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

        // Clean glossy golden "How to Earn?" CTA (no dark orange bottom lip)
        Positioned(
          left: 416,
          top: 256,
          width: 448,
          height: 105,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 480,
              height: 113,
              child: _GoldenHowToEarnButton(onTap: onHowToEarn),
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
              child: _RewardsFeatureCard3D(
                line1: 'Daily',
                line2: 'Tasks',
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
                icon: Icons.task_alt_rounded,
                onTap: onHowToEarn,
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
              child: _RewardsFeatureCard3D(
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
                onTap: onHowToEarn,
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
              child: _RewardsFeatureCard3D(
                line1: 'Refer &',
                line2: 'Earn',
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
                icon: Icons.card_giftcard_rounded,
                onTap: onHowToEarn,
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
class _RewardsMobileArtboard extends StatelessWidget {
  final double maxW;
  final String studentAsset;
  final VoidCallback? onHowToEarn;

  const _RewardsMobileArtboard({
    required this.maxW,
    required this.studentAsset,
    this.onHowToEarn,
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
          const RepaintBoundary(
            child: CustomPaint(
              painter: _RewardsBackdropPainter(isCompact: true),
            ),
          ),
          const RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RewardsWavesPainter(isCompact: true),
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
                  // Soft sunburst halo behind gift box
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

                  // Left Student Cutout with purple contour shadow & soft edge fade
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
                              child: _StudentWithPurpleShadow(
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
                        painter: _RewardsCornerRibbonPainter(),
                      ),
                    ),
                  ),

                  // Right 3D Gift Box + Laurels + Purple Dome Podium
                  Positioned(
                    left: 995,
                    top: (cardsTop - 340 - 20 * t).clamp(8.0, virtualHeight),
                    width: 480,
                    height: 410,
                    child: const IgnorePointer(
                      child: CustomPaint(
                        painter: _RewardsMobileGiftPainter(),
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _HeavyRewardsSegoeText(
                                  text: 'Earn More ',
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
                                        painter: _RewardsBurstDashesPainter(),
                                      ),
                                    ),
                                    const Positioned(
                                      left: 6,
                                      right: 6,
                                      bottom: -14,
                                      child: CustomPaint(
                                        size: Size.fromHeight(14),
                                        painter: _RewardsGoldUnderlinePainter(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 80 + 10 * t,
                                      child: _HotPinkRewardsPill(
                                        fontSize: 48 + 4 * t,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 18 + 20 * t),
                            Text(
                              'Complete tasks, play tests and\nrefer friends to earn bonus coins!',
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
                              width: 458 + 38 * t,
                              height: 108 + 10 * t,
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: SizedBox(
                                  width: 480,
                                  height: 113,
                                  child: _GoldenHowToEarnButton(
                                    onTap: onHowToEarn,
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
                        child: _RewardsFeatureCard3D(
                          line1: 'Daily',
                          line2: 'Tasks',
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
                          icon: Icons.task_alt_rounded,
                          onTap: onHowToEarn,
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
                        child: _RewardsFeatureCard3D(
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
                          onTap: onHowToEarn,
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
                        child: _RewardsFeatureCard3D(
                          line1: 'Refer &',
                          line2: 'Earn',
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
                          icon: Icons.card_giftcard_rounded,
                          onTap: onHowToEarn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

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

// =============================================================================
// SHARED WIDGETS
// =============================================================================
class _StudentWithPurpleShadow extends StatelessWidget {
  final String assetPath;
  final double blurSigma;
  final Offset shadowOffset;

  const _StudentWithPurpleShadow({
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

class _HeavyRewardsSegoeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double letterSpacing;
  final double extraStroke;

  const _HeavyRewardsSegoeText({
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

class _HotPinkRewardsPill extends StatelessWidget {
  final double fontSize;

  const _HotPinkRewardsPill({required this.fontSize});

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
          border: Border.all(color: const Color(0xFFFF88CB), width: 1.6),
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
                child: _HeavyRewardsSegoeText(
                  text: 'Rewards',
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

class _GoldenHowToEarnButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _GoldenHowToEarnButton({this.onTap});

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
                          'How to Earn?',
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

class _RewardsFeatureCard3D extends StatelessWidget {
  final String line1;
  final String line2;
  final double skewDeg;
  final List<Color> faceColors;
  final List<Color> edgeColors;
  final List<Color> sqColors;
  final Color sqStroke;
  final IconData icon;
  final VoidCallback? onTap;

  const _RewardsFeatureCard3D({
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
                  border: Border.all(color: Colors.white, width: 3.2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                                    Icon(icon, size: 46, color: Colors.white),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                          style: const TextStyle(
                            fontSize: 24.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF120C3A),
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
// PAINTERS (Exact Contest-matching Backdrop, Waves, Ribbons & 3D Gift Scene)
// =============================================================================
class _RewardsBackdropPainter extends CustomPainter {
  final bool isCompact;

  const _RewardsBackdropPainter({this.isCompact = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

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

    // Soft radiant glow halo behind the golden coin centerpiece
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

    // Top-left sparkle dots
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

    // Right-edge 3×6 white rounded-square halftone grid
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
  bool shouldRepaint(covariant _RewardsBackdropPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _RewardsWavesPainter extends CustomPainter {
  final bool isCompact;

  const _RewardsWavesPainter({this.isCompact = false});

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
      // Bold diagonal corner triple ribbons overlapping bottom-left of student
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
  }

  @override
  bool shouldRepaint(covariant _RewardsWavesPainter oldDelegate) =>
      oldDelegate.isCompact != isCompact;
}

class _RewardsCornerRibbonPainter extends CustomPainter {
  const _RewardsCornerRibbonPainter();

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
  bool shouldRepaint(covariant _RewardsCornerRibbonPainter oldDelegate) =>
      false;
}

class _RewardsGiftPodiumPainter extends CustomPainter {
  const _RewardsGiftPodiumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(1254, 42);
    canvas.scale(0.68);
    canvas.translate(-1272, -16);
    _paintRewardsGiftScene(canvas, 1272, 128);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RewardsGiftPodiumPainter oldDelegate) => false;
}

class _RewardsMobileGiftPainter extends CustomPainter {
  const _RewardsMobileGiftPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.50, size.height * 0.54);
    canvas.scale(1.18);
    canvas.translate(-1272, -138);
    _paintRewardsGiftScene(canvas, 1272, 128);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RewardsMobileGiftPainter oldDelegate) => false;
}

/// Pure-Flutter 3D Golden Gift Box with purple satin ribbon + floating coins
/// + symmetrical golden laurel branches + glossy purple cylindrical podium.
void _paintRewardsGiftScene(Canvas canvas, double cx, double giftY) {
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
    Rect.fromCenter(center: Offset(cx, 238), width: 148, height: 30),
    Paint()
      ..color = const Color(0xFF2E086E).withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
  );

  // Symmetrical golden laurel wreath arcs hugging the hero coin smoothly
  _drawRewardsLaurel(canvas, cx, giftY + 10, mirror: false);
  _drawRewardsLaurel(canvas, cx, giftY + 10, mirror: true);

  // Single bold glossy 3D Golden Star Coin centerpiece
  canvas.save();
  canvas.translate(cx, giftY + 6);

  _drawHeroRewardCoin(canvas, const Offset(0, 4), 84);

  // Crisp 4-point white star glints on hero coin rim
  _drawCoinSparkle(canvas, const Offset(-52, -56), 15);
  _drawCoinSparkle(canvas, const Offset(56, 48), 11);

  canvas.restore();
}

void _drawHeroRewardCoin(Canvas canvas, Offset center, double r) {
  canvas.save();
  canvas.translate(center.dx, center.dy);

  // Deep bronze-amber 3D edge thickness
  canvas.drawCircle(
    const Offset(0, 12),
    r,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFF9E4400),
          Color(0xFFD97706),
          Color(0xFFB45309),
          Color(0xFF7A3000),
        ],
      ).createShader(Rect.fromCircle(center: const Offset(0, 12), radius: r)),
  );

  // Outer gleaming metallic gold rim face
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.75, -1.0),
        end: Alignment(0.75, 1.0),
        colors: [
          Color(0xFFFFFBC2),
          Color(0xFFFFDC2E),
          Color(0xFFF5A200),
          Color(0xFFC96800),
        ],
        stops: [0.0, 0.28, 0.68, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
  );
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..color = const Color(0xFFA85200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );

  // Recessed inner golden disc with subtle milled inner ring ticks
  final innerR = r * 0.78;
  canvas.drawCircle(
    Offset.zero,
    innerR,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE69100),
          Color(0xFFFFCA14),
          Color(0xFFFFDF4A),
          Color(0xFFD97706),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: innerR)),
  );
  canvas.drawCircle(
    Offset.zero,
    innerR,
    Paint()
      ..color = const Color(0xFFFFF3A1).withValues(alpha: 0.80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6,
  );
  final innerTickPaint = Paint()
    ..color = const Color(0xFF9C4700).withValues(alpha: 0.25)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;
  for (int i = 0; i < 24; i++) {
    final angle = i * (2 * math.pi / 24);
    canvas.drawLine(
      Offset(math.cos(angle) * (r * 0.84), math.sin(angle) * (r * 0.84)),
      Offset(math.cos(angle) * (r * 0.90), math.sin(angle) * (r * 0.90)),
      innerTickPaint,
    );
  }

  // Crisp glossy embossed "$" emblem matching Icons.monetization_on_rounded
  final dollarShadowTp = TextPainter(
    text: TextSpan(
      text: r'$',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: r * 1.18,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF9A3E00),
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  dollarShadowTp.paint(
    canvas,
    Offset(-dollarShadowTp.width / 2 + 2.5, -dollarShadowTp.height / 2 + 3.5),
  );

  final dollarTp = TextPainter(
    text: TextSpan(
      text: r'$',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: r * 1.18,
        fontWeight: FontWeight.w900,
        height: 1.0,
        foreground: Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFFF8C4),
              Color(0xFFFFE066),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.52)),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  dollarTp.paint(
    canvas,
    Offset(-dollarTp.width / 2, -dollarTp.height / 2 - 1),
  );

  // Crisp glossy upper-left specular reflection arc
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r - 3)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-r * 0.78, -r * 0.10)
      ..quadraticBezierTo(-r * 0.45, -r * 0.85, r * 0.35, -r * 0.72)
      ..quadraticBezierTo(-r * 0.18, -r * 0.48, -r * 0.78, -r * 0.10)
      ..close(),
    Paint()..color = Colors.white.withValues(alpha: 0.42),
  );
  canvas.restore();

  canvas.restore();
}

void _drawCoinSparkle(Canvas canvas, Offset center, double r) {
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

void _drawRewardsLaurel(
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

  // Smooth circular golden stem hugging the coin (stops cleanly under tip leaf)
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

  // Plump glossy golden teardrop leaf (origin at base, pointing straight UP)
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

  // 6 evenly spaced leaf pairs tapering smoothly upward along the circular arc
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

    // Outer leaf fanning gracefully away from coin
    drawLeaf(x, y, tangentRot - 0.56, scale, outerLeafPaint);
    // Inner leaf fanning gently along coin border
    drawLeaf(x, y, tangentRot + 0.42, scale * 0.86, innerLeafPaint);
  }

  // Crisp single crown tip leaf capping the stem end (no bare stem poking out!)
  final tipTheta = endDeg * math.pi / 180;
  drawLeaf(
    math.cos(tipTheta) * arcR,
    math.sin(tipTheta) * arcR,
    tipTheta - math.pi + 0.04,
    0.78,
    innerLeafPaint,
  );

  canvas.restore();
}

class _RewardsGoldUnderlinePainter extends CustomPainter {
  const _RewardsGoldUnderlinePainter();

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
  bool shouldRepaint(covariant _RewardsGoldUnderlinePainter oldDelegate) =>
      false;
}

class _RewardsBurstDashesPainter extends CustomPainter {
  const _RewardsBurstDashesPainter();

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
  bool shouldRepaint(covariant _RewardsBurstDashesPainter oldDelegate) => false;
}
