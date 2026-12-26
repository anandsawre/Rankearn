import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Navigation Shortcut Cards Tokenized with Centralized Design System
class TournamentShortcuts extends StatelessWidget {
  final bool isDesktop;
  final String activeShortcut; // 'all', 'my', 'leaderboard', 'rewards', 'rules'
  final ValueChanged<String> onShortcutTap;

  const TournamentShortcuts({
    super.key,
    required this.isDesktop,
    required this.activeShortcut,
    required this.onShortcutTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return Row(
        children: [
          Expanded(
            child: _buildDesktopPill(
              keyName: 'all',
              icon: Icons.emoji_events_rounded,
              label: 'All Contests',
            ),
          ),
          const SizedBox(width: AppSpacing.sm * 1.75),
          Expanded(
            child: _buildDesktopPill(
              keyName: 'my',
              icon: Icons.assignment_outlined,
              label: 'My Contests',
            ),
          ),
          const SizedBox(width: AppSpacing.sm * 1.75),
          Expanded(
            child: _buildDesktopPill(
              keyName: 'leaderboard',
              icon: Icons.bar_chart_rounded,
              label: 'Leaderboard',
            ),
          ),
          const SizedBox(width: AppSpacing.sm * 1.75),
          Expanded(
            child: _buildDesktopPill(
              keyName: 'rewards',
              icon: Icons.card_giftcard_rounded,
              label: 'Rewards',
            ),
          ),
          const SizedBox(width: AppSpacing.sm * 1.75),
          Expanded(
            child: _buildDesktopPill(
              keyName: 'rules',
              icon: Icons.info_outline_rounded,
              label: 'Rules & Eligibility',
            ),
          ),
        ],
      );
    }

    // Mobile: 4 Colored Pods (Row of 4 equal pods)
    return Row(
      children: [
        Expanded(
          child: _buildMobilePod(
            keyName: 'all',
            label: 'All\nContests',
            icon: Icons.emoji_events_rounded,
            bgColor: AppColors.contestShortcutPurpleBg,
            iconBgColor: AppColors.contestShortcutPurpleIcon,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildMobilePod(
            keyName: 'my',
            label: 'My\nContests',
            icon: Icons.assignment_outlined,
            bgColor: AppColors.contestShortcutPinkBg,
            iconBgColor: AppColors.contestShortcutPinkIcon,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildMobilePod(
            keyName: 'leaderboard',
            label: 'Leader\nboard',
            icon: Icons.bar_chart_rounded,
            bgColor: AppColors.contestShortcutGreenBg,
            iconBgColor: AppColors.contestShortcutGreenIcon,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildMobilePod(
            keyName: 'rules',
            label: 'Rules &\nRewards',
            icon: Icons.card_giftcard_rounded,
            bgColor: AppColors.contestShortcutAmberBg,
            iconBgColor: AppColors.contestShortcutAmberIcon,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopPill({
    required String keyName,
    required IconData icon,
    required String label,
  }) {
    final isSelected = activeShortcut == keyName;
    final accent = _accentForKey(keyName);

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.contestShortcut,
      child: InkWell(
        onTap: () => onShortcutTap(keyName),
        borderRadius: AppRadii.contestShortcut,
        child: Container(
          decoration: isSelected
              ? BoxDecoration(
                  gradient: AppGlossyGradients.purple,
                  borderRadius: AppRadii.contestShortcut,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 1.4,
                  ),
                  boxShadow: AppGlossyShadows.glow(
                    const Color(0xFF7D22E8),
                    blur: 12,
                    dy: 4,
                  ),
                )
              : AppGlossyDecorations.porcelainCard(
                  radius: 14,
                  borderWidth: 1.6,
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.45,
                    opacity: 0.36,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isSelected)
                        Icon(icon, size: 18, color: Colors.white)
                      else
                        GlossyIconPod(
                          icon: icon,
                          color: accent,
                          size: 24,
                          iconSize: 14,
                          radius: 7,
                          showShadow: false,
                        ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : AppGlossyColors.navyHeading,
                          ),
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

  Widget _buildMobilePod({
    required String keyName,
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color iconBgColor,
  }) {
    final isSelected = activeShortcut == keyName;

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.contestShortcut,
      child: InkWell(
        onTap: () => onShortcutTap(keyName),
        borderRadius: AppRadii.contestShortcut,
        child: Container(
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 16,
            accent: iconBgColor,
            borderWidth: isSelected ? 2.0 : 1.5,
            topAlpha: isSelected ? 40 : 24,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.42,
                    opacity: 0.36,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GlossyIconPod(
                        icon: icon,
                        color: iconBgColor,
                        size: 36,
                        iconSize: 19,
                        radius: 11,
                        showShadow: isSelected,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 10.8,
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                          height: 1.15,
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

  Color _accentForKey(String keyName) {
    switch (keyName) {
      case 'my':
        return const Color(0xFFEC4899);
      case 'leaderboard':
        return const Color(0xFF16A34A);
      case 'rewards':
        return const Color(0xFFF59E0B);
      case 'rules':
        return const Color(0xFF0677E8);
      default:
        return const Color(0xFF7D22E8);
    }
  }
}
