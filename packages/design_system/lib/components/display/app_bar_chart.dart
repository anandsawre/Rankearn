import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Reusable vertical bar chart component matching the Rankearn design system.
///
/// Features:
/// - Rounded pill-top bars with smooth vertical gradient
/// - Responsive horizontal grid lines with comma-formatted Y-axis labels
/// - Design token support (`AppColors`, `AppTypography`, `AppRadii`)
class AppBarChart extends StatelessWidget {
  final List<String> dates;
  final List<double> values;
  final double height;
  final List<Color> barColors;
  final double? maxY;
  final List<double>? yLabels;
  final String emptyText;

  const AppBarChart({
    super.key,
    this.dates = const [],
    this.values = const [],
    this.height = 165,
    this.barColors = const [
      Color(0xFF34D399), // lighter emerald green top
      Color(0xFF10B981), // rich emerald green bottom
    ],
    this.maxY,
    this.yLabels,
    this.emptyText = 'No user growth data available',
  });

  @override
  Widget build(BuildContext context) {
    final hasNonZero = values.any((v) => v > 0);
    if (dates.isEmpty || values.isEmpty || !hasNonZero) {
      return SizedBox(
        height: height,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlossyIconPod(
                icon: Icons.bar_chart_rounded,
                gradient: AppGlossyGradients.blue,
                color: Color(0xFF0677E8),
                size: 38,
                iconSize: 20,
                radius: 12,
                showShadow: false,
              ),
              const SizedBox(height: 10),
              Text(
                emptyText,
                style: TextStyle(
                  fontFamily: AppTypography.fontHeading,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, height),
          painter: _AppBarChartPainter(
            dates: dates,
            values: values,
            barColors: barColors,
            maxY: maxY,
            yLabels: yLabels,
          ),
        );
      },
    );
  }
}

class _AppBarChartPainter extends CustomPainter {
  final List<String> dates;
  final List<double> values;
  final List<Color> barColors;
  final double? maxY;
  final List<double>? yLabels;

