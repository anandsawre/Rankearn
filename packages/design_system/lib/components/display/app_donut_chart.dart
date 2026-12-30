import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Data model representing a single slice in the Donut Chart.
class DonutSlice {
  final String label;
  final double percentage;
  final Color color;
  final int? count;

  const DonutSlice({
    required this.label,
    required this.percentage,
    required this.color,
    this.count,
  });

  /// Factory helper to build from a record for backwards compatibility.
  factory DonutSlice.fromRecord(
    ({String name, double percentage, Color color}) record,
  ) {
    return DonutSlice(
      label: record.name,
      percentage: record.percentage,
      color: record.color,
    );
  }
}

/// A highly reusable, responsive Donut Chart with rounded pill segments,
/// center metric label, and side legend matching the Rankearn design system.
///
/// Features:
/// - Rounded pill-cap arcs (`StrokeCap.round`) by default
/// - Automatic responsive stroke width (22px large, 13.5px compact)
/// - Center metric count & "Total" label with comma formatting
/// - Side legend with circular dot indicator, label, and bold percentage
class AppDonutChart extends StatelessWidget {
  final List<DonutSlice> slices;
  final int totalCount;
  final String totalLabel;
  final double? chartSize;
  final double? strokeWidth;
  final StrokeCap strokeCap;
  final double gapAngle;
  final TextStyle? totalNumberStyle;
  final TextStyle? totalLabelStyle;
  final TextStyle? legendLabelStyle;
  final TextStyle? legendPercentageStyle;
  final double legendSpacing;
  final MainAxisAlignment legendAlignment;
  final bool fillHeight;

