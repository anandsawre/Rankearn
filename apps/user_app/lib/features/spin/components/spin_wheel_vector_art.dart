import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/spin_reward_model.dart';

// =============================================================================
// SHARED VECTOR PRIMITIVES (Exact 1600 × 700 Rankearn Spin & Win Palette)
// =============================================================================

Path _starPath(double rOut, double rIn) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final a = -math.pi / 2 + (i * math.pi) / 5;
    final r = i.isEven ? rOut : rIn;
    final x = math.cos(a) * r;
    final y = math.sin(a) * r;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

void drawSpinStarCoin(
  Canvas canvas,
  double cx,
  double cy, {
  double r = 20,
  double flatRatio = 1.0,
  double rotDeg = 0,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (rotDeg != 0) canvas.rotate(rotDeg * math.pi / 180);

  final ry = r * flatRatio;

  if (flatRatio < 0.99) {
    final thick = math.max(5.0, r * 0.36);
    final sidePath = Path()
      ..moveTo(-r, 0)
      ..lineTo(-r, thick)
      ..arcToPoint(
        Offset(r, thick),
        radius: Radius.elliptical(r, ry),
        clockwise: false,
      )
      ..lineTo(r, 0)
      ..close();
    canvas.drawPath(
      sidePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8F3F00),
            Color(0xFFE58C00),
            Color(0xFFFFDE4D),
            Color(0xFFC96B00),
            Color(0xFF7C3200),
          ],
          stops: [0.0, 0.30, 0.55, 0.82, 1.0],
        ).createShader(Rect.fromLTRB(-r, 0, r, thick + ry)),
    );
    canvas.drawPath(
      sidePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFF8F4200)
        ..strokeWidth = 0.9,
    );
    final reedPaint = Paint()
      ..color = const Color(0xFF7C3200).withValues(alpha: 0.28)
      ..strokeWidth = 0.85;
    for (int i = -3; i <= 3; i++) {
      final dx = i * (r * 0.24);
      canvas.drawLine(
        Offset(dx, ry * 0.56),
        Offset(dx, thick + ry * 0.56),
        reedPaint,
      );
    }
  } else {
    canvas.drawCircle(
      Offset(-r * 0.08, r * 0.12),
      r,
      Paint()..color = const Color(0xFFA64C00),
    );
  }

  final outerRect = Rect.fromCenter(
    center: Offset.zero,
    width: r * 2,
    height: ry * 2,
  );
  canvas.drawOval(
    outerRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.7, -1.0),
        end: Alignment(0.8, 1.0),
        colors: [
          Color(0xFFFFF9B2),
          Color(0xFFFFE028),
          Color(0xFFF5A200),
          Color(0xFFC45C00),
        ],
        stops: [0.0, 0.28, 0.68, 1.0],
      ).createShader(outerRect),
  );
  canvas.drawOval(
    outerRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFFFF7B8)
      ..strokeWidth = math.max(0.8, r * 0.065),
  );

  final innerRect = Rect.fromCenter(
    center: Offset.zero,
    width: r * 1.56,
    height: ry * 1.56,
  );
  canvas.drawOval(
    innerRect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.24, -0.40),
        radius: 0.85,
        colors: [
          Color(0xFFFFF48F),
          Color(0xFFFFCC14),
          Color(0xFFEB9400),
          Color(0xFFC96800),
        ],
        stops: [0.0, 0.48, 0.88, 1.0],
      ).createShader(innerRect),
  );
  canvas.drawOval(
    innerRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFC96A00)
      ..strokeWidth = math.max(0.7, r * 0.055),
  );

  // Curved top-left specular crescent
  canvas.save();
  canvas.translate(-r * 0.28, -ry * 0.32);
  canvas.rotate(-28 * math.pi / 180);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset.zero,
      width: r * 0.56,
      height: ry * 0.28,
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.44),
  );
  canvas.restore();

  // Embossed 2-tone star
  canvas.save();
  canvas.scale(1.0, flatRatio);
  final darkStar = _starPath(r * 0.47, r * 0.22);
  canvas.save();
  canvas.translate(r * 0.03, r * 0.04);
  canvas.drawPath(
    darkStar,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF5A600), Color(0xFFBD6200)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.5)),
  );
  canvas.restore();
  final lightStar = _starPath(r * 0.45, r * 0.21);
  canvas.drawPath(
    lightStar,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFDE8), Color(0xFFFFE156)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.5)),
  );
  canvas.drawPath(
    lightStar,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFC46B00)
      ..strokeWidth = 0.55
      ..strokeJoin = StrokeJoin.round,
  );
  canvas.restore();

  canvas.restore();
}

void drawSpinPoppingCoin3D(
  Canvas canvas,
  double cx,
  double cy, {
  double r = 36,
  double rotDeg = 18,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.rotate(rotDeg * math.pi / 180);

  final rx = r * 0.88;
  final ry = r * 1.02;
  final ex = -r * 0.22;
  final ey = r * 0.14;

  // Drop shadow
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(ex - 2, ey + 8),
      width: rx * 2.04,
      height: ry * 2.02,
    ),
    Paint()
      ..color = const Color(0xFF310D66).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
  );

  // Thick metallic side edge
  final edgeRect = Rect.fromCenter(
    center: Offset(ex, ey),
    width: rx * 2,
    height: ry * 2,
  );
  final edgeShader = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8F3F00),
      Color(0xFFE58C00),
      Color(0xFFFFDE4D),
      Color(0xFFC96B00),
      Color(0xFF7C3200),
    ],
    stops: [0.0, 0.30, 0.55, 0.82, 1.0],
  ).createShader(edgeRect);
  canvas.drawOval(edgeRect, Paint()..shader = edgeShader);

  final shell = Path()
    ..moveTo(-rx * 0.65, -ry * 0.72)
    ..lineTo(ex - rx * 0.65, ey - ry * 0.72)
    ..lineTo(ex + rx * 0.45, ey + ry * 0.88)
    ..lineTo(rx * 0.45, ry * 0.88)
    ..close();
  canvas.drawPath(shell, Paint()..shader = edgeShader);

  // Front golden face
  final frontRect = Rect.fromCenter(
    center: Offset.zero,
    width: rx * 2,
    height: ry * 2,
  );
  canvas.drawOval(
    frontRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.7, -1.0),
        end: Alignment(0.8, 1.0),
        colors: [
          Color(0xFFFFF9B2),
          Color(0xFFFFE028),
          Color(0xFFF5A200),
          Color(0xFFC45C00),
        ],
        stops: [0.0, 0.28, 0.68, 1.0],
      ).createShader(frontRect),
  );
  canvas.drawOval(
    frontRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFFFF9C4)
      ..strokeWidth = 1.8,
  );

  final innerRect = Rect.fromCenter(
    center: Offset.zero,
    width: rx * 1.54,
    height: ry * 1.54,
  );
  canvas.drawOval(
    innerRect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.24, -0.40),
        radius: 0.85,
        colors: [
          Color(0xFFFFF48F),
          Color(0xFFFFCC14),
          Color(0xFFEB9400),
          Color(0xFFC96800),
        ],
      ).createShader(innerRect),
  );
  canvas.drawOval(
    innerRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFC96800)
      ..strokeWidth = 1.4,
  );

  // Specular arc
  canvas.save();
  canvas.translate(-rx * 0.3, -ry * 0.34);
  canvas.rotate(20 * math.pi / 180);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset.zero,
      width: rx * 0.40,
      height: ry * 0.84,
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.38),
  );
  canvas.restore();

  // Perspective embossed star
  canvas.save();
  canvas.translate(1.5, 2.0);
  canvas.scale(0.9, 1.04);
  canvas.drawPath(
    _starPath(r * 0.46, r * 0.21),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF5A600), Color(0xFFBD6200)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.5)),
  );
  canvas.restore();

  canvas.save();
  canvas.scale(0.9, 1.04);
  final star = _starPath(r * 0.44, r * 0.20);
  canvas.drawPath(
    star,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFDE8), Color(0xFFFFE156)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.5)),
  );
  canvas.drawPath(
    star,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFCC7000)
      ..strokeWidth = 0.6
      ..strokeJoin = StrokeJoin.round,
  );
  canvas.restore();

  canvas.restore();
}

