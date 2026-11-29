import 'package:flutter/material.dart';
import '../../tokens/radii.dart';

/// Style variants for Match / Battle Card wave background
enum BattleWaveStyle { layeredWave, subtleClean }

/// Premium Reusable Match Card with Layered Wave Background.
/// Integrates a multi-layer organic wave background matching the Rankearn reference specification.
class BattleWaveCard extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color backgroundColor;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final Color leftGlowColor;
  final Color centerGlowColor;
  final Color rightGlowColor;
  final double waveIntensity;
  final BattleWaveStyle style;

  const BattleWaveCard({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.backgroundColor = Colors.white,
    this.border,
    this.boxShadow,
    this.leftGlowColor = const Color(0xFF10B981),
    this.centerGlowColor = const Color(0xFFF59E0B),
    this.rightGlowColor = const Color(0xFFEF4444),
    this.waveIntensity = 1.0,
    this.style = BattleWaveStyle.layeredWave,
  });

  @override
  Widget build(BuildContext context) {
    // 28px rounded corners matching the reference image perfectly
    final effectiveRadius = borderRadius ?? AppRadii.borderLg;
    final effectiveBorder =
        border ??
        Border.all(color: const Color(0xFFE2E8F0).withAlpha(160), width: 1.0);
    final effectiveShadow =
        boxShadow ??
        const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: effectiveShadow,
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: Stack(
          children: [
            // Layered Wave Custom Painter
            Positioned.fill(
              child: CustomPaint(
                painter: MatchCardWavePainter(
                  leftColor: leftGlowColor,
                  centerColor: centerGlowColor,
                  rightColor: rightGlowColor,
                  intensity: waveIntensity,
                ),
              ),
            ),
            if (padding != null)
              Padding(padding: padding!, child: child)
            else
              child,
          ],
        ),
      ),
    );
  }
}

/// Backward compatibility typedef
typedef BattleBlendedWavesPainter = MatchCardWavePainter;

/// Premium Layered Wave Custom Painter for 1v1 Player Versus Match Cards.
/// Features multiple translucent organic wave ribbons, specular white highlights,
/// and a warm sunny-yellow center gradient that matches the reference image.
class MatchCardWavePainter extends CustomPainter {
  final Color leftColor;
  final Color centerColor;
  final Color rightColor;
  final double intensity;
  final BattleWaveStyle style;

  const MatchCardWavePainter({
    this.leftColor = const Color(0xFF10B981),
    this.centerColor = const Color(0xFFF59E0B),
    this.rightColor = const Color(0xFFEF4444),
    this.intensity = 1.0,
    this.style = BattleWaveStyle.layeredWave,
  });

  @override
  void paint(Canvas canvas, Size size) {
    paintCornerRibbonWaveCard(
      canvas,
      size,
      primaryDark: const Color(0xFF047857),
      primaryMain: const Color(0xFF059669),
      primaryLight: const Color(0xFF34D399),
      primaryTint: const Color(0xFFD1FAE5),
      goldStart: const Color(0xFFF59E0B),
      goldEnd: const Color(0xFFFACC15),
      dotColor: const Color(0xFF10B981),
      rightPrimaryDark: const Color(0xFFB91C1C),
      rightPrimaryMain: const Color(0xFFEF4444),
      rightPrimaryLight: const Color(0xFFFB7185),
      rightPrimaryTint: const Color(0xFFFFE4E6),
      rightDotColor: const Color(0xFFF43F5E),
      intensity: intensity,
    );
  }

  @override
  bool shouldRepaint(covariant MatchCardWavePainter oldDelegate) =>
      oldDelegate.leftColor != leftColor ||
      oldDelegate.centerColor != centerColor ||
      oldDelegate.rightColor != rightColor ||
      oldDelegate.intensity != intensity ||
      oldDelegate.style != style;
}

