import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Responsive Statistics Cards Tokenized with Centralized Design System.
/// - Desktop: Single row of 4 cards.
/// - Mobile: Clean 2x2 grid displaying all 4 cards.
class TournamentStatsCards extends StatelessWidget {
  final bool isDesktop;
  final int activeCount;
  final int participationCount;
  final String myRank;
  final String totalRewards;

  const TournamentStatsCards({
    super.key,
    required this.isDesktop,
    required this.activeCount,
    required this.participationCount,
    required this.myRank,
    required this.totalRewards,
  });

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return Row(
        children: [
          Expanded(
            child: _buildDesktopCard(
              icon: Icons.emoji_events_rounded,
              iconBgColor: AppColors.contestCoinAmber,
              watermarkIcon: Icons.emoji_events_rounded,
              title: 'Active\nContests',
              value: activeCount.toString(),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: _buildDesktopCard(
              icon: Icons.people_alt_rounded,
              iconBgColor: AppColors.contestBlue,
              watermarkIcon: Icons.people_alt_rounded,
              title: 'My Participation',
              value: participationCount.toString(),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: _buildDesktopCard(
              icon: Icons.workspace_premium_rounded,
              iconBgColor: AppColors.contestPurple,
              watermarkIcon: Icons.workspace_premium_rounded,
              title: 'My Rank',
              value: myRank,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: _buildDesktopCard(
              icon: Icons.card_giftcard_rounded,
              iconBgColor: AppColors.contestActiveGreen,
              watermarkIcon: Icons.card_giftcard_rounded,
              title: 'Total Rewards',
              value: totalRewards,
            ),
          ),
        ],
      );
    }

    // Mobile: 2x2 Grid displaying all 4 cards
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMobileCard(
                icon: Icons.emoji_events_rounded,
                iconBgColor: AppColors.contestCoinAmber,
                title: 'Active Contests',
                value: activeCount.toString(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildMobileCard(
                icon: Icons.people_alt_rounded,
                iconBgColor: AppColors.contestBlue,
                title: 'My Participation',
                value: participationCount.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _buildMobileCard(
                icon: Icons.workspace_premium_rounded,
                iconBgColor: AppColors.contestPurple,
                title: 'My Rank',
                value: myRank,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildMobileCard(
                icon: Icons.card_giftcard_rounded,
                iconBgColor: AppColors.contestActiveGreen,
                title: 'Total Rewards',
                value: totalRewards,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopCard({
    required IconData icon,
    required Color iconBgColor,
    required IconData watermarkIcon,
    required String title,
    required String value,
  }) {
    final gradient = _glossyGradientForColor(iconBgColor);
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: iconBgColor,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.42,
                opacity: 0.36,
              ),
            ),
            // Background subtle watermark icon
            Positioned(
              right: -4,
              bottom: -6,
              child: Icon(
                watermarkIcon,
                size: 56,
                color: iconBgColor.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: gradient,
                    color: iconBgColor,
                    size: 46,
                    iconSize: 24,
                    radius: 13,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          style: AppTypography.contestStatLabel.copyWith(
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          style: AppTypography.contestStatValue.copyWith(
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileCard({
    required IconData icon,
    required Color iconBgColor,
    required String title,
    required String value,
  }) {
    final gradient = _glossyGradientForColor(iconBgColor);
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: iconBgColor,
        borderWidth: 1.6,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.44,
                opacity: 0.36,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
              child: Row(
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: gradient,
                    color: iconBgColor,
                    size: 36,
                    iconSize: 19,
                    radius: 11,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _glossyGradientForColor(Color base) {
    if (base == AppColors.contestCoinAmber) return AppGlossyGradients.amber;
    if (base == AppColors.contestBlue) return AppGlossyGradients.blue;
    if (base == AppColors.contestPurple) return AppGlossyGradients.purple;
    if (base == AppColors.contestActiveGreen) return AppGlossyGradients.emerald;
    return AppGlossyGradients.glossyFromColor(base);
  }
}