void drawSpinCrownIcon(
  Canvas canvas,
  double cx,
  double cy, {
  double scale = 1.0,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);

  final body = Path()
    ..moveTo(-24, 14)
    ..lineTo(-32, -12)
    ..lineTo(-11, 2)
    ..lineTo(0, -20)
    ..lineTo(11, 2)
    ..lineTo(32, -12)
    ..lineTo(24, 14)
    ..quadraticBezierTo(0, 20, -24, 14)
    ..close();

  canvas.drawPath(
    body,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.7, -1.0),
        end: Alignment(0.8, 1.0),
        colors: [
          Color(0xFFFFF9B2),
          Color(0xFFFFE028),
          Color(0xFFF5A200),
          Color(0xFFC45C00),
        ],
      ).createShader(const Rect.fromLTRB(-34, -22, 34, 22)),
  );
  canvas.drawPath(
    body,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFB85C00)
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round,
  );

  // Specular left half
  final shine = Path()
    ..moveTo(-24, 14)
    ..lineTo(-32, -12)
    ..lineTo(-11, 2)
    ..lineTo(0, -20)
    ..lineTo(0, 16)
    ..quadraticBezierTo(-12, 16, -24, 14)
    ..close();
  canvas.drawPath(
    shine,
    Paint()..color = const Color(0xFFFFF9AD).withValues(alpha: 0.40),
  );

  final band = Path()
    ..moveTo(-24, 12)
    ..quadraticBezierTo(0, 18, 24, 12)
    ..lineTo(23, 19)
    ..quadraticBezierTo(0, 24, -23, 19)
    ..close();
  canvas.drawPath(
    band,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFCB1A), Color(0xFFFFFCD4), Color(0xFFE08800)],
      ).createShader(const Rect.fromLTRB(-24, 12, 24, 24)),
  );
  canvas.drawPath(
    band,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFA85200)
      ..strokeWidth = 0.9,
  );

  for (final tip in const [
    Offset(-32, -13),
    Offset(0, -21.5),
    Offset(32, -13),
  ]) {
    final pr = tip.dx == 0 ? 4.4 : 3.8;
    canvas.drawCircle(
      tip,
      pr,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF9B2), Color(0xFFF5A200)],
        ).createShader(Rect.fromCircle(center: tip, radius: pr)),
    );
    canvas.drawCircle(
      tip,
      pr,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFB85C00)
        ..strokeWidth = 0.8,
    );
  }

  canvas.restore();
}

void drawSpinMiniGiftBox(
  Canvas canvas,
  double cx,
  double cy, {
  double scale = 1.0,
  Color boxColor = const Color(0xFFFF389E),
  Color lidColor = const Color(0xFFFF68B8),
  Color ribColor = const Color(0xFFFFD826),
}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);

  final bowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = ribColor
    ..strokeWidth = 4.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final leftBow = Path()
    ..moveTo(-1, -14)
    ..cubicTo(-8, -27, -23, -23, -17, -14)
    ..cubicTo(-14, -10, -6, -10, -1, -14)
    ..close();
  final rightBow = Path()
    ..moveTo(1, -14)
    ..cubicTo(8, -27, 23, -23, 17, -14)
    ..cubicTo(14, -10, 6, -10, 1, -14)
    ..close();
  canvas.drawPath(leftBow, bowPaint);
  canvas.drawPath(rightBow, bowPaint);

  final bodyRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-19, -4, 38, 24),
    const Radius.circular(4),
  );
  canvas.drawRRect(bodyRect, Paint()..color = boxColor);
  canvas.drawRRect(
    bodyRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 1.1,
  );

  final lidRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-22, -13, 44, 11),
    const Radius.circular(3.5),
  );
  canvas.drawRRect(lidRect, Paint()..color = lidColor);
  canvas.drawRRect(
    lidRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 1.1,
  );

  canvas.drawRect(
    const Rect.fromLTWH(-4.2, -13.5, 8.4, 34),
    Paint()..color = ribColor,
  );

  canvas.restore();
}

void drawSpinLightningBolt(
  Canvas canvas,
  double cx,
  double cy, {
  double scale = 1.0,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);

  final bolt = Path()
    ..moveTo(4, -20)
    ..lineTo(-16, 2)
    ..lineTo(-2, 2)
    ..lineTo(-8, 21)
    ..lineTo(16, -4)
    ..lineTo(1, -4)
    ..close();
  canvas.drawPath(
    bolt,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF9B2),
          Color(0xFFFFE028),
          Color(0xFFF5A200),
          Color(0xFFC45C00),
        ],
      ).createShader(const Rect.fromLTRB(-18, -22, 18, 22)),
  );
  canvas.drawPath(
    bolt,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFD97706)
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round,
  );

  canvas.restore();
}

void drawSpinLaurel(
  Canvas canvas,
  double cx,
  double cy, {
  bool mirror = false,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (mirror) canvas.scale(-1, 1);

  // Mathematically pure circular arc so every leaf follows the stem tangent
  const arcCenter = Offset(86, 0);
  const arcR = 114.0;
  const startDeg = 148.0; // bottom
  const endDeg = 212.0; // top
  const startRad = startDeg * math.pi / 180;
  const sweepRad = (endDeg - startDeg) * math.pi / 180;

  canvas.drawArc(
    Rect.fromCircle(center: arcCenter, radius: arcR),
    startRad,
    sweepRad,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFD47600)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round,
  );

  // Graceful teardrop leaf pointing straight UP (0, 0) -> (0, -21)
  final leafPath = Path()
    ..moveTo(0, 0)
    ..cubicTo(-5.4, -7.2, -4.8, -15.2, 0, -21)
    ..cubicTo(4.8, -15.2, 5.4, -7.2, 0, 0)
    ..close();

  final outerShader = const LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFFD97F00), Color(0xFFFFC314), Color(0xFFFFE64D)],
  ).createShader(const Rect.fromLTRB(-6, -22, 6, 1));
  final innerShader = const LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFFF5A200), Color(0xFFFFD829), Color(0xFFFFF176)],
  ).createShader(const Rect.fromLTRB(-6, -22, 6, 1));
  final strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xFFBE6200)
    ..strokeWidth = 0.5;
  final veinPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xFFFEF3C7).withValues(alpha: 0.65)
    ..strokeWidth = 0.8
    ..strokeCap = StrokeCap.round;

  const pairCount = 5;
  for (int i = 0; i < pairCount; i++) {
    final t = i / pairCount;
    final theta = (startDeg + (endDeg - startDeg) * (0.10 + t * 0.78)) *
        math.pi /
        180;
    final pt = Offset(
      arcCenter.dx + math.cos(theta) * arcR,
      arcCenter.dy + math.sin(theta) * arcR,
    );
    // Exact upward-pointing tangent rotation for a leaf pointing to -Y
    final tangentRot = theta + math.pi;
    final leafScale = 1.02 - t * 0.22;

    // Outer leaf (fans gently outward & upward)
    canvas.save();
    canvas.translate(pt.dx, pt.dy);
    canvas.rotate(tangentRot - 0.62);
    canvas.scale(leafScale);
    canvas.drawPath(leafPath, Paint()..shader = outerShader);
    canvas.drawPath(leafPath, strokePaint);
    canvas.drawLine(const Offset(0, -3), const Offset(0, -15), veinPaint);
    canvas.restore();

    // Inner leaf (fans gently inward & upward)
    canvas.save();
    canvas.translate(pt.dx, pt.dy);
    canvas.rotate(tangentRot + 0.62);
    canvas.scale(leafScale * 0.92);
    canvas.drawPath(leafPath, Paint()..shader = innerShader);
    canvas.drawPath(leafPath, strokePaint);
    canvas.drawLine(const Offset(0, -3), const Offset(0, -15), veinPaint);
    canvas.restore();
  }

  // Crown tip leaf pointing smoothly along the top tangent
  const tipTheta = endDeg * math.pi / 180;
  final tipPt = Offset(
    arcCenter.dx + math.cos(tipTheta) * arcR,
    arcCenter.dy + math.sin(tipTheta) * arcR,
  );
  canvas.save();
  canvas.translate(tipPt.dx, tipPt.dy);
  canvas.rotate(tipTheta + math.pi);
  canvas.scale(0.84);
  canvas.drawPath(leafPath, Paint()..shader = innerShader);
  canvas.drawPath(leafPath, strokePaint);
  canvas.restore();

  canvas.restore();
}