  _AppBarChartPainter({
    required this.dates,
    required this.values,
    required this.barColors,
    this.maxY,
    this.yLabels,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftMargin = 40.0;
    const bottomMargin = 22.0;
    const topMargin = 18.0;
    const rightMargin = 12.0;

    final chartWidth = size.width - leftMargin - rightMargin;
    final chartHeight = size.height - topMargin - bottomMargin;

    if (chartWidth <= 10 || chartHeight <= 10 || values.isEmpty) return;

    final effectiveMaxY = maxY ?? () {
      final maxVal = values.fold<double>(0, (m, v) => math.max(m, v));
      if (maxVal <= 0) return 100.0;
      // Snap up to an exact integer multiple of 4 so grid labels match bar heights 1:1
      final target = (maxVal * 1.15).ceil();
      final step = math.max(1, (target / 4.0).ceil());
      return (step * 4).toDouble();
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

      final formattedVal = yVal == 0
          ? '0'
          : yVal.round().toString().replaceAllMapped(
                RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                (m) => '${m[1]},',
              );

      final tp = TextPainter(
        text: TextSpan(text: formattedVal, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftMargin - tp.width - 6, yPos - tp.height / 2));
    }

    // Draw subtle background pill tracks + 3D glossy bars
    final barCount = math.min(dates.length, values.length);
    if (barCount == 0) return;
    final slotWidth = chartWidth / barCount;
    final barWidth = math.min(slotWidth * 0.54, 26.0);
    final baseColor = barColors.isNotEmpty ? barColors.last : const Color(0xFF10B981);
    final topColor = barColors.length > 1 ? barColors.first : const Color(0xFF34D399);

    for (int i = 0; i < barCount; i++) {
      final x = leftMargin + (i * slotWidth) + (slotWidth - barWidth) / 2;

      // Subtle recessed pill track for balanced column rhythm
      final trackRRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, topMargin, barWidth, chartHeight),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      );
      canvas.drawRRect(
        trackRRect,
        Paint()..color = const Color(0xFFF1F5FD),
      );

      final val = values[i];
      if (val > 0) {
        final normalized = (val / effectiveMaxY).clamp(0.0, 1.0);
        final barHeight = math.max(6.0, normalized * chartHeight);
        final y = topMargin + chartHeight - barHeight;
        final rect = Rect.fromLTWH(x, y, barWidth, barHeight);
        final rrect = RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
          bottomLeft: const Radius.circular(3),
          bottomRight: const Radius.circular(3),
        );

        // Soft ambient glow shadow behind active bar
        canvas.drawRRect(
          rrect.shift(const Offset(0, 2.5)),
          Paint()
            ..color = baseColor.withValues(alpha: 0.28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5),
        );

        // Rich vertical glossy bar gradient
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: barColors.length >= 2
                  ? barColors
                  : [
                      Color.alphaBlend(Colors.white.withValues(alpha: 0.24), topColor),
                      baseColor,
                    ],
            ).createShader(rect),
        );

        // Glossy top-half specular sheen clipped inside bar
        canvas.save();
        canvas.clipRRect(rrect);
        final sheenRect = Rect.fromLTWH(x, y, barWidth, math.min(barHeight * 0.55, 28.0));
        canvas.drawRect(
          sheenRect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.42),
                Colors.white.withValues(alpha: 0.0),
              ],
            ).createShader(sheenRect),
        );
        // Thin vertical left-edge crystal highlight
        canvas.drawRect(
          Rect.fromLTWH(x + 2, y + 3, 2.5, math.max(0, barHeight - 6)),
          Paint()..color = Colors.white.withValues(alpha: 0.26),
        );
        canvas.restore();

        // Crisp subtle white inner rim
        canvas.drawRRect(
          rrect.deflate(0.6),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );

        // Crisp compact count label above active bar
        final countLabel = val == val.roundToDouble()
            ? '${val.round()}'
            : val.toStringAsFixed(1);
        final countTp = TextPainter(
          text: TextSpan(
            text: countLabel,
            style: TextStyle(
              fontFamily: AppTypography.fontHeading,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: baseColor,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final labelY = math.max(2.0, y - countTp.height - 3);
        countTp.paint(canvas, Offset(x + (barWidth - countTp.width) / 2, labelY));
      }

      // Draw X Label
      final tp = TextPainter(
        text: TextSpan(text: dates[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(leftMargin + (i * slotWidth) + (slotWidth - tp.width) / 2, size.height - tp.height),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AppBarChartPainter oldDelegate) {
    return oldDelegate.dates != dates ||
        oldDelegate.values != values ||
        oldDelegate.barColors != barColors ||
        oldDelegate.maxY != maxY;
  }
}

/// A centralized, reusable Bar Chart Card component tokenized with
/// [AppColors], [AppRadii], [AppShadows], and [AppTypography].
class AppBarChartCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color iconColor;
  final Color? iconBg;
  final Widget? trailingHeader;
  final List<String> dates;
  final List<double> values;
  final List<Color> barColors;
  final double? maxY;
  final List<double>? yLabels;
  final double chartHeight;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final String emptyText;

  const AppBarChartCard({
    super.key,
    required this.title,
    this.icon = Icons.people_alt_rounded,
    this.iconColor = const Color(0xFF3B82F6),
    this.iconBg,
    this.trailingHeader,
    this.dates = const [],
    this.values = const [],
    this.barColors = const [
      Color(0xFF34D399),
      Color(0xFF10B981),
    ],
    this.maxY,
    this.yLabels,
    this.chartHeight = 165,
    this.height = 260,
    this.padding,
    this.isLoading = false,
    this.emptyText = 'No user growth data in this period',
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
                          : AppBarChart(
                              dates: dates,
                              values: values,
                              height: chartHeight,
                              barColors: barColors,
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
                    AppBarChart(
                      dates: dates,
                      values: values,
                      height: chartHeight,
                      barColors: barColors,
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

