import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Category Filter Chips Tokenized with Centralized Design System
class TournamentFilterChips extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final int totalCount;

  const TournamentFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('all', 'All', null),
      ('running', 'Running', Icons.circle),
      ('upcoming', 'Upcoming', Icons.calendar_today_rounded),
      ('completed', 'Completed', Icons.check_rounded),
      ('free', 'Free Entry', Icons.confirmation_number_outlined),
      ('paid', 'Paid Entry', Icons.monetization_on_outlined),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Row(
        children: filters.map((f) {
          final isSelected = selectedFilter == f.$1;
          final isRunning = f.$1 == 'running';

          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Material(
              color: Colors.transparent,
              borderRadius: AppRadii.borderPill,
              child: InkWell(
                onTap: () => onFilterChanged(f.$1),
                borderRadius: AppRadii.borderPill,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? AppGlossyGradients.emerald
                        : AppGlossyGradients.porcelainSurface,
                    borderRadius: AppRadii.borderPill,
                    border: Border.all(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.65)
                          : Colors.white,
                      width: isSelected ? 1.3 : 1.4,
                    ),
                    boxShadow: isSelected
                        ? AppGlossyShadows.glow(
                            const Color(0xFF16A34A),
                            blur: 8,
                            dy: 2,
                          )
                        : const [
                            BoxShadow(
                              color: Color(0x142C3E78),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadii.borderPill,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.36,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7.5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isRunning) ...[
                                Container(
                                  width: 7.5,
                                  height: 7.5,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.contestBadgeRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ] else if (f.$3 != null) ...[
                                Icon(
                                  f.$3,
                                  size: 13.5,
                                  color: isSelected
                                      ? Colors.white
                                      : AppGlossyColors.navyBody,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                f.$2,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : AppGlossyColors.navyHeading,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