void drawSpinGoldenTrophy(
  Canvas canvas,
  double cx,
  double cy, {
  double scale = 1.0,
}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);

  final goldGrad = const LinearGradient(
    begin: Alignment(-0.7, -1.0),
    end: Alignment(0.8, 1.0),
    colors: [
      Color(0xFFFFF9B2),
      Color(0xFFFFE028),
      Color(0xFFF5A200),
      Color(0xFFC45C00),
    ],
    stops: [0.0, 0.28, 0.68, 1.0],
  );
  final rimGrad = const LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFFCB1A),
      Color(0xFFFFFCD4),
      Color(0xFFFFE45C),
      Color(0xFFE08800),
      Color(0xFFB85800),
    ],
  );

  // Soft shadow underneath trophy
  canvas.drawOval(
    const Rect.fromLTWH(-44, 58, 88, 16),
    Paint()
      ..color = const Color(0xFF310D66).withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
  );

  // Left & right handles
  final leftHandle = Path()
    ..moveTo(-46, -40)
    ..cubicTo(-80, -46, -80, -2, -36, 8)
    ..lineTo(-33, 0)
    ..cubicTo(-64, -8, -64, -38, -43, -33)
    ..close();
  final rightHandle = Path()
    ..moveTo(46, -40)
    ..cubicTo(80, -46, 80, -2, 36, 8)
    ..lineTo(33, 0)
    ..cubicTo(64, -8, 64, -38, 43, -33)
    ..close();
  final handlePaint = Paint()
    ..shader = goldGrad.createShader(const Rect.fromLTRB(-80, -46, 80, 12));
  final handleStroke = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xFFA85200)
    ..strokeWidth = 1.4;
  canvas.drawPath(leftHandle, handlePaint);
  canvas.drawPath(leftHandle, handleStroke);
  canvas.drawPath(rightHandle, handlePaint);
  canvas.drawPath(rightHandle, handleStroke);

  // Stem & tiered base
  final stem = Path()
    ..moveTo(-12, 8)
    ..lineTo(12, 8)
    ..cubicTo(10, 20, 18, 32, 26, 44)
    ..lineTo(-26, 44)
    ..cubicTo(-18, 32, -10, 20, -12, 8)
    ..close();
  canvas.drawPath(
    stem,
    Paint()..shader = goldGrad.createShader(const Rect.fromLTRB(-26, 8, 26, 44)),
  );
  canvas.drawPath(
    stem,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFA85200)
      ..strokeWidth = 1.2,
  );
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 20), width: 32, height: 10),
    Paint()..shader = rimGrad.createShader(const Rect.fromLTRB(-16, 15, 16, 25)),
  );

  final tier1 = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-34, 42, 68, 12),
    const Radius.circular(4),
  );
  canvas.drawRRect(
    tier1,
    Paint()..shader = rimGrad.createShader(const Rect.fromLTRB(-34, 42, 34, 54)),
  );
  canvas.drawRRect(
    tier1,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFA85200)
      ..strokeWidth = 1.1,
  );

  final tier2 = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-42, 52, 84, 13),
    const Radius.circular(4.5),
  );
  canvas.drawRRect(
    tier2,
    Paint()
      ..shader = goldGrad.createShader(const Rect.fromLTRB(-42, 52, 42, 65)),
  );
  canvas.drawRRect(
    tier2,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF9C4700)
      ..strokeWidth = 1.1,
  );

  // Goblet bowl
  final bowl = Path()
    ..moveTo(-50, -56)
    ..lineTo(50, -56)
    ..lineTo(42, -16)
    ..cubicTo(36, 8, 20, 14, 0, 14)
    ..cubicTo(-20, 14, -36, 8, -42, -16)
    ..close();
  canvas.drawPath(
    bowl,
    Paint()
      ..shader = goldGrad.createShader(const Rect.fromLTRB(-52, -58, 52, 16)),
  );
  canvas.drawPath(
    bowl,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFA85400)
      ..strokeWidth = 1.4,
  );

  // Specular highlight band
  final shine = Path()
    ..moveTo(-36, -48)
    ..lineTo(-20, -48)
    ..lineTo(-23, -12)
    ..cubicTo(-24, -2, -28, 2, -35, -2)
    ..cubicTo(-38, -8, -38, -30, -36, -48)
    ..close();
  canvas.drawPath(
    shine,
    Paint()..color = const Color(0xFFFFFDE0).withValues(alpha: 0.56),
  );

  // Top rim collar
  final collar = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-54, -62, 108, 12),
    const Radius.circular(6),
  );
  canvas.drawRRect(
    collar,
    Paint()..shader = rimGrad.createShader(const Rect.fromLTRB(-54, -62, 54, -50)),
  );
  canvas.drawRRect(
    collar,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFA85200)
      ..strokeWidth = 1.2,
  );

  canvas.restore();
}

// =============================================================================
// 1. PASTEL LAVENDER STUDIO BACKDROP & BOTTOM SILK WAVES
// =============================================================================

class SpinBackdropPainter extends CustomPainter {
  const SpinBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final full = Offset.zero & size;

    // Main diagonal pastel lavender-white wash
    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDFCCFF),
            Color(0xFFF3ECFF),
            Color(0xFFFFFFFF),
            Color(0xFFEFE6FF),
            Color(0xFFD7BEFF),
          ],
          stops: [0.0, 0.22, 0.50, 0.78, 1.0],
        ).createShader(full),
    );

    final isPortrait = h > w * 1.15;

    if (isPortrait) {
      // Aspect-aware mobile/portrait layout (Auth & Spin mobile):
      // keeps circles round, top veils subtle, and bottom waves sleek.
      final glowCenter = Offset(w * 0.50, h * 0.42);
      canvas.drawCircle(
        glowCenter,
        w * 0.78,
        Paint()
          ..shader = const RadialGradient(
            colors: [
              Color(0xFFFFFFFF),
              Color(0xC2FBF7FF),
              Color(0x00E8D8FF),
            ],
            stops: [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: glowCenter, radius: w * 0.78)),
      );

      final pinkC = Offset(w * 0.08, h * 0.28);
      canvas.drawCircle(
        pinkC,
        w * 0.62,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0x99FFDEF5), Color(0x00EFE5FF)],
          ).createShader(Rect.fromCircle(center: pinkC, radius: w * 0.62)),
      );

      final lavC = Offset(w * 0.92, h * 0.62);
      canvas.drawCircle(
        lavC,
        w * 0.64,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0x99D9C0FF), Color(0x00F7F2FF)],
          ).createShader(Rect.fromCircle(center: lavC, radius: w * 0.64)),
      );

      final topVeilH = math.min(h * 0.16, w * 0.34);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(w * 0.56, 0)
          ..cubicTo(
            w * 0.34,
            topVeilH * 0.48,
            w * 0.18,
            topVeilH * 0.78,
            0,
            topVeilH,
          )
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x6CC6A2FF), Color(0x30E9DCFF), Color(0x00FFFFFF)],
          ).createShader(Rect.fromLTWH(0, 0, w * 0.56, topVeilH)),
      );

      canvas.drawPath(
        Path()
          ..moveTo(w, 0)
          ..lineTo(w * 0.50, 0)
          ..cubicTo(
            w * 0.70,
            topVeilH * 0.44,
            w * 0.86,
            topVeilH * 0.72,
            w,
            topVeilH * 0.92,
          )
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0x5CC6A2FF), Color(0x28E9DCFF), Color(0x00FFFFFF)],
          ).createShader(Rect.fromLTWH(w * 0.50, 0, w * 0.50, topVeilH)),
      );

      // Sleek bottom multi-layer violet silk waves anchored cleanly at bottom
      final waveH = math.min(h * 0.14, w * 0.28);
      final baseTop = h - waveH;

      canvas.drawPath(
        Path()
          ..moveTo(-10, baseTop + waveH * 0.16)
          ..cubicTo(
            w * 0.24,
            baseTop - waveH * 0.08,
            w * 0.52,
            baseTop + waveH * 0.48,
            w * 0.82,
            baseTop + waveH * 0.24,
          )
          ..quadraticBezierTo(w * 0.94, baseTop + waveH * 0.12, w + 10, baseTop)
          ..lineTo(w + 10, h + 10)
          ..lineTo(-10, h + 10)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xA6D29CFF), Color(0x70B46EFF), Color(0xC79E3EFF)],
          ).createShader(Rect.fromLTWH(0, baseTop, w, waveH)),
      );

      final frontWave = Path()
        ..moveTo(-10, baseTop + waveH * 0.46)
        ..cubicTo(
          w * 0.28,
          baseTop + waveH * 0.20,
          w * 0.56,
          baseTop + waveH * 0.72,
          w + 10,
          baseTop + waveH * 0.36,
        )
        ..lineTo(w + 10, h + 10)
        ..lineTo(-10, h + 10)
        ..close();
      canvas.drawPath(
        frontWave,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0x999C38FF), Color(0x5CE0C2FF), Color(0xB88B2CF5)],
          ).createShader(Rect.fromLTWH(0, baseTop + waveH * 0.20, w, waveH)),
      );

      canvas.drawPath(
        Path()
          ..moveTo(-10, baseTop + waveH * 0.465)
          ..cubicTo(
            w * 0.28,
            baseTop + waveH * 0.205,
            w * 0.56,
            baseTop + waveH * 0.725,
            w + 10,
            baseTop + waveH * 0.365,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: 0.65)
          ..strokeWidth = 2.0,
      );
      return;
    }

    // Center white studio glow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.54),
        width: w * 0.68,
        height: h * 0.86,
      ),
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFFFFFFF),
            Color(0xB8FBF7FF),
            Color(0x00E8D8FF),
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.54),
            width: w * 0.68,
            height: h * 0.86,
          ),
        ),
    );

    // Left soft pink wash
    final pinkRect = Rect.fromCenter(
      center: Offset(w * 0.14, h * 0.56),
      width: w * 0.44,
      height: h * 0.74,
    );
    canvas.drawOval(
      pinkRect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x94FFDEF5), Color(0x00EFE5FF)],
        ).createShader(pinkRect),
    );

    // Right lavender wash
    final lavRect = Rect.fromCenter(
      center: Offset(w * 0.85, h * 0.50),
      width: w * 0.46,
      height: h * 0.78,
    );
    canvas.drawOval(
      lavRect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x8CDFCBFF), Color(0x00F7F2FF)],
        ).createShader(lavRect),
    );

    // Top diagonal translucent silk veils
    final topSilkL = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.24, 0)
      ..cubicTo(w * 0.17, h * 0.16, w * 0.09, h * 0.26, 0, h * 0.34)
      ..close();
    canvas.drawPath(
      topSilkL,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x78C6A2FF), Color(0x36E9DCFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.26, h * 0.36)),
    );

    final topSilkR = Path()
      ..moveTo(w, 0)
      ..lineTo(w * 0.76, 0)
      ..cubicTo(w * 0.83, h * 0.16, w * 0.91, h * 0.25, w, h * 0.33)
      ..close();
    canvas.drawPath(
      topSilkR,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0x78C6A2FF), Color(0x36E9DCFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(w * 0.74, 0, w * 0.26, h * 0.36)),
    );

    // Translucent sweeping white side curves
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.28)
        ..cubicTo(w * 0.11, h * 0.40, w * 0.18, h * 0.58, w * 0.22, h * 0.90)
        ..lineTo(0, h * 0.90)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.29)
        ..cubicTo(w * 0.89, h * 0.41, w * 0.83, h * 0.58, w * 0.79, h * 0.90)
        ..lineTo(w, h * 0.90)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );

    // Smooth bottom multi-layer violet silk waves
    canvas.drawPath(
      Path()
        ..moveTo(-10, h * 0.82)
        ..cubicTo(w * 0.12, h * 0.78, w * 0.21, h * 0.89, w * 0.36, h * 0.95)
        ..lineTo(-10, h + 10)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xC7D29CFF), Color(0x94B46EFF), Color(0x2EE6CCFF)],
        ).createShader(Rect.fromLTWH(0, h * 0.78, w * 0.38, h * 0.24)),
    );

    canvas.drawPath(
      Path()
        ..moveTo(w + 10, h * 0.78)
        ..cubicTo(w * 0.89, h * 0.83, w * 0.81, h * 0.91, w * 0.66, h * 0.96)
        ..lineTo(w + 10, h + 10)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Color(0xE0B559FF), Color(0xA69E3EFF), Color(0x29E0C2FF)],
        ).createShader(Rect.fromLTWH(w * 0.64, h * 0.78, w * 0.38, h * 0.24)),
    );

    final deepWave = Path()
      ..moveTo(-10, h * 0.90)
      ..cubicTo(w * 0.14, h * 0.85, w * 0.28, h * 0.96, w * 0.50, h * 0.94)
      ..cubicTo(w * 0.74, h * 0.92, w * 0.87, h * 0.84, w + 10, h * 0.88)
      ..lineTo(w + 10, h + 10)
      ..lineTo(-10, h + 10)
      ..close();
    canvas.drawPath(
      deepWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0x8F9C38FF), Color(0x47CB94FF), Color(0xAD8B2CF5)],
        ).createShader(Rect.fromLTWH(0, h * 0.84, w, h * 0.18)),
    );

    final ridgePath = Path()
      ..moveTo(-10, h * 0.903)
      ..cubicTo(w * 0.14, h * 0.853, w * 0.28, h * 0.963, w * 0.50, h * 0.943)
      ..cubicTo(w * 0.74, h * 0.923, w * 0.87, h * 0.843, w + 10, h * 0.883);
    canvas.drawPath(
      ridgePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.58)
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant SpinBackdropPainter oldDelegate) => false;
}

