import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'glossy_hero_banner_template.dart';

/// Bright lavender-violet glossy Live Tests Hero Banner powered by
/// [GlossyHeroBannerTemplate].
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
    return GlossyHeroBannerTemplate(
      leadingText: 'Live',
      pillText: 'Tests',
      desktopHeadlineFontSize: 52,
      subtitle: 'Compete in real-time and\nwin exciting rewards!',
      ctaLabel: 'Join Live Test',
      hiddenSemanticsText: 'Live Tests',
      badge: const GlossyHeroBadgeData(
        label: 'LIVE NOW',
        color: Color(0xFFE11D48),
        showGlowingDot: true,
      ),
      imageAssetPath: imageAssetPath,
      onCtaTap: onJoinLiveTest ?? onBannerTap,
      borderRadius: borderRadius,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Real-time',
          line2: 'Ranking',
          icon: Icons.leaderboard_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Win',
          line2: 'Coins',
          icon: Icons.monetization_on_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'All India',
          line2: 'Compete',
          icon: Icons.public_rounded,
        ),
      ],
      scenePainter: _paintLiveBroadcastScene,
    );
  }
}

void _paintLiveBroadcastScene(Canvas canvas, double cx) {
  paintGlossyHeroLaurel(canvas, cx - 2, 116, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 116, mirror: true);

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

  final c = Offset(cx, 112);

  // Expanding translucent signal wave arcs
  for (final (r, op) in const [(96.0, 0.36), (78.0, 0.52)]) {
    final wavePaint = Paint()
      ..color = const Color(0xFFFFE5F1).withValues(alpha: op)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi * 0.82,
      math.pi * 0.64,
      false,
      wavePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      math.pi * 0.18,
      math.pi * 0.64,
      false,
      wavePaint,
    );
  }

  // 3D crimson-pink broadcast medallion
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
        colors: [Color(0xFFFF7AA8), Color(0xFFE11D48), Color(0xFF9F1239)],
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

  // Glossy play triangle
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

  // Specular arc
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

  // Floating golden "LIVE" badge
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

  paintGlossyHeroSparkle(canvas, Offset(cx - 102, 30), 16);
  paintGlossyHeroSparkle(canvas, Offset(cx + 114, 78), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx - 92, 168), 11);
  paintGlossyHeroSparkle(canvas, Offset(cx + 96, 206), 12);
}
