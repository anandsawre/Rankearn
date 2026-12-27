import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/spin_reward_model.dart';

/// Shared geometry constants mirroring the 800 x 880 SVG coordinate system
/// (`viewBox="100 40 800 880"`, wheel center at SVG `(500, 400)`).
class LuckyWheelGeometry {
  LuckyWheelGeometry._();

  static const double viewWidth = 800.0;
  static const double viewHeight = 880.0;
  static const double aspectRatio = viewHeight / viewWidth; // 1.1

  static const double viewOffsetX = 100.0;
  static const double viewOffsetY = 40.0;

  static const double svgCenterX = 500.0;
  static const double svgCenterY = 400.0;

  static const double rDisc = 285.5;
  static const double rSilverIn = 284.0;
  static const double rSilverOut = 297.5;
  static const double rNotchTip = 324.5;
  static const double rStud = 316.0;
  static const double rAccentRing = 113.5;

  static const double rRedRimOut = 336.0;
  static const double rRedRimIn = 296.0;

  static const double rHubOuter = 69.0;
  static const double rHubCrest = 61.5;
  static const double rHubGroove = 55.5;
  static const double rHubKnob = 54.2;

  static double scaleFor(Size size) => size.width / viewWidth;

  static Offset pt(double svgX, double svgY, double s) =>
      Offset((svgX - viewOffsetX) * s, (svgY - viewOffsetY) * s);

  static Offset center(double s) => pt(svgCenterX, svgCenterY, s);

  static Offset polar(Offset c, double r, double rad) =>
      Offset(c.dx + r * math.cos(rad), c.dy + r * math.sin(rad));
}

class _SliceTheme {
  final Color fill;
  final Color textColor;
  final Color ringColor;

  const _SliceTheme(this.fill, this.textColor, this.ringColor);
}

/// Vibrant candy-glossy 8-slice palette keeping the classic red wheel intact.
const List<_SliceTheme> _kSliceThemes = [
  _SliceTheme(Color(0xFF1D9BF0), Colors.white, Color(0xFFFFC107)),
  _SliceTheme(Color(0xFFDF2F86), Colors.white, Color(0xFFFFFFFF)),
  _SliceTheme(Color(0xFFFFA01C), Colors.white, Color(0xFF1D9BF0)),
  _SliceTheme(Color(0xFFFDFBFF), Color(0xFF0A1F44), Color(0xFFDF2F86)),
  _SliceTheme(Color(0xFF1EAE5C), Colors.white, Color(0xFFFFC107)),
  _SliceTheme(Color(0xFFEB4A44), Colors.white, Color(0xFFFFFFFF)),
  _SliceTheme(Color(0xFFFFA01C), Colors.white, Color(0xFF1D9BF0)),
  _SliceTheme(Color(0xFF1EAE5C), Colors.white, Color(0xFFFFFFFF)),
];

