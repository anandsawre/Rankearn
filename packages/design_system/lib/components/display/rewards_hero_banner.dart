import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glossy_hero_banner_template.dart';

/// Bright lavender-violet glossy Rewards Hero Banner powered by
/// [GlossyHeroBannerTemplate].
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
    return GlossyHeroBannerTemplate(
      leadingText: 'Earn More',
      pillText: 'Rewards',
      subtitle:
          'Complete tasks, play tests and\nrefer friends to earn bonus coins!',
      ctaLabel: 'How to Earn?',
      imageAssetPath: imageAssetPath,
      onCtaTap: onHowToEarn ?? onBannerTap,
      borderRadius: borderRadius,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Daily',
          line2: 'Tasks',
          icon: Icons.task_alt_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Win',
          line2: 'Coins',
          icon: Icons.monetization_on_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Refer &',
          line2: 'Earn',
          icon: Icons.card_giftcard_rounded,
        ),
      ],
      scenePainter: _paintRewardsCoinScene,
    );
  }
}

void _paintRewardsCoinScene(Canvas canvas, double cx) {
  const coinY = 128.0;

  // Smooth golden laurel wreath arcs hugging the coin
  paintGlossyHeroLaurel(canvas, cx, coinY + 10, mirror: false);
  paintGlossyHeroLaurel(canvas, cx, coinY + 10, mirror: true);

  canvas.save();
  canvas.translate(cx, coinY + 6);
  _drawHeroRewardCoin(canvas, const Offset(0, 4), 84);
  paintGlossyHeroSparkle(canvas, const Offset(-52, -56), 15);
  paintGlossyHeroSparkle(canvas, const Offset(56, 48), 11);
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

  // Recessed inner golden disc with subtle milled ring ticks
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

  // Glossy embossed "$" emblem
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

  // Specular reflection arc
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
