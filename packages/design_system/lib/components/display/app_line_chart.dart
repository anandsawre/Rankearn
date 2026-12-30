import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Presentation style for the highlighted tooltip / badge on [AppLineChart].
enum AppLineChartTooltipStyle {
  /// Standard card with date and value (white card with border & shadow).
  card,

  /// Compact colored pill badge (e.g. `• 8,742 Live`).
  pill,
}

/// Reusable smooth area / spline line chart component matching the Rankearn design system.
///
/// Features:
/// - Smooth cubic bezier curve with gradient fill
/// - Responsive horizontal grid lines with comma-formatted Y-axis labels
/// - Highlighted point with interactive / static floating tooltip card or pill badge
/// - Design token support (`AppColors`, `AppTypography`, `AppRadii`)
class AppLineChart extends StatelessWidget {
  final List<String> dates;
  final List<double> values;
  final int? highlightedIndex;
  final String? tooltipDate;
  final String? tooltipValue;
  final double height;
  final Color lineColor;
  final Color? fillColor;
  final double? maxY;
  final List<double>? yLabels;
  final AppLineChartTooltipStyle tooltipStyle;
  final String Function(double)? yLabelFormatter;
  final String emptyText;

  const AppLineChart({
    super.key,
    this.dates = const [],
    this.values = const [],
    this.highlightedIndex,
    this.tooltipDate,
    this.tooltipValue,
    this.height = 165,
    this.lineColor = const Color(0xFF6366F1),
    this.fillColor,
    this.maxY,
    this.yLabels,
    this.tooltipStyle = AppLineChartTooltipStyle.card,
    this.yLabelFormatter,
    this.emptyText = 'No activity data in selected range',
  });

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty || values.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            emptyText,
            style: TextStyle(
              fontFamily: AppTypography.fontHeading,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, height),
          painter: _AppLineChartPainter(
            dates: dates,
            values: values,
            highlightedIndex: highlightedIndex,
            tooltipDate: tooltipDate,
            tooltipValue: tooltipValue,
            lineColor: lineColor,
            fillColor: fillColor,
            maxY: maxY,
            yLabels: yLabels,
            tooltipStyle: tooltipStyle,
            yLabelFormatter: yLabelFormatter,
          ),
        );
      },
    );
  }
}

class _AppLineChartPainter extends CustomPainter {
  final List<String> dates;
  final List<double> values;
  final int? highlightedIndex;
  final String? tooltipDate;
  final String? tooltipValue;
  final Color lineColor;
  final Color? fillColor;
  final double? maxY;
  final List<double>? yLabels;
  final AppLineChartTooltipStyle tooltipStyle;
  final String Function(double)? yLabelFormatter;

  _AppLineChartPainter({
    required this.dates,
    required this.values,
    this.highlightedIndex,
    this.tooltipDate,
    this.tooltipValue,
    required this.lineColor,
    this.fillColor,
    this.maxY,
    this.yLabels,
    this.tooltipStyle = AppLineChartTooltipStyle.card,
    this.yLabelFormatter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftMargin = 48.0;
    const bottomMargin = 22.0;
    const topMargin = 30.0;
    const rightMargin = 18.0;

    final chartWidth = size.width - leftMargin - rightMargin;
    final chartHeight = size.height - topMargin - bottomMargin;

    if (chartWidth <= 10 || chartHeight <= 10 || values.isEmpty) return;

    final effectiveMaxY = maxY ?? () {
      final maxVal = values.fold<double>(0, (m, v) => math.max(m, v));
      return (maxVal <= 0 ? 100.0 : maxVal * 1.25);
    }();

    final effectiveYLabels = yLabels ?? [
      effectiveMaxY,
      effectiveMaxY * 0.75,
      effectiveMaxY * 0.5,
      effectiveMaxY * 0.25,
      0.0,
    ];

    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    final textStyle = TextStyle(
      fontFamily: AppTypography.fontHeading,
      color: AppColors.textSecondary,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    // Draw Y grid lines & labels
    for (int i = 0; i < effectiveYLabels.length; i++) {
      final yVal = effectiveYLabels[i];
      final yPos = topMargin + (chartHeight * (i / (effectiveYLabels.length - 1)));

      canvas.drawLine(
        Offset(leftMargin, yPos),
        Offset(size.width - rightMargin, yPos),
        gridPaint,
      );

      final formattedVal = yLabelFormatter != null
          ? yLabelFormatter!(yVal)
          : yVal == 0
              ? '0'
              : yVal.round().toString().replaceAllMapped(
                    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                    (m) => '${m[1]},',
                  );

      final tp = TextPainter(
        text: TextSpan(text: formattedVal, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftMargin - tp.width - 8, yPos - tp.height / 2));
    }

    // Points calculation
    final points = <Offset>[];
    final count = math.min(dates.length, values.length);
    final dx = count > 1 ? (chartWidth / (count - 1)) : 0.0;

    for (int i = 0; i < count; i++) {
      final x = leftMargin + (i * dx);
      final normalizedY = (values[i] / effectiveMaxY).clamp(0.0, 1.0);
      final y = topMargin + chartHeight - (normalizedY * chartHeight);
      points.add(Offset(x, y));

      // Draw X Label
      final tp = TextPainter(
        text: TextSpan(text: dates[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, size.height - tp.height));
    }

    if (points.isEmpty) return;

    // Build overshoot-free smooth monotone cubic curve (clamped to chart bounds)
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    final baselineY = topMargin + chartHeight;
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
        if (secants[i - 1] * secants[i] <= 0) {
          tangents[i] = 0.0; // Local extremum: keep tangent flat to prevent overshoot
        } else {
          tangents[i] = (secants[i - 1] + secants[i]) / 2.0;
        }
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
          (p0.dy + tangents[i] * dxSeg).clamp(topMargin, baselineY),
        );
        final c2 = Offset(
          p1.dx - dxSeg,
          (p1.dy - tangents[i + 1] * dxSeg).clamp(topMargin, baselineY),
        );
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy);
      }
    }

