import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Shared geometry helpers for the glossy Rankearn Hero Banner painters.
Path buildStarPath(double rOut, double rIn, {Offset center = Offset.zero}) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final angle = -math.pi / 2 + (i * math.pi) / 5;
    final r = i.isEven ? rOut : rIn;
    final x = center.dx + math.cos(angle) * r;
    final y = center.dy + math.sin(angle) * r;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

/// Draws a glowing 4-point lens flare centered at [center].
void drawLensFlare(
  Canvas canvas,
  Offset center,
  double size, {
  bool warmGold = false,
  double glowOpacity = 0.9,
}) {
  final glowRadius = size * 1.45;
  final glowPaint = Paint()
    ..shader = RadialGradient(
      colors: warmGold
          ? [
              Color.fromRGBO(255, 253, 224, glowOpacity),
              Color.fromRGBO(255, 213, 40, glowOpacity * 0.55),
              const Color(0x00FFAE00),
            ]
          : [
              Color.fromRGBO(255, 255, 255, glowOpacity),
              Color.fromRGBO(255, 232, 255, glowOpacity * 0.58),
              const Color(0x00FFFFFF),
            ],
      stops: const [0.0, 0.38, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
  canvas.drawCircle(center, glowRadius, glowPaint);

  final arm = size * 0.16;
  final star = Path()
    ..moveTo(center.dx, center.dy - size)
    ..lineTo(center.dx + arm, center.dy - arm)
    ..lineTo(center.dx + size, center.dy)
    ..lineTo(center.dx + arm, center.dy + arm)
    ..lineTo(center.dx, center.dy + size)
    ..lineTo(center.dx - arm, center.dy + arm)
    ..lineTo(center.dx - size, center.dy)
    ..lineTo(center.dx - arm, center.dy - arm)
    ..close();
  canvas.drawPath(
    star,
    Paint()..color = warmGold ? const Color(0xFFFFFDE0) : Colors.white,
  );
}

void drawDashedCircle(
  Canvas canvas,
  Offset center,
  double radius,
  Paint paint, {
  double dashLength = 7,
  double gapLength = 7,
}) {
  final circumference = 2 * math.pi * radius;
  final count = (circumference / (dashLength + gapLength)).floor();
  final stepAngle = (2 * math.pi) / count;
  final dashAngle = stepAngle * (dashLength / (dashLength + gapLength));
  final rect = Rect.fromCircle(center: center, radius: radius);
  for (int i = 0; i < count; i++) {
    canvas.drawArc(rect, i * stepAngle, dashAngle, false, paint);
  }
}

void _drawFlatCoin(
  Canvas canvas,
  double cx,
  double cy,
  double rx,
  double ry,
  double thickness, {
  bool showStar = false,
}) {
  final wallRect = Rect.fromCenter(
    center: Offset(cx, cy + thickness),
    width: rx * 2,
    height: ry * 2,
  );
  final wallPath = Path()
    ..moveTo(cx - rx, cy)
    ..lineTo(cx - rx, cy + thickness)
    ..arcTo(wallRect, math.pi, -math.pi, false)
    ..lineTo(cx + rx, cy)
    ..close();

  canvas.drawPath(
    wallPath,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFFB85900),
          Color(0xFFF7A800),
          Color(0xFFFFE14D),
          Color(0xFFE08200),
          Color(0xFF9C4200),
        ],
        stops: [0.0, 0.30, 0.58, 0.85, 1.0],
      ).createShader(Rect.fromLTWH(cx - rx, cy, rx * 2, thickness + ry)),
  );
  canvas.drawPath(
    wallPath,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0xFFA85200),
  );

  // Subtle vertical coin reeding ridges
  final ridgePaint = Paint()
    ..color = const Color(0x478F3F00)
    ..strokeWidth = 0.9;
  for (int i = -3; i <= 3; i++) {
    final dx = i * (rx * 0.24);
    canvas.drawLine(
      Offset(cx + dx, cy + ry * 0.55),
      Offset(cx + dx, cy + thickness + ry * 0.55),
      ridgePaint,
    );
  }

  final topRect = Rect.fromCenter(
    center: Offset(cx, cy),
    width: rx * 2,
    height: ry * 2,
  );
  canvas.drawOval(
    topRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.7, -1.0),
        end: Alignment(0.7, 1.0),
        colors: [
          Color(0xFFFFF89E),
          Color(0xFFFFDA26),
          Color(0xFFFFA800),
          Color(0xFFD96B00),
        ],
        stops: [0.0, 0.32, 0.70, 1.0],
      ).createShader(topRect),
  );
  canvas.drawOval(
    topRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = const Color(0xFFFFF49E),
  );

  final innerRect = Rect.fromCenter(
    center: Offset(cx, cy),
    width: rx * 1.56,
    height: ry * 1.52,
  );
  canvas.drawOval(innerRect, Paint()..color = const Color(0xFFFFCA14));
  canvas.drawOval(
    innerRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFFD97B00),
  );

  if (showStar) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(1.0, ry / rx);
    canvas.drawPath(
      buildStarPath(rx * 0.42, rx * 0.19),
      Paint()..color = const Color(0xFFFFF39C),
    );
    canvas.restore();
  }
}

void _drawHeroTrophy(Canvas canvas, {double scale = 1.0}) {
  canvas.save();
  canvas.scale(scale);

  // Soft radiant glow behind cup
  canvas.drawCircle(
    const Offset(0, -14),
    62,
    Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0x85FFFDE0),
          Color(0x48FFD528),
          Color(0x00FFAE00),
        ],
        stops: [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCircle(center: const Offset(0, -14), radius: 62)),
  );

  const trophyGrad = LinearGradient(
    begin: Alignment(-0.76, -1.0),
    end: Alignment(0.76, 1.0),
    colors: [
      Color(0xFFFFF89E),
      Color(0xFFFFDB28),
      Color(0xFFF5A200),
      Color(0xFFC45F00),
    ],
    stops: [0.0, 0.25, 0.60, 1.0],
  );
  const rimGrad = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFFC81A),
      Color(0xFFFFFBD0),
      Color(0xFFFFDD42),
      Color(0xFFCC7200),
    ],
    stops: [0.0, 0.32, 0.62, 1.0],
  );

  final strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = const Color(0xFF9C4D00);

  // Left handle
  final leftHandle = Path()
    ..moveTo(-34, -34)
    ..cubicTo(-59, -39, -59, -4, -27, 4)
    ..lineTo(-24, -2)
    ..cubicTo(-46, -8, -46, -30, -32, -27)
    ..close();
  canvas.drawPath(
    leftHandle,
    Paint()..shader = trophyGrad.createShader(const Rect.fromLTWH(-59, -39, 35, 45)),
  );
  canvas.drawPath(leftHandle, strokePaint);

  // Right handle
  final rightHandle = Path()
    ..moveTo(34, -34)
    ..cubicTo(59, -39, 59, -4, 27, 4)
    ..lineTo(24, -2)
    ..cubicTo(46, -8, 46, -30, 32, -27)
    ..close();
  canvas.drawPath(
    rightHandle,
    Paint()..shader = trophyGrad.createShader(const Rect.fromLTWH(24, -39, 35, 45)),
  );
  canvas.drawPath(rightHandle, strokePaint);

  // Stem & Pedestal
  final stem = Path()
    ..moveTo(-9, 5)
    ..lineTo(9, 5)
    ..cubicTo(8, 12, 13, 18, 17, 22)
    ..lineTo(-17, 22)
    ..cubicTo(-13, 18, -8, 12, -9, 5)
    ..close();
  canvas.drawPath(
    stem,
    Paint()..shader = trophyGrad.createShader(const Rect.fromLTWH(-17, 5, 34, 17)),
  );

  final midBase = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-22, 21, 44, 11),
    const Radius.circular(3),
  );
  canvas.drawRRect(
    midBase,
    Paint()..shader = trophyGrad.createShader(midBase.outerRect),
  );
  canvas.drawRRect(
    midBase,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0xFFA85200),
  );

  final botBase = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-30, 31, 60, 11),
    const Radius.circular(3.5),
  );
  canvas.drawRRect(
    botBase,
    Paint()..shader = rimGrad.createShader(botBase.outerRect),
  );
  canvas.drawRRect(
    botBase,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = const Color(0xFFA85200),
  );

  // Goblet bowl
  final bowl = Path()
    ..moveTo(-38, -44)
    ..lineTo(38, -44)
    ..lineTo(33, -15)
    ..cubicTo(29, 4, 16, 10, 0, 10)
    ..cubicTo(-16, 10, -29, 4, -33, -15)
    ..close();
  canvas.drawPath(
    bowl,
    Paint()..shader = trophyGrad.createShader(const Rect.fromLTWH(-38, -44, 76, 54)),
  );
  canvas.drawPath(
    bowl,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFA85400),
  );

  // Curved specular highlight
  final shine = Path()
    ..moveTo(-28, -38)
    ..lineTo(-17, -38)
    ..lineTo(-19, -12)
    ..cubicTo(-20, -4, -23, 0, -27, -3)
    ..cubicTo(-29, -8, -29, -24, -28, -38)
    ..close();
  canvas.drawPath(shine, Paint()..color = const Color(0x94FFFCE0));

  // Top rim
  final rim = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-42, -49, 84, 9.5),
    const Radius.circular(4.75),
  );
  canvas.drawRRect(
    rim,
    Paint()..shader = rimGrad.createShader(rim.outerRect),
  );
  canvas.drawRRect(
    rim,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFFA85400),
  );

  // Embossed 5-point star
  final star = buildStarPath(17.5, 8.0, center: const Offset(0, -18));
  canvas.drawPath(star, Paint()..color = const Color(0xFFFFF59E));
  canvas.drawPath(
    star,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFC46B00),
  );

  canvas.restore();
}

/// Studio silk pastel lilac-to-lavender backdrop with S-curve floor,
/// sweeping corner silk ribbons, bokeh orbs, and iridescent frosted border.
class HeroBannerBackdropPainter extends CustomPainter {
  final double borderRadius;

  const HeroBannerBackdropPainter({this.borderRadius = 32});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 1520.0;
    final sy = size.height / 556.0;
    canvas.save();
    canvas.scale(sx, sy);