// =============================================================================
// 2. LEFT HERO PROMO ARTWORK (Open Gift Box + Bow + Coins + Rolled Ribbon)
// =============================================================================

class SpinLeftPromoArtwork extends StatelessWidget {
  final double width;

  const SpinLeftPromoArtwork({super.key, this.width = 430});

  @override
  Widget build(BuildContext context) {
    final height = width * (430 / 480);
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: const _SpinLeftPromoPainter(),
      ),
    );
  }
}

class _SpinLeftPromoPainter extends CustomPainter {
  const _SpinLeftPromoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Design coordinate space mapped cleanly from HTML left promo (x: 40..520, y: 120..550)
    final sx = size.width / 480;
    final sy = size.height / 430;
    final s = math.min(sx, sy);
    canvas.save();
    canvas.translate((size.width - 480 * s) / 2, (size.height - 430 * s) / 2);
    canvas.scale(s);
    canvas.translate(-40, -120);

    // 1. Upward golden beam bursting out of gift box
    canvas.drawPath(
      Path()
        ..moveTo(168, 318)
        ..lineTo(378, 318)
        ..lineTo(398, 176)
        ..lineTo(144, 198)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xE0FFD528), Color(0x75FFEF99), Color(0x00FFFDE0)],
        ).createShader(const Rect.fromLTRB(144, 176, 398, 318))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // 2. Fluttering confetti strips & specks

    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(102, 222)
        ..cubicTo(114, 218, 128, 228, 134, 242)
        ..cubicTo(122, 242, 110, 235, 102, 222)
        ..close(),
      const Color(0xFFF02496),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(106, 276)
        ..cubicTo(118, 272, 128, 286, 122, 302)
        ..cubicTo(114, 294, 110, 284, 106, 276)
        ..close(),
      const Color(0xFFB04CFF),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(92, 266)
        ..cubicTo(100, 264, 114, 272, 118, 280)
        ..cubicTo(108, 282, 98, 276, 92, 266)
        ..close(),
      const Color(0xFFFFBE00),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(96, 318)
        ..cubicTo(112, 310, 128, 312, 138, 320)
        ..cubicTo(124, 324, 110, 326, 96, 318)
        ..close(),
      const Color(0xFFFF4D79),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(140, 162)
        ..cubicTo(150, 156, 162, 166, 162, 178)
        ..cubicTo(152, 176, 144, 170, 140, 162)
        ..close(),
      const Color(0xFFC084FC),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(340, 152)
        ..cubicTo(348, 148, 354, 162, 350, 176)
        ..cubicTo(342, 170, 340, 160, 340, 152)
        ..close(),
      const Color(0xFFE6246E),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(378, 184)
        ..cubicTo(388, 182, 396, 196, 386, 212)
        ..cubicTo(380, 202, 376, 194, 378, 184)
        ..close(),
      const Color(0xFFF43F8E),
    );
    _drawRibbonPetal(
      canvas,
      Path()
        ..moveTo(338, 202)
        ..cubicTo(348, 196, 356, 204, 352, 214)
        ..cubicTo(344, 212, 340, 208, 338, 202)
        ..close(),
      const Color(0xFFEC4899),
    );
    for (final dot in const [
      (152.0, 210.0, Color(0xFFFFAA00), 3.6),
      (190.0, 134.0, Color(0xFFEC4899), 3.2),
      (374.0, 152.0, Color(0xFFA855F7), 3.4),
      (126.0, 200.0, Color(0xFFFB7185), 3.0),
      (406.0, 202.0, Color(0xFFFACC15), 3.2),
      (322.0, 168.0, Color(0xFFFF8C1A), 2.8),
    ]) {
      canvas.drawCircle(Offset(dot.$1, dot.$2), dot.$4, Paint()..color = dot.$3);
    }

    // 3. Open 3D purple gift box base
    canvas.save();
    canvas.translate(274, 326);
    canvas.rotate(-3 * math.pi / 180);

    final cavity = Path()
      ..moveTo(-108, -34)
      ..lineTo(106, -34)
      ..lineTo(114, -4)
      ..lineTo(-116, -4)
      ..close();
    canvas.drawPath(
      cavity,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3C057A), Color(0xFF6D14B8), Color(0xFFFFB814)],
        ).createShader(const Rect.fromLTRB(-116, -34, 114, -4)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -18), width: 188, height: 40),
      Paint()
        ..color = const Color(0xFFFFD926).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Overflowing embossed golden star coins
    drawSpinStarCoin(canvas, -58, -20, r: 32, flatRatio: 0.94, rotDeg: -14);
    drawSpinStarCoin(canvas, 56, -18, r: 31, flatRatio: 0.92, rotDeg: 16);
    drawSpinStarCoin(canvas, 0, -34, r: 41, flatRatio: 0.96, rotDeg: 4);
    drawSpinStarCoin(canvas, -34, -4, r: 24, flatRatio: 0.56, rotDeg: -4);
    drawSpinStarCoin(canvas, 36, -3, r: 24, flatRatio: 0.56, rotDeg: 5);
    drawSpinStarCoin(canvas, 2, 2, r: 22, flatRatio: 0.46, rotDeg: 0);

    // Front wall shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-112, -2, 224, 84),
        const Radius.circular(14),
      ),
      Paint()
        ..color = const Color(0xFF310D66).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    final boxWall = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-112, -10, 224, 84),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      boxWall,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB44CFF), Color(0xFF7C1CF0), Color(0xFF4E08AB)],
        ).createShader(const Rect.fromLTWH(-112, -10, 224, 84)),
    );
    canvas.drawRRect(
      boxWall,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFDFADFF)
        ..strokeWidth = 2.0,
    );
    // Vertical gold ribbon
    canvas.drawRect(
      const Rect.fromLTWH(-20, -10, 40, 84),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFF9B2),
            Color(0xFFFFE028),
            Color(0xFFF5A200),
            Color(0xFFC45C00),
          ],
        ).createShader(const Rect.fromLTWH(-20, -10, 40, 84)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-16, -10, 10, 84),
      Paint()..color = const Color(0xFFFFFBD1).withValues(alpha: 0.42),
    );
    canvas.restore();

    // 4. Hinged open purple lid + plush golden satin bow
    canvas.save();
    canvas.translate(236, 200);
    canvas.rotate(-22 * math.pi / 180);

    final underside = Path()
      ..moveTo(-108, 18)
      ..lineTo(108, 18)
      ..cubicTo(102, 44, 92, 50, 72, 52)
      ..lineTo(-74, 52)
      ..cubicTo(-94, 50, -104, 44, -108, 18)
      ..close();
    canvas.drawPath(
      underside,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C0366), Color(0xFF580EA8), Color(0xFF8B2CF5)],
        ).createShader(const Rect.fromLTRB(-108, 18, 108, 52)),
    );

    final lidTop = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-112, -26, 224, 52),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      lidTop,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDF99FF),
            Color(0xFFA238FF),
            Color(0xFF6E14D6),
            Color(0xFF4E08AB),
          ],
        ).createShader(const Rect.fromLTWH(-112, -26, 224, 52)),
    );
    canvas.drawRRect(
      lidTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF0D2FF)
        ..strokeWidth = 2.2,
    );
    canvas.drawLine(
      const Offset(-96, -21),
      const Offset(96, -21),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.58)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-20, -26, 40, 52),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFF9B2),
            Color(0xFFFFE028),
            Color(0xFFF5A200),
            Color(0xFFC45C00),
          ],
        ).createShader(const Rect.fromLTWH(-20, -26, 40, 52)),
    );

    // Lush satin bow
    canvas.save();
    canvas.translate(0, -24);
    final bowOuter = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF69C),
          Color(0xFFFFD218),
          Color(0xFFF59800),
          Color(0xFFC45C00),
        ],
      ).createShader(const Rect.fromLTRB(-92, -54, 92, 18));
    final bowInner = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB85C00), Color(0xFFDF7C00), Color(0xFFFFBE1A)],
      ).createShader(const Rect.fromLTRB(-92, -42, 92, 18));

    // Left loop
    canvas.drawPath(
      Path()
        ..moveTo(-8, 6)
        ..cubicTo(-26, -42, -92, -42, -80, -4)
        ..cubicTo(-74, 12, -46, 18, -8, 6)
        ..close(),
      bowInner,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-6, 2)
        ..cubicTo(-26, -54, -92, -48, -74, -12)
        ..cubicTo(-66, 2, -40, 12, -6, 2)
        ..close(),
      bowOuter,
    );
    // Right loop
    canvas.drawPath(
      Path()
        ..moveTo(8, 6)
        ..cubicTo(26, -42, 92, -42, 80, -4)
        ..cubicTo(74, 12, 46, 18, 8, 6)
        ..close(),
      bowInner,
    );
    canvas.drawPath(
      Path()
        ..moveTo(6, 2)
        ..cubicTo(26, -54, 92, -48, 74, -12)
        ..cubicTo(66, 2, 40, 12, 6, 2)
        ..close(),
      bowOuter,
    );
    // Bow knot
    final knot = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-17, -14, 34, 28),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      knot,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF9B2), Color(0xFFFFCF12), Color(0xFFD47200)],
        ).createShader(const Rect.fromLTWH(-17, -14, 34, 28)),
    );
    canvas.drawRRect(
      knot,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFA85200)
        ..strokeWidth = 1.3,
    );
    canvas.restore();
    canvas.restore();

    // 5. Floating popping 3D star coin on right of box
    drawSpinPoppingCoin3D(canvas, 418, 258, r: 36, rotDeg: 18);

    // Crisp 4-point white sparkles around coins & gift lid
    void drawSparkle(Offset c, double r) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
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

    drawSparkle(const Offset(442, 214), 11);
    drawSparkle(const Offset(248, 228), 10);
    drawSparkle(const Offset(164, 248), 8);

    // 6. Thick 3D rolled purple-to-magenta "Spin & Win" ribbon
    canvas.save();
    canvas.translate(268, 388);
    canvas.rotate(-5.5 * math.pi / 180);

    // Left swallowtail wing
    final tailL = Path()
      ..moveTo(-226, 4)
      ..lineTo(-162, -16)
      ..lineTo(-160, 56)
      ..lineTo(-226, 78)
      ..lineTo(-194, 38)
      ..close();
    canvas.drawPath(
      tailL,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF229B0), Color(0xFF9E048C)],
        ).createShader(const Rect.fromLTRB(-226, -16, -160, 78)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-186, 44)
        ..lineTo(-160, 34)
        ..lineTo(-160, 56)
        ..close(),
      Paint()..color = const Color(0xFF480270),
    );

    // Right symmetrical swallowtail wing (matching tailL cleanly)
    final tailR = Path()
      ..moveTo(226, 4)
      ..lineTo(162, -16)
      ..lineTo(160, 56)
      ..lineTo(226, 78)
      ..lineTo(194, 38)
      ..close();
    canvas.drawPath(
      tailR,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9E048C), Color(0xFFF229B0)],
        ).createShader(const Rect.fromLTRB(160, -16, 226, 78)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(186, 44)
        ..lineTo(160, 34)
        ..lineTo(160, 56)
        ..close(),
      Paint()..color = const Color(0xFF480270),
    );

    // Rolled underside lip
    final rollLip = Path()
      ..moveTo(-190, 36)
      ..quadraticBezierTo(0, 18, 190, 38)
      ..cubicTo(194, 46, 190, 56, 180, 60)
      ..quadraticBezierTo(0, 40, -180, 58)
      ..cubicTo(-192, 54, -196, 46, -190, 36)
      ..close();
    canvas.drawPath(
      rollLip,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF480694), Color(0xFF6908B3), Color(0xFFB50474)],
        ).createShader(const Rect.fromLTRB(-196, 18, 196, 62)),
    );

    // Main arched front plate
    final frontD = Path()
      ..moveTo(-192, -42)
      ..quadraticBezierTo(0, -62, 192, -38)
      ..cubicTo(202, -8, 200, 24, 190, 48)
      ..quadraticBezierTo(0, 28, -190, 48)
      ..cubicTo(-202, 24, -202, -12, -192, -42)
      ..close();
    canvas.drawPath(
      frontD,
      Paint()
        ..color = const Color(0xFF4C099E).withValues(alpha: 0.34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawPath(
      frontD,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.0, -0.3),
          end: Alignment(1.0, 0.3),
          colors: [
            Color(0xFF7614ED),
            Color(0xFF9E1CF2),
            Color(0xFFCE12C4),
            Color(0xFFED148E),
          ],
          stops: [0.0, 0.34, 0.68, 1.0],
        ).createShader(const Rect.fromLTRB(-202, -62, 202, 48)),
    );
    canvas.drawPath(
      frontD,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF5C2FF)
        ..strokeWidth = 2.4,
    );

    // Top sheen inside ribbon
    canvas.save();
    canvas.clipPath(frontD);
    canvas.drawPath(
      Path()
        ..moveTo(-204, -56)
        ..lineTo(204, -56)
        ..lineTo(204, 2)
        ..quadraticBezierTo(0, -20, -204, 2)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );
    canvas.restore();

    // Satin top highlight rim
    canvas.drawPath(
      Path()
        ..moveTo(-178, -36)
        ..quadraticBezierTo(0, -54, 178, -32),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    // "Spin & Win" bold italic headline
    final shadowTp = TextPainter(
      text: const TextSpan(
        text: 'Spin & Win',
        style: TextStyle(
          fontSize: 58,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -1.4,
          color: Color(0xB83E0470),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    shadowTp.paint(
      canvas,
      Offset(-shadowTp.width / 2 + 2.5, -shadowTp.height / 2 + 4.5),
    );

    final mainTp = TextPainter(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 58,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -1.4,
        ),
        children: [
          const TextSpan(text: 'Spin & ', style: TextStyle(color: Colors.white)),
          TextSpan(
            text: 'Win',
            style: TextStyle(
              foreground: Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF985),
                    Color(0xFFFFE226),
                    Color(0xFFFFAA00),
                  ],
                ).createShader(const Rect.fromLTRB(0, 0, 120, 62)),
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    mainTp.paint(canvas, Offset(-mainTp.width / 2, -mainTp.height / 2));
    canvas.restore();

    // 7. Subtitle + golden swoosh + framing golden laurels
    canvas.save();
    canvas.translate(268, 492);
    canvas.rotate(-5 * math.pi / 180);

    final sub1 = TextPainter(
      text: const TextSpan(
        text: 'Spin the Wheel &',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: Color(0xFF180D48),
          letterSpacing: -0.35,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    sub1.paint(canvas, Offset(-sub1.width / 2, -34));

    final sub2 = TextPainter(
      text: const TextSpan(
        text: 'Win Exciting Rewards!',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: Color(0xFF180D48),
          letterSpacing: -0.35,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    sub2.paint(canvas, Offset(-sub2.width / 2, -1));

    canvas.drawPath(
      Path()
        ..moveTo(-154, 44)
        ..quadraticBezierTo(-6, 29, 156, 39)
        ..quadraticBezierTo(-6, 41, -154, 44)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x59FFAA00),
            Color(0xFFFFC812),
            Color(0xFFFFE642),
            Color(0xFFFFAE00),
            Color(0x40F59E0B),
          ],
        ).createShader(const Rect.fromLTRB(-154, 29, 156, 44)),
    );

    drawSpinLaurel(canvas, -192, 22, mirror: false);
    drawSpinLaurel(canvas, 192, 22, mirror: true);
    canvas.restore();

    canvas.restore();
  }

  void _drawRibbonPetal(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.96));
  }

  @override
  bool shouldRepaint(covariant _SpinLeftPromoPainter oldDelegate) => false;
}

// =============================================================================
// 3. INTERACTIVE PURPLE & GOLD PEDESTAL WHEEL PAINTERS
// =============================================================================

/// Geometry constants matching the 1600×700 wheel stage (`cx=800, cy=376, r=204`)
class SpinPurpleWheelGeometry {
  static const double boxW = 460;
  static const double boxH = 490;
  static const double centerX = 230;
  static const double centerY = 222;
  static const double aspectRatio = boxH / boxW;

  static const double rBezel = 192;
  static const double rInnerDrum = 175;
  static const double rDisc = 166;
  static const double rStuds = 183;
  static const double rHub = 54;

  static double scaleFor(Size size) => size.width / boxW;
  static Offset center(double s) => Offset(centerX * s, centerY * s);
}

class SpinPurplePedestalPainter extends CustomPainter {
  const SpinPurplePedestalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = SpinPurpleWheelGeometry.scaleFor(size);
    canvas.save();
    canvas.scale(s);

    // Ground blur shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(230, 446), width: 416, height: 36),
      Paint()
        ..color = const Color(0xFF4F12A8).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Cylindrical pedestal body
    final wall = Path()
      ..moveTo(52, 382)
      ..lineTo(52, 426)
      ..cubicTo(52, 452, 408, 452, 408, 426)
      ..lineTo(408, 382)
      ..close();
    canvas.drawPath(
      wall,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF5D11BD),
            Color(0xFFA855F7),
            Color(0xFF7C1CF0),
            Color(0xFF590EB8),
            Color(0xFF3F068A),
          ],
          stops: [0.0, 0.28, 0.54, 0.82, 1.0],
        ).createShader(const Rect.fromLTRB(52, 382, 408, 452)),
    );

    // Top ellipse plate
    final topRect = Rect.fromCenter(
      center: const Offset(230, 382),
      width: 356,
      height: 54,
    );
    canvas.drawOval(
      topRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFA24CFF),
            Color(0xFFD9B3FF),
            Color(0xFFB46BFF),
            Color(0xFF7D22E8),
            Color(0xFF6212C9),
          ],
        ).createShader(topRect),
    );
    canvas.drawOval(
      topRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFE9D5FF)
        ..strokeWidth = 1.8,
    );

    // Soft cast shadow on pedestal top
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(230, 384), width: 294, height: 32),
      Paint()
        ..color = const Color(0xFF4C09A8).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Two curved purple cradle struts
    final strutPaint = Paint()..color = const Color(0xFF4F0CA8);
    final strutStroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFC084FC)
      ..strokeWidth = 1.1;
    final leftStrut = Path()
      ..moveTo(104, 384)
      ..lineTo(128, 326)
      ..lineTo(158, 336)
      ..lineTo(136, 390)
      ..quadraticBezierTo(118, 396, 104, 384)
      ..close();
    final rightStrut = Path()
      ..moveTo(356, 384)
      ..lineTo(332, 326)
      ..lineTo(302, 336)
      ..lineTo(324, 390)
      ..quadraticBezierTo(342, 396, 356, 384)
      ..close();
    canvas.drawPath(leftStrut, strutPaint);
    canvas.drawPath(leftStrut, strutStroke);
    canvas.drawPath(rightStrut, strutPaint);
    canvas.drawPath(rightStrut, strutStroke);

    // Top-left 3 golden motion burst dashes
    canvas.save();
    canvas.translate(36, 78);
    canvas.rotate(-26 * math.pi / 180);
    for (final d in const [
      (-24.0, -8.0, 36.0, -12.0, Color(0xFFFFBE00)),
      (-20.0, -28.0, 32.0, 14.0, Color(0xFFFFD014)),
      (-14.0, 14.0, 30.0, -38.0, Color(0xFFFFAA00)),
    ]) {
      canvas.save();
      canvas.translate(d.$1, d.$2);
      canvas.rotate(d.$4 * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-d.$3 / 2, -4.5, d.$3, 9),
          const Radius.circular(4.5),
        ),
        Paint()..color = d.$5,
      );
      canvas.restore();
    }
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinPurplePedestalPainter oldDelegate) => false;
}