/// Layer 1: Ambient floor shadows, flared side shadows, red curved pedestal
/// body, overhang cast shadow, and glossy cylindrical plinth base bar.
class WheelStandPainter extends CustomPainter {
  const WheelStandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);

    Offset p(double x, double y) => LuckyWheelGeometry.pt(x, y, s);

    // 1. Wide ambient floor ellipse shadow
    final floorRect = Rect.fromCenter(
      center: p(500, 836),
      width: 720 * s,
      height: 104 * s,
    );
    final floorBlur = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 11 * s)
      ..shader = const RadialGradient(
        colors: [
          Color(0x759CA3AB),
          Color(0x38B5BBC2),
          Color(0x0FD8DCE0),
          Color(0x00FFFFFF),
        ],
        stops: [0.0, 0.52, 0.84, 1.0],
      ).createShader(floorRect);
    canvas.drawOval(floorRect, floorBlur);

    // 2. Angled left / right floor flare shadows next to plinth bar
    final leftFlare = Path()
      ..moveTo(p(256, 844).dx, p(256, 844).dy)
      ..lineTo(p(192, 894).dx, p(192, 894).dy)
      ..lineTo(p(260, 894).dx, p(260, 894).dy)
      ..close();
    canvas.drawPath(
      leftFlare,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Color(0x6B9EA4AB), Color(0x00FFFFFF)],
        ).createShader(Rect.fromPoints(p(192, 844), p(260, 894))),
    );

    final rightFlare = Path()
      ..moveTo(p(744, 844).dx, p(744, 844).dy)
      ..lineTo(p(808, 894).dx, p(808, 894).dy)
      ..lineTo(p(740, 894).dx, p(740, 894).dy)
      ..close();
    canvas.drawPath(
      rightFlare,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0x6B9EA4AB), Color(0x00FFFFFF)],
        ).createShader(Rect.fromPoints(p(740, 844), p(808, 894))),
    );

    // 3. Tight dark contact shadow under plinth bar
    final contactRect = Rect.fromCenter(
      center: p(500, 886),
      width: 520 * s,
      height: 18 * s,
    );
    canvas.drawOval(
      contactRect,
      Paint()
        ..color = const Color(0x475E656D)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * s),
    );

    // 4. Curved flared red pedestal bell body
    final standPath = Path()
      ..moveTo(p(358, 675).dx, p(358, 675).dy)
      ..cubicTo(
        p(325, 718).dx,
        p(325, 718).dy,
        p(294, 776).dx,
        p(294, 776).dy,
        p(276, 844).dx,
        p(276, 844).dy,
      )
      ..lineTo(p(724, 844).dx, p(724, 844).dy)
      ..cubicTo(
        p(706, 776).dx,
        p(706, 776).dy,
        p(675, 718).dx,
        p(675, 718).dy,
        p(642, 675).dx,
        p(642, 675).dy,
      )
      ..close();

    final standBounds = Rect.fromLTRB(
      p(276, 675).dx,
      p(276, 675).dy,
      p(724, 844).dx,
      p(724, 844).dy,
    );

    canvas.drawPath(
      standPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFB51214),
            Color(0xFFD41819),
            Color(0xFFDF1E1F),
            Color(0xFFD41819),
            Color(0xFFB51214),
          ],
          stops: [0.0, 0.18, 0.50, 0.82, 1.0],
        ).createShader(standBounds),
    );

    // Vertical overhang shadow directly under the wheel rim
    canvas.drawPath(
      standPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xB84E0202),
            Color(0x476E0505),
            Color(0x008B0909),
            Color(0x57450101),
          ],
          stops: [0.0, 0.35, 0.70, 1.0],
        ).createShader(standBounds),
    );

    // Clipped curved shadow cast by the red outer wheel rim
    canvas.save();
    canvas.clipPath(standPath);
    canvas.drawCircle(
      c,
      340 * s,
      Paint()
        ..color = const Color(0x574C0202)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 11 * s),
    );
    canvas.restore();

    // 5. Glossy horizontal cylindrical plinth base bar
    final plinthRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        p(252, 841).dx,
        p(252, 841).dy,
        496 * s,
        46 * s,
      ),
      Radius.circular(6.5 * s),
    );
    canvas.drawRRect(
      plinthRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC31516),
            Color(0xFFEE362D),
            Color(0xFFF44234),
            Color(0xFFD51818),
            Color(0xFFAB0D0E),
            Color(0xFF6F0505),
          ],
          stops: [0.0, 0.14, 0.30, 0.56, 0.86, 1.0],
        ).createShader(plinthRect.outerRect),
    );

    // Crisp subtle horizontal specular top sheen line across plinth
    canvas.drawLine(
      p(258, 848.5),
      p(742, 848.5),
      Paint()
        ..color = const Color(0x47FFFFFF)
        ..strokeWidth = 1.8 * s
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Layer 2 (Rotating via GPU Transform): 8 vibrant colored slices, radial
/// condensed reward labels, and thin contrasting concentric accent arcs.
///
/// Slice 0 is centered at 12 o'clock (`-pi / 2`) so `LuckyWheelScreen`'s
/// authoritative landing math (`targetNorm = 2*pi - targetIndex * sectorAngle`)
/// lands the exact winning slice under the 12 o'clock pointer.
class WheelSlicesPainter extends CustomPainter {
  final List<SpinRewardItem> rewards;

  const WheelSlicesPainter({required this.rewards});

  @override
  void paint(Canvas canvas, Size size) {
    final total = rewards.length;
    if (total == 0) return;

    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);
    final rDisc = LuckyWheelGeometry.rDisc * s;
    final rAccent = LuckyWheelGeometry.rAccentRing * s;
    final sectorAngle = (2 * math.pi) / total;

    canvas.save();
    // Clip tightly to the inner disc circle
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: c, radius: rDisc)),
    );

    canvas.translate(c.dx, c.dy);

    final arcRect = Rect.fromCircle(center: Offset.zero, radius: rDisc + s);
    final accentRect = Rect.fromCircle(center: Offset.zero, radius: rAccent);
    const overdraw = 0.0026; // eliminates anti-alias seam cracks

    for (int i = 0; i < total; i++) {
      final reward = rewards[i];
      final theme = _kSliceThemes[i % _kSliceThemes.length];
      final midAngle = (i * sectorAngle) - (math.pi / 2);
      final startAngle = midAngle - (sectorAngle / 2);

      // 1. Vibrant radial candy-gloss wedge fill (brighter center → rich rim)
      final hsl = HSLColor.fromColor(theme.fill);
      final bright = hsl
          .withLightness((hsl.lightness + 0.08).clamp(0.0, 1.0))
          .toColor();
      final deep = hsl
          .withLightness((hsl.lightness - 0.07).clamp(0.0, 1.0))
          .toColor();
      canvas.drawArc(
        arcRect,
        startAngle - overdraw,
        sectorAngle + overdraw * 2,
        true,
        Paint()
          ..shader = RadialGradient(
            colors: [bright, theme.fill, deep],
            stops: const [0.18, 0.62, 1.0],
          ).createShader(arcRect),
      );

      // Subtle glossy white seam line separating slices crisply
      canvas.drawLine(
        Offset.zero,
        Offset(
          math.cos(startAngle) * (rDisc + s),
          math.sin(startAngle) * (rDisc + s),
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..strokeWidth = 1.4 * s,
      );

      // 2. Crisp thin contrasting concentric accent arc around hub
      canvas.drawArc(
        accentRect,
        startAngle + 0.007,
        sectorAngle - 0.014,
        false,
        Paint()
          ..color = theme.ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4 * s
          ..strokeCap = StrokeCap.butt,
      );

      // 3. Bold outward radial prize label (live title + optional subtitle)
      _paintRadialLabel(
        canvas: canvas,
        reward: reward,
        textColor: theme.textColor,
        midAngle: midAngle,
        scale: s,
      );
    }

    canvas.restore();
  }

  void _paintRadialLabel({
    required Canvas canvas,
    required SpinRewardItem reward,
    required Color textColor,
    required double midAngle,
    required double scale,
  }) {
    final title = reward.title.trim();
    final subtitle = reward.subtitle.trim();
    final hasSubtitle = subtitle.isNotEmpty;

    final maxRadialWidth = 132.0 * scale;
    final radialCenter = 194.0 * scale;

    canvas.save();
    canvas.rotate(midAngle);

    // Primary chunky title (auto-scales down smoothly if text is wide)
    double titleFontSize = (hasSubtitle ? 40.0 : 50.0) * scale;
    TextPainter titlePainter = _layoutText(
      title,
      titleFontSize,
      textColor,
      FontWeight.w900,
    );
    if (titlePainter.width > maxRadialWidth) {
      titleFontSize *= maxRadialWidth / titlePainter.width;
      titlePainter = _layoutText(
        title,
        titleFontSize,
        textColor,
        FontWeight.w900,
      );
    }

    if (hasSubtitle) {
      double subFontSize = 20.0 * scale;
      TextPainter subPainter = _layoutText(
        subtitle,
        subFontSize,
        textColor.withValues(alpha: 0.94),
        FontWeight.w800,
      );
      if (subPainter.width > maxRadialWidth) {
        subFontSize *= maxRadialWidth / subPainter.width;
        subPainter = _layoutText(
          subtitle,
          subFontSize,
          textColor.withValues(alpha: 0.94),
          FontWeight.w800,
        );
      }

      final gap = 1.5 * scale;
      final totalHeight = titlePainter.height + gap + subPainter.height;
      final topY = -totalHeight / 2;

      titlePainter.paint(
        canvas,
        Offset(radialCenter - titlePainter.width / 2, topY),
      );
      subPainter.paint(
        canvas,
        Offset(
          radialCenter - subPainter.width / 2,
          topY + titlePainter.height + gap,
        ),
      );
    } else {
      titlePainter.paint(
        canvas,
        Offset(
          radialCenter - titlePainter.width / 2,
          -titlePainter.height / 2,
        ),
      );
    }

    canvas.restore();
  }

  TextPainter _layoutText(
    String text,
    double fontSize,
    Color color,
    FontWeight weight,
  ) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.0,
          letterSpacing: 0.4,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }

  @override
  bool shouldRepaint(covariant WheelSlicesPainter oldDelegate) =>
      oldDelegate.rewards != rewards;
}