    const w = 1520.0;
    const h = 556.0;
    const fullRect = Rect.fromLTWH(0, 0, w, h);

    // 1. Base pastel lilac-to-lavender widescreen canvas
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF6DCFF),
            Color(0xFFFBF2FF),
            Color(0xFFF0E3FF),
            Color(0xFFE5D7FF),
            Color(0xFFD8C6FF),
          ],
          stops: [0.0, 0.26, 0.52, 0.78, 1.0],
        ).createShader(fullRect),
    );

    // 2. Focal studio radial glows
    void drawEllipseGlow(Offset c, double rx, double ry, List<Color> colors,
        List<double> stops) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1.0, ry / rx);
      canvas.drawCircle(
        Offset.zero,
        rx,
        Paint()
          ..shader = RadialGradient(colors: colors, stops: stops)
              .createShader(Rect.fromCircle(center: Offset.zero, radius: rx)),
      );
      canvas.restore();
    }

    drawEllipseGlow(
      const Offset(204, 274),
      236,
      268,
      const [Color(0xF5FFFFFF), Color(0x85F7DCFF), Color(0x00E5BAFF)],
      const [0.0, 0.56, 1.0],
    );
    drawEllipseGlow(
      const Offset(696, 186),
      370,
      220,
      const [Color(0xF5FFFFFF), Color(0x8AFCF4FF), Color(0x00F2E1FF)],
      const [0.0, 0.58, 1.0],
    );
    drawEllipseGlow(
      const Offset(1262, 222),
      340,
      235,
      const [Color(0xDBFFFFFF), Color(0x57EEDBFF), Color(0x00DCC0FF)],
      const [0.0, 0.54, 1.0],
    );
    drawEllipseGlow(
      const Offset(24, 146),
      210,
      265,
      const [Color(0x70F57EFF), Color(0x29F0B8FF), Color(0x00F5E3FF)],
      const [0.0, 0.52, 1.0],
    );
    drawEllipseGlow(
      const Offset(1506, 296),
      185,
      290,
      const [Color(0x66C084FC), Color(0x29E0BAFF), Color(0x00F3E8FF)],
      const [0.0, 0.54, 1.0],
    );

    // Subtle decorative frosted ring halo framing left portrait
    canvas.drawCircle(
      const Offset(206, 264),
      186,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xA6FFFFFF),
    );
    drawDashedCircle(
      canvas,
      const Offset(206, 264),
      214,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0x61E9C8FF),
    );

    // 3. Translucent diagonal silk planes
    final topLeftSweep = Path()
      ..moveTo(0, 0)
      ..lineTo(420, 0)
      ..cubicTo(344, 108, 198, 198, 0, 264)
      ..close();
    canvas.drawPath(
      topLeftSweep,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x61F3A8FF), Color(0x2EEBD4FF), Color(0x00FFFFFF)],
          stops: [0.0, 0.56, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 420, 264)),
    );

    final silkWhiteBeam = Path()
      ..moveTo(390, 0)
      ..lineTo(680, 0)
      ..cubicTo(594, 146, 444, 260, 178, 360)
      ..lineTo(96, 290)
      ..cubicTo(266, 204, 354, 114, 390, 0)
      ..close();
    canvas.drawPath(
      silkWhiteBeam,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(0.7, -1.0),
          end: Alignment(-0.7, 1.0),
          colors: [Color(0x9EFFFFFF), Color(0x3DFFFFFF), Color(0x00F6EBFF)],
          stops: [0.0, 0.52, 1.0],
        ).createShader(const Rect.fromLTWH(96, 0, 584, 360)),
    );

    final softPlane = Path()
      ..moveTo(730, 0)
      ..lineTo(900, 0)
      ..cubicTo(824, 158, 690, 284, 492, 398)
      ..lineTo(402, 352)
      ..cubicTo(568, 252, 676, 138, 730, 0)
      ..close();
    canvas.drawPath(softPlane, Paint()..color = const Color(0x38FFFFFF));

    // 4. Lower horizon S-curve cool floor
    final coolFloor = Path()
      ..moveTo(526, 556)
      ..cubicTo(680, 448, 920, 384, 1520, 338)
      ..lineTo(1520, 556)
      ..close();
    canvas.drawPath(
      coolFloor,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.5, -1.0),
          end: Alignment(0.8, 1.0),
          colors: [
            Color(0xEBE8EBFF),
            Color(0xE0EEF1FF),
            Color(0xE6ECE5FF),
            Color(0xF0E2D2FF),
          ],
          stops: [0.0, 0.48, 0.82, 1.0],
        ).createShader(const Rect.fromLTWH(526, 338, 994, 218)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(532, 556)
        ..cubicTo(686, 449, 924, 385, 1520, 339),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0x9EFFFFFF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(720, 556)
        ..cubicTo(950, 470, 1248, 424, 1520, 402)
        ..lineTo(1520, 556)
        ..close(),
      Paint()..color = const Color(0x47FFFFFF),
    );
    drawEllipseGlow(
      const Offset(1174, 548),
      315,
      60,
      const [Color(0x3DFFE57F), Color(0x14FFF0C2), Color(0x00FFFFFF)],
      const [0.0, 0.60, 1.0],
    );

    // 5. Studio bokeh orbs
    void drawBokeh(Offset c, double r, double alpha, double sigma) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = Color.fromRGBO(255, 255, 255, alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
      );
    }

    drawBokeh(const Offset(352, 86), 10, 0.34, 6);
    drawBokeh(const Offset(622, 44), 11, 0.22, 6);
    drawBokeh(const Offset(964, 118), 14, 0.20, 6);
    drawBokeh(const Offset(1046, 242), 20, 0.16, 10);
    drawBokeh(const Offset(1472, 196), 13, 0.20, 6);
    drawBokeh(const Offset(1396, 414), 10, 0.22, 6);

    // 6. Corner 1: Top-left hot-pink / magenta silk wave
    final waveTLHalo = Path()
      ..moveTo(0, 0)
      ..lineTo(214, 0)
      ..cubicTo(154, 58, 80, 116, 0, 162)
      ..close();
    canvas.drawPath(
      waveTLHalo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x75EB52FF), Color(0x2EF0B6FF), Color(0x00FCE8FF)],
          stops: [0.0, 0.58, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 214, 162)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 132)
        ..cubicTo(70, 96, 130, 50, 174, 0)
        ..lineTo(186, 0)
        ..cubicTo(138, 56, 74, 106, 0, 142)
        ..close(),
      Paint()..color = const Color(0xD1FFFFFF),
    );
    final waveTLPink = Path()
      ..moveTo(0, 0)
      ..lineTo(174, 0)
      ..cubicTo(126, 50, 68, 96, 0, 132)
      ..close();
    canvas.drawPath(
      waveTLPink.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x38581C87)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      waveTLPink,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF14BF),
            Color(0xFFF536FF),
            Color(0xFFD868FF),
            Color(0xFFEFA6FF),
          ],
          stops: [0.0, 0.42, 0.82, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 174, 132)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(110, 0)
        ..cubicTo(76, 34, 38, 66, 0, 90)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xB8B800A4), Color(0xB8E21CE8), Color(0x1CF982FF)],
          stops: [0.0, 0.60, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 110, 90)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 131)
        ..cubicTo(68, 95, 126, 49, 172, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xEBFFE8FF),
    );

    // 7. Corner 2: Top-center metallic gold & royal violet ribbons
    final tcGold = Path()
      ..moveTo(844, -2)
      ..cubicTo(942, 72, 1092, 74, 1224, -2)
      ..lineTo(1174, -2)
      ..cubicTo(1074, 54, 968, 50, 904, -2)
      ..close();
    canvas.drawPath(
      tcGold.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x38581C87)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      tcGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFF58D00),
            Color(0xFFFFC300),
            Color(0xFFFFF47D),
            Color(0xFFFFBC00),
            Color(0xFFE07800),
          ],
          stops: [0.0, 0.28, 0.49, 0.74, 1.0],
        ).createShader(const Rect.fromLTWH(844, 0, 380, 74)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(848, 0)
        ..cubicTo(946, 70, 1092, 72, 1218, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xEBFFFAD1),
    );
    canvas.drawPath(
      Path()
        ..moveTo(906, -2)
        ..cubicTo(972, 54, 1076, 56, 1186, -2)
        ..lineTo(1210, -2)
        ..cubicTo(1088, 64, 964, 62, 888, -2)
        ..close(),
      Paint()..color = const Color(0xF0FFFFFF),
    );
    final tcPurple = Path()
      ..moveTo(934, -2)
      ..cubicTo(1016, 52, 1136, 52, 1264, -2)
      ..close();
    canvas.drawPath(
      tcPurple.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x38581C87)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      tcPurple,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5A1EF2),
            Color(0xFF7F1CFF),
            Color(0xFFB824FF),
            Color(0xFF9E1CF2),
          ],
          stops: [0.0, 0.36, 0.72, 1.0],
        ).createShader(const Rect.fromLTWH(934, 0, 330, 52)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(982, -2)
        ..cubicTo(1046, 32, 1130, 32, 1214, -2)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xD1D946EF), Color(0xD1A855F7), Color(0xD17C3AED)],
          stops: [0.0, 0.52, 1.0],
        ).createShader(const Rect.fromLTWH(982, 0, 232, 32)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(936, 0)
        ..cubicTo(1018, 50, 1136, 50, 1260, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xDBF5C7FF),
    );

    // 8. Corner 3: Bottom-left royal indigo-blue & orchid wave
    canvas.drawPath(
      Path()
        ..moveTo(0, 388)
        ..cubicTo(118, 462, 268, 518, 492, 556)
        ..lineTo(0, 556)
        ..close(),
      Paint()..color = const Color(0x47D896FF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 404)
        ..cubicTo(118, 470, 268, 522, 468, 556)
        ..lineTo(486, 556)
        ..cubicTo(282, 518, 126, 464, 0, 394)
        ..close(),
      Paint()..color = const Color(0xDBFFFFFF),
    );
    final blPurple = Path()
      ..moveTo(0, 406)
      ..cubicTo(116, 472, 266, 524, 464, 556)
      ..lineTo(0, 556)
      ..close();
    canvas.drawPath(
      blPurple.shift(const Offset(0, -4)),
      Paint()
        ..color = const Color(0x334C1D95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      blPurple,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF4E12E6),
            Color(0xFF7F22FC),
            Color(0xFFBE42FF),
            Color(0xFFE894FF),
          ],
          stops: [0.0, 0.44, 0.80, 1.0],
        ).createShader(const Rect.fromLTWH(0, 406, 464, 150)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 448)
        ..cubicTo(102, 498, 224, 536, 376, 556)
        ..lineTo(0, 556)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.0, -0.7),
          end: Alignment.bottomRight,
          colors: [Color(0xFF2952FF), Color(0xFF4221F2), Color(0xFF3C0FC9)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(const Rect.fromLTWH(0, 448, 376, 108)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 492)
        ..cubicTo(80, 526, 168, 548, 272, 556)
        ..lineTo(0, 556)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xC7191B8F), Color(0xC72C3AE0), Color(0x004F46E5)],
          stops: [0.0, 0.68, 1.0],
        ).createShader(const Rect.fromLTWH(0, 492, 272, 64)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 407)
        ..cubicTo(116, 472, 264, 523, 460, 556),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD9FF), Color(0xFFEA99FF), Color(0x38FFFFFF)],
          stops: [0.0, 0.56, 1.0],
        ).createShader(const Rect.fromLTWH(0, 407, 460, 149)),
    );

    // 9. Corner 4: Bottom-center gold arch & delicate magenta corner
    canvas.drawPath(
      Path()
        ..moveTo(880, 558)
        ..cubicTo(1044, 504, 1284, 504, 1472, 558)
        ..lineTo(1454, 558)
        ..cubicTo(1276, 512, 1052, 512, 898, 558)
        ..close(),
      Paint()..color = const Color(0xF2FFFFFF),
    );
    final brGold = Path()
      ..moveTo(892, 558)
      ..cubicTo(1050, 510, 1276, 510, 1460, 558)
      ..lineTo(1388, 558)
      ..cubicTo(1240, 524, 1080, 524, 960, 558)
      ..close();
    canvas.drawPath(
      brGold.shift(const Offset(0, -4)),
      Paint()
        ..color = const Color(0x334C1D95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      brGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFEB8200),
            Color(0xFFFFC000),
            Color(0xFFFFF47D),
            Color(0xFFFFBA00),
            Color(0xFFE37900),
          ],
          stops: [0.0, 0.28, 0.50, 0.74, 1.0],
        ).createShader(const Rect.fromLTWH(892, 510, 568, 48)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(942, 558)
        ..cubicTo(1076, 520, 1242, 520, 1404, 558)
        ..lineTo(1374, 558)
        ..cubicTo(1232, 528, 1086, 528, 966, 558)
        ..close(),
      Paint()..color = const Color(0x57D97706),
    );
    canvas.drawPath(
      Path()
        ..moveTo(900, 556)
        ..cubicTo(1056, 512, 1270, 512, 1450, 556),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xEBFFFAD1),
    );

    // Bottom-right delicate hot-pink corner swoosh
    canvas.drawPath(
      Path()
        ..moveTo(1404, 558)
        ..cubicTo(1450, 534, 1488, 514, 1520, 492)
        ..lineTo(1520, 502)
        ..cubicTo(1490, 522, 1454, 540, 1418, 558)
        ..close(),
      Paint()..color = const Color(0xC2FFFFFF),
    );
    final brPink = Path()
      ..moveTo(1416, 558)
      ..cubicTo(1456, 537, 1490, 518, 1520, 498)
      ..lineTo(1520, 558)
      ..close();
    canvas.drawPath(
      brPink.shift(const Offset(0, -4)),
      Paint()
        ..color = const Color(0x334C1D95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      brPink,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF9E24F7),
            Color(0xFFE014C8),
            Color(0xFFFF38BF),
            Color(0xFFFF7AD4),
          ],
          stops: [0.0, 0.48, 0.86, 1.0],
        ).createShader(const Rect.fromLTWH(1416, 498, 104, 60)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1462, 558)
        ..cubicTo(1488, 544, 1505, 534, 1520, 524)
        ..lineTo(1520, 558)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xB86110C4), Color(0xB8A619D9), Color(0x00DB27B7)],
          stops: [0.0, 0.66, 1.0],
        ).createShader(const Rect.fromLTWH(1462, 524, 58, 34)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1418, 557)
        ..cubicTo(1457, 536, 1491, 518, 1520, 499),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xDBFFD6F7),
    );

    // Subtle ambient sparkles kissing ribbons
    drawLensFlare(canvas, const Offset(92, 74), 9.5, glowOpacity: 0.88);
    drawLensFlare(canvas, const Offset(334 + 720 * 0.985, 54), 8.5,
        warmGold: true, glowOpacity: 0.80);
    drawLensFlare(canvas, const Offset(334 + 838 * 0.985, 521), 7.5,
        warmGold: true, glowOpacity: 0.76);
    drawLensFlare(canvas, const Offset(334 + 1162 * 0.985, 522), 6.0,
        glowOpacity: 0.74);
    drawLensFlare(canvas, const Offset(334 + 918 * 0.985, 80), 6.5,
        warmGold: true, glowOpacity: 0.60);

    canvas.restore();

    // Iridescent frosted outer border & inner satin bevel
    final outerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.25, 1.25, size.width - 2.5, size.height - 2.5),
      Radius.circular(borderRadius),
    );
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xEBFF99F8),
            Color(0xF5FFFFFF),
            Color(0xE0E5CCFF),
            Color(0xE0FFF6CF),
            Color(0xE6F294FF),
          ],
          stops: [0.0, 0.24, 0.54, 0.78, 1.0],
        ).createShader(Offset.zero & size),
    );
    final innerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(3.0, 3.0, size.width - 6.0, size.height - 6.0),
      Radius.circular((borderRadius - 2).clamp(0.0, 999.0)),
    );
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xE0FFFFFF), Color(0x3DFFFFFF), Color(0xB8FFFFFF)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant HeroBannerBackdropPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius;
}