  const AppDonutChart({
    super.key,
    required this.slices,
    this.totalCount = 0,
    this.totalLabel = 'Total',
    this.chartSize,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.gapAngle = 0.035,
    this.totalNumberStyle,
    this.totalLabelStyle,
    this.legendLabelStyle,
    this.legendPercentageStyle,
    this.legendSpacing = 12.0,
    this.legendAlignment = MainAxisAlignment.center,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSize = chartSize ?? 92.0;
    final isLarge = effectiveSize >= 120.0;
    final effectiveStroke = strokeWidth ?? (isLarge ? 22.0 : 13.5);

    final donutVisual = SizedBox(
      width: effectiveSize,
      height: effectiveSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(effectiveSize, effectiveSize),
            painter: _DonutChartPainter(
              slices: slices,
              strokeWidth: effectiveStroke,
              strokeCap: strokeCap,
              gapAngle: gapAngle,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatNumber(totalCount),
                style:
                    totalNumberStyle ??
                    TextStyle(
                      fontFamily: AppTypography.fontHeading,
                      fontSize: isLarge ? 22 : 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
              ),
              Text(
                totalLabel,
                style:
                    totalLabelStyle ??
                    TextStyle(
                      fontFamily: AppTypography.fontHeading,
                      fontSize: isLarge ? 12 : 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );

    final roundedPcts = _largestRemainderPercentages(slices);
    final legendItems = slices.asMap().entries.map((entry) {
      final i = entry.key;
      final s = entry.value;
      final displayPct = roundedPcts[i];
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: isLarge ? 3.5 : 2.5,
        ),
        child: Row(
          children: [
            Container(
              width: isLarge ? 10 : 9,
              height: isLarge ? 10 : 9,
              decoration: BoxDecoration(
                gradient: AppGlossyGradients.glossyFromColor(s.color),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.0),
                boxShadow: AppGlossyShadows.glow(s.color, blur: 4, dy: 1.5),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                s.label,
                style:
                    legendLabelStyle ??
                    TextStyle(
                      fontFamily: AppTypography.fontHeading,
                      fontSize: isLarge ? 13 : 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              s.count != null
                  ? '$displayPct% (${_formatNumber(s.count!)})'
                  : '$displayPct%',
              style:
                  legendPercentageStyle ??
                  TextStyle(
                    fontFamily: AppTypography.fontHeading,
                    fontSize: isLarge ? 13 : 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
            ),
          ],
        ),
      );
    }).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        donutVisual,
        SizedBox(width: legendSpacing),
        Expanded(
          child: legendItems.isEmpty
              ? Center(
                  child: Text(
                    'No data available',
                    style: TextStyle(
                      fontFamily: AppTypography.fontHeading,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: legendItems,
                  ),
                ),
        ),
      ],
    );
  }

  static String _formatNumber(int n) {
    if (n >= 1000) {
      final s = n.toString();
      final len = s.length;
      final part1 = s.substring(0, len - 3);
      final part2 = s.substring(len - 3);
      return '$part1,$part2';
    }
    return n.toString();
  }
}

/// A card container wrapper around [AppDonutChart], featuring standard Rankearn borders,
/// elevation, circular header badge icon, and title.
class AppDonutChartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconBg;
  final List<DonutSlice> slices;
  final int totalCount;
  final String totalLabel;
  final double? height;
  final bool fillHeight;
  final double? chartSize;
  final double? strokeWidth;
  final StrokeCap strokeCap;
  final Widget? trailingHeader;
  final BorderRadius? iconRadius;
  final BoxShape iconShape;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;

  const AppDonutChartCard({
    super.key,
    required this.title,
    this.icon = Icons.pie_chart_rounded,
    this.iconBg = const Color(0xFF3B82F6),
    this.slices = const [],
    this.totalCount = 0,
    this.totalLabel = 'Total',
    this.height = 260,
    this.fillHeight = false,
    this.chartSize,
    this.strokeWidth,
    this.strokeCap = StrokeCap.round,
    this.trailingHeader,
    this.iconRadius,
    this.iconShape = BoxShape.circle,
    this.padding,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isExpandedMode = fillHeight || height != null;
    final effectivePadding = padding ??
        (height != null && height! >= 240
            ? const EdgeInsets.all(20)
            : const EdgeInsets.all(12));

    return Container(
      height: height,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: iconBg,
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
              padding: effectivePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: isExpandedMode ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  // Header Row with Glossy Badge Icon
                  Row(
                    children: [
                      GlossyIconPod(
                        icon: icon,
                        color: iconBg,
                        size: 28,
                        iconSize: 15,
                        circle: iconRadius == null && iconShape == BoxShape.circle,
                        radius: 9,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // ignore: use_null_aware_elements
                      if (trailingHeader != null) trailingHeader!,
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Donut Chart + Legend
                  if (isLoading && slices.isEmpty)
                    if (isExpandedMode)
                      const Expanded(
                        child: Center(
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
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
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
                  else if (isExpandedMode)
                    Expanded(
                      child: AppDonutChart(
                        slices: slices,
                        totalCount: totalCount,
                        totalLabel: totalLabel,
                        chartSize: chartSize,
                        strokeWidth: strokeWidth,
                        strokeCap: strokeCap,
                        fillHeight: true,
                      ),
                    )
                  else
                    AppDonutChart(
                      slices: slices,
                      totalCount: totalCount,
                      totalLabel: totalLabel,
                      chartSize: chartSize,
                      strokeWidth: strokeWidth,
                      strokeCap: strokeCap,
                      fillHeight: false,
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

/// Largest-remainder rounding so donut legend percentages sum cleanly to 100%.
List<int> _largestRemainderPercentages(List<DonutSlice> slices) {
  if (slices.isEmpty) return const [];
  final total = slices.fold<double>(0, (sum, s) => sum + math.max(0, s.percentage));
  if (total <= 0) return List<int>.filled(slices.length, 0);

  final exact = slices.map((s) => (math.max(0, s.percentage) / total) * 100.0).toList();
  final floored = exact.map((v) => v.floor()).toList();
  int remainder = 100 - floored.fold<int>(0, (sum, v) => sum + v);

  final indices = List<int>.generate(slices.length, (i) => i)
    ..sort((a, b) => (exact[b] - floored[b]).compareTo(exact[a] - floored[a]));

  for (int k = 0; k < indices.length && remainder > 0; k++, remainder--) {
    floored[indices[k]]++;
  }
  return floored;
}

class _DonutChartPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final double strokeWidth;
  final StrokeCap strokeCap;
  final double gapAngle;

  _DonutChartPainter({
    required this.slices,
    required this.strokeWidth,
    required this.strokeCap,
    required this.gapAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - (strokeWidth / 2);
    if (radius <= 0) return;

    final trackRect = Rect.fromCircle(center: center, radius: radius);

    final totalPct = slices.fold<double>(0, (sum, s) => sum + s.percentage);
    if (totalPct <= 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = AppColors.borderSubtle
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      return;
    }

    double startAngle = -math.pi / 2;
    for (final s in slices) {
      final sweepAngle = (s.percentage / totalPct) * (2 * math.pi) - gapAngle;

      if (sweepAngle > 0) {
        final drawStart = startAngle + (gapAngle / 2);
        final hsl = HSLColor.fromColor(s.color);
        final lighter = hsl
            .withLightness((hsl.lightness + 0.10).clamp(0.0, 0.90))
            .withSaturation((hsl.saturation + 0.06).clamp(0.0, 1.0))
            .toColor();
        final darker = hsl
            .withLightness((hsl.lightness - 0.10).clamp(0.08, 1.0))
            .toColor();

        // Exact GlossyIconPod colored glow shadow
        canvas.drawArc(
          trackRect,
          drawStart,
          sweepAngle,
          false,
          Paint()
            ..color = s.color.withValues(alpha: 0.34)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = strokeCap
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0),
        );

        // Exact GlossyIconPod rich vertical 3-stop gradient
        canvas.drawArc(
          trackRect,
          drawStart,
          sweepAngle,
          false,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [lighter, s.color, darker],
            ).createShader(trackRect)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = strokeCap,
        );

        // Crisp white outer bevel rim matching GlossyIconPod border
        canvas.drawArc(
          Rect.fromCircle(
            center: center,
            radius: radius + strokeWidth / 2 - 0.6,
          ),
          drawStart,
          sweepAngle,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..strokeCap = StrokeCap.round,
        );
      }

      startAngle += sweepAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}