class SpinPurpleWheelSlicesPainter extends CustomPainter {
  final List<SpinRewardItem> rewards;

  const SpinPurpleWheelSlicesPainter({required this.rewards});

  static const List<List<Color>> _slicePalettes = [
    [Color(0xFFF72F66), Color(0xFFC91048)], // 0: Hot Crimson Pink
    [Color(0xFFFFC514), Color(0xFFF07200)], // 1: Amber Orange
    [Color(0xFF4BE322), Color(0xFF189C14)], // 2: Bright Emerald
    [Color(0xFF1EB4FF), Color(0xFF0466CF)], // 3: Electric Sky Blue
    [Color(0xFFE01DF5), Color(0xFF960CC9)], // 4: Vivid Magenta
    [Color(0xFFFFC414), Color(0xFFF26B00)], // 5: Warm Orange-Gold
    [Color(0xFFFFFFFF), Color(0xFFEBF0FB)], // 6: Crisp Pearl White
    [Color(0xFF3CD134), Color(0xFF117C1A)], // 7: Deep Lush Green
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = SpinPurpleWheelGeometry.scaleFor(size);
    final count = rewards.isNotEmpty ? rewards.length : 8;
    final stepRad = (2 * math.pi) / count;
    const r = SpinPurpleWheelGeometry.rDisc;

    canvas.save();
    canvas.scale(s);
    canvas.translate(
      SpinPurpleWheelGeometry.centerX,
      SpinPurpleWheelGeometry.centerY,
    );

    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    for (int i = 0; i < count; i++) {
      final startRad = -math.pi / 2 - stepRad / 2 + i * stepRad;
      final midRad = startRad + stepRad / 2;
      final item = rewards.isNotEmpty ? rewards[i] : null;
      final palette = _slicePalettes[i % _slicePalettes.length];
      final isLightSlice = (i % _slicePalettes.length) == 6;

      final wedge = Path()
        ..moveTo(0, 0)
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: r + 2),
          startRad,
          stepRad,
          false,
        )
        ..close();

