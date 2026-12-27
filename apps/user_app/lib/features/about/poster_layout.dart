import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';

/// Shared Rankearn brand poster scaffold with glossy emerald & gold waves,
/// frosted porcelain elevation on desktop, and responsive full-width mobile layout.
class RankearnPosterScaffold extends StatelessWidget {
  final Widget heroContent;
  final List<Widget> bodySections;
  final Widget footerContent;
  final double footerHeight;

  const RankearnPosterScaffold({
    super.key,
    required this.heroContent,
    required this.bodySections,
    required this.footerContent,
    this.footerHeight = 112,
  });

  static const deepGreen = Color(0xFF065F46);
  static const forestText = Color(0xFF064E3B);
  static const gold = Color(0xFFFACC15);
  static const amber = Color(0xFFF59E0B);
  static const mintCardBg = Color(0xFFEBF9F1);
  static const mintBorder = Color(0xFFD1FAE5);
  static const creamCardBg = Color(0xFFFEFCE8);
  static const creamBorder = Color(0xFFFEF08A);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final isDesktop = constraints.maxWidth >= 1024;
            final hPad = isDesktop ? 40.0 : (isWide ? 28.0 : 16.0);

            Widget constrainContent(Widget child) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1600),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: child,
                    ),
                  ),
                );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Full-width Top Curved Glossy Header + Hero
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      const Color(0xFFECFDF5),
                                      Colors.white.withValues(alpha: 0.94),
                                      Colors.white,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: topPad + (isDesktop ? 96 : 88),
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _PosterTopWavePainter(),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 1600),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        hPad,
                                        topPad + (isDesktop ? 14 : 12),
                                        hPad,
                                        0,
                                      ),
                                      child: Row(
                                        children: [
                                          // Frosted glass back button
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white
                                                  .withValues(alpha: 0.18),
                                              border: Border.all(
                                                color: Colors.white
                                                    .withValues(alpha: 0.40),
                                                width: 1.2,
                                              ),
                                            ),
                                            child: Material(
                                              color: Colors.transparent,
                                              shape: const CircleBorder(),
                                              child: InkWell(
                                                onTap: () =>
                                                    Navigator.of(context)
                                                        .maybePop(),
                                                customBorder:
                                                    const CircleBorder(),
                                                child: const Padding(
                                                  padding: EdgeInsets.all(8),
                                                  child: Icon(
                                                    Icons.arrow_back_rounded,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const GlossyIconPod(
                                            icon: Icons.emoji_events_rounded,
                                            gradient: AppGlossyGradients.amber,
                                            color: Color(0xFFF59E0B),
                                            size: 38,
                                            iconSize: 22,
                                            radius: 12,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .baseline,
                                                  textBaseline:
                                                      TextBaseline.alphabetic,
                                                  children: [
                                                    const Text(
                                                      'Rank',
                                                      style: TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontSize: 22,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: Colors.white,
                                                        letterSpacing: -0.4,
                                                        height: 1.05,
                                                      ),
                                                    ),
                                                    ShaderMask(
                                                      blendMode:
                                                          BlendMode.srcIn,
                                                      shaderCallback:
                                                          (bounds) =>
                                                              const LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Color(0xFFFFF08A),
                                                          Color(0xFFFACC15),
                                                          Color(0xFFF59E0B),
                                                        ],
                                                      ).createShader(bounds),
                                                      child: const Text(
                                                        'earn',
                                                        style: TextStyle(
                                                          fontFamily: 'Inter',
                                                          fontSize: 22,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: Colors.white,
                                                          letterSpacing: -0.4,
                                                          height: 1.05,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const Text(
                                                  'Learn • Practice • Earn',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFFD1FAE5),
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
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: isDesktop ? 22 : 18,
                                  ),
                                  child: constrainContent(heroContent),
                                ),
                              ],
                            ),
                          ],
                        ),

                        constrainContent(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: bodySections,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Full-width Bottom Curved Glossy Footer
                    SizedBox(
                      height: footerHeight,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PosterBottomWavePainter(),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 18,
                            child: constrainContent(footerContent),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Reusable glossy tinted porcelain card used across all 5 info/legal screens.
class PosterGlossyCard extends StatelessWidget {
  final Widget child;
  final Color accent;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  const PosterGlossyCard({
    super.key,
    required this.child,
    this.accent = const Color(0xFF10B981),
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final outerRadius = BorderRadius.circular(radius);
    final innerRadius = BorderRadius.circular((radius - 1.8).clamp(4.0, 999.0));

    final cardContent = ClipRRect(
      borderRadius: innerRadius,
      child: Stack(
        children: [
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.30),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(accent, topAlpha: 22),
        borderRadius: outerRadius,
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.13),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Color(0x0A182258),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: onTap == null
          ? cardContent
          : Material(
              color: Colors.transparent,
              borderRadius: outerRadius,
              child: InkWell(
                onTap: onTap,
                borderRadius: outerRadius,
                child: cardContent,
              ),
            ),
    );
  }
}

/// Reusable glossy amber section pill flanked by soft gradient dividers.
class PosterSectionDivider extends StatelessWidget {
  final String title;

  const PosterSectionDivider({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxPillW = (constraints.maxWidth - 48).clamp(80.0, 460.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(
              child: Divider(color: Color(0xFFD9E6DF), thickness: 1.2),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxPillW),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFBE0), Color(0xFFFEF08A)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1FD97706),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: RankearnPosterScaffold.forestText,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: Color(0xFFD9E6DF), thickness: 1.2),
            ),
          ],
        );
      },
    );
  }
}