/// Layer 3 (Stationary above rotating disc): Subtle studio sheen + concave
/// inner drum shadow keeping realistic depth as slices spin underneath.
class WheelInnerShadowPainter extends CustomPainter {
  const WheelInnerShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);
    final rDisc = LuckyWheelGeometry.rDisc * s;
    final rect = Rect.fromCircle(center: c, radius: rDisc);

    // Subtle sheen band near top-center
    canvas.drawCircle(
      c,
      rDisc,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.12, -0.36),
          radius: 1.2,
          colors: [
            Color(0x2EFFFFFF),
            Color(0x0AFFFFFF),
            Color(0x0F000000),
          ],
          stops: [0.0, 0.56, 1.0],
        ).createShader(rect),
    );

    // Crisp glossy glass-dome crescent reflection on upper half
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - rDisc * 0.96, c.dy - rDisc * 0.08)
        ..quadraticBezierTo(
          c.dx - rDisc * 0.28,
          c.dy - rDisc * 1.18,
          c.dx + rDisc * 0.86,
          c.dy - rDisc * 0.34,
        )
        ..quadraticBezierTo(
          c.dx + rDisc * 0.08,
          c.dy - rDisc * 0.58,
          c.dx - rDisc * 0.96,
          c.dy - rDisc * 0.08,
        )
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.04),
          ],
        ).createShader(rect),
    );
    canvas.restore();

    // Concave drum inner rim shadow
    canvas.drawCircle(
      c,
      rDisc,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x00000000),
            Color(0x00000000),
            Color(0x29000000),
            Color(0x61000000),
            Color(0x8F000000),
          ],
          stops: [0.0, 0.86, 0.935, 0.98, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Layer 4 (Static): Outer glossy molded red rim, notched metallic silver inner
/// bezel ring with sharp triangular diamond peaks aligned to slice seams, and
/// 3D spherical gold rivet studs centered above each slice midpoint.
class WheelRimPainter extends CustomPainter {
  final int sectorCount;

  const WheelRimPainter({this.sectorCount = 8});

  @override
  void paint(Canvas canvas, Size size) {
    final n = sectorCount > 0 ? sectorCount : 8;
    final sectorAngle = (2 * math.pi) / n;
    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);

    final rRedOut = LuckyWheelGeometry.rRedRimOut * s;
    final rRedIn = LuckyWheelGeometry.rRedRimIn * s;
    final rSilverIn = LuckyWheelGeometry.rSilverIn * s;
    final rSilverOut = LuckyWheelGeometry.rSilverOut * s;
    final rNotchTip = LuckyWheelGeometry.rNotchTip * s;
    final rStud = LuckyWheelGeometry.rStud * s;

    // 1. Outer glossy molded red rim (evenodd annulus)
    final redRimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: c, radius: rRedOut))
      ..addOval(Rect.fromCircle(center: c, radius: rRedIn));

    final redBounds = Rect.fromCircle(center: c, radius: rRedOut);

    canvas.drawPath(
      redRimPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.04),
          radius: 1.04,
          colors: [
            Color(0xFFBC1213),
            Color(0xFFE31D1D),
            Color(0xFFF22922),
            Color(0xFFF75B4B),
          ],
          stops: [0.87, 0.92, 0.97, 1.0],
        ).createShader(redBounds),
    );

    // Subtle fiery orange-red studio glow overlay
    canvas.drawPath(
      redRimPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x94FF7A52),
            Color(0x29FF3C1F),
            Color(0x00FFFFFF),
            Color(0x75FF511C),
          ],
          stops: [0.0, 0.28, 0.68, 1.0],
        ).createShader(redBounds),
    );

    // Outer beveled glossy coral highlight lip
    canvas.drawCircle(
      c,
      333.5 * s,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * s
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFF8577),
            Color(0xFFEB2B26),
            Color(0xFFCE1415),
            Color(0xFFDF201C),
          ],
          stops: [0.0, 0.35, 0.75, 1.0],
        ).createShader(redBounds),
    );

    // Crisp dark crimson hairline separating red outer bezel from silver ring
    canvas.drawCircle(
      c,
      296.8 * s,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * s
        ..color = const Color(0x738A0909),
    );

    // 2. Metallic silver inner bezel ring with outward triangular diamond peaks
    //    positioned right on the seams between slices.
    final baseHalfAngle = 5.3 * math.pi / 180.0;
    final bezelPath = Path()..fillType = PathFillType.evenOdd;
    final outerRect = Rect.fromCircle(center: c, radius: rSilverOut);

    for (int i = 0; i < n; i++) {
      final seamRad = -math.pi / 2 - sectorAngle / 2 + i * sectorAngle;
      final nextSeamRad = seamRad + sectorAngle;
      final pLeft =
          LuckyWheelGeometry.polar(c, rSilverOut, seamRad - baseHalfAngle);
      final pTip = LuckyWheelGeometry.polar(c, rNotchTip, seamRad);
      final pRight =
          LuckyWheelGeometry.polar(c, rSilverOut, seamRad + baseHalfAngle);

      if (i == 0) {
        bezelPath.moveTo(pLeft.dx, pLeft.dy);
      } else {
        bezelPath.lineTo(pLeft.dx, pLeft.dy);
      }
      bezelPath.lineTo(pTip.dx, pTip.dy);
      bezelPath.lineTo(pRight.dx, pRight.dy);

      final arcStart = seamRad + baseHalfAngle;
      final arcSweep = (nextSeamRad - baseHalfAngle) - arcStart;
      if (arcSweep > 0) {
        bezelPath.arcTo(outerRect, arcStart, arcSweep, false);
      }
    }
    bezelPath.close();
    bezelPath.addOval(Rect.fromCircle(center: c, radius: rSilverIn));

    // Soft lift shadow under silver bezel
    canvas.drawPath(
      bezelPath.shift(Offset(0, 1.5 * s)),
      Paint()
        ..color = const Color(0x6B450202)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.6 * s),
    );

    canvas.drawPath(
      bezelPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.7, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [
            Color(0xFFF7F8F9),
            Color(0xFFEEF0F3),
            Color(0xFFD7DBE0),
            Color(0xFFEEF0F3),
            Color(0xFFF7F8F9),
          ],
          stops: [0.0, 0.22, 0.50, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: rNotchTip)),
    );

    canvas.drawPath(
      bezelPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * s
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFBCC2CA),
    );

    // Subtle embossed chevron highlights on each outward triangular peak
    for (int i = 0; i < n; i++) {
      final seamRad = -math.pi / 2 - sectorAngle / 2 + i * sectorAngle;
      final baseOffset = 3.4 * math.pi / 180.0;
      final pBaseL =
          LuckyWheelGeometry.polar(c, rSilverOut - 3.5 * s, seamRad - baseOffset);
      final pBaseR =
          LuckyWheelGeometry.polar(c, rSilverOut - 3.5 * s, seamRad + baseOffset);
      final pApex = LuckyWheelGeometry.polar(c, rNotchTip - 7.5 * s, seamRad);
      final facet = Path()
        ..moveTo(pBaseL.dx, pBaseL.dy)
        ..lineTo(pApex.dx, pApex.dy)
        ..lineTo(pBaseR.dx, pBaseR.dy)
        ..close();

      final alpha = i.isEven ? 0.78 : 0.52;
      canvas.drawPath(
        facet,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.72 * alpha),
              const Color(0xFFE1E5EA).withValues(alpha: 0.35 * alpha),
              const Color(0xFFB8BEC6).withValues(alpha: 0.48 * alpha),
            ],
          ).createShader(facet.getBounds()),
      );
    }

    // 3. Spherical 3D gold rivet studs centered above each slice midpoint
    for (int i = 0; i < n; i++) {
      final midRad = -math.pi / 2 + i * sectorAngle;
      final studPos = LuckyWheelGeometry.polar(c, rStud, midRad);

      // Recessed crimson socket halo
      canvas.drawCircle(
        studPos,
        12.2 * s,
        Paint()..color = const Color(0x737C0A0A),
      );

      // Drop shadow beneath stud
      canvas.drawCircle(
        studPos + Offset(1.0 * s, 2.0 * s),
        10.2 * s,
        Paint()
          ..color = const Color(0x8F4D0303)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.2 * s),
      );

      // 3D glossy spherical gold rivet dome
      final studRadius = 10.2 * s;
      canvas.drawCircle(
        studPos,
        studRadius,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.24, -0.36),
            radius: 1.24,
            colors: [
              Color(0xFFFFF8BF),
              Color(0xFFF8D24C),
              Color(0xFFD5941D),
              Color(0xFF7C4707),
            ],
            stops: [0.0, 0.28, 0.64, 1.0],
          ).createShader(Rect.fromCircle(center: studPos, radius: studRadius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant WheelRimPainter oldDelegate) =>
      oldDelegate.sectorCount != sectorCount;
}

