import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Bright lavender-violet glossy "All-India Mega Contests" Hero Banner powered
/// by the shared [GlossyHeroBannerTemplate] design system component.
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
    return GlossyHeroBannerTemplate(
      leadingText: 'All-India Mega',
      pillText: 'Contests',
      desktopHeadlineFontSize: 46,
      desktopCtaFontSize: 34,
      subtitle:
          'Compete with thousands of students and\nwin coins, prizes & certificates!',
      ctaLabel: 'Explore Contests',
      onCtaTap: onExploreTap,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Compete',
          line2: 'Live',
          icon: Icons.groups_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Win',
          line2: 'Rewards',
          icon: Icons.card_giftcard_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Get',
          line2: 'Certificates',
          icon: Icons.card_membership_rounded,
        ),
      ],
      scenePainter: _paintContestTrophyScene,
    );
  }
}

void _paintContestTrophyScene(Canvas canvas, double cx) {
  // Smooth symmetrical golden laurel wreath arcs wrapping the trophy
  paintGlossyHeroLaurel(canvas, cx - 2, 118, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 118, mirror: true);

  // Giant 3D Golden Trophy Cup
  canvas.save();
  canvas.translate(cx, 128);
  canvas.scale(1.38);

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

  // Twinkle glints flanking trophy
  paintGlossyHeroSparkle(canvas, Offset(cx - 68, 28), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx + 82, 54), 12);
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