/// Stylized vector portrait of an Indian student girl holding a purple spiral
/// Rankearn notebook & pen under chin, floral white kurti, purple dupatta.
/// Design coordinate space: 445 × 556.
class HeroBannerGirlPortraitPainter extends CustomPainter {
  const HeroBannerGirlPortraitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 445.0, size.height / 556.0);

    const hairMain = LinearGradient(
      begin: Alignment(-0.6, -1.0),
      end: Alignment(0.6, 1.0),
      colors: [Color(0xFF7C4627), Color(0xFF5A2E16), Color(0xFF2C1409)],
      stops: [0.0, 0.42, 1.0],
    );
    const skinMain = LinearGradient(
      begin: Alignment(-0.56, -1.0),
      end: Alignment(0.64, 1.0),
      colors: [Color(0xFFFFE2CC), Color(0xFFF5C6A5), Color(0xFFDE9F79)],
      stops: [0.0, 0.54, 1.0],
    );
    const dupattaMain = LinearGradient(
      begin: Alignment(-0.7, -1.0),
      end: Alignment(0.7, 1.0),
      colors: [Color(0xFFCF7AF2), Color(0xFF9E39D9), Color(0xFF6B18AB)],
      stops: [0.0, 0.48, 1.0],
    );
    const kurtiBase = LinearGradient(
      begin: Alignment(-0.8, -1.0),
      end: Alignment(0.8, 1.0),
      colors: [Color(0xFFFFFFFF), Color(0xFFFAF6FB), Color(0xFFEEE4F2)],
      stops: [0.0, 0.68, 1.0],
    );
    const goldJewel = LinearGradient(
      begin: Alignment(-0.7, -1.0),
      end: Alignment(0.7, 1.0),
      colors: [Color(0xFFFFF49A), Color(0xFFF7BE1E), Color(0xFFB87600)],
      stops: [0.0, 0.50, 1.0],
    );

    // 1. Long flowing wavy hair behind shoulders
    final hairBack = Path()
      ..moveTo(134, 114)
      ..cubicTo(110, 156, 86, 226, 62, 322)
      ..cubicTo(42, 402, 54, 490, 56, 556)
      ..lineTo(344, 556)
      ..cubicTo(350, 492, 340, 426, 316, 364)
      ..cubicTo(296, 314, 286, 260, 272, 200)
      ..cubicTo(266, 130, 224, 72, 178, 72)
      ..cubicTo(154, 72, 144, 92, 134, 114)
      ..close();
    canvas.drawPath(
      hairBack.shift(const Offset(6, 8)),
      Paint()
        ..color = const Color(0x3342127A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    canvas.drawPath(
      hairBack,
      Paint()..shader = hairMain.createShader(const Rect.fromLTWH(50, 72, 300, 484)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(146, 218)
        ..cubicTo(112, 290, 82, 396, 88, 556)
        ..lineTo(308, 556)
        ..cubicTo(314, 446, 282, 332, 248, 228)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x8548220F), Color(0x851E0C04)],
        ).createShader(const Rect.fromLTWH(82, 218, 232, 338)),
    );

    // 2. Draped vivid purple dupatta
    final dupatta = Path()
      ..moveTo(134, 268)
      ..cubicTo(84, 282, 46, 336, 24, 468)
      ..lineTo(12, 556)
      ..lineTo(138, 556)
      ..lineTo(146, 320)
      ..close();
    canvas.drawPath(
      dupatta,
      Paint()..shader = dupattaMain.createShader(const Rect.fromLTWH(12, 268, 134, 288)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(104, 286)
        ..cubicTo(72, 346, 52, 434, 42, 556),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0x6B5C1294),
    );
    canvas.drawPath(
      Path()
        ..moveTo(122, 296)
        ..cubicTo(98, 354, 84, 440, 74, 556),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..color = const Color(0x75E9B3FF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(74, 316)
        ..cubicTo(48, 378, 32, 456, 22, 556),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0x59E5A6FF),
    );

    // 3. White floral kurti torso & sleeves
    final kurtiPath = Path()
      ..moveTo(136, 276)
      ..cubicTo(102, 294, 82, 340, 74, 428)
      ..lineTo(78, 556)
      ..lineTo(328, 556)
      ..lineTo(336, 410)
      ..cubicTo(334, 342, 314, 300, 276, 280)
      ..lineTo(210, 264)
      ..close();
    canvas.drawPath(
      kurtiPath,
      Paint()..shader = kurtiBase.createShader(const Rect.fromLTWH(74, 264, 262, 292)),
    );
    canvas.drawPath(
      kurtiPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFDED0E6),
    );

    // Scattered tiny floral embroidery clipped to kurti
    canvas.save();
    canvas.clipPath(kurtiPath);
    const petalColors = [
      Color(0xE6EC4899),
      Color(0xE6F59E0B),
      Color(0xE6F43F5E),
      Color(0xE6FACC15),
      Color(0xE6DB2777),
    ];
    const spots = [
      [110.0, 326.0], [134.0, 344.0], [104.0, 378.0], [138.0, 392.0],
      [116.0, 434.0], [96.0, 492.0], [274.0, 330.0], [296.0, 362.0],
      [282.0, 412.0], [308.0, 456.0], [288.0, 504.0], [312.0, 534.0],
      [168.0, 324.0], [198.0, 342.0], [234.0, 322.0], [250.0, 364.0],
      [156.0, 374.0], [248.0, 424.0], [124.0, 524.0], [252.0, 538.0],
      [186.0, 540.0], [220.0, 520.0],
    ];
    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xE622C55E);
    for (int i = 0; i < spots.length; i++) {
      final fx = spots[i][0];
      final fy = spots[i][1];
      final col = petalColors[i % petalColors.length];
      canvas.drawPath(
        Path()
          ..moveTo(fx - 4, fy + 2)
          ..quadraticBezierTo(fx, fy + 9, fx + 5, fy + 6),
        stemPaint,
      );
      canvas.drawCircle(Offset(fx - 2.6, fy - 1.5), 2.3, Paint()..color = col);
      canvas.drawCircle(Offset(fx + 2.6, fy - 1.2), 2.3, Paint()..color = col);
      canvas.drawCircle(
        Offset(fx, fy - 3.6),
        2.2,
        Paint()..color = petalColors[(i + 2) % petalColors.length],
      );
      canvas.drawCircle(
        Offset(fx, fy - 1.2),
        1.4,
        Paint()..color = const Color(0xE6FEF08A),
      );
    }
    canvas.restore();

    // Neckline scoop
    final neckSkin = Path()
      ..moveTo(166, 265)
      ..quadraticBezierTo(204, 310, 248, 269)
      ..lineTo(236, 254)
      ..lineTo(178, 254)
      ..close();
    canvas.drawPath(
      neckSkin,
      Paint()..shader = skinMain.createShader(const Rect.fromLTWH(166, 254, 82, 56)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(164, 268)
        ..quadraticBezierTo(204, 318, 250, 272),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFD6C4DC),
    );

    // 4. Neck & chin shadow
    final neckRect = const Rect.fromLTWH(166, 204, 78, 70);
    canvas.drawPath(
      Path()
        ..moveTo(172, 204)
        ..lineTo(236, 204)
        ..lineTo(244, 274)
        ..lineTo(166, 274)
        ..close(),
      Paint()..shader = skinMain.createShader(neckRect),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(204, 220), width: 64, height: 24),
      Paint()..color = const Color(0x6BE3A882),
    );

    // 5. Purple spiral-bound "Rankearn" notebook cradled against chest
    canvas.save();
    canvas.translate(204, 434);
    canvas.rotate(12 * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-56, -68, 120, 146),
        const Radius.circular(10),
      ),
      Paint()
        ..color = const Color(0x4738125C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    final bookRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-60, -74, 120, 146),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      bookRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.76, -1.0),
          end: Alignment(0.76, 1.0),
          colors: [Color(0xFF8742B8), Color(0xFF60228F), Color(0xFF3C0D66)],
          stops: [0.0, 0.46, 1.0],
        ).createShader(bookRRect.outerRect),
    );
    canvas.drawRRect(
      bookRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB784E8),
    );
    // Spiral loops
    final coilPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFFE2E8F0);
    final holePaint = Paint()..color = const Color(0xFF280845);
    for (double sy = -62; sy <= 62; sy += 9.5) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(-59, sy), width: 14, height: 5),
        coilPaint,
      );
      canvas.drawCircle(Offset(-53, sy), 1.5, holePaint);
    }
    // Glossy cover top sheen
    canvas.drawPath(
      Path()
        ..moveTo(-48, -70)
        ..lineTo(50, -70)
        ..quadraticBezierTo(56, -70, 56, -60)
        ..lineTo(56, -22)
        ..quadraticBezierTo(0, -38, -48, -18)
        ..close(),
      Paint()..color = const Color(0x14FFFFFF),
    );
    // White graduation cap emblem
    canvas.drawPath(
      Path()
        ..moveTo(0, -36)
        ..lineTo(22, -25)
        ..lineTo(0, -14)
        ..lineTo(-22, -25)
        ..close(),
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-12, -20)
        ..lineTo(-12, -11)
        ..cubicTo(-12, -6, 12, -6, 12, -11)
        ..lineTo(12, -20)
        ..lineTo(0, -14)
        ..close(),
      Paint()..color = const Color(0xFFE9D5FF),
    );
    canvas.drawLine(
      const Offset(20, -24),
      const Offset(20, -10),
      Paint()
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFACC15),
    );
    // Brand wordmark
    final tp = TextPainter(
      text: const TextSpan(
        text: 'Rankearn',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18.5,
          fontWeight: FontWeight.w800,
          fontStyle: FontStyle.italic,
          letterSpacing: -0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(2 - tp.width / 2, 12 - tp.height / 2));
    canvas.drawPath(
      Path()
        ..moveTo(-32, 25)
        ..quadraticBezierTo(2, 18, 36, 28)
        ..quadraticBezierTo(2, 23, -32, 25)
        ..close(),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.restore();

    // 6. Right arm cradling bottom edge of notebook
    final rightArm = Path()
      ..moveTo(122, 396)
      ..cubicTo(102, 444, 108, 504, 166, 516)
      ..lineTo(266, 516)
      ..cubicTo(282, 516, 288, 492, 272, 484)
      ..lineTo(182, 478)
      ..cubicTo(166, 476, 158, 446, 162, 406)
      ..close();
    canvas.drawPath(
      rightArm,
      Paint()..shader = skinMain.createShader(const Rect.fromLTWH(102, 396, 186, 120)),
    );
    canvas.drawPath(
      rightArm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD69973),
    );
    final rightSleeve = Path()
      ..moveTo(92, 318)
      ..cubicTo(82, 372, 88, 450, 118, 498)
      ..lineTo(154, 484)
      ..cubicTo(134, 440, 134, 388, 146, 334)
      ..close();
    canvas.drawPath(
      rightSleeve,
      Paint()..shader = kurtiBase.createShader(const Rect.fromLTWH(82, 318, 72, 180)),
    );
    canvas.drawPath(
      rightSleeve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFDFD1E6),
    );

    // 7. Right ear & golden jhumka earring
    final earRect = Rect.fromCenter(center: const Offset(148, 158), width: 22, height: 36);
    canvas.drawOval(earRect, Paint()..shader = skinMain.createShader(earRect));
    canvas.drawOval(
      earRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFD69872),
    );
    canvas.save();
    canvas.translate(152, 174);
    canvas.rotate(-8 * math.pi / 180);
    canvas.drawCircle(
      Offset.zero,
      3.4,
      Paint()..shader = goldJewel.createShader(Rect.fromCircle(center: Offset.zero, radius: 4)),
    );
    final jhumka = Path()
      ..moveTo(-2, 3)
      ..lineTo(2, 3)
      ..lineTo(6, 24)
      ..lineTo(0, 36)
      ..lineTo(-5, 22)
      ..close();
    canvas.drawPath(
      jhumka,
      Paint()..shader = goldJewel.createShader(const Rect.fromLTWH(-5, 3, 11, 33)),
    );
    canvas.drawPath(
      jhumka,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = const Color(0xFFB87600),
    );
    canvas.drawCircle(const Offset(0, 14), 2.2, Paint()..color = const Color(0xFFFFF7BF));
    canvas.restore();

    // 8. Smiling face
    canvas.save();
    canvas.translate(206, 150);
    canvas.rotate(-5 * math.pi / 180);
    final face = Path()
      ..moveTo(-48, -36)
      ..cubicTo(-48, -84, 48, -84, 48, -34)
      ..cubicTo(52, 14, 44, 58, 10, 74)
      ..cubicTo(-10, 82, -34, 62, -46, 28)
      ..close();
    canvas.drawPath(
      face,
      Paint()..shader = skinMain.createShader(const Rect.fromLTWH(-48, -84, 100, 166)),
    );
    canvas.drawPath(
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFDC9F7A),
    );

    // Rosy cheek blush
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(26, 24), width: 24, height: 15),
      Paint()
        ..color = const Color(0x38F472B6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-18, 24), width: 24, height: 15),
      Paint()
        ..color = const Color(0x2EF472B6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Hair bangs
    final bangs = Path()
      ..moveTo(-52, -16)
      ..cubicTo(-54, -68, -6, -96, 36, -74)
      ..cubicTo(14, -68, -8, -50, -18, -26)
      ..cubicTo(-26, -8, -32, 10, -48, 22)
      ..close();
    canvas.drawPath(
      bangs,
      Paint()..shader = hairMain.createShader(const Rect.fromLTWH(-54, -96, 90, 118)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-44, -48)
        ..cubicTo(-24, -76, 10, -80, 28, -68),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x99B87A4B),
    );

    // Eyebrows
    final browPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF291A12);
    canvas.drawPath(
      Path()
        ..moveTo(-20, -18)
        ..quadraticBezierTo(-4, -26, 10, -19),
      browPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(22, -20)
        ..quadraticBezierTo(34, -27, 45, -21),
      browPaint,
    );

    // Warm eyes with catchlights
    void drawEye(double ex, double ey, double rx) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ex, ey), width: rx * 2, height: 11),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(ex + 1.8, ey),
        4.1,
        Paint()..color = const Color(0xFF28150C),
      );
      canvas.drawCircle(
        Offset(ex + 0.8, ey - 1.6),
        1.4,
        Paint()..color = Colors.white,
      );
      canvas.drawPath(
        Path()
          ..moveTo(ex - rx - 1, ey - 1)
          ..quadraticBezierTo(ex, ey - 9, ex + rx + 1, ey - 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF1C100A),
      );
    }

    drawEye(-5, -4, 9.5);
    drawEye(33, -7, 7.6);

    // Nose & golden nose pin
    canvas.drawPath(
      Path()
        ..moveTo(18, -4)
        ..cubicTo(24, 8, 28, 18, 22, 25)
        ..quadraticBezierTo(17, 28, 12, 24),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFCB8C67),
    );
    canvas.drawCircle(
      const Offset(29, 20),
      1.8,
      Paint()..color = const Color(0xFFF7BE1E),
    );

    // Warm smile
    canvas.drawPath(
      Path()
        ..moveTo(-2, 40)
        ..quadraticBezierTo(14, 44, 27, 38)
        ..quadraticBezierTo(16, 54, -2, 40)
        ..close(),
      Paint()..color = const Color(0xFFEB506A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-1, 40)
        ..quadraticBezierTo(13, 36, 27, 38)
        ..quadraticBezierTo(14, 42, -1, 40)
        ..close(),
      Paint()..color = const Color(0xFFD93D5A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(2, 41)
        ..quadraticBezierTo(13, 43, 24, 39),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xB8FFFFFF),
    );
    canvas.restore();

    // 9. Left arm holding pen near chin + wristwatch
    canvas.save();
    canvas.translate(232, 232);
    canvas.rotate(-28 * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4.2, -18, 8.4, 64),
        const Radius.circular(3.5),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF94A3B8), Color(0xFF4C2C5C), Color(0xFF1E1326)],
          stops: [0.0, 0.38, 1.0],
        ).createShader(const Rect.fromLTWH(-4.2, -18, 8.4, 64)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, -18)
        ..lineTo(4, -18)
        ..lineTo(0, -28)
        ..close(),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-4.2, -6, 8.4, 4),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.restore();

    final leftForearm = Path()
      ..moveTo(294, 398)
      ..lineTo(270, 296)
      ..cubicTo(266, 284, 272, 274, 286, 272)
      ..cubicTo(296, 274, 304, 284, 308, 302)
      ..lineTo(326, 392)
      ..close();
    canvas.drawPath(
      leftForearm,
      Paint()..shader = skinMain.createShader(const Rect.fromLTWH(266, 272, 60, 126)),
    );
    canvas.drawPath(
      leftForearm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD49872),
    );

    final hand = Path()
      ..moveTo(244, 264)
      ..cubicTo(242, 250, 256, 238, 276, 244)
      ..cubicTo(294, 252, 294, 272, 284, 286)
      ..cubicTo(272, 292, 250, 282, 244, 264)
      ..close();
    canvas.drawPath(
      hand,
      Paint()..shader = skinMain.createShader(const Rect.fromLTWH(242, 238, 52, 54)),
    );
    canvas.drawPath(
      hand,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFD49872),
    );

    // Gold wristwatch
    canvas.save();
    canvas.translate(304, 376);
    canvas.rotate(-14 * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-20, -5.5, 40, 11),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFF18181B),
    );
    canvas.drawCircle(
      Offset.zero,
      9.5,
      Paint()..shader = goldJewel.createShader(Rect.fromCircle(center: Offset.zero, radius: 10)),
    );
    canvas.drawCircle(
      Offset.zero,
      9.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFF92400E),
    );
    canvas.drawCircle(Offset.zero, 6.8, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -4),
      Paint()
        ..strokeWidth = 1.1
        ..color = const Color(0xFF18181B),
    );
    canvas.drawLine(
      Offset.zero,
      const Offset(3.5, 1.5),
      Paint()
        ..strokeWidth = 1.0
        ..color = const Color(0xFF18181B),
    );
    canvas.restore();

    final leftSleeve = Path()
      ..moveTo(278, 398)
      ..lineTo(336, 392)
      ..lineTo(348, 518)
      ..cubicTo(344, 548, 304, 554, 280, 540)
      ..close();
    canvas.drawPath(
      leftSleeve,
      Paint()..shader = kurtiBase.createShader(const Rect.fromLTWH(278, 392, 70, 162)),
    );
    canvas.drawPath(
      leftSleeve,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFDCD0E4),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Plump 3D faceted golden crown with tapered burst rays and tip pearls.