/// Layer 5a: Brushed-gold faceted teardrop pointer pointing at 12 o'clock.
/// Drawn in full wheel coordinate space so rotating it around `center` wobbles
/// smoothly around the exact hub spindle pivot.
class WheelPointerPainter extends CustomPainter {
  const WheelPointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = LuckyWheelGeometry.scaleFor(size);
    Offset p(double x, double y) => LuckyWheelGeometry.pt(x, y, s);

    final nose = p(500, 286);
    final left = p(467, 355);
    final right = p(533, 355);
    final inner = p(500, 348);

    final fullOutline = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(nose.dx, nose.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(inner.dx, inner.dy)
      ..close();

    // Soft cast shadow onto wheel face
    canvas.drawPath(
      fullOutline.shift(Offset(0, 3.5 * s)),
      Paint()
        ..color = const Color(0x701F1200)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.0 * s),
    );

    // Left bright gold facet
    final leftFacet = Path()
      ..moveTo(nose.dx, nose.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(inner.dx, inner.dy)
      ..close();
    canvas.drawPath(
      leftFacet,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.7, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [
            Color(0xFFFFF3A0),
            Color(0xFFF5C63A),
            Color(0xFFCC8A15),
          ],
          stops: [0.0, 0.38, 1.0],
        ).createShader(Rect.fromPoints(nose, left)),
    );

