import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Glossy Porcelain Leaderboard Filter Tabs (Desktop & Mobile).
class LeaderboardFilterTabs extends StatelessWidget {
  final LeaderboardScope selectedScope;
  final LeaderboardPeriod selectedPeriod;
  final ValueChanged<LeaderboardScope> onScopeChanged;
  final ValueChanged<LeaderboardPeriod> onPeriodChanged;
  final bool isDesktop;

  const LeaderboardFilterTabs({
    super.key,
    required this.selectedScope,
    required this.selectedPeriod,
    required this.onScopeChanged,
    required this.onPeriodChanged,
    this.isDesktop = true,
  });

  @override
  Widget build(BuildContext context) {
    return isDesktop ? _buildDesktopTabs() : _buildMobilePills();
  }

  Widget _buildDesktopTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildDesktopTabButton(
            label: 'Global',
            icon: Icons.public_rounded,
            isSelected: selectedScope == LeaderboardScope.global,
            onTap: () => onScopeChanged(LeaderboardScope.global),
          ),
          const SizedBox(width: AppSpacing.sm),
          _buildDesktopTabButton(
            label: 'Friends',
            icon: Icons.people_alt_rounded,
            isSelected: selectedScope == LeaderboardScope.friends,
            onTap: () => onScopeChanged(LeaderboardScope.friends),
          ),
          const SizedBox(width: AppSpacing.sm),
          _buildDesktopTabButton(
            label: 'Weekly',
            icon: Icons.calendar_today_rounded,
            isSelected: selectedPeriod == LeaderboardPeriod.weekly,
            onTap: () => onPeriodChanged(LeaderboardPeriod.weekly),
          ),
          const SizedBox(width: AppSpacing.sm),
          _buildDesktopTabButton(
            label: 'Monthly',
            icon: Icons.calendar_month_rounded,
            isSelected: selectedPeriod == LeaderboardPeriod.monthly,
            onTap: () => onPeriodChanged(LeaderboardPeriod.monthly),
          ),
          const SizedBox(width: AppSpacing.sm),
          _buildDesktopTabButton(
            label: 'All Time',
            icon: Icons.workspace_premium_rounded,
            isSelected: selectedPeriod == LeaderboardPeriod.allTime,
            onTap: () => onPeriodChanged(LeaderboardPeriod.allTime),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTabButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: isSelected
              ? AppGlossyDecorations.glossyButton(
                  color: const Color(0xFF00A864),
                  gradient: AppGlossyGradients.emerald,
                  radius: 12,
                  blur: 9,
                  dy: 2,
                  borderOpacity: 0.62,
                )
              : BoxDecoration(
                  color: const Color(0xFFF3F6FD),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 1.4),
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              children: [
                if (isSelected)
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.28,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8.5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: isSelected
                            ? Colors.white
                            : AppGlossyColors.navyBody,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppGlossyColors.navyHeading,
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w700,
                          fontFamilyFallback: AppTypography.fontFallbacks,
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
    );
  }

  Widget _buildMobilePills() {
    final pills = [
      (
        'All Time',
        selectedPeriod == LeaderboardPeriod.allTime &&
            selectedScope == LeaderboardScope.global,
        () {
          onScopeChanged(LeaderboardScope.global);
          onPeriodChanged(LeaderboardPeriod.allTime);
        },
      ),
      (
        'This Week',
        selectedPeriod == LeaderboardPeriod.weekly &&
            selectedScope == LeaderboardScope.global,
        () {
          onScopeChanged(LeaderboardScope.global);
          onPeriodChanged(LeaderboardPeriod.weekly);
        },
      ),
      (
        'This Month',
        selectedPeriod == LeaderboardPeriod.monthly &&
            selectedScope == LeaderboardScope.global,
        () {
          onScopeChanged(LeaderboardScope.global);
          onPeriodChanged(LeaderboardPeriod.monthly);
        },
      ),
      (
        'Friends',
        selectedScope == LeaderboardScope.friends,
        () => onScopeChanged(LeaderboardScope.friends),
      ),
    ];

    return Row(
      children: [
        for (int i = 0; i < pills.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(11),
              child: InkWell(
                onTap: pills[i].$3,
                borderRadius: BorderRadius.circular(11),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: pills[i].$2
                      ? AppGlossyDecorations.glossyButton(
                          color: const Color(0xFF00A864),
                          gradient: AppGlossyGradients.emerald,
                          radius: 11,
                          blur: 8,
                          dy: 2,
                        )
                      : BoxDecoration(
                          color: const Color(0xFFF3F6FD),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Colors.white, width: 1.2),
                        ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      children: [
                        if (pills[i].$2)
                          const Positioned.fill(
                            child: GlossySheenOverlay(
                              heightFraction: 0.48,
                              opacity: 0.28,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                          child: Center(
                            child: Text(
                              pills[i].$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: pills[i].$2
                                    ? Colors.white
                                    : AppGlossyColors.navyHeading,
                                fontSize: 11.5,
                                fontWeight: pills[i].$2
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                fontFamilyFallback: AppTypography.fontFallbacks,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
