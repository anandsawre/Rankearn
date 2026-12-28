import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Clean, airy, porcelain-grade vector background designed to match Rankearn's
/// glossy card UI language.
///
/// - Keeps the **left content zone bright & crisp** for maximum text contrast.
/// - Places smooth **silk aurora ribbons**, **hairline radar arcs**, a
///   **faded dot matrix**, and subtle **micro-sparkles** in the right margin.
class GlossyCardAmbientBackdrop extends StatelessWidget {
  final Color accent;
  final Color? secondaryColor;
  final bool showSheen;

  const GlossyCardAmbientBackdrop({
    super.key,
    required this.accent,
    this.secondaryColor,
    this.showSheen = true,
  });

  @override
  Widget build(BuildContext context) {
    final secondary =
        secondaryColor ?? Color.lerp(accent, Colors.white, 0.55) ?? accent;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _AmbientBackdropPainter(
                accent: accent,
                secondary: secondary,
              ),
            ),
          ),
          if (showSheen)
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.34, opacity: 0.34),
            ),
        ],
      ),
    );
  }
}

class _AmbientBackdropPainter extends CustomPainter {
  final Color accent;
  final Color secondary;

  const _AmbientBackdropPainter({
    required this.accent,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Directional luminosity wash: airy edge tint, crisp bright center.
    final baseWash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          accent.withValues(alpha: 0.04),
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.0),
          accent.withValues(alpha: 0.045),
          accent.withValues(alpha: 0.095),
        ],
        stops: const [0.0, 0.22, 0.56, 0.78, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, baseWash);

    // 1b. Tasteful Left-Side Architectural Accents (stays clean behind text).
    final leftArcCenter = Offset(w * 0.02, h * 0.06);
    canvas.drawCircle(
      leftArcCenter,
      (h * 0.62).clamp(52.0, 88.0),
      Paint()
        ..color = accent.withValues(alpha: 0.065)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawCircle(
      leftArcCenter,
      (h * 0.86).clamp(72.0, 118.0),
      Paint()
        ..color = accent.withValues(alpha: 0.038)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Soft bottom-left sweeping silk corner curve + white specular rim.
    final leftRibbon = Path()
      ..moveTo(0, h * 0.56)
      ..cubicTo(
        w * 0.06,
        h * 0.74,
        w * 0.14,
        h * 0.86,
        w * 0.26,
        h,
      )
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftRibbon,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.075),
            secondary.withValues(alpha: 0.04),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.56, w * 0.26, h * 0.44)),
    );
    final leftRim = Path()
      ..moveTo(0, h * 0.56)
      ..cubicTo(
        w * 0.06,
        h * 0.74,
        w * 0.14,
        h * 0.86,
        w * 0.26,
        h,
      );
    canvas.drawPath(
      leftRim,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.58)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Subtle 3x2 faded dot cluster tucked in bottom-left margin.
    const lCols = 3;
    const lRows = 2;
    const lSpacing = 8.0;
    const lStartX = 14.0;
    final lStartY = h - 14.0 - (lRows - 1) * lSpacing;
    for (var r = 0; r < lRows; r++) {
      for (var c = 0; c < lCols; c++) {
        final fadeX = 1.0 - (c / (lCols + 0.4));
        final fadeY = (r + 1) / lRows;
        final alpha = (0.12 * fadeX * fadeY).clamp(0.025, 0.12);
        canvas.drawCircle(
          Offset(lStartX + c * lSpacing, lStartY + r * lSpacing),
          1.2,
          Paint()..color = accent.withValues(alpha: alpha),
        );
      }
    }

    // One tiny delicate floating sparkle near left margin.
    _drawDiamondSparkle(
      canvas,
      Offset(w * 0.18, h * 0.18),
      2.6,
      accent.withValues(alpha: 0.14),
    );

    // 2. Soft right-side ambient radial aura (stays away from left text).
    final auraCenter = Offset(w * 0.94, h * 0.24);
    final auraRadius = (w * 0.34).clamp(90.0, 210.0);
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.14),
          secondary.withValues(alpha: 0.08),
          accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(Rect.fromCircle(center: auraCenter, radius: auraRadius));
    canvas.drawCircle(auraCenter, auraRadius, auraPaint);

    // 3. Sweeping silk aurora ribbon (outer soft wave hugging right half).
    final ribbon1 = Path()
      ..moveTo(w * 0.56, h)
      ..cubicTo(
        w * 0.68,
        h * 0.52,
        w * 0.80,
        h * 0.40,
        w,
        h * 0.18,
      )
      ..lineTo(w, h)
      ..close();
    final ribbon1Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          accent.withValues(alpha: 0.10),
          secondary.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(w * 0.56, 0, w * 0.44, h));
    canvas.drawPath(ribbon1, ribbon1Paint);

    // 4. Inner glossy edge ribbon + crisp white specular rim.
    final ribbon2 = Path()
      ..moveTo(w * 0.72, h)
      ..cubicTo(
        w * 0.80,
        h * 0.62,
        w * 0.88,
        h * 0.54,
        w,
        h * 0.42,
      )
      ..lineTo(w, h)
      ..close();
    final ribbon2Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          accent.withValues(alpha: 0.06),
        ],
      ).createShader(Rect.fromLTWH(w * 0.72, h * 0.42, w * 0.28, h * 0.58));
    canvas.drawPath(ribbon2, ribbon2Paint);

    final rimLine = Path()
      ..moveTo(w * 0.56, h)
      ..cubicTo(
        w * 0.68,
        h * 0.52,
        w * 0.80,
        h * 0.40,
        w,
        h * 0.18,
      );
    canvas.drawPath(
      rimLine,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 5. Fine concentric radar / orbit hairline arcs from top-right.
    final arcCenter = Offset(w * 0.96, h * 0.04);
    for (final spec in [
      (radius: (w * 0.11).clamp(48.0, 86.0), alpha: 0.12),
      (radius: (w * 0.19).clamp(80.0, 142.0), alpha: 0.08),
      (radius: (w * 0.27).clamp(112.0, 198.0), alpha: 0.045),
    ]) {
      canvas.drawCircle(
        arcCenter,
        spec.radius,
        Paint()
          ..color = accent.withValues(alpha: spec.alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // 6. Subtle faded dot matrix tucked into top-right corner.
    const cols = 5;
    const rows = 3;
    const spacing = 9.0;
    final startX = w - 18 - (cols - 1) * spacing;
    const startY = 14.0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final fadeX = (c + 1) / cols;
        final fadeY = 1.0 - (r / (rows + 0.5));
        final alpha = (0.19 * fadeX * fadeY).clamp(0.03, 0.19);
        canvas.drawCircle(
          Offset(startX + c * spacing, startY + r * spacing),
          1.35,
          Paint()..color = accent.withValues(alpha: alpha),
        );
      }
    }

    // 7. Two crisp floating micro-diamond sparkles in right negative space.
    _drawDiamondSparkle(
      canvas,
      Offset(w * 0.66, h * 0.26),
      3.8,
      accent.withValues(alpha: 0.18),
    );
    _drawDiamondSparkle(
      canvas,
      Offset(w * 0.78, h * 0.76),
      2.6,
      Colors.white.withValues(alpha: 0.75),
    );
  }

  void _drawDiamondSparkle(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - size)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AmbientBackdropPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.secondary != secondary;
}