/// Shared sweeping corner-ribbon + gold accent + halftone-dot wave painter
/// matching the modern emerald/violet & gold reference card aesthetic.
void paintCornerRibbonWaveCard(
  Canvas canvas,
  Size size, {
  required Color primaryDark,
  required Color primaryMain,
  required Color primaryLight,
  required Color primaryTint,
  required Color goldStart,
  required Color goldEnd,
  required Color dotColor,
  Color? rightPrimaryDark,
  Color? rightPrimaryMain,
  Color? rightPrimaryLight,
  Color? rightPrimaryTint,
  Color? rightDotColor,
  double intensity = 1.0,
}) {
  final rDark = rightPrimaryDark ?? primaryDark;
  final rMain = rightPrimaryMain ?? primaryMain;
  final rLight = rightPrimaryLight ?? primaryLight;
  final rTint = rightPrimaryTint ?? primaryTint;
  final rDot = rightDotColor ?? dotColor;

  final w = size.width;
  final h = size.height;
  int a(int base) => (base * intensity).round().clamp(0, 255);

  // 1. Soft tri-tone pastel base gradient (left tint -> warm ivory center -> right tint)
  final basePaint = Paint()
    ..isAntiAlias = true
    ..shader = LinearGradient(
      colors: [
        primaryTint.withAlpha(a(75)),
        const Color(0xFFFFFBEB),
        rTint.withAlpha(a(75)),
      ],
      stops: const [0.0, 0.50, 1.0],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));
  canvas.drawRect(Rect.fromLTWH(0, 0, w, h), basePaint);

  // 1b. Soft ambient halos (left avatar, warm center VS glow, right avatar)
  canvas.drawCircle(
    Offset(w * 0.22, h * 0.44),
    w * 0.24,
    Paint()
      ..isAntiAlias = true
      ..shader = RadialGradient(
        colors: [
          primaryLight.withAlpha(a(36)),
          primaryLight.withAlpha(0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.22, h * 0.44), radius: w * 0.24),
      ),
  );
  canvas.drawCircle(
    Offset(w * 0.50, h * 0.50),
    w * 0.24,
    Paint()
      ..isAntiAlias = true
      ..shader = RadialGradient(
        colors: [
          goldEnd.withAlpha(a(52)),
          goldEnd.withAlpha(0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.50, h * 0.50), radius: w * 0.24),
      ),
  );
  canvas.drawCircle(
    Offset(w * 0.78, h * 0.44),
    w * 0.24,
    Paint()
      ..isAntiAlias = true
      ..shader = RadialGradient(
        colors: [
          rLight.withAlpha(a(36)),
          rLight.withAlpha(0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.78, h * 0.44), radius: w * 0.24),
      ),
  );

  // 1c. Subtle translucent center wave ribbon connecting left & right
  final centerWave = Path()
    ..moveTo(0, h * 0.52)
    ..cubicTo(w * 0.25, h * 0.80, w * 0.65, h * 0.22, w, h * 0.48)
    ..lineTo(w, h)
    ..lineTo(0, h)
    ..close();
  canvas.drawPath(
    centerWave,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [
          primaryLight.withAlpha(a(24)),
          goldEnd.withAlpha(a(22)),
          rLight.withAlpha(a(24)),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h)),
  );
  final centerStroke = Path()
    ..moveTo(0, h * 0.52)
    ..cubicTo(w * 0.25, h * 0.80, w * 0.65, h * 0.22, w, h * 0.48);
  canvas.drawPath(
    centerStroke,
    Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white.withAlpha(a(130)),
  );

  // 2. Ultra-subtle Halftone Dot Matrix (Top-Right & Bottom-Left corners)
  final dotPaint = Paint()..isAntiAlias = true;
  const step = 8.0;
  final maxDist = (w * 0.16).clamp(38.0, 64.0);

  void drawCornerDots(Offset origin, Color color) {
    final cols = (maxDist / step).ceil();
    for (int i = 0; i <= cols; i++) {
      for (int j = 0; j <= cols; j++) {
        final dx = origin.dx == 0 ? i * step + 6 : w - (i * step + 6);
        final dy = origin.dy == 0 ? j * step + 6 : h - (j * step + 6);
        final dist = (Offset(dx, dy) - origin).distance;
        if (dist > maxDist) continue;
        final t = 1.0 - (dist / maxDist);
        final radius = 0.7 + (t * 1.1);
        dotPaint.color = color.withAlpha(a((t * t * 38).round()));
        canvas.drawCircle(Offset(dx, dy), radius, dotPaint);
      }
    }
  }

  drawCornerDots(Offset(w, 0), rDot);
  drawCornerDots(Offset(0, h), dotColor);

  // 3. TOP-LEFT CORNER SWEEPING RIBBONS (compact, buttery-smooth arcs that stay clear of content)
  // 3a. Softest outer mist arc
  final tlOuter = Path()
    ..moveTo(0, h * 0.40)
    ..cubicTo(w * 0.10, h * 0.20, w * 0.24, h * 0.12, w * 0.42, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(
    tlOuter,
    Paint()
      ..isAntiAlias = true
      ..color = primaryLight.withAlpha(a(22)),
  );

  // 3b. Medium translucent arc
  final tlMid = Path()
    ..moveTo(0, h * 0.31)
    ..cubicTo(w * 0.09, h * 0.15, w * 0.20, h * 0.09, w * 0.35, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(
    tlMid,
    Paint()
      ..isAntiAlias = true
      ..color = primaryLight.withAlpha(a(48)),
  );

  // 3c. Sleek Gold crescent accent
  final tlGold = Path()
    ..moveTo(0, h * 0.25)
    ..cubicTo(w * 0.08, h * 0.11, w * 0.18, h * 0.07, w * 0.31, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(
    tlGold,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [goldStart, goldEnd],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.32, h * 0.26)),
  );

  // 3d. Deep rich primary corner arc
  final tlDeep = Path()
    ..moveTo(0, h * 0.20)
    ..cubicTo(w * 0.07, h * 0.08, w * 0.16, h * 0.06, w * 0.28, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(
    tlDeep,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [primaryDark, primaryMain],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.30, h * 0.22)),
  );

  // 3e. Brighter corner highlight + crisp hairline white stroke
  final tlCorner = Path()
    ..moveTo(0, h * 0.13)
    ..cubicTo(w * 0.05, h * 0.04, w * 0.13, h * 0.04, w * 0.22, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(
    tlCorner,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [primaryMain, primaryLight.withAlpha(a(200))],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.24, h * 0.14)),
  );

  final tlStroke = Path()
    ..moveTo(0, h * 0.13)
    ..cubicTo(w * 0.05, h * 0.04, w * 0.13, h * 0.04, w * 0.22, 0);
  canvas.drawPath(
    tlStroke,
    Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withAlpha(a(210)),
  );

  // 4. BOTTOM-RIGHT MIRRORED CORNER RIBBONS (compact, buttery-smooth arcs)
  // 4a. Softest outer mist arc
  final brOuter = Path()
    ..moveTo(w * 0.58, h)
    ..cubicTo(w * 0.76, h * 0.88, w * 0.90, h * 0.80, w, h * 0.60)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(
    brOuter,
    Paint()
      ..isAntiAlias = true
      ..color = rLight.withAlpha(a(22)),
  );

  // 4b. Medium translucent arc
  final brMid = Path()
    ..moveTo(w * 0.65, h)
    ..cubicTo(w * 0.80, h * 0.91, w * 0.91, h * 0.85, w, h * 0.69)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(
    brMid,
    Paint()
      ..isAntiAlias = true
      ..color = rLight.withAlpha(a(52)),
  );

  // 4c. Sleek Gold crescent accent
  final brGold = Path()
    ..moveTo(w * 0.69, h)
    ..cubicTo(w * 0.82, h * 0.93, w * 0.92, h * 0.89, w, h * 0.75)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(
    brGold,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [goldEnd, goldStart],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(w * 0.68, h * 0.74, w * 0.32, h * 0.26)),
  );

  // 4d. Deep rich primary corner arc
  final brDeep = Path()
    ..moveTo(w * 0.72, h)
    ..cubicTo(w * 0.84, h * 0.94, w * 0.93, h * 0.92, w, h * 0.80)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(
    brDeep,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [rMain, rDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.70, h * 0.78, w * 0.30, h * 0.22)),
  );

  // 4e. Inner corner highlight + crisp hairline white stroke
  final brInner = Path()
    ..moveTo(w * 0.78, h)
    ..cubicTo(w * 0.87, h * 0.96, w * 0.95, h * 0.96, w, h * 0.87)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(
    brInner,
    Paint()
      ..isAntiAlias = true
      ..color = rDark.withAlpha(a(130)),
  );

  final brStroke = Path()
    ..moveTo(w * 0.78, h)
    ..cubicTo(w * 0.87, h * 0.96, w * 0.95, h * 0.96, w, h * 0.87);
  canvas.drawPath(
    brStroke,
    Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withAlpha(a(210)),
  );
}