/// Glossy radial halo placed behind poster hero illustrations.
class PosterHeroGlow extends StatelessWidget {
  final double size;

  const PosterHeroGlow({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color(0xFFFDE047),
            Color(0xAAFACD15),
            Color(0x00FACC15),
          ],
          stops: [0.0, 0.56, 1.0],
        ),
      ),
    );
  }
}

/// Title with second word highlighted inside a glossy warm amber pill.
class PosterHighlightedTitle extends StatelessWidget {
  final String prefix;
  final String highlighted;

  const PosterHighlightedTitle({
    super.key,
    required this.prefix,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        Text(
          prefix,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: RankearnPosterScaffold.forestText,
            letterSpacing: -0.5,
            height: 1.1,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF06A), Color(0xFFFACC15), Color(0xFFF59E0B)],
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33D97706),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11.5),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.36),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 3.5),
                  child: Text(
                    highlighted,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: RankearnPosterScaffold.forestText,
                      letterSpacing: -0.5,
                      height: 1.12,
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

class PosterBurstPainter extends CustomPainter {
  const PosterBurstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = RankearnPosterScaffold.deepGreen
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final angles = [-math.pi * 0.72, -math.pi * 0.45, -math.pi * 0.18];
    final origin = Offset(size.width * 0.2, size.height * 0.85);
    for (final a in angles) {
      final p1 = origin + Offset(math.cos(a) * 5, math.sin(a) * 5);
      final p2 = origin + Offset(math.cos(a) * 12, math.sin(a) * 12);
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PosterTopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final goldPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.42)
      ..cubicTo(w * 0.78, h * 0.62, w * 0.42, h * 0.94, 0, h * 0.90)
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    final greenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.94, 0)
      ..cubicTo(w * 0.76, h * 0.44, w * 0.50, h * 0.86, 0, h * 0.88)
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withValues(alpha: 0.18), 6, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);

    // Glossy soft highlight sheen curve
    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.68, 0)
      ..cubicTo(w * 0.48, h * 0.34, w * 0.25, h * 0.54, 0, h * 0.60)
      ..close();
    canvas.drawPath(
      highlightPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x28FFFFFF), Color(0x04FFFFFF)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.68, h * 0.60)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PosterBottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final goldPath = Path()
      ..moveTo(0, h * 0.28)
      ..cubicTo(w * 0.28, h * 0.02, w * 0.64, h * 0.38, w, h * 0.12)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    final greenPath = Path()
      ..moveTo(0, h * 0.38)
      ..cubicTo(w * 0.26, h * 0.14, w * 0.64, h * 0.44, w, h * 0.22)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withValues(alpha: 0.16), 5, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);

    // Subtle top sheen band along footer wave
    final sheenPath = Path()
      ..moveTo(0, h * 0.38)
      ..cubicTo(w * 0.26, h * 0.14, w * 0.64, h * 0.44, w, h * 0.22)
      ..lineTo(w, h * 0.50)
      ..cubicTo(w * 0.64, h * 0.64, w * 0.26, h * 0.40, 0, h * 0.58)
      ..close();
    canvas.drawPath(sheenPath, Paint()..color = const Color(0x14FFFFFF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