      canvas.drawPath(
        wedge,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment(
              math.cos(midRad) * 0.25,
              math.sin(midRad) * 0.25,
            ),
            end: Alignment(math.cos(midRad), math.sin(midRad)),
            colors: palette,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      );
      canvas.drawPath(
        wedge,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFFFFD57A)
          ..strokeWidth = 2.4,
      );

      if (item == null) continue;

      final textColor = isLightSlice ? const Color(0xFF140B42) : Colors.white;
      final dist = r * 0.68;
      canvas.save();
      canvas.translate(math.cos(midRad) * dist, math.sin(midRad) * dist);
      canvas.rotate(midRad + math.pi / 2);

      final isGift = item.type == SpinRewardType.surpriseGift;
      final isCrown = item.type == SpinRewardType.rankBooster;

      if (isGift) {
        drawSpinMiniGiftBox(
          canvas,
          0,
          -20,
          scale: 0.72,
          boxColor: const Color(0xFFB52BFF),
          lidColor: const Color(0xFFE599F7),
          ribColor: const Color(0xFFFFD826),
        );
      } else if (isCrown) {
        drawSpinCrownIcon(canvas, 0, -22, scale: 0.56);
      }

      final hasIcon = isGift || isCrown;
      final titleSize = hasIcon
          ? 16.5
          : (item.title.length >= 5 ? 20.0 : 27.0);
      final titleTp = TextPainter(
        text: TextSpan(
          text: item.title,
          style: TextStyle(
            color: textColor,
            fontSize: titleSize,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            height: 1.0,
            shadows: isLightSlice
                ? null
                : const [
                    Shadow(
                      color: Color(0x402C0566),
                      offset: Offset(0, 1.5),
                      blurRadius: 2,
                    ),
                  ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final subTp = TextPainter(
        text: TextSpan(
          text: item.subtitle,
          style: TextStyle(
            color: textColor,
            fontSize: hasIcon ? 14.0 : 15.5,
            fontWeight: FontWeight.w700,
            height: 1.05,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      final topY = hasIcon ? 2.0 : -titleTp.height * 0.72;
      titleTp.paint(canvas, Offset(-titleTp.width / 2, topY));
      subTp.paint(canvas, Offset(-subTp.width / 2, topY + titleTp.height + 1));

      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinPurpleWheelSlicesPainter oldDelegate) =>
      oldDelegate.rewards != rewards;
}

class SpinPurpleWheelBezelPainter extends CustomPainter {
  final int sectorCount;

  const SpinPurpleWheelBezelPainter({required this.sectorCount});

  @override
  void paint(Canvas canvas, Size size) {
    final s = SpinPurpleWheelGeometry.scaleFor(size);
    final cx = SpinPurpleWheelGeometry.centerX;
    final cy = SpinPurpleWheelGeometry.centerY;
    final center = Offset(cx, cy);

    canvas.save();
    canvas.scale(s);

    // Outer drop shadow behind purple bezel
    canvas.drawCircle(
      Offset(cx, cy + 8),
      SpinPurpleWheelGeometry.rBezel,
      Paint()
        ..color = const Color(0xFF4A119C).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Outer glossy purple bezel ring (hollow ring via evenOdd)
    final outerBezel = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCircle(center: center, radius: SpinPurpleWheelGeometry.rBezel),
      )
      ..addOval(
        Rect.fromCircle(
          center: center,
          radius: SpinPurpleWheelGeometry.rInnerDrum,
        ),
      );
    canvas.drawPath(
      outerBezel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.7, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [
            Color(0xFFD87AFF),
            Color(0xFF9B2AF5),
            Color(0xFF6D12D6),
            Color(0xFF43059C),
          ],
          stops: [0.0, 0.28, 0.68, 1.0],
        ).createShader(
          Rect.fromCircle(center: center, radius: SpinPurpleWheelGeometry.rBezel),
        ),
    );
    canvas.drawCircle(
      center,
      SpinPurpleWheelGeometry.rBezel,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF5D0FE)
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      center,
      SpinPurpleWheelGeometry.rBezel - 7,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.34)
        ..strokeWidth = 1.8,
    );

    // Inner purple ring lining the disc
    final innerDrum = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCircle(
          center: center,
          radius: SpinPurpleWheelGeometry.rInnerDrum,
        ),
      )
      ..addOval(
        Rect.fromCircle(center: center, radius: SpinPurpleWheelGeometry.rDisc),
      );
    canvas.drawPath(
      innerDrum,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A079E), Color(0xFF7C1CF0), Color(0xFF2E0470)],
        ).createShader(
          Rect.fromCircle(
            center: center,
            radius: SpinPurpleWheelGeometry.rInnerDrum,
          ),
        ),
    );

    // Stationary concave inner shadow over the spinning disc
    final discRect = Rect.fromCircle(
      center: center,
      radius: SpinPurpleWheelGeometry.rDisc,
    );
    canvas.drawCircle(
      center,
      SpinPurpleWheelGeometry.rDisc,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x00000000),
            Color(0x00000000),
            Color(0x332B0466),
            Color(0x7A22024F),
          ],
          stops: [0.0, 0.80, 0.93, 1.0],
        ).createShader(discRect),
    );

    // Soft glass highlight near top of wheel
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy - 90), width: 264, height: 112),
      Paint()..color = Colors.white.withValues(alpha: 0.09),
    );

    // Inner crisp gold rim ring
    canvas.drawCircle(
      center,
      SpinPurpleWheelGeometry.rDisc + 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFCB1A),
            Color(0xFFFFFCD4),
            Color(0xFFFFE45C),
            Color(0xFFE08800),
            Color(0xFFB85800),
          ],
        ).createShader(discRect)
        ..strokeWidth = 5.0,
    );

    // Metallic 3D spherical gold studs around bezel
    final studCount = sectorCount > 0 ? sectorCount : 8;
    for (int i = 0; i < studCount; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / studCount);
      final pt = Offset(
        cx + math.cos(a) * SpinPurpleWheelGeometry.rStuds,
        cy + math.sin(a) * SpinPurpleWheelGeometry.rStuds,
      );
      canvas.drawCircle(
        pt + const Offset(0, 1.2),
        7.2,
        Paint()..color = const Color(0xFF43059C).withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        pt,
        6.0,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.4),
            radius: 0.8,
            colors: [
              Color(0xFFFFFCD6),
              Color(0xFFFFDA33),
              Color(0xFFD98200),
              Color(0xFF7C3E00),
            ],
          ).createShader(Rect.fromCircle(center: pt, radius: 6.0)),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinPurpleWheelBezelPainter oldDelegate) =>
      oldDelegate.sectorCount != sectorCount;
}