    // Right warm bronze-gold facet
    final rightFacet = Path()
      ..moveTo(nose.dx, nose.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(inner.dx, inner.dy)
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF3C439),
            Color(0xFFD99419),
            Color(0xFF9E5E08),
          ],
          stops: [0.0, 0.48, 1.0],
        ).createShader(Rect.fromPoints(nose, right)),
    );

    // Crisp subtle machined edge around pointer wings
    final edgePath = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(nose.dx, nose.dy)
      ..lineTo(right.dx, right.dy);
    canvas.drawPath(
      edgePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * s
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF7E4A06),
    );

    // Fine specular nose ridge line
    canvas.drawLine(
      p(500, 287),
      p(500, 338),
      Paint()
        ..color = const Color(0x8CFFF4B5)
        ..strokeWidth = 1.1 * s,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Layer 5b: Outer beveled gold hub ring, machined groove, and true conic
/// brushed-brass sunburst metallic center spin knob.
class WheelHubKnobPainter extends CustomPainter {
  const WheelHubKnobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);

    final rOuter = LuckyWheelGeometry.rHubOuter * s;
    final rCrest = LuckyWheelGeometry.rHubCrest * s;
    final rGroove = LuckyWheelGeometry.rHubGroove * s;
    final rKnob = LuckyWheelGeometry.rHubKnob * s;

    final outerRect = Rect.fromCircle(center: c, radius: rOuter);

    // 1. Rich cast shadow beneath outer beveled gold hub bezel
    canvas.drawCircle(
      c + Offset(0, 6 * s),
      rOuter,
      Paint()
        ..color = const Color(0x751E1300)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8.5 * s),
    );

    // 2. Outer beveled gold bezel
    canvas.drawCircle(
      c,
      rOuter,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.64, -0.76),
          end: Alignment(0.64, 0.76),
          colors: [
            Color(0xFF995D0A),
            Color(0xFFF2C43D),
            Color(0xFF8B4D06),
            Color(0xFFFFE785),
            Color(0xFFA8670E),
          ],
          stops: [0.0, 0.22, 0.48, 0.76, 1.0],
        ).createShader(outerRect),
    );

    canvas.drawCircle(
      c,
      rOuter,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s
        ..color = const Color(0xFF734105),
    );

    // Thin bright specular bevel crest along middle of outer ring
    canvas.drawCircle(
      c,
      rCrest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..color = const Color(0x73FFEF9E),
    );

    // 3. Machined dark recessed groove ring separating outer bezel & knob
    canvas.drawCircle(c, rGroove, Paint()..color = const Color(0xFF6B3903));

    // 4. True conic brushed-gold sunburst metallic knob (matching all 9 stops)
    final knobRect = Rect.fromCircle(center: c, radius: rKnob);
    canvas.drawCircle(
      c,
      rKnob,
      Paint()
        ..shader = const SweepGradient(
          colors: [
            Color(0xFFF8D354), // 3:00 (0°)
            Color(0xFF8B4B06), // 4:30 (42°)
            Color(0xFFFFD95E), // 6:00 (90°)
            Color(0xFF6F3703), // 7:30 (138°)
            Color(0xFFE5A021), // 9:00 (185°)
            Color(0xFF7E4205), // 10:30 (228°)
            Color(0xFFF5C237), // 12:00 (274°)
            Color(0xFF793C04), // 1:30 (318°)
            Color(0xFFF8D354), // 3:00 (360°)
          ],
          stops: [
            0.0,
            42 / 360,
            90 / 360,
            138 / 360,
            185 / 360,
            228 / 360,
            274 / 360,
            318 / 360,
            1.0,
          ],
        ).createShader(knobRect),
    );

    // Soft inner radial dome highlight + outer darkening around knob edge
    canvas.drawCircle(
      c,
      rKnob,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x59FFF5BC),
            Color(0x00FFF5BC),
            Color(0x00000000),
            Color(0x6B3C1C01),
          ],
          stops: [0.0, 0.22, 0.82, 1.0],
        ).createShader(knobRect),
    );

    // Hairline perimeter bevel around knob
    canvas.drawCircle(
      c,
      rKnob - 0.2 * s,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * s
        ..color = const Color(0x803D1E01),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Convenience combined painter kept for compatibility.
class WheelPainter extends CustomPainter {
  final List<SpinRewardItem> rewards;
  final double currentAngle;

  const WheelPainter({required this.rewards, required this.currentAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final s = LuckyWheelGeometry.scaleFor(size);
    final c = LuckyWheelGeometry.center(s);

    const WheelStandPainter().paint(canvas, size);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(currentAngle);
    canvas.translate(-c.dx, -c.dy);
    WheelSlicesPainter(rewards: rewards).paint(canvas, size);
    canvas.restore();

    const WheelInnerShadowPainter().paint(canvas, size);
    WheelRimPainter(sectorCount: rewards.length).paint(canvas, size);
    const WheelPointerPainter().paint(canvas, size);
    const WheelHubKnobPainter().paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) =>
      oldDelegate.currentAngle != currentAngle ||
      oldDelegate.rewards != rewards;
}
