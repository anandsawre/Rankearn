import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'glossy_hero_banner_template.dart';

/// Bright lavender-violet glossy 1v1 Battle Hero Banner powered by
/// [GlossyHeroBannerTemplate].
class BattleHeroBanner extends StatelessWidget {
  final String? imageAssetPath;
  final VoidCallback? onStartBattle;
  final VoidCallback? onBannerTap;
  final BorderRadius? borderRadius;

  const BattleHeroBanner({
    super.key,
    this.imageAssetPath = 'assets/images/hero_student_cutout.png',
    this.onStartBattle,
    this.onBannerTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyHeroBannerTemplate(
      leadingText: '1v1 Quiz',
      pillText: 'Battle',
      desktopHeadlineFontSize: 50,
      desktopCtaFontSize: 36,
      subtitle:
          'Challenge real players, show your skills\nand win exciting rewards!',
      ctaLabel: 'Start Battle',
      badge: const GlossyHeroBadgeData(
        label: '1V1 ARENA',
        color: Color(0xFF6B12DB),
        icon: Icons.flash_on_rounded,
      ),
      imageAssetPath: imageAssetPath,
      onCtaTap: onStartBattle ?? onBannerTap,
      borderRadius: borderRadius,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Quick',
          line2: 'Match',
          icon: Icons.flash_on_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Play',
          line2: 'Friends',
          icon: Icons.groups_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Win',
          line2: 'Rewards',
          icon: Icons.emoji_events_rounded,
        ),
      ],
      scenePainter: _paintBattleVsShieldScene,
    );
  }
}

void _paintBattleVsShieldScene(Canvas canvas, double cx) {
  paintGlossyHeroLaurel(canvas, cx - 2, 116, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 116, mirror: true);

  canvas.drawCircle(
    Offset(cx, 116),
    108,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF5B8).withValues(alpha: 0.85),
          const Color(0xFFFFD84D).withValues(alpha: 0.30),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, 116), radius: 108)),
  );

  _drawDuelSword(canvas, Offset(cx, 118), angle: -0.78);
  _drawDuelSword(canvas, Offset(cx, 118), angle: 0.78);

  final shieldCenter = Offset(cx, 116);
  Path buildShield(double s) {
    return Path()
      ..moveTo(shieldCenter.dx, shieldCenter.dy - 88 * s)
      ..quadraticBezierTo(
        shieldCenter.dx + 46 * s,
        shieldCenter.dy - 78 * s,
        shieldCenter.dx + 74 * s,
        shieldCenter.dy - 62 * s,
      )
      ..lineTo(shieldCenter.dx + 68 * s, shieldCenter.dy + 2 * s)
      ..cubicTo(
        shieldCenter.dx + 64 * s,
        shieldCenter.dy + 54 * s,
        shieldCenter.dx + 22 * s,
        shieldCenter.dy + 82 * s,
        shieldCenter.dx,
        shieldCenter.dy + 94 * s,
      )
      ..cubicTo(
        shieldCenter.dx - 22 * s,
        shieldCenter.dy + 82 * s,
        shieldCenter.dx - 64 * s,
        shieldCenter.dy + 54 * s,
        shieldCenter.dx - 68 * s,
        shieldCenter.dy + 2 * s,
      )
      ..lineTo(shieldCenter.dx - 74 * s, shieldCenter.dy - 62 * s)
      ..quadraticBezierTo(
        shieldCenter.dx - 46 * s,
        shieldCenter.dy - 78 * s,
        shieldCenter.dx,
        shieldCenter.dy - 88 * s,
      )
      ..close();
  }

  canvas.drawPath(
    buildShield(1.06).shift(const Offset(0, 6)),
    Paint()
      ..color = const Color(0xFF4C0AA8).withValues(alpha: 0.42)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 8),
  );
  canvas.drawPath(
    buildShield(1.06),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFD97706)],
      ).createShader(Rect.fromCircle(center: shieldCenter, radius: 96)),
  );

  final innerShield = buildShield(0.92);
  canvas.drawPath(
    innerShield,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8621EB), Color(0xFF5D11C4), Color(0xFFEC177F)],
      ).createShader(Rect.fromCircle(center: shieldCenter, radius: 88)),
  );

  canvas.save();
  canvas.clipPath(innerShield);
  canvas.drawPath(
    Path()
      ..moveTo(shieldCenter.dx - 80, shieldCenter.dy - 92)
      ..lineTo(shieldCenter.dx + 80, shieldCenter.dy - 92)
      ..lineTo(shieldCenter.dx - 80, shieldCenter.dy + 34)
      ..close(),
    Paint()..color = Colors.white.withValues(alpha: 0.22),
  );
  canvas.restore();

  final vsShadow = TextPainter(
    text: const TextSpan(
      text: 'VS',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 64,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        color: Color(0xFF4C0AA8),
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  vsShadow.paint(
    canvas,
    Offset(
      shieldCenter.dx - vsShadow.width / 2 + 3,
      shieldCenter.dy - vsShadow.height / 2 + 4,
    ),
  );

  final vsTp = TextPainter(
    text: TextSpan(
      text: 'VS',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 64,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        height: 1.0,
        foreground: Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFF59D), Color(0xFFFFB300)],
          ).createShader(Rect.fromCircle(center: shieldCenter, radius: 34)),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  vsTp.paint(
    canvas,
    Offset(
      shieldCenter.dx - vsTp.width / 2,
      shieldCenter.dy - vsTp.height / 2 - 2,
    ),
  );

  paintGlossyHeroSparkle(canvas, Offset(cx - 102, 28), 16);
  paintGlossyHeroSparkle(canvas, Offset(cx + 110, 48), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx - 94, 174), 11);
  paintGlossyHeroSparkle(canvas, Offset(cx + 98, 202), 12);
}

void _drawDuelSword(Canvas canvas, Offset center, {required double angle}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);

  canvas.drawPath(
    Path()
      ..moveTo(-10, 42)
      ..lineTo(-10, -96)
      ..lineTo(0, -124)
      ..lineTo(10, -96)
      ..lineTo(10, 42)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFE2E8F0), Color(0xFF94A3B8)],
      ).createShader(const Rect.fromLTWH(-10, -124, 20, 166)),
  );
  canvas.drawLine(
    const Offset(0, -118),
    const Offset(0, 38),
    Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..strokeWidth = 2.0,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, 38, 56, 13),
      const Radius.circular(6),
    ),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF176), Color(0xFFFFB300), Color(0xFFD97706)],
      ).createShader(const Rect.fromLTWH(-28, 38, 56, 13)),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-7, 50, 14, 34),
      const Radius.circular(5),
    ),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8B2CF5), Color(0xFF4E04B8)],
      ).createShader(const Rect.fromLTWH(-7, 50, 14, 34)),
  );
  canvas.drawCircle(
    const Offset(0, 90),
    9,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF59D), Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: const Offset(0, 90), radius: 9)),
  );

  canvas.restore();
}