class HeroBannerCrownPainter extends CustomPainter {
  const HeroBannerCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.56);
    final s = math.min(size.width / 190.0, size.height / 86.0);
    canvas.scale(s);

    const lightFacet = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFCA8), Color(0xFFFFDD24), Color(0xFFFFAD00)],
      stops: [0.0, 0.55, 1.0],
    );
    const darkFacet = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFC414), Color(0xFFD66900)],
    );
    const rimGrad = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFFFFC81A),
        Color(0xFFFFFBD0),
        Color(0xFFFFDD42),
        Color(0xFFCC7200),
      ],
      stops: [0.0, 0.32, 0.62, 1.0],
    );

    // Tapered burst rays
    final rays = [
      Path()
        ..moveTo(-58, -2)
        ..lineTo(-86, -16)
        ..cubicTo(-89, -14, -88, -8, -84, -7)
        ..lineTo(-57, 2)
        ..close(),
      Path()
        ..moveTo(-59, 11)
        ..lineTo(-85, 11)
        ..cubicTo(-88, 12, -88, 17, -84, 18)
        ..lineTo(-59, 15)
        ..close(),
      Path()
        ..moveTo(58, -2)
        ..lineTo(86, -16)
        ..cubicTo(89, -14, 88, -8, 84, -7)
        ..lineTo(57, 2)
        ..close(),
      Path()
        ..moveTo(59, 11)
        ..lineTo(85, 11)
        ..cubicTo(88, 12, 88, 17, 84, 18)
        ..lineTo(59, 15)
        ..close(),
    ];
    final rayStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.45
      ..color = const Color(0xFFD97A00);
    for (final r in rays) {
      canvas.drawPath(r, Paint()..shader = lightFacet.createShader(r.getBounds()));
      canvas.drawPath(r, rayStroke);
    }

    // Soft warm shadow under crown
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 29), width: 84, height: 15),
      Paint()
        ..color = const Color(0x3DC96F00)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Rear crown peaks
    final rear = Path()
      ..moveTo(-36, 18)
      ..lineTo(-24, -15)
      ..lineTo(-9, 8)
      ..lineTo(0, -18)
      ..lineTo(9, 8)
      ..lineTo(24, -15)
      ..lineTo(36, 18)
      ..close();
    canvas.drawPath(
      rear,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD97B00), Color(0xFF9E4700)],
        ).createShader(rear.getBounds()),
    );

    // Front crown shell
    final front = Path()
      ..moveTo(-36, 22)
      ..lineTo(-46, -20)
      ..lineTo(-15, 4)
      ..lineTo(0, -31)
      ..lineTo(15, 4)
      ..lineTo(46, -20)
      ..lineTo(36, 22)
      ..quadraticBezierTo(0, 29, -36, 22)
      ..close();
    canvas.drawPath(
      front,
      Paint()..shader = lightFacet.createShader(front.getBounds()),
    );
    final rightFacet = Path()
      ..moveTo(0, -31)
      ..lineTo(15, 4)
      ..lineTo(46, -20)
      ..lineTo(36, 22)
      ..quadraticBezierTo(18, 25, 0, 24)
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()
        ..shader = darkFacet.createShader(rightFacet.getBounds()),
    );
    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFCC6C00),
    );
    canvas.drawLine(
      const Offset(0, -29),
      const Offset(0, 22),
      Paint()
        ..strokeWidth = 1.8
        ..color = const Color(0xB8FFF9BD),
    );

    // Curved brim band
    final brim = Path()
      ..moveTo(-37, 19)
      ..quadraticBezierTo(0, 27, 37, 19)
      ..lineTo(35, 28)
      ..quadraticBezierTo(0, 36, -35, 28)
      ..close();
    canvas.drawPath(brim, Paint()..shader = rimGrad.createShader(brim.getBounds()));
    canvas.drawPath(
      brim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xFFB85C00),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-31, 23.5)
        ..quadraticBezierTo(0, 30, 31, 23.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x99FFF8C4),
    );

    // 3 tip pearls
    for (final p in const [
      (Offset(-46.5, -21), 5.8),
      (Offset(0, -32.5), 6.8),
      (Offset(46.5, -21), 5.8),
    ]) {
      final c = p.$1;
      final r = p.$2;
      canvas.drawCircle(
        c,
        r,
        Paint()..shader = lightFacet.createShader(Rect.fromCircle(center: c, radius: r)),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = const Color(0xFFC96A00),
      );
      canvas.drawCircle(
        c + const Offset(-1.9, -1.9),
        r * 0.36,
        Paint()..color = const Color(0xE6FFFFFF),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Flanking golden laurel wreath embracing the "Earn Rewards" pill.
/// Positions paired almond leaves mathematically along the curved stem
/// cubic Bezier so every leaf grows cleanly out of the stem and fans upward.
class HeroBannerLaurelPainter extends CustomPainter {
  final bool mirror;

  const HeroBannerLaurelPainter({this.mirror = false});

  Offset _bezierPoint(
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
    double t,
  ) {
    final u = 1.0 - t;
    final uu = u * u;
    final tt = t * t;
    return Offset(
      uu * u * p0.dx + 3 * uu * t * p1.dx + 3 * u * tt * p2.dx + tt * t * p3.dx,
      uu * u * p0.dy + 3 * uu * t * p1.dy + 3 * u * tt * p2.dy + tt * t * p3.dy,
    );
  }

  Offset _bezierTangent(
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
    double t,
  ) {
    final u = 1.0 - t;
    return Offset(
      3 * u * u * (p1.dx - p0.dx) +
          6 * u * t * (p2.dx - p1.dx) +
          3 * t * t * (p3.dx - p2.dx),
      3 * u * u * (p1.dy - p0.dy) +
          6 * u * t * (p2.dy - p1.dy) +
          3 * t * t * (p3.dy - p2.dy),
    );
  }

  void _drawLeaf(
    Canvas canvas, {
    required Offset base,
    required double angleRad,
    required double length,
    required double width,
    required Paint fill,
    required Paint stroke,
    required Paint vein,
  }) {
    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(-width, -length * 0.30, -width * 0.82, -length * 0.72, 0, -length)
      ..cubicTo(width * 0.82, -length * 0.72, width, -length * 0.30, 0, 0)
      ..close();

    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angleRad);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
    canvas.drawLine(
      Offset(0, -length * 0.14),
      Offset(0, -length * 0.76),
      vein,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final s = math.min(size.width / 64.0, size.height / 112.0);
    canvas.scale(mirror ? -s : s, s);
    canvas.translate(-2, 2);

    const p0 = Offset(18, 48);
    const p1 = Offset(-20, 32);
    const p2 = Offset(-26, -18);
    const p3 = Offset(10, -48);

    // Sweeping golden stem
    final stemPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, p3.dx, p3.dy);
    canvas.drawPath(
      stemPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFC26200), Color(0xFFE58A00), Color(0xFFFFC114)],
        ).createShader(const Rect.fromLTWH(-26, -48, 46, 98)),
    );

    final outerFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [Color(0xFFFFA500), Color(0xFFFFD828), Color(0xFFFFF89E)],
        stops: [0.0, 0.56, 1.0],
      ).createShader(const Rect.fromLTWH(-8, -24, 16, 24));
    final innerFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFFFB200), Color(0xFFFFE248), Color(0xFFFFFBC2)],
        stops: [0.0, 0.58, 1.0],
      ).createShader(const Rect.fromLTWH(-7, -22, 14, 22));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFC46800);
    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xB8FFF8C2);

    // 6 clean paired leaves growing along the curved stem
    const stops = [0.12, 0.27, 0.42, 0.57, 0.72, 0.86];
    for (int i = 0; i < stops.length; i++) {
      final t = stops[i];
      final pt = _bezierPoint(p0, p1, p2, p3, t);
      final tan = _bezierTangent(p0, p1, p2, p3, t);
      final stemAngle = math.atan2(tan.dy, tan.dx) + math.pi / 2;

      // Taper smoothly toward the top tip
      final scale = 1.08 - i * 0.08;
      final outLen = 21.5 * scale;
      final outWid = 6.2 * scale;
      final inLen = 19.0 * scale;
      final inWid = 5.4 * scale;

      // Outer left-curving leaf
      _drawLeaf(
        canvas,
        base: pt,
        angleRad: stemAngle - 0.68,
        length: outLen,
        width: outWid,
        fill: outerFill,
        stroke: stroke,
        vein: vein,
      );
      // Inner right-curving leaf
      _drawLeaf(
        canvas,
        base: pt,
        angleRad: stemAngle + 0.58,
        length: inLen,
        width: inWid,
        fill: innerFill,
        stroke: stroke,
        vein: vein,
      );
    }

    // Crisp crown tip leaf extending smoothly along end tangent
    final tipTan = _bezierTangent(p0, p1, p2, p3, 1.0);
    final tipAngle = math.atan2(tipTan.dy, tipTan.dx) + math.pi / 2;
    _drawLeaf(
      canvas,
      base: p3,
      angleRad: tipAngle,
      length: 16.5,
      width: 4.8,
      fill: innerFill,
      stroke: stroke,
      vein: vein,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeroBannerLaurelPainter oldDelegate) =>
      oldDelegate.mirror != mirror;
}

