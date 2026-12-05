import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared Rankearn brand poster scaffold with curved emerald & gold waves.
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
    this.footerHeight = 108,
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
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Curved Header + Hero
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
                                    const Color(0xFFF0FDF4),
                                    Colors.white.withAlpha(240),
                                    Colors.white,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: topPad + 84,
                            width: double.infinity,
                            child: CustomPaint(painter: _PosterTopWavePainter()),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  14,
                                  topPad + 10,
                                  16,
                                  0,
                                ),
                                child: Row(
                                  children: [
                                    Material(
                                      color: Colors.white.withAlpha(36),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.of(context).maybePop(),
                                        customBorder: const CircleBorder(),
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
                                    const SizedBox(width: 10),
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(28),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: const Icon(
                                        Icons.emoji_events_rounded,
                                        color: gold,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          RichText(
                                            text: const TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: 'Rank',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'Plus Jakarta Sans',
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                    letterSpacing: -0.5,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: 'earn',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'Plus Jakarta Sans',
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.w900,
                                                    color: gold,
                                                    letterSpacing: -0.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Text(
                                            'Learn • Practice • Earn',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  isWide ? 28 : 16,
                                  18,
                                  isWide ? 24 : 14,
                                  0,
                                ),
                                child: heroContent,
                              ),
                            ],
                          ),
                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 28 : 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: bodySections,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Bottom Curved Footer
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
                              left: isWide ? 28 : 16,
                              right: isWide ? 28 : 16,
                              bottom: 16,
                              child: footerContent,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Title with second word highlighted inside a warm yellow pill + burst accent.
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
      runSpacing: 4,
      children: [
        Text(
          prefix,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: RankearnPosterScaffold.forestText,
            letterSpacing: -0.7,
            height: 1.1,
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFACC15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                highlighted,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: RankearnPosterScaffold.forestText,
                  letterSpacing: -0.6,
                  height: 1.15,
                ),
              ),
            ),
            const Positioned(
              right: -18,
              top: -8,
              child: CustomPaint(
                size: Size(18, 18),
                painter: PosterBurstPainter(),
              ),
            ),
          ],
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

    // 1. Sleek golden-amber ribbon wave peeking along the right curve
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
      ..cubicTo(
        w * 0.78,
        h * 0.62,
        w * 0.42,
        h * 0.94,
        0,
        h * 0.90,
      )
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    // 2. Deep emerald main S-wave (keeps brand + tagline cleanly on green)
    final greenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.94, 0)
      ..cubicTo(
        w * 0.76,
        h * 0.44,
        w * 0.50,
        h * 0.86,
        0,
        h * 0.88,
      )
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withAlpha(45), 6, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);

    // 3. Subtle translucent highlight curve for depth
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(14)
      ..style = PaintingStyle.fill;
    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.65, 0)
      ..cubicTo(
        w * 0.48,
        h * 0.34,
        w * 0.25,
        h * 0.56,
        0,
        h * 0.62,
      )
      ..close();
    canvas.drawPath(highlightPath, highlightPaint);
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
      ..cubicTo(
        w * 0.28,
        h * 0.02,
        w * 0.64,
        h * 0.38,
        w,
        h * 0.12,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    final greenPath = Path()
      ..moveTo(0, h * 0.38)
      ..cubicTo(
        w * 0.26,
        h * 0.14,
        w * 0.64,
        h * 0.44,
        w,
        h * 0.22,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withAlpha(40), 5, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
