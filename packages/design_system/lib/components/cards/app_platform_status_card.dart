import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Data model for an individual service status row in [AppPlatformStatusCard].
class PlatformServiceItem {
  final String name;
  final String status;
  final bool isHealthy;

  const PlatformServiceItem({
    required this.name,
    this.status = 'Operational',
    this.isHealthy = true,
  });
}

/// Data model for platform health metrics (e.g. Uptime, Response Time, Last Updated).
class PlatformMetricItem {
  final IconData icon;
  final String label;
  final String value;

  const PlatformMetricItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// Centralized, theme-tokenized Platform Status Card Component.
///
/// Displays real-time operational status of backend services, health badge,
/// and infrastructure metrics (uptime, latency, last sync) with Rankearn design tokens.
class AppPlatformStatusCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final bool isAllOperational;
  final List<PlatformServiceItem> services;
  final List<PlatformMetricItem> metrics;
  final double? height;
  final bool fillHeight;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;

  const AppPlatformStatusCard({
    super.key,
    this.title = 'Platform Status',
    this.badgeText = 'Checking...',
    this.isAllOperational = true,
    this.services = const [],
    this.metrics = const [],
    this.height = 300,
    this.fillHeight = false,
    this.padding,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isExpandedMode = fillHeight || height != null;

    Widget content;
    if (isLoading && services.isEmpty) {
      content = const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
          ),
        ),
      );
    } else if (services.isEmpty && metrics.isEmpty) {
      content = Center(
        child: Text(
          'No telemetry checks available',
          style: TextStyle(
            fontFamily: AppTypography.fontHeading,
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      );
    } else {
      final servicesColumn = Column(
        mainAxisSize: MainAxisSize.min,
        children: services.map((svc) {
          final isHealthy = svc.isHealthy;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      GlossyIconPod(
                        icon: isHealthy ? Icons.check_rounded : Icons.priority_high_rounded,
                        gradient: isHealthy ? AppGlossyGradients.emerald : AppGlossyGradients.crimson,
                        color: isHealthy ? const Color(0xFF10B981) : const Color(0xFFE11D48),
                        size: 20,
                        iconSize: 12,
                        circle: true,
                        showShadow: false,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          svc.name,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  svc.status,
                  style: TextStyle(
                    fontFamily: AppTypography.fontHeading,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isHealthy ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: isExpandedMode ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (isExpandedMode)
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: servicesColumn,
              ),
            )
          else
            servicesColumn,
          if (metrics.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Divider(color: AppColors.borderSubtle, height: 1),
            ),
            ...metrics.map((metric) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            metric.icon,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              metric.label,
                              style: TextStyle(
                                fontFamily: AppTypography.fontHeading,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      metric.value,
                      style: TextStyle(
                        fontFamily: AppTypography.fontHeading,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      );
    }

    final statusAccent =
        isAllOperational ? const Color(0xFF10B981) : const Color(0xFFE11D48);
    return Container(
      height: height,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: statusAccent,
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
              padding: padding ?? const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: isExpandedMode ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  // ── Header Bar ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GlossyIconPod(
                              icon: isAllOperational
                                  ? Icons.verified_rounded
                                  : Icons.warning_amber_rounded,
                              gradient: isAllOperational
                                  ? AppGlossyGradients.emerald
                                  : AppGlossyGradients.crimson,
                              color: statusAccent,
                              size: 28,
                              iconSize: 15,
                              radius: 9,
                            ),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontHeading,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppGlossyColors.navyHeading,
                                  letterSpacing: -0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: isAllOperational
                                ? const [Color(0xFFFFFFFF), Color(0xFFD1FAE5)]
                                : const [Color(0xFFFFFFFF), Color(0xFFFFE4E6)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: statusAccent.withValues(alpha: 0.35),
                            width: 1.0,
                          ),
                          boxShadow: AppGlossyShadows.glow(
                            statusAccent,
                            blur: 5,
                            dy: 1.5,
                          ),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isAllOperational
                                ? const Color(0xFF047857)
                                : const Color(0xFFBE123C),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (isExpandedMode) Expanded(child: content) else content,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

