import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'hero_promo_banner_painter.dart';

/// Glossy pastel-silk Hero Promotional Banner matching the Rankearn Home
/// widescreen template (`1520 × 556`). Renders the exact same proportional
/// composition across desktop, tablet, and mobile viewports.
///
/// Only the `"Start Learning"` CTA button triggers [onStartLearning]; the
/// three feature pills (`Practice Tests`, `Win Coins`, `Track Progress`) are
/// decorative.
class HeroPromoBanner extends StatelessWidget {
  static const String defaultStudentAsset =
      'assets/images/hero_student_cutout.png';

  final VoidCallback onStartLearning;
  final String? imageAssetPath;
  final BorderRadius? borderRadius;

  const HeroPromoBanner({
    super.key,
    required this.onStartLearning,
    this.imageAssetPath,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(28);
    final cornerRadius = radius.topLeft.x;
    final innerRadius = BorderRadius.circular(
      (cornerRadius - 1.8).clamp(0.0, 999.0),
    );
    final studentAsset = imageAssetPath ?? defaultStudentAsset;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 40 ||
            (constraints.hasBoundedHeight && constraints.maxHeight < 40)) {
          return const SizedBox.shrink();
        }

        final useContestDesktopHeight = constraints.maxWidth >= 740;
        final aspectHeight = constraints.maxWidth * (420 / 1560);
        // Unified height across all hero banners: 1560 × 420 ratio on tablet &
        // desktop, with a 174px minimum on compact mobile viewports.
        final bannerHeight = aspectHeight < 174.0 ? 174.0 : aspectHeight;
        final virtualHeight =
            (1520.0 * bannerHeight / constraints.maxWidth).clamp(556.0, 1100.0);

        const shadow = [
          BoxShadow(
            color: Color(0x2B7C56D9),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ];

        return Container(
          height: bannerHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: shadow,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                useContestDesktopHeight
                    ? _ContestHeightDesktopHeroBanner(
                        borderRadius: cornerRadius,
                        studentAsset: studentAsset,
                        onStartLearning: onStartLearning,
                      )
                    : _WideHeroBanner(
                        borderRadius: cornerRadius,
                        studentAsset: studentAsset,
                        virtualHeight: virtualHeight,
                        onStartLearning: onStartLearning,
                      ),
                // Crisp double-rimmed white glass card edge matching all glossy cards
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(
                          color: Colors.white,
                          width: 2.0,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(1.8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: innerRadius,
                            border: Border.all(
                              color: const Color(0xD9EFE8FF),
                              width: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StudentPortraitSlot extends StatelessWidget {
  final String assetPath;

  const _StudentPortraitSlot({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    Widget silhouetteLayer({
      required Color color,
      required double sigma,
      required Offset offset,
    }) {
      return Transform.translate(
        offset: offset,
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: ui.TileMode.decal,
          ),
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.low,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // Soft ambient pink-magenta studio halo behind shoulders & head
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.08, -0.05),
                  radius: 0.62,
                  colors: [
                    Color(0x52FF2FC8),
                    Color(0x24E879F9),
                    Color(0x00FF85EC),
                  ],
                  stops: [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),

          // Deep wide pink-orchid drop shadow matching exact portrait silhouette
          IgnorePointer(
            child: silhouetteLayer(
              color: const Color(0x52D61FBA),
              sigma: 26,
              offset: const Offset(10, 12),
            ),
          ),

          // Crisp closer hot-pink rim glow hugging hair, dupatta & notebook
          IgnorePointer(
            child: silhouetteLayer(
              color: const Color(0x6BFF2EC4),
              sigma: 12,
              offset: const Offset(4, 3),
            ),
          ),

          // Sharp foreground student portrait
          Image.asset(
            assetPath,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, _, _) => const RepaintBoundary(
              child: CustomPaint(
                painter: HeroBannerGirlPortraitPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContestHeightDesktopHeroBanner extends StatelessWidget {
  final double borderRadius;
  final String studentAsset;
  final VoidCallback onStartLearning;

  const _ContestHeightDesktopHeroBanner({
    required this.borderRadius,
    required this.studentAsset,
    required this.onStartLearning,
  });

  @override
  Widget build(BuildContext context) {
    // Exact Contest vertical height artboard (1560 × 420).
    // Scales each locked visual group uniformly by 420 / 556 so zero elements
    // (student PNG, book, mobile phone, crown, copy, CTA, 3 pills) ever drift.
    const double s = 420.0 / 556.0;
    const double girlHeight = 556.0 * 1.03 * s;
    const double girlWidth = girlHeight * (665.0 / 720.0);
    const double girlLeft = 204.0 * s - girlWidth * 0.50;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: HeroBannerBackdropPainter(borderRadius: borderRadius),
          ),
        ),
        FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: SizedBox(
            width: 1560,
            height: 420,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Left Student PNG — anchored flush left, slightly bigger & lifted
                Positioned(
                  left: 0,
                  top: 0,
                  width: 454 * s,
                  height: 420,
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
                        stops: [0.0, 0.88, 1.0],
                      ).createShader(bounds),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: girlLeft,
                            bottom: 10,
                            width: girlWidth,
                            height: girlHeight,
                            child: _StudentPortraitSlot(
                              assetPath: studentAsset,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Center Copy Group (crown, headline, pill, desc, CTA) — locked together
                Positioned(
                  left: 344,
                  top: 0,
                  width: 720 * s,
                  height: 420,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 720,
                      height: 556,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Positioned(
                            left: 271,
                            top: 5,
                            width: 190,
                            height: 86,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: HeroBannerCrownPainter(),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 56,
                            top: 84,
                            width: 624,
                            height: 72,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: const Text(
                                  'Learn & Practice',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Color(0xFF100C3B),
                                    fontSize: 60,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: -1.4,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Positioned(
                            left: 32,
                            top: 148,
                            width: 668,
                            height: 116,
                            child: _EarnRewardsPill(
                              pillWidth: 562,
                              pillHeight: 88,
                              fontSize: 62,
                              laurelSize: Size(64, 112),
                            ),
                          ),
                          const Positioned(
                            left: 68,
                            top: 266,
                            width: 600,
                            child: _HeroDescription(
                              fontSize: 28.5,
                              fontWeight: FontWeight.w600,
                              textAlign: TextAlign.left,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              dividerWidth: 108,
                              dividerHeight: 6.2,
                            ),
                          ),
                          Positioned(
                            left: 66,
                            top: 394,
                            width: 444,
                            height: 101,
                            child: _GlossyGoldenCtaButton(
                              onPressed: onStartLearning,
                              fontSize: 38,
                              arrowDiscSize: 67,
                            ),
                          ),
                          const Positioned(
                            left: 124,
                            top: 465,
                            width: 44,
                            height: 44,
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter:
                                    HeroBannerSparklePainter(warmGold: true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Right Book + Mobile Phone Scene + 3 Feature Pills — locked together
                Positioned(
                  left: 980,
                  top: 0,
                  width: 660 * s,
                  height: 420,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                    child: const SizedBox(
                      width: 660,
                      height: 556,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 140,
                            top: 0,
                            width: 510,
                            height: 420,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: Size(510, 420),
                                painter: HeroBannerScenePainter(),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 6,
                            top: 408,
                            child: _DecorativeFeaturePill(
                              width: 204,
                              height: 86,
                              horizontalPadding: 16,
                              iconType: HeroBannerMiniIconType.clipboardPencil,
                              line1: 'Practice',
                              line2: 'Tests',
                              fontSize: 21,
                              iconSize: 54,
                            ),
                          ),
                          Positioned(
                            left: 224,
                            top: 408,
                            child: _DecorativeFeaturePill(
                              width: 192,
                              height: 86,
                              horizontalPadding: 16,
                              iconType: HeroBannerMiniIconType.coinsMini,
                              line1: 'Win',
                              line2: 'Coins',
                              fontSize: 21,
                              iconSize: 54,
                            ),
                          ),
                          Positioned(
                            left: 430,
                            top: 408,
                            child: _DecorativeFeaturePill(
                              width: 204,
                              height: 86,
                              horizontalPadding: 16,
                              iconType: HeroBannerMiniIconType.barChart,
                              line1: 'Track',
                              line2: 'Progress',
                              fontSize: 21,
                              iconSize: 54,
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
        ),
      ],
    );
  }
}

class _WideHeroBanner extends StatelessWidget {
  final double borderRadius;
  final String studentAsset;
  final double virtualHeight;
  final VoidCallback onStartLearning;

  const _WideHeroBanner({
    required this.borderRadius,
    required this.studentAsset,
    required this.virtualHeight,
    required this.onStartLearning,
  });

  @override
  Widget build(BuildContext context) {
    final extra = (virtualHeight - 556.0).clamp(0.0, 544.0);
    final t = (extra / 240.0).clamp(0.0, 1.0);
    final topShift = extra * 0.16;
    final midShift = extra * 0.46;
    final bottomShift = extra * 0.78;
    final sceneShift = extra * 0.36;

    // Match Contest hero banner mobile student PNG size & position exactly
    // (converted from 1560-space to 1520-space via ratio 1520 / 1560).
    final girlHeight = t > 0
        ? (virtualHeight * 0.98).clamp(406.0, 662.0)
        : virtualHeight * 0.94;
    final girlWidth = t > 0
        ? girlHeight * (1297.0 / 1213.0) * 0.88
        : girlHeight * (665.0 / 720.0);
    final girlLeft = t > 0
        ? (-89.6 - 17.5 * t)
        : (204.0 - girlWidth * 0.52);
    final girlClipWidth = t > 0 ? (396.0 + 17.5 * t) : 414.0;
    final girlBottom = t > 0 ? (23.4 + 13.6 * t) : 0.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1: Full-bleed studio silk backdrop, corner ribbons & frosted frame
        RepaintBoundary(
          child: CustomPaint(
            painter: HeroBannerBackdropPainter(
              borderRadius: borderRadius,
            ),
          ),
        ),

        // Foreground exact desktop composition scaled proportionally
        FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: SizedBox(
            width: 1520,
            height: virtualHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Layer 1.5: Left student portrait cutout grounded flush at bottom
                // with soft right-edge fade so she blends cleanly beside hero copy.
                Positioned(
                  left: 0,
                  top: 0,
                  width: girlClipWidth,
                  height: virtualHeight,
                  child: ClipRect(
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: const [
                          Colors.white,
                          Colors.white,
                          Color(0x00FFFFFF),
                        ],
                        stops: t > 0
                            ? const [0.0, 0.78, 1.0]
                            : const [0.0, 0.88, 1.0],
                      ).createShader(bounds),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: girlLeft,
                            bottom: girlBottom,
                            width: girlWidth,
                            height: girlHeight,
                            child: _StudentPortraitSlot(
                              assetPath: studentAsset,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Layer 2–4: Main hero content shifted right by (334, 0) scale(0.985, 1)
                Positioned(
                  left: 334,
                  top: 0,
                  width: 1186,
                  height: virtualHeight,
                  child: Transform.scale(
                    scaleX: 0.985,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 1200,
                      height: virtualHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Right 3D illustration scene
                          Positioned(
                            left: 670,
                            top: sceneShift,
                            width: 510,
                            height: 420,
                            child: const RepaintBoundary(
                              child: CustomPaint(
                                size: Size(510, 420),
                                painter: HeroBannerScenePainter(),
                              ),
                            ),
                          ),

                          // Floating 3D golden crown
                          Positioned(
                            left: 271,
                            top: 5 + topShift,
                            width: 190,
                            height: 86,
                            child: const RepaintBoundary(
                              child: CustomPaint(
                                painter: HeroBannerCrownPainter(),
                              ),
                            ),
                          ),

                          // Bold italic headline: "Learn & Practice"
                          Positioned(
                            left: 56 - 6 * t,
                            top: 84 + topShift - 6 * t,
                            width: 624 + 16 * t,
                            height: 72 + 20 * t,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Learn & Practice',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: const Color(0xFF100C3B),
                                    fontSize: 60 + 18 * t,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: -1.4,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Glossy "Earn Rewards" capsule pill + flanking golden laurels
                          Positioned(
                            left: 32,
                            top: 148 + topShift + 12 * t,
                            width: 668,
                            height: 116 + 24 * t,
                            child: _EarnRewardsPill(
                              pillWidth: 562,
                              pillHeight: 88 + 24 * t,
                              fontSize: 62 + 12 * t,
                              laurelSize: Size(64, 112 + 18 * t),
                            ),
                          ),

                          // 2-line description + lavender pill behind "Rankearn."
                          Positioned(
                            left: 68,
                            top: 266 + midShift - 4 * t,
                            width: 600 + 36 * t,
                            child: _HeroDescription(
                              fontSize: 28.5 + 10.0 * t,
                              fontWeight:
                                  t > 0.3 ? FontWeight.w700 : FontWeight.w600,
                              textAlign: TextAlign.left,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              dividerWidth: 108 + 28 * t,
                              dividerHeight: 6.2 + 1.8 * t,
                            ),
                          ),

                          // Interactive glossy 3D golden "Start Learning" CTA button
                          Positioned(
                            left: 66,
                            top: 394 + bottomShift - 18 * t,
                            width: 444,
                            height: 101 + 21 * t,
                            child: _GlossyGoldenCtaButton(
                              onPressed: onStartLearning,
                              fontSize: 38 + 9 * t,
                              arrowDiscSize: 67 + 11 * t,
                            ),
                          ),

                          // Warm lens flare kissing bottom-left of CTA
                          Positioned(
                            left: 124,
                            top: 465 + bottomShift - 18 * t,
                            width: 44,
                            height: 44,
                            child: const IgnorePointer(
                              child: CustomPaint(
                                painter:
                                    HeroBannerSparklePainter(warmGold: true),
                              ),
                            ),
                          ),

                          // 3 decorative frosted white feature pills
                          Positioned(
                            left: 536,
                            top: 408 + bottomShift - 10 * t,
                            child: _DecorativeFeaturePill(
                              width: 204,
                              height: 86 + 22 * t,
                              horizontalPadding: 16 - 5 * t,
                              iconType: HeroBannerMiniIconType.clipboardPencil,
                              line1: 'Practice',
                              line2: 'Tests',
                              fontSize: 21 + 7 * t,
                              iconSize: 54 - 8 * t,
                            ),
                          ),
                          Positioned(
                            left: 754,
                            top: 408 + bottomShift - 10 * t,
                            child: _DecorativeFeaturePill(
                              width: 192,
                              height: 86 + 22 * t,
                              horizontalPadding: 16 - 5 * t,
                              iconType: HeroBannerMiniIconType.coinsMini,
                              line1: 'Win',
                              line2: 'Coins',
                              fontSize: 21 + 7 * t,
                              iconSize: 54 - 8 * t,
                            ),
                          ),
                          Positioned(
                            left: 960,
                            top: 408 + bottomShift - 10 * t,
                            child: _DecorativeFeaturePill(
                              width: 204,
                              height: 86 + 22 * t,
                              horizontalPadding: 16 - 5 * t,
                              iconType: HeroBannerMiniIconType.barChart,
                              line1: 'Track',
                              line2: 'Progress',
                              fontSize: 21 + 7 * t,
                              iconSize: 54 - 8 * t,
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
        ),
      ],
    );
  }
}

class _EarnRewardsPill extends StatelessWidget {
  final double pillWidth;
  final double pillHeight;
  final double fontSize;
  final Size laurelSize;

  const _EarnRewardsPill({
    required this.pillWidth,
    required this.pillHeight,
    required this.fontSize,
    required this.laurelSize,
  });

  @override
  Widget build(BuildContext context) {
    final radius = pillHeight / 2;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Left golden laurel
        Positioned(
          left: 0,
          child: SizedBox(
            width: laurelSize.width,
            height: laurelSize.height,
            child: const RepaintBoundary(
              child: CustomPaint(painter: HeroBannerLaurelPainter()),
            ),
          ),
        ),
        // Right mirrored golden laurel
        Positioned(
          right: 0,
          child: SizedBox(
            width: laurelSize.width,
            height: laurelSize.height,
            child: const RepaintBoundary(
              child: CustomPaint(
                painter: HeroBannerLaurelPainter(mirror: true),
              ),
            ),
          ),
        ),
        // Glowing outer gradient border capsule
        Container(
          width: pillWidth,
          height: pillHeight,
          padding: EdgeInsets.all(pillHeight * 0.048),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFF85EC),
                Color(0xFFFF2BC2),
                Color(0xFFAA3BFF),
                Color(0xFF691EE0),
              ],
              stops: [0.0, 0.32, 0.68, 1.0],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x575A0470),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 4),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Main magenta-to-purple fill
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius - 4),
                      gradient: const LinearGradient(
                        begin: Alignment(-1.0, -0.2),
                        end: Alignment(1.0, 0.2),
                        colors: [
                          Color(0xFFEA0068),
                          Color(0xFFC2007B),
                          Color(0xFF7C058A),
                          Color(0xFF480473),
                        ],
                        stops: [0.0, 0.30, 0.62, 1.0],
                      ),
                    ),
                  ),
                ),
                // Inner beveled border ring
                Positioned.fill(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius - 6),
                      border: Border.all(
                        color: const Color(0x57FFFFFF),
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                // Upper softbox reflection gloss
                Positioned(
                  left: pillWidth * 0.04,
                  right: pillWidth * 0.04,
                  top: 0,
                  height: pillHeight * 0.44,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(radius - 6),
                        bottom: Radius.circular(pillWidth * 0.35),
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x61FFFFFF),
                          Color(0x14FFFFFF),
                          Color(0x00FFFFFF),
                        ],
                        stops: [0.0, 0.52, 1.0],
                      ),
                    ),
                  ),
                ),
                // Dual-color bold italic headline: "Earn" + gold "Rewards"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Earn ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -0.9,
                            height: 1.0,
                            shadows: const [
                              Shadow(
                                color: Color(0x752C003D),
                                blurRadius: 7,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFFF985),
                              Color(0xFFFFE124),
                              Color(0xFFFFA600),
                            ],
                            stops: [0.0, 0.42, 1.0],
                          ).createShader(bounds),
                          child: Text(
                            'Rewards',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: fontSize,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -0.9,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Top star flare
        Positioned(
          top: -laurelSize.height * 0.04,
          right: pillWidth * 0.34,
          child: SizedBox(
            width: pillHeight * 0.46,
            height: pillHeight * 0.46,
            child: const IgnorePointer(
              child: CustomPaint(painter: HeroBannerSparklePainter()),
            ),
          ),
        ),
        // Bottom star flare
        Positioned(
          bottom: -laurelSize.height * 0.04,
          left: pillWidth * 0.40,
          child: SizedBox(
            width: pillHeight * 0.40,
            height: pillHeight * 0.40,
            child: const IgnorePointer(
              child: CustomPaint(painter: HeroBannerSparklePainter()),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroDescription extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final CrossAxisAlignment crossAxisAlignment;
  final double dividerWidth;
  final double dividerHeight;

  const _HeroDescription({
    required this.fontSize,
    this.fontWeight = FontWeight.w600,
    required this.textAlign,
    required this.crossAxisAlignment,
    required this.dividerWidth,
    required this.dividerHeight,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: const Color(0xFF120F3C),
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: -0.35,
      height: 1.22,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: textAlign == TextAlign.center
              ? Alignment.center
              : Alignment.centerLeft,
          child: Text(
            'Take tests, improve your skills and',
            maxLines: 1,
            textAlign: textAlign,
            style: textStyle,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: textAlign == TextAlign.center
              ? Alignment.center
              : Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('earn coins with', style: textStyle),
              const SizedBox(width: 6),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: fontSize * 0.28,
                  vertical: fontSize * 0.06,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xC7E5D7FF),
                  borderRadius: BorderRadius.circular(fontSize * 0.34),
                ),
                child: Text(
                  'Rankearn.',
                  style: TextStyle(
                    color: const Color(0xFF0F0D3B),
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.45,
                    height: 1.12,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: fontSize * 0.38),
        Container(
          width: dividerWidth,
          height: dividerHeight,
          decoration: BoxDecoration(
            color: const Color(0xFFFF00B4),
            borderRadius: BorderRadius.circular(dividerHeight / 2),
          ),
        ),
      ],
    );
  }
}

class _GlossyGoldenCtaButton extends StatefulWidget {
  final VoidCallback onPressed;
  final double fontSize;
  final double arrowDiscSize;

  const _GlossyGoldenCtaButton({
    required this.onPressed,
    required this.fontSize,
    required this.arrowDiscSize,
  });

  @override
  State<_GlossyGoldenCtaButton> createState() => _GlossyGoldenCtaButtonState();
}

class _GlossyGoldenCtaButtonState extends State<_GlossyGoldenCtaButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed
        ? 0.972
        : _hovered
            ? 1.018
            : 1.0;

    return Semantics(
      button: true,
      label: 'Start Learning',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final lip = (h * 0.089).clamp(4.0, 9.0);
                final faceH = h - lip;
                final radius = faceH / 2;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 3D deep orange-amber bottom lip
                    Positioned(
                      left: 0,
                      right: 0,
                      top: lip,
                      height: faceH,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFF78A00), Color(0xFFD94F00)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(
                                201,
                                93,
                                0,
                                _hovered ? 0.44 : 0.36,
                              ),
                              blurRadius: _hovered ? 24 : 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Main bright glossy golden top face
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: faceH,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(radius),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFFFF86B),
                                      Color(0xFFFFDC1A),
                                      Color(0xFFFFAD00),
                                      Color(0xFFFF8D00),
                                    ],
                                    stops: [0.0, 0.28, 0.76, 1.0],
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFFFFEA70),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            // Upper white glossy reflection crescent
                            Positioned(
                              left: radius * 0.42,
                              right: radius * 0.42,
                              top: 3,
                              height: faceH * 0.36,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(radius),
                                    bottom: Radius.circular(faceH * 0.9),
                                  ),
                                  color: const Color(0x61FFFFFF),
                                ),
                              ),
                            ),
                            // Text + glossy purple arrow badge
                            Padding(
                              padding: EdgeInsets.only(
                                left: faceH * 0.38,
                                right: faceH * 0.16,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Start Learning',
                                          maxLines: 1,
                                          style: TextStyle(
                                            color: const Color(0xFF0C0F38),
                                            fontSize: widget.fontSize,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.7,
                                            height: 1.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: faceH * 0.12),
                                  _PurpleArrowDisc(size: widget.arrowDiscSize),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PurpleArrowDisc extends StatelessWidget {
  final double size;

  const _PurpleArrowDisc({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment(-0.6, -1.0),
          end: Alignment(0.6, 1.0),
          colors: [
            Color(0xFFC34EFF),
            Color(0xFF7C10E6),
            Color(0xFF4500A3),
          ],
          stops: [0.0, 0.45, 1.0],
        ),
        border: Border.all(
          color: const Color(0xFFE29AFF),
          width: size * 0.036,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x472E0078),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.06,
            width: size * 0.58,
            height: size * 0.24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size),
                color: const Color(0x52FFFFFF),
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: size * 0.58,
          ),
        ],
      ),
    );
  }
}

class _DecorativeFeaturePill extends StatelessWidget {
  final double width;
  final double height;
  final double horizontalPadding;
  final HeroBannerMiniIconType iconType;
  final String line1;
  final String line2;
  final double fontSize;
  final double iconSize;

  const _DecorativeFeaturePill({
    required this.width,
    required this.height,
    this.horizontalPadding = 16,
    required this.iconType,
    required this.line1,
    required this.line2,
    required this.fontSize,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xF5FFFFFF),
            Color(0xEBFAF8FF),
            Color(0xF0EFE8FF),
          ],
          stops: [0.0, 0.60, 1.0],
        ),
        border: Border.all(color: Colors.white, width: 2.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x295F3CA8),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: RepaintBoundary(
              child: CustomPaint(painter: HeroBannerMiniIconPainter(iconType)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line1,
                    style: TextStyle(
                      color: const Color(0xFF100C3D),
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.08,
                    ),
                  ),
                  Text(
                    line2,
                    style: TextStyle(
                      color: const Color(0xFF100C3D),
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.08,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
