import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

/// Daily Streak Card matching the Rankearn reference dashboard sidebar
class DailyStreakCard extends StatelessWidget {
  final int streakDays;
  final int completedDays;
  final List<String> days;
  final VoidCallback? onTap;

  final Color accentColor;

  const DailyStreakCard({
    super.key,
    this.streakDays = 7,
    this.completedDays = 5,
    this.days = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    this.onTap,
    this.accentColor = const Color(0xFFF97316),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.warmAmberCard(radius: 22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // 1. Soft Halo Glow in Top Right
            Positioned(
              top: -25,
              right: -25,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withAlpha(20),
                ),
              ),
            ),

            // 2. Concentric Arc Ring
            Positioned(
              top: -35,
              right: -35,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accentColor.withAlpha(18),
                    width: 1.0,
                  ),
                ),
              ),
            ),

            // 3. Faint Flame Watermark Icon in lower-right
            Positioned(
              right: 12,
              bottom: -10,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -0.12,
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    size: 68,
                    color: accentColor.withAlpha(20),
                  ),
                ),
              ),
            ),

            // 4. Foreground Content
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: AppRadii.borderLg,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Row: Flame Icon + Streak Details
                      Row(
                        children: [
                          // Glossy 3D Flame Pod
                          const GlossyIconPod(
                            icon: Icons.local_fire_department_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: Color(0xFFF57C08),
                            size: 48,
                            iconSize: 28,
                            circle: true,
                          ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily Streak',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$streakDays Days',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 7 Day Trackers Row (Mon - Sun)
              Row(
                children: List.generate(days.length, (index) {
                  final isCompleted = index < completedDays;
                  final dayLabel = days[index];

                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isCompleted
                                ? AppGlossyGradients.emerald
                                : null,
                            color: isCompleted
                                ? null
                                : Colors.white.withValues(alpha: 0.78),
                            border: Border.all(
                              color: isCompleted
                                  ? Colors.white.withValues(alpha: 0.6)
                                  : const Color(0xFFFCD34D).withValues(alpha: 0.6),
                              width: 1.0,
                            ),
                            boxShadow: isCompleted
                                ? AppGlossyShadows.glow(
                                    const Color(0xFF16870A),
                                    blur: 6,
                                    dy: 2,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          dayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isCompleted
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isCompleted
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    ),
          ],
        ),
      ),
    );
  }
}