/// Complete Right 3D Illustration Scene (clipboard, motion bursts, smartphone
/// with sunburst & trophy, pink + blue books, coin stacks, graduation cap,
/// red-ribbon winner medal, and floating tilted golden star coin).
/// Source region inside HTML shifted content: x in [670..1180], y in [0..420].
class HeroBannerScenePainter extends CustomPainter {
  const HeroBannerScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 510.0, size.height / 420.0);
    canvas.save();
    canvas.translate((size.width - 510 * s) / 2, (size.height - 420 * s) / 2);
    canvas.scale(s);
    canvas.translate(-670, 0);

    // Ground shadow pool
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(916, 386), width: 428, height: 60),
      Paint()
        ..color = const Color(0x3D4A1B96)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 1. Background tilted clipboard
    canvas.save();
    canvas.translate(792, 194);
    canvas.rotate(-13 * math.pi / 180);
    final clipBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-66, -90, 132, 180),
      const Radius.circular(19),
    );
    canvas.drawRRect(
      clipBody.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x3D1E0B4A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      clipBody,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB8C6FF), Color(0xFF8B99FF), Color(0xFF6B72EA)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(clipBody.outerRect),
    );
    canvas.drawRRect(
      clipBody,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFE7ECFF),
    );
    // Top clasp arch
    final clasp = Path()
      ..moveTo(-32, -86)
      ..cubicTo(-26, -108, 26, -108, 32, -86)
      ..lineTo(34, -74)
      ..lineTo(-34, -74)
      ..close();
    canvas.drawPath(
      clasp,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE8ECFF), Color(0xFFA5B4FC)],
        ).createShader(clasp.getBounds()),
    );
    canvas.drawPath(
      clasp,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -96, 22, 6.5),
        const Radius.circular(3.25),
      ),
      Paint()..color = const Color(0xFFE6DDFF),
    );
    // Paper sheet
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-54, -72, 108, 148),
        const Radius.circular(11),
      ),
      Paint()..color = const Color(0xF7FFFFFF),
    );
    // 3 emerald checkboxes + lines
    for (final ry in const [-48.0, -12.0, 24.0]) {
      final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(-43, ry, 24, 24),
        const Radius.circular(6.5),
      );
      canvas.drawRRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment(-0.7, -1.0),
            end: Alignment(0.7, 1.0),
            colors: [Color(0xFF3BF06E), Color(0xFF0EC443), Color(0xFF068F2C)],
            stops: [0.0, 0.55, 1.0],
          ).createShader(box.outerRect),
      );
      canvas.drawRRect(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = const Color(0xFF86EFAC),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-37, ry + 12.5)
          ..lineTo(-32.5, ry + 17)
          ..lineTo(-24.5, ry + 7.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-12, ry + 4.5, 53, 6),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF9FB0DA),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-12, ry + 14, 35, 4.8),
          const Radius.circular(2.4),
        ),
        Paint()..color = const Color(0xFFCBD6F0),
      );
    }
    canvas.restore();

    // 2. Three golden-orange motion burst rays
    final bursts = [
      Path()
        ..moveTo(862, 96)
        ..lineTo(833, 56)
        ..cubicTo(831, 50, 839, 45, 845, 50)
        ..lineTo(869, 92)
        ..close(),
      Path()
        ..moveTo(881, 84)
        ..lineTo(875, 44)
        ..cubicTo(875, 39, 883, 38, 885, 44)
        ..lineTo(888, 83)
        ..close(),
      Path()
        ..moveTo(896, 89)
        ..lineTo(908, 62)
        ..cubicTo(911, 58, 916, 61, 914, 67)
        ..lineTo(901, 91)
        ..close(),
    ];
    for (final b in bursts) {
      canvas.drawPath(
        b,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFCA8), Color(0xFFFFDD24), Color(0xFFFFAD00)],
          ).createShader(b.getBounds()),
      );
      canvas.drawPath(
        b,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.45
          ..color = const Color(0xFFD97A00),
      );
    }

    // 3. Tilted 3D smartphone with sunburst & glowing golden trophy
    canvas.save();
    canvas.translate(1042, 174);
    canvas.rotate(14 * math.pi / 180);

    const phoneEdgeGrad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFF4DB8),
        Color(0xFF8B2CF5),
        Color(0xFFFFC114),
        Color(0xFFFF2E97),
      ],
      stops: [0.0, 0.28, 0.62, 1.0],
    );
    final housing = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-94, -162, 204, 322),
      const Radius.circular(34),
    );
    canvas.drawRRect(
      housing.shift(const Offset(0, 12)),
      Paint()
        ..color = const Color(0x422C1068)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawRRect(
      housing,
      Paint()..shader = phoneEdgeGrad.createShader(housing.outerRect),
    );
    // Hardware buttons
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(108, -62, 4, 28),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFD97706),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(108, -24, 4, 42),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB45309),
    );
    // Obsidian glass bezel
    final bezel = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-100, -160, 202, 318),
      const Radius.circular(33),
    );
    canvas.drawRRect(bezel, Paint()..color = const Color(0xFF130C2B));
    canvas.drawRRect(
      bezel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4
        ..shader = phoneEdgeGrad.createShader(bezel.outerRect),
    );
    // Glowing sunburst screen
    final scrRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-83, -145, 168, 288),
      const Radius.circular(22),
    );
    canvas.save();
    canvas.clipRRect(scrRRect);
    canvas.drawRect(
      scrRRect.outerRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.08),
          radius: 0.78,
          colors: [
            Color(0xFFD25EFF),
            Color(0xFF7A24F5),
            Color(0xFF3E11C4),
            Color(0xFF220878),
          ],
          stops: [0.0, 0.42, 0.82, 1.0],
        ).createShader(scrRRect.outerRect),
    );
    for (int i = 0; i < 12; i++) {
      final a0 = (i * 30 - 9) * math.pi / 180;
      final a1 = (i * 30 + 9) * math.pi / 180;
      final ray = Path()
        ..moveTo(0, -14)
        ..lineTo(math.cos(a0) * 260, -14 + math.sin(a0) * 260)
        ..lineTo(math.cos(a1) * 260, -14 + math.sin(a1) * 260)
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..color = i.isEven
              ? const Color(0x47FF6EFF)
              : const Color(0x24C084FC),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-83, -145)
        ..lineTo(-8, -145)
        ..lineTo(-83, 32)
        ..close(),
      Paint()..color = const Color(0x24FFFFFF),
    );
    canvas.save();
    canvas.translate(0, -16);
    canvas.rotate(-9 * math.pi / 180);
    _drawHeroTrophy(canvas, scale: 1.24);
    canvas.restore();
    canvas.restore();

    // Dynamic island notch
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-34, -150, 68, 15),
        const Radius.circular(7.5),
      ),
      Paint()..color = const Color(0xFF0B071C),
    );
    canvas.drawCircle(
      const Offset(20, -142.5),
      3.3,
      Paint()..color = const Color(0xFF343E6B),
    );
    canvas.drawLine(
      const Offset(95, -116),
      const Offset(95, 112),
      Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xC7FFF7B8),
    );
    canvas.restore();

    // 4. Bottom 3D hardcover book (hot-pink / magenta)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(904, 386), width: 292, height: 36),
      Paint()
        ..color = const Color(0x52380D6B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(758, 354)
        ..cubicTo(756, 369, 768, 377, 782, 381)
        ..lineTo(876, 404)
        ..quadraticBezierTo(896, 409, 914, 401)
        ..lineTo(1068, 340)
        ..quadraticBezierTo(1076, 334, 1070, 326)
        ..lineTo(882, 288)
        ..close(),
      Paint()..color = const Color(0xFF8F023C),
    );
    const pageGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF), Color(0xFFD8E0F2)],
      stops: [0.0, 0.52, 1.0],
    );
    final pinkPages = Path()
      ..moveTo(766, 320)
      ..cubicTo(758, 332, 759, 348, 770, 356)
      ..lineTo(882, 390)
      ..quadraticBezierTo(896, 394, 908, 389)
      ..lineTo(1060, 330)
      ..lineTo(1060, 298)
      ..lineTo(908, 356)
      ..quadraticBezierTo(896, 361, 882, 357)
      ..close();
    canvas.drawPath(
      pinkPages,
      Paint()..shader = pageGrad.createShader(pinkPages.getBounds()),
    );
    canvas.drawPath(
      pinkPages,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xFFBCC6DC),
    );
    for (final t in const [0.24, 0.48, 0.72]) {
      canvas.drawPath(
        Path()
          ..moveTo(765, 322 + 32 * t)
          ..lineTo(884, 357 + 32 * t)
          ..quadraticBezierTo(896, 361 + 32 * t, 908, 356 + 32 * t)
          ..lineTo(1058, 298 + 32 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..color = const Color(0xB89CAAC8),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(762, 316)
        ..cubicTo(752, 336, 755, 358, 768, 368)
        ..lineTo(880, 402)
        ..lineTo(880, 390)
        ..lineTo(770, 356)
        ..cubicTo(760, 348, 758, 332, 766, 320)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF3D90), Color(0xFFD60A5F), Color(0xFF8A0239)],
          stops: [0.0, 0.52, 1.0],
        ).createShader(const Rect.fromLTWH(752, 316, 128, 86)),
    );
    final pinkTop = Path()
      ..moveTo(776, 300)
      ..lineTo(948, 248)
      ..lineTo(1064, 284)
      ..quadraticBezierTo(1072, 288, 1064, 296)
      ..lineTo(906, 360)
      ..quadraticBezierTo(888, 366, 868, 360)
      ..lineTo(768, 326)
      ..cubicTo(755, 321, 756, 306, 776, 300)
      ..close();
    canvas.drawPath(
      pinkTop,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF5EA8), Color(0xFFF01872), Color(0xFFBF0655)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(pinkTop.getBounds()),
    );
    canvas.drawPath(
      pinkTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFFFF8AC0),
    );
    canvas.drawPath(
      Path()
        ..moveTo(768, 322)
        ..lineTo(870, 356)
        ..quadraticBezierTo(889, 362, 905, 355)
        ..lineTo(1058, 294),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xD6FFBEDC),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(912, 314), width: 224, height: 44),
      Paint()
        ..color = const Color(0x73690030)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    const creamGrad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFEF5), Color(0xFFF7EBD0), Color(0xFFE3CFA0)],
      stops: [0.0, 0.65, 1.0],
    );
    final pinkRibbon = Path()
      ..moveTo(796, 340)
      ..lineTo(827, 350)
      ..lineTo(825, 412)
      ..lineTo(810, 398)
      ..lineTo(795, 411)
      ..close();
    canvas.drawPath(
      pinkRibbon.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x3D1E0B4A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      pinkRibbon,
      Paint()..shader = creamGrad.createShader(pinkRibbon.getBounds()),
    );
    canvas.drawPath(
      pinkRibbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD8C494),
    );

    // 5. Top 3D hardcover book (royal electric blue)
    canvas.drawPath(
      Path()
        ..moveTo(782, 288)
        ..cubicTo(780, 302, 792, 309, 806, 313)
        ..lineTo(892, 336)
        ..quadraticBezierTo(910, 340, 926, 332)
        ..lineTo(1052, 278)
        ..quadraticBezierTo(1060, 272, 1054, 265)
        ..lineTo(892, 232)
        ..close(),
      Paint()..color = const Color(0xFF062578),
    );
    final bluePages = Path()
      ..moveTo(790, 256)
      ..cubicTo(782, 268, 783, 282, 794, 289)
      ..lineTo(896, 320)
      ..quadraticBezierTo(908, 324, 920, 319)
      ..lineTo(1046, 270)
      ..lineTo(1046, 240)
      ..lineTo(920, 288)
      ..quadraticBezierTo(908, 292, 896, 288)
      ..close();
    canvas.drawPath(
      bluePages,
      Paint()..shader = pageGrad.createShader(bluePages.getBounds()),
    );
    canvas.drawPath(
      bluePages,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xFFBDC8DE),
    );
    for (final t in const [0.26, 0.52, 0.78]) {
      canvas.drawPath(
        Path()
          ..moveTo(789, 257 + 30 * t)
          ..lineTo(898, 288 + 30 * t)
          ..quadraticBezierTo(908, 292 + 30 * t, 920, 288 + 30 * t)
          ..lineTo(1044, 240 + 30 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = const Color(0xB89EADD0),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(786, 250)
        ..cubicTo(776, 268, 779, 286, 792, 296)
        ..lineTo(894, 328)
        ..lineTo(894, 318)
        ..lineTo(794, 289)
        ..cubicTo(784, 282, 782, 268, 790, 256)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF308EFF), Color(0xFF1154E3), Color(0xFF082DA1)],
          stops: [0.0, 0.52, 1.0],
        ).createShader(const Rect.fromLTWH(776, 250, 118, 78)),
    );
    final blueTop = Path()
      ..moveTo(796, 238)
      ..lineTo(946, 196)
      ..lineTo(1052, 228)
      ..quadraticBezierTo(1060, 232, 1052, 239)
      ..lineTo(920, 290)
      ..quadraticBezierTo(904, 296, 886, 290)
      ..lineTo(792, 260)
      ..cubicTo(780, 256, 780, 242, 796, 238)
      ..close();
    canvas.drawPath(
      blueTop,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4FB0FF), Color(0xFF1E75FF), Color(0xFF0B46D9)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(blueTop.getBounds()),
    );
    canvas.drawPath(
      blueTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFF8CD0FF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(794, 256)
        ..lineTo(888, 286)
        ..quadraticBezierTo(906, 292, 920, 285)
        ..lineTo(1046, 236),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xDBBDE4FF),
    );
    final blueRibbon = Path()
      ..moveTo(830, 274)
      ..lineTo(859, 283)
      ..lineTo(857, 344)
      ..lineTo(843, 331)
      ..lineTo(828, 342)
      ..close();
    canvas.drawPath(
      blueRibbon.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x3D1E0B4A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      blueRibbon,
      Paint()..shader = creamGrad.createShader(blueRibbon.getBounds()),
    );
    canvas.drawPath(
      blueRibbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD8C494),
    );

    // 6. Two stacked golden coin piles
    const rearCoins = [356.0, 343.0, 330.0, 317.0, 304.0];
    for (int i = 0; i < rearCoins.length; i++) {
      _drawFlatCoin(canvas, 756, rearCoins[i], 32, 11.2, 12.5,
          showStar: i == rearCoins.length - 1);
    }
    const frontCoins = [378.0, 365.0, 352.0];
    for (int i = 0; i < frontCoins.length; i++) {
      _drawFlatCoin(canvas, 711, frontCoins[i], 31, 10.8, 12.5,
          showStar: i == frontCoins.length - 1);
    }

    // 7. Black 3D graduation cap (mortarboard)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(902, 254), width: 120, height: 32),
      Paint()
        ..color = const Color(0x6B041C6B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    final skullcap = Path()
      ..moveTo(845, 196)
      ..lineTo(845, 240)
      ..quadraticBezierTo(902, 266, 960, 240)
      ..lineTo(960, 196)
      ..close();
    canvas.drawPath(
      skullcap,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF181B29),
            Color(0xFF3C4359),
            Color(0xFF212536),
            Color(0xFF0F111C),
          ],
          stops: [0.0, 0.35, 0.72, 1.0],
        ).createShader(skullcap.getBounds()),
    );
    canvas.drawPath(
      skullcap,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFF363C4F),
    );
    canvas.drawPath(
      Path()
        ..moveTo(862, 204)
        ..lineTo(876, 208)
        ..lineTo(876, 248)
        ..lineTo(862, 243)
        ..close(),
      Paint()..color = const Color(0x1AFFFFFF),
    );
    final capTop = Path()
      ..moveTo(902, 152)
      ..lineTo(1004, 188)
      ..lineTo(902, 222)
      ..lineTo(800, 186)
      ..close();
    canvas.drawPath(
      capTop,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4E566E), Color(0xFF2B3042), Color(0xFF141724)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(capTop.getBounds()),
    );
    canvas.drawPath(
      capTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF6A738A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(800, 186)
        ..lineTo(902, 222)
        ..lineTo(902, 230)
        ..lineTo(800, 193)
        ..close(),
      Paint()..color = const Color(0xFF11131D),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1004, 188)
        ..lineTo(902, 222)
        ..lineTo(902, 230)
        ..lineTo(1004, 195)
        ..close(),
      Paint()..color = const Color(0xFF1D2233),
    );
    canvas.drawPath(
      Path()
        ..moveTo(808, 186)
        ..lineTo(902, 219)
        ..lineTo(996, 188),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xA69AA5BE),
    );
    // Button & golden tassel
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(902, 185), width: 13, height: 8),
      Paint()..color = const Color(0xFFFFDA26),
    );
    canvas.drawPath(
      Path()
        ..moveTo(902, 185)
        ..lineTo(982, 206)
        ..lineTo(982, 252),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFFFD92B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(902, 184)
        ..lineTo(982, 205)
        ..lineTo(982, 252),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFF6A8),
    );
    canvas.drawCircle(
      const Offset(982, 254),
      6.2,
      Paint()..color = const Color(0xFFFFD92B),
    );
    final tassel = Path()
      ..moveTo(976, 258)
      ..lineTo(988, 258)
      ..lineTo(994, 294)
      ..quadraticBezierTo(982, 299, 970, 294)
      ..close();
    canvas.drawPath(
      tassel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF89E), Color(0xFFFFDA26), Color(0xFFFFA800)],
        ).createShader(tassel.getBounds()),
    );
    canvas.drawPath(
      tassel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFB85C00),
    );

    // 8. Golden winner medal with red swallowtail ribbons
    canvas.save();
    canvas.translate(1002, 326);
    const redRibbonGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFF4757), Color(0xFFDC143C), Color(0xFF99001F)],
      stops: [0.0, 0.55, 1.0],
    );
    final leftRib = Path()
      ..moveTo(-18, 28)
      ..lineTo(-34, 74)
      ..lineTo(-12, 64)
      ..lineTo(0, 78)
      ..lineTo(2, 34)
      ..close();
    final rightRib = Path()
      ..moveTo(18, 28)
      ..lineTo(36, 74)
      ..lineTo(14, 64)
      ..lineTo(2, 78)
      ..lineTo(0, 34)
      ..close();
    canvas.drawPath(
      leftRib,
      Paint()..shader = redRibbonGrad.createShader(leftRib.getBounds()),
    );
    canvas.drawPath(
      rightRib,
      Paint()..shader = redRibbonGrad.createShader(rightRib.getBounds()),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-5, 30)
        ..lineTo(1, 78)
        ..lineTo(6, 30)
        ..close(),
      Paint()..color = const Color(0x7A7A000D),
    );
    const goldGrad = LinearGradient(
      begin: Alignment(-0.7, -1.0),
      end: Alignment(0.7, 1.0),
      colors: [
        Color(0xFFFFF89E),
        Color(0xFFFFDA26),
        Color(0xFFFFA800),
        Color(0xFFD96B00),
      ],
      stops: [0.0, 0.32, 0.70, 1.0],
    );
    canvas.drawCircle(
      const Offset(3, 12.5),
      41,
      Paint()
        ..color = const Color(0x422C1068)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      const Offset(3, 2.5),
      41,
      Paint()..color = const Color(0xFFB85C00),
    );
    canvas.drawCircle(
      Offset.zero,
      41,
      Paint()..shader = goldGrad.createShader(Rect.fromCircle(center: Offset.zero, radius: 41)),
    );
    canvas.drawCircle(
      Offset.zero,
      41,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFF5A8),
    );
    canvas.drawCircle(Offset.zero, 33, Paint()..color = const Color(0xFFFFAE00));
    canvas.drawCircle(
      Offset.zero,
      33,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFFC46800),
    );
    canvas.drawCircle(
      Offset.zero,
      29.5,
      Paint()..shader = goldGrad.createShader(Rect.fromCircle(center: Offset.zero, radius: 29.5)),
    );
    canvas.drawCircle(
      Offset.zero,
      29.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFFFF8C2),
    );
    final medalStar = buildStarPath(21, 9.5);
    canvas.drawPath(medalStar, Paint()..color = const Color(0xFFFFF378));
    canvas.drawPath(
      medalStar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFC96E00),
    );
    canvas.save();
    canvas.translate(-12, -18);
    canvas.rotate(-30 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 28, height: 10),
      Paint()..color = const Color(0x85FFFFFF),
    );
    canvas.restore();
    canvas.restore();

    // 9. Floating tilted 3D golden star coin
    canvas.save();
    canvas.translate(1112, 310);
    canvas.rotate(24 * math.pi / 180);
    final coinSideRect = Rect.fromCenter(
      center: const Offset(-6, 5.5),
      width: 70,
      height: 80,
    );
    canvas.drawOval(
      coinSideRect.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x422C1068)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawOval(
      coinSideRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFB85900),
            Color(0xFFF7A800),
            Color(0xFFFFE14D),
            Color(0xFFE08200),
            Color(0xFF9C4200),
          ],
          stops: [0.0, 0.30, 0.58, 0.85, 1.0],
        ).createShader(coinSideRect),
    );
    canvas.drawOval(
      coinSideRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0xFF9C4A00),
    );
    final coinFaceRect = Rect.fromCenter(center: Offset.zero, width: 70, height: 80);
    canvas.drawOval(
      coinFaceRect,
      Paint()..shader = goldGrad.createShader(coinFaceRect),
    );
    canvas.drawOval(
      coinFaceRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFF8B8),
    );
    final coinInnerRect = Rect.fromCenter(center: Offset.zero, width: 54, height: 62);
    canvas.drawOval(coinInnerRect, Paint()..color = const Color(0xFFFFCA14));
    canvas.drawOval(
      coinInnerRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFCC6C00),
    );
    canvas.save();
    canvas.scale(0.92, 1.04);
    final bigCoinStar = buildStarPath(19, 8.6);
    canvas.drawPath(bigCoinStar, Paint()..color = const Color(0xFFFFF6A6));
    canvas.drawPath(
      bigCoinStar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFCC7000),
    );
    canvas.restore();
    canvas.save();
    canvas.translate(-11, -16);
    canvas.rotate(18 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 17, height: 34),
      Paint()..color = const Color(0x57FFFFFF),
    );
    canvas.restore();
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum HeroBannerMiniIconType { clipboardPencil, coinsMini, barChart }

