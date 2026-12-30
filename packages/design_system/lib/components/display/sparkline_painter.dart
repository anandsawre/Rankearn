import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Custom Painter for smooth overshoot-free curved sparkline waves
class SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final Color? fillColor;
  final double strokeWidth;

  const SparklinePainter({
    required this.data,
    required this.lineColor,
    this.fillColor,
    this.strokeWidth = 2.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final isFlat = (maxVal - minVal) == 0;
    final range = isFlat ? 1.0 : (maxVal - minVal);

    final topPad = size.height * 0.14;
    final botPad = size.height * 0.86;
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalized = isFlat ? 0.35 : (data[i] - minVal) / range;
      final y = botPad - (normalized * (botPad - topPad));
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
    } else {
      final n = points.length;
      final secants = List<double>.filled(n - 1, 0.0);
      for (int i = 0; i < n - 1; i++) {
        final dxSeg = points[i + 1].dx - points[i].dx;
        secants[i] = dxSeg == 0 ? 0.0 : (points[i + 1].dy - points[i].dy) / dxSeg;
      }
      final tangents = List<double>.filled(n, 0.0);
      tangents[0] = secants[0];
      tangents[n - 1] = secants[n - 2];
      for (int i = 1; i < n - 1; i++) {
        tangents[i] = (secants[i - 1] * secants[i] <= 0)
            ? 0.0
            : (secants[i - 1] + secants[i]) / 2.0;
      }
      for (int i = 0; i < n - 1; i++) {
        if (secants[i] == 0.0) {
          tangents[i] = 0.0;
          tangents[i + 1] = 0.0;
        } else {
          final a = tangents[i] / secants[i];
          final b = tangents[i + 1] / secants[i];
          final sumSq = a * a + b * b;
          if (sumSq > 9.0) {
            final tau = 3.0 / math.sqrt(sumSq);
            tangents[i] = tau * a * secants[i];
            tangents[i + 1] = tau * b * secants[i];
          }
        }
      }
      for (int i = 0; i < n - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final dxSeg = (p1.dx - p0.dx) / 3.0;
        final c1 = Offset(
          p0.dx + dxSeg,
          (p0.dy + tangents[i] * dxSeg).clamp(topPad, botPad),
        );
        final c2 = Offset(
          p1.dx - dxSeg,
          (p1.dy - tangents[i + 1] * dxSeg).clamp(topPad, botPad),
        );
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy);
      }
    }

    // Draw soft glossy gradient fill under wave
    if (fillColor != null) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor!.withAlpha(64),
            fillColor!.withAlpha(0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);
    }

    canvas.drawPath(path, linePaint);

    // Subtle crisp end dot for polish
    final last = points.last;
    canvas.drawCircle(last, 2.8, Paint()..color = Colors.white);
    canvas.drawCircle(last, 2.0, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant SparklinePainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