class SpinPurplePointerPainter extends CustomPainter {
  const SpinPurplePointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = SpinPurpleWheelGeometry.scaleFor(size);
    final cx = SpinPurpleWheelGeometry.centerX;

    canvas.save();
    canvas.scale(s);

    final ptr = Path()
      ..moveTo(cx - 26, 20)
      ..quadraticBezierTo(cx, 14, cx + 26, 20)
      ..quadraticBezierTo(cx + 31, 22, cx + 28, 29)
      ..lineTo(cx + 5, 72)
      ..quadraticBezierTo(cx, 80, cx - 5, 72)
      ..lineTo(cx - 28, 29)
      ..quadraticBezierTo(cx - 31, 22, cx - 26, 20)
      ..close();

    canvas.drawPath(
      ptr.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0xFF310D66).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      ptr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.6, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [
            Color(0xFFFFF9B2),
            Color(0xFFFFE028),
            Color(0xFFF5A200),
            Color(0xFFC45C00),
          ],
        ).createShader(Rect.fromLTRB(cx - 30, 14, cx + 30, 80)),
    );
    canvas.drawPath(
      ptr,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFB85800)
        ..strokeWidth = 2.1
        ..strokeJoin = StrokeJoin.round,
    );

    // Specular left facet
    final facet = Path()
      ..moveTo(cx - 22, 24)
      ..quadraticBezierTo(cx - 10, 21, cx, 21)
      ..lineTo(cx, 69)
      ..lineTo(cx - 24, 28)
      ..close();
    canvas.drawPath(
      facet,
      Paint()..color = const Color(0xFFFFF9B2).withValues(alpha: 0.45),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinPurplePointerPainter oldDelegate) => false;
}

class SpinGoldHubPainter extends CustomPainter {
  const SpinGoldHubPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = SpinPurpleWheelGeometry.scaleFor(size);
    final center = Offset(
      SpinPurpleWheelGeometry.centerX,
      SpinPurpleWheelGeometry.centerY,
    );
    const r = SpinPurpleWheelGeometry.rHub;

    canvas.save();
    canvas.scale(s);