    // Gradient fill path
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, topMargin + chartHeight)
      ..lineTo(points.first.dx, topMargin + chartHeight)
      ..close();

    final fillBase = fillColor ?? lineColor;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillBase.withAlpha(60),
          fillBase.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(leftMargin, topMargin, chartWidth, chartHeight))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Stroke path
    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, strokePaint);

    // Draw circular dots
    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    final dotBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      if (i == highlightedIndex) continue;
      canvas.drawCircle(points[i], 3.5, dotPaint);
      canvas.drawCircle(points[i], 3.5, dotBorderPaint);
    }

    // Draw Highlighted Point & Tooltip
    if (highlightedIndex != null &&
        highlightedIndex! >= 0 &&
        highlightedIndex! < points.length) {
      final hlPoint = points[highlightedIndex!];

      // Outer glow ring
      canvas.drawCircle(
        hlPoint,
        6.5,
        Paint()
          ..color = lineColor.withAlpha(40)
          ..style = PaintingStyle.fill,
      );
      // Main circle
      canvas.drawCircle(
        hlPoint,
        4.5,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.fill,
      );
      // White center
      canvas.drawCircle(
        hlPoint,
        2.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );

      if (tooltipStyle == AppLineChartTooltipStyle.pill) {
        final text = tooltipValue ?? '${values[highlightedIndex!].round()}';
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: const TextStyle(
              fontFamily: AppTypography.fontHeading,
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final pillWidth = tp.width + 26;
        const pillHeight = 24.0;
        final maxTtLeft = (size.width - rightMargin - pillWidth < leftMargin)
            ? leftMargin
            : size.width - rightMargin - pillWidth;
        final ttLeft =
            (hlPoint.dx - pillWidth / 2).clamp(leftMargin, maxTtLeft);
        final ttTop = (hlPoint.dy - pillHeight - 8).clamp(2.0, size.height);

        final pillRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(ttLeft, ttTop, pillWidth, pillHeight),
          const Radius.circular(12),
        );

        // Shadow
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..color = lineColor.withAlpha(90)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );

        // Pill Surface
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..color = lineColor
            ..style = PaintingStyle.fill,
        );

        // White Dot
        canvas.drawCircle(
          Offset(ttLeft + 10, ttTop + pillHeight / 2),
          2.5,
          Paint()..color = Colors.white,
        );

        // Text
        tp.paint(
          canvas,
          Offset(ttLeft + 18, ttTop + (pillHeight - tp.height) / 2),
        );
      } else {
        // Tooltip Card
        final tooltipWidth = 96.0;
        final tooltipHeight = 36.0;
        final maxTtLeft = (size.width - rightMargin - tooltipWidth < leftMargin)
            ? leftMargin
            : size.width - rightMargin - tooltipWidth;
        final ttLeft = (hlPoint.dx - tooltipWidth / 2).clamp(leftMargin, maxTtLeft);
        final ttTop = (hlPoint.dy - tooltipHeight - 8).clamp(2.0, size.height);

        final shadowRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(ttLeft, ttTop, tooltipWidth, tooltipHeight),
          const Radius.circular(8),
        );

        // Shadow
        canvas.drawRRect(
          shadowRRect,
          Paint()
            ..color = Colors.black.withAlpha(20)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );

        // Card surface
        canvas.drawRRect(
          shadowRRect,
          Paint()
            ..color = AppColors.surface
            ..style = PaintingStyle.fill,
        );

        // Card border
        canvas.drawRRect(
          shadowRRect,
          Paint()
            ..color = AppColors.borderSubtle
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );

        // Downward pointer arrow clamped neatly within rounded tooltip box
        final arrowX = hlPoint.dx.clamp(ttLeft + 10, ttLeft + tooltipWidth - 10);
        final arrowPath = Path()
          ..moveTo(arrowX - 5, ttTop + tooltipHeight)
          ..lineTo(arrowX + 5, ttTop + tooltipHeight)
          ..lineTo(arrowX, ttTop + tooltipHeight + 5)
          ..close();
        canvas.drawPath(arrowPath, Paint()..color = AppColors.surface);
        canvas.drawPath(
          Path()
            ..moveTo(arrowX - 5, ttTop + tooltipHeight)
            ..lineTo(arrowX, ttTop + tooltipHeight + 5)
            ..lineTo(arrowX + 5, ttTop + tooltipHeight),
          Paint()
            ..color = AppColors.borderSubtle
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );

        // Date Text
        final dateTp = TextPainter(
          text: TextSpan(
            text: tooltipDate ?? dates[highlightedIndex!],
            style: TextStyle(
              fontFamily: AppTypography.fontHeading,
              color: AppColors.textPrimary,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        dateTp.paint(canvas, Offset(ttLeft + (tooltipWidth - dateTp.width) / 2, ttTop + 4));

        // Value Text
        final valTp = TextPainter(
          text: TextSpan(
            text: tooltipValue ?? '${values[highlightedIndex!].round()}',
            style: TextStyle(
              fontFamily: AppTypography.fontHeading,
              color: lineColor,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        valTp.paint(canvas, Offset(ttLeft + (tooltipWidth - valTp.width) / 2, ttTop + 18));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AppLineChartPainter oldDelegate) {
    return oldDelegate.dates != dates ||
        oldDelegate.values != values ||
        oldDelegate.highlightedIndex != highlightedIndex ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.maxY != maxY;
  }
}

/// A centralized, reusable Line Chart Card component tokenized with
/// [AppColors], [AppRadii], [AppShadows], and [AppTypography].
class AppLineChartCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color iconColor;
  final Color? iconBg;
  final Widget? trailingHeader;
  final List<String> dates;
  final List<double> values;
  final int? highlightedIndex;
  final String? tooltipDate;
  final String? tooltipValue;
  final Color lineColor;
  final Color? fillColor;
  final double? maxY;
  final List<double>? yLabels;
  final double chartHeight;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final String emptyText;

  const AppLineChartCard({
    super.key,
    required this.title,
    this.icon = Icons.bar_chart_rounded,
    this.iconColor = const Color(0xFF6366F1),
    this.iconBg,
    this.trailingHeader,
    this.dates = const [],
    this.values = const [],
    this.highlightedIndex,
    this.tooltipDate,
    this.tooltipValue,
    this.lineColor = const Color(0xFF6366F1),
    this.fillColor,
    this.maxY,
    this.yLabels,
    this.chartHeight = 165,
    this.height = 260,
    this.padding,
    this.isLoading = false,
    this.emptyText = 'No attempts recorded in selected range',
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconBg ?? iconColor;
    return Container(
      height: height,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.34,
                opacity: 0.44,
              ),
            ),
            Padding(
              padding: padding ?? const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: height != null ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (icon != null) ...[
                              GlossyIconPod(
                                icon: icon!,
                                color: accent,
                                size: 28,
                                iconSize: 15,
                                radius: 9,
                              ),
                              const SizedBox(width: 9),
                            ],
                            Flexible(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontHeading,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppGlossyColors.navyHeading,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (trailingHeader != null) ...[
                        const SizedBox(width: 8),
                        trailingHeader!,
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Chart Area
                  if (height != null)
                    Expanded(
                      child: (isLoading && values.isEmpty)
                          ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                                ),
                              ),
                            )
                          : AppLineChart(
                              dates: dates,
                              values: values,
                              highlightedIndex: highlightedIndex,
                              tooltipDate: tooltipDate,
                              tooltipValue: tooltipValue,
                              height: chartHeight,
                              lineColor: lineColor,
                              fillColor: fillColor,
                              maxY: maxY,
                              yLabels: yLabels,
                              emptyText: emptyText,
                            ),
                    )
                  else if (isLoading && values.isEmpty)
                    SizedBox(
                      height: chartHeight,
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                          ),
                        ),
                      ),
                    )
                  else
                    AppLineChart(
                      dates: dates,
                      values: values,
                      highlightedIndex: highlightedIndex,
                      tooltipDate: tooltipDate,
                      tooltipValue: tooltipValue,
                      height: chartHeight,
                      lineColor: lineColor,
                      fillColor: fillColor,
                      maxY: maxY,
                      yLabels: yLabels,
                      emptyText: emptyText,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