/// Cute glossy mini icons for the 3 decorative frosted white feature pills.
class HeroBannerMiniIconPainter extends CustomPainter {
  final HeroBannerMiniIconType type;

  const HeroBannerMiniIconPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final s = math.min(size.width / 54.0, size.height / 54.0);
    canvas.scale(s);

    switch (type) {
      case HeroBannerMiniIconType.clipboardPencil:
        final back = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-24, -22, 34, 44),
          const Radius.circular(7),
        );
        canvas.drawRRect(back, Paint()..color = const Color(0xFF2865F5));
        canvas.drawRRect(
          back,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = const Color(0xFF93C5FD),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-18, -15, 22, 31),
            const Radius.circular(3.5),
          ),
          Paint()..color = const Color(0xFFEEF5FF),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-14, -26, 14, 8),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF93C5FD),
        );
        for (final ry in const [-9.0, 0.0, 9.0]) {
          canvas.drawCircle(
            Offset(-13, ry),
            2.2,
            Paint()..color = const Color(0xFF06B6D4),
          );
          canvas.drawLine(
            Offset(-8, ry),
            Offset(1, ry),
            Paint()
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round
              ..color = const Color(0xFF60A5FA),
          );
        }
        canvas.save();
        canvas.translate(14, 4);
        canvas.rotate(36 * math.pi / 180);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4.5, -22, 9, 34),
            const Radius.circular(2),
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFF4D9E), Color(0xFFE11D74), Color(0xFFBE125D)],
            ).createShader(const Rect.fromLTWH(-4.5, -22, 9, 34)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4.5, -22, 9, 6.5),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFFDA4AF),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-4.5, 12)
            ..lineTo(4.5, 12)
            ..lineTo(0, 21)
            ..close(),
          Paint()..color = const Color(0xFFFDE68A),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-1.6, 17.5)
            ..lineTo(1.6, 17.5)
            ..lineTo(0, 21)
            ..close(),
          Paint()..color = const Color(0xFF1E1B4B),
        );
        canvas.restore();
      case HeroBannerMiniIconType.coinsMini:
        canvas.save();
        canvas.translate(12, -5);
        canvas.rotate(20 * math.pi / 180);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 28, height: 34),
          Paint()..color = const Color(0xFFC26200),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-3, -0.5), width: 27, height: 33),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF89E), Color(0xFFFFDA26), Color(0xFFFFA800)],
            ).createShader(
                Rect.fromCenter(center: const Offset(-3, -0.5), width: 27, height: 33)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-3, -0.5), width: 19, height: 24),
          Paint()..color = const Color(0xFFFFCA14),
        );
        canvas.restore();
        _drawFlatCoin(canvas, -7, 10, 18, 6.8, 7.5);
        _drawFlatCoin(canvas, -7, 2, 18, 6.8, 7.5, showStar: true);
      case HeroBannerMiniIconType.barChart:
        final lilac = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-21, 3, 10, 17),
          const Radius.circular(3.5),
        );
        canvas.drawRRect(
          lilac,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFC084FC), Color(0xFF7E22CE)],
            ).createShader(lilac.outerRect),
        );
        final indigo1 = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-6, -4, 10, 24),
          const Radius.circular(3.5),
        );
        canvas.drawRRect(
          indigo1,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF818CF8), Color(0xFF4338CA)],
            ).createShader(indigo1.outerRect),
        );
        final indigo2 = RRect.fromRectAndRadius(
          const Rect.fromLTWH(9, -12, 10, 32),
          const Radius.circular(3.5),
        );
        canvas.drawRRect(
          indigo2,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF818CF8), Color(0xFF4338CA)],
            ).createShader(indigo2.outerRect),
        );
        final trendPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFFF8C00);
        canvas.drawPath(
          Path()
            ..moveTo(-22, -2)
            ..lineTo(-8, -14)
            ..lineTo(0, -9)
            ..lineTo(17, -22),
          trendPaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(9, -23)
            ..lineTo(20, -23)
            ..lineTo(19, -12),
          trendPaint,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeroBannerMiniIconPainter oldDelegate) =>
      oldDelegate.type != type;
}

/// Reusable 4-point sparkle flare widget painter.
class HeroBannerSparklePainter extends CustomPainter {
  final bool warmGold;

  const HeroBannerSparklePainter({this.warmGold = false});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.42;
    drawLensFlare(
      canvas,
      Offset(size.width / 2, size.height / 2),
      radius,
      warmGold: warmGold,
    );
  }

  @override
  bool shouldRepaint(covariant HeroBannerSparklePainter oldDelegate) =>
      oldDelegate.warmGold != warmGold;
}