    // Contact shadow
    canvas.drawCircle(
      center + const Offset(0, 4),
      r + 2,
      Paint()
        ..color = const Color(0xFF4F0A9C).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    // Dark bronze base thickness
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFA85200));

    // Gold outer rim ring
    final rimCenter = center + const Offset(0, -2.5);
    canvas.drawCircle(
      rimCenter,
      r - 1.5,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFCB1A),
            Color(0xFFFFFCD4),
            Color(0xFFFFE45C),
            Color(0xFFE08800),
            Color(0xFFB85800),
          ],
        ).createShader(Rect.fromCircle(center: rimCenter, radius: r)),
    );
    canvas.drawCircle(
      rimCenter,
      r - 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFFFF7B8)
        ..strokeWidth = 1.6,
    );

    // Brushed gold radial face
    canvas.drawCircle(
      rimCenter,
      r - 10.5,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.85,
          colors: [
            Color(0xFFFFF9AE),
            Color(0xFFFFD51A),
            Color(0xFFF59E00),
            Color(0xFFC46200),
          ],
          stops: [0.0, 0.46, 0.84, 1.0],
        ).createShader(Rect.fromCircle(center: rimCenter, radius: r - 10)),
    );
    canvas.drawCircle(
      rimCenter,
      r - 10.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFCC6C00)
        ..strokeWidth = 2.0,
    );

    // Top curved white specular sheen
    final sheen = Path()
      ..moveTo(rimCenter.dx - 32, rimCenter.dy - 17)
      ..arcTo(
        Rect.fromCircle(center: rimCenter, radius: 37),
        -2.64,
        2.14,
        false,
      )
      ..quadraticBezierTo(
        rimCenter.dx,
        rimCenter.dy - 29,
        rimCenter.dx - 32,
        rimCenter.dy - 17,
      )
      ..close();
    canvas.drawPath(
      sheen,
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinGoldHubPainter oldDelegate) => false;
}

// =============================================================================
// 4. STANDALONE MINI WIDGETS (Header, Pills, Cards)
// =============================================================================

class SpinMiniGiftWidget extends StatelessWidget {
  final double size;
  final Color boxColor;
  final Color lidColor;
  final Color ribColor;

  const SpinMiniGiftWidget({
    super.key,
    this.size = 34,
    this.boxColor = const Color(0xFFFF7A00),
    this.lidColor = const Color(0xFFFFAE1A),
    this.ribColor = const Color(0xFFFF2A85),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InlinePainter(
          (canvas, sz) => drawSpinMiniGiftBox(
            canvas,
            sz.width / 2,
            sz.height * 0.56,
            scale: sz.width / 52,
            boxColor: boxColor,
            lidColor: lidColor,
            ribColor: ribColor,
          ),
        ),
      ),
    );
  }
}

class SpinStarCoinWidget extends StatelessWidget {
  final double size;

  const SpinStarCoinWidget({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InlinePainter(
          (canvas, sz) => drawSpinStarCoin(
            canvas,
            sz.width / 2,
            sz.height / 2,
            r: sz.width * 0.45,
          ),
        ),
      ),
    );
  }
}

class SpinCrownWidget extends StatelessWidget {
  final double size;

  const SpinCrownWidget({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InlinePainter(
          (canvas, sz) => drawSpinCrownIcon(
            canvas,
            sz.width / 2,
            sz.height * 0.52,
            scale: sz.width / 72,
          ),
        ),
      ),
    );
  }
}

class SpinLightningBoltWidget extends StatelessWidget {
  final double size;

  const SpinLightningBoltWidget({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InlinePainter(
          (canvas, sz) => drawSpinLightningBolt(
            canvas,
            sz.width / 2,
            sz.height / 2,
            scale: sz.width / 46,
          ),
        ),
      ),
    );
  }
}

class SpinCoinStackWidget extends StatelessWidget {
  final double width;
  final double height;

  const SpinCoinStackWidget({super.key, this.width = 48, this.height = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _InlinePainter((canvas, sz) {
          final sx = sz.width / 56;
          drawSpinStarCoin(
            canvas,
            sz.width * 0.66,
            sz.height * 0.68,
            r: 15 * sx,
            flatRatio: 0.48,
          );
          drawSpinStarCoin(
            canvas,
            sz.width * 0.66,
            sz.height * 0.50,
            r: 15 * sx,
            flatRatio: 0.48,
          );
          drawSpinStarCoin(
            canvas,
            sz.width * 0.66,
            sz.height * 0.32,
            r: 15 * sx,
            flatRatio: 0.48,
          );
          drawSpinStarCoin(
            canvas,
            sz.width * 0.28,
            sz.height * 0.54,
            r: 14 * sx,
            flatRatio: 0.92,
            rotDeg: -14,
          );
        }),
      ),
    );
  }
}

class SpinTrophyWidget extends StatelessWidget {
  final double width;
  final double height;

  const SpinTrophyWidget({super.key, this.width = 148, this.height = 104});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _InlinePainter((canvas, sz) {
          final s = sz.height / 104;
          drawSpinGoldenTrophy(
            canvas,
            sz.width * 0.44,
            sz.height * 0.50,
            scale: 0.76 * s,
          );
          // 3 golden motion burst dashes on top-right
          canvas.save();
          canvas.translate(sz.width * 0.76, sz.height * 0.44);
          canvas.rotate(12 * math.pi / 180);
          for (final b in const [
            (0.0, -14.0, -10.0, Color(0xFFFFBE00)),
            (18.0, -2.0, 26.0, Color(0xFFFFD014)),
            (28.0, 18.0, 60.0, Color(0xFFFFAA00)),
          ]) {
            canvas.save();
            canvas.translate(b.$1 * s, b.$2 * s);
            canvas.rotate(b.$3 * math.pi / 180);
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: 6.5 * s,
                  height: 22 * s,
                ),
                Radius.circular(3.2 * s),
              ),
              Paint()..color = b.$4,
            );
            canvas.restore();
          }
          canvas.restore();
        }),
      ),
    );
  }
}

class SpinRankearnLogoMark extends StatelessWidget {
  final double size;

  const SpinRankearnLogoMark({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InlinePainter((canvas, sz) {
          final s = sz.width / 120;
          canvas.save();
          canvas.scale(s);

          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(10, 40, 28, 80),
              const Radius.circular(6),
            ),
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF9333EA),
                  Color(0xFF5B10C9),
                  Color(0xFF2E057A),
                ],
              ).createShader(const Rect.fromLTWH(10, 40, 28, 80)),
          );

          final loop = Path()
            ..moveTo(36, 42)
            ..lineTo(68, 42)
            ..cubicTo(98, 42, 108, 60, 102, 80)
            ..cubicTo(97, 96, 82, 103, 66, 104)
            ..lineTo(106, 126)
            ..lineTo(96, 130)
            ..cubicTo(74, 128, 56, 118, 42, 104)
            ..lineTo(36, 104)
            ..lineTo(36, 80)
            ..lineTo(58, 80)
            ..cubicTo(72, 80, 76, 74, 76, 68)
            ..cubicTo(76, 61, 70, 57, 58, 57)
            ..lineTo(36, 57)
            ..close();
          canvas.drawPath(
            loop,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFF04D),
                  Color(0xFFFFC208),
                  Color(0xFFFF8C1A),
                  Color(0xFFE81492),
                  Color(0xFF9A0EA8),
                ],
              ).createShader(const Rect.fromLTRB(36, 42, 108, 130)),
          );

          canvas.save();
          canvas.translate(46, 26);
          canvas.rotate(-14 * math.pi / 180);
          canvas.drawPath(
            Path()
              ..moveTo(-24, 6)
              ..lineTo(-24, 22)
              ..quadraticBezierTo(0, 32, 24, 22)
              ..lineTo(24, 6)
              ..close(),
            Paint()..color = const Color(0xFF4C0FA8),
          );
          final capTop = Path()
            ..moveTo(0, -16)
            ..lineTo(46, 4)
            ..lineTo(0, 20)
            ..lineTo(-46, 4)
            ..close();
          canvas.drawPath(
            capTop,
            Paint()
              ..shader = const LinearGradient(
                colors: [
                  Color(0xFFC084FC),
                  Color(0xFF7E22CE),
                  Color(0xFF4C0FA8),
                ],
              ).createShader(const Rect.fromLTRB(-46, -16, 46, 20)),
          );
          canvas.drawLine(
            const Offset(-36, 8),
            const Offset(-39, 36),
            Paint()
              ..color = const Color(0xFF6D28D9)
              ..strokeWidth = 3.4
              ..strokeCap = StrokeCap.round,
          );
          canvas.restore();
          canvas.restore();
        }),
      ),
    );
  }
}

class _InlinePainter extends CustomPainter {
  final void Function(Canvas canvas, Size size) onPaint;

  const _InlinePainter(this.onPaint);

  @override
  void paint(Canvas canvas, Size size) => onPaint(canvas, size);

  @override
  bool shouldRepaint(covariant _InlinePainter oldDelegate) => false;
}
