import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Full-width Glossy Porcelain Daily Streak Banner:
/// - Flame glossy icon pod
/// - Real current streak count e.g. "0 Days" / "7 Days"
/// - Seven weekday indicators (Mon-Sun) with glossy emerald checkmarks & progress track
/// - Motivator section with glossy calendar icon and "Keep Learning!"
class ProfileStreakBanner extends StatelessWidget {
  final int streakDays;
  final int completedDays;
  final VoidCallback? onTap;

  const ProfileStreakBanner({
    super.key,
    this.streakDays = 0,
    this.completedDays = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final clampedCompleted = completedDays.clamp(0, 7);
    const accent = Color(0xFFF97316);

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            hoverColor: accent.withValues(alpha: 0.04),
            splashColor: accent.withValues(alpha: 0.10),
            child: Stack(
              children: [
                // Glossy dome sheen across top half
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.44,
                    opacity: 0.44,
                  ),
                ),
                // Soft warm orange halo glow on left behind flame pod
                Positioned(
                  left: -26,
                  top: -26,
                  child: IgnorePointer(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(alpha: 0.16),
                            accent.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Home-tab matched right halo + concentric arc ring
                Positioned(
                  top: -28,
                  right: -24,
                  child: IgnorePointer(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF8B5CF6).withAlpha(16),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -40,
                  right: -36,
                  child: IgnorePointer(
                    child: Container(
                      width: 122,
                      height: 122,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withAlpha(18),
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 800;

                      if (isNarrow) {
                        // Mobile/Tablet layout: Top row flame & streak + motivator, bottom row weekday dots
                        return Column(
                          children: [
                            Row(
                              children: [
                                _buildFlameIcon(),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                                        style: AppTypography.metricValue
                                            .copyWith(
                                          color: AppGlossyColors.navyHeading,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        'Current Streak',
                                        style: AppTypography.metricLabel
                                            .copyWith(
                                          color: AppGlossyColors.navyBody,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: _buildMotivator(compact: true),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(
                              height: 1,
                              color: Color(0xFFE2E8F0),
                            ),
                            const SizedBox(height: 12),
                            _buildWeekdayRow(weekdays, clampedCompleted),
                          ],
                        );
                      }

                      // Desktop layout: Single horizontal row
                      return Row(
                        children: [
                          // 1. Flame + Days Count
                          _buildFlameIcon(),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                                style: AppTypography.metricValue.copyWith(
                                  color: AppGlossyColors.navyHeading,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Current Streak',
                                style: AppTypography.metricLabel.copyWith(
                                  color: AppGlossyColors.navyBody,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 24),

                          // 2. 7-Day Indicators with glossy track
                          Expanded(
                            child: _buildWeekdayRow(weekdays, clampedCompleted),
                          ),
                          const SizedBox(width: 20),

                          // 3. Soft Hairline Vertical Divider
                          Container(
                            height: 40,
                            width: 1,
                            color: const Color(0xFFE2E8F0),
                          ),
                          const SizedBox(width: 20),

                          // 4. Motivator Section
                          _buildMotivator(compact: false),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3D Glossy Flame Icon Pod
  // ---------------------------------------------------------------------------
  Widget _buildFlameIcon() {
    return const GlossyIconPod(
      icon: Icons.local_fire_department_rounded,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFB224), Color(0xFFF97316), Color(0xFFC2410C)],
      ),
      color: Color(0xFFF97316),
      size: 46,
      iconSize: 26,
      circle: true,
      showShadow: true,
    );
  }

  // ---------------------------------------------------------------------------
  // Weekday Indicators with glossy progress track
  // ---------------------------------------------------------------------------
  Widget _buildWeekdayRow(List<String> weekdays, int clampedCompleted) {
    final activeFraction = clampedCompleted <= 1
        ? 0.0
        : ((clampedCompleted - 1) / (weekdays.length - 1)).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        const minWidth = 280.0;
        final targetWidth = constraints.maxWidth >= minWidth
            ? constraints.maxWidth
            : minWidth;

        final stackWidget = SizedBox(
          width: targetWidth,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Base inactive track
              Positioned(
                top: 12.5,
                left: 14,
                right: 14,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.centerLeft,
                  child: activeFraction > 0
                      ? FractionallySizedBox(
                          widthFactor: activeFraction,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppGlossyGradients.emerald,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x3010B981),
                                  blurRadius: 5,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
              ),

              // Dots & Day Labels
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(weekdays.length, (index) {
                  final isCompleted = index < clampedCompleted;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Circle Indicator (3D Glossy Emerald or Porcelain Pending)
                      isCompleted
                          ? const GlossyIconPod(
                              icon: Icons.check_rounded,
                              gradient: AppGlossyGradients.emerald,
                              color: Color(0xFF10B981),
                              size: 28,
                              iconSize: 16,
                              circle: true,
                              showShadow: true,
                            )
                          : Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFEDF2FA),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xFFD5DFEF),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                      const SizedBox(height: 5),

                      // Weekday label
                      Text(
                        weekdays[index],
                        style: AppTypography.metricLabel.copyWith(
                          fontWeight: isCompleted
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isCompleted
                              ? const Color(0xFF047857)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        );

        if (constraints.maxWidth < minWidth) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: stackWidget,
          );
        }

        return stackWidget;
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Motivator: Calendar + "Keep Learning! Maintain your streak"
  // ---------------------------------------------------------------------------
  Widget _buildMotivator({required bool compact}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossyIconPod(
          icon: Icons.calendar_month_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF8B5CF6),
          size: 40,
          iconSize: 21,
          radius: 12,
          showShadow: true,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Keep Learning!',
              style: AppTypography.captionBold.copyWith(
                color: AppGlossyColors.navyHeading,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'Maintain your streak',
              style: AppTypography.microTag.copyWith(
                color: AppGlossyColors.navyBody,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
