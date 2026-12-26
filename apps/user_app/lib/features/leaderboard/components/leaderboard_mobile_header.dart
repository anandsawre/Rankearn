import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Compact Glossy Porcelain Mobile Header Strip (avoids duplicating the main AppHeader).
/// Displays a trophy GlossyIconPod, "Leaderboard" title, and scope dropdown pill.
class LeaderboardMobileHeader extends StatelessWidget {
  final LeaderboardScope selectedScope;
  final ValueChanged<LeaderboardScope> onScopeChanged;

  const LeaderboardMobileHeader({
    super.key,
    required this.selectedScope,
    required this.onScopeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: const Color(0xFF059669),
        borderWidth: 1.6,
        topAlpha: 26,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.30),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const GlossyIconPod(
                    icon: Icons.emoji_events_rounded,
                    gradient: AppGlossyGradients.amber,
                    color: Color(0xFFD97706),
                    size: 38,
                    iconSize: 21,
                    radius: 12,
                    showShadow: true,
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Leaderboard',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppGlossyColors.navyHeading,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Compete & climb the ranks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppGlossyColors.navyBody,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: AppGlossyDecorations.glossyButton(
                      color: const Color(0xFF00A864),
                      gradient: AppGlossyGradients.emerald,
                      radius: 18,
                      blur: 8,
                      dy: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: PopupMenuButton<LeaderboardScope>(
                      initialValue: selectedScope,
                      tooltip: 'Change Leaderboard Scope',
                      onSelected: onScopeChanged,
                      offset: const Offset(0, 34),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.borderMd,
                      ),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: LeaderboardScope.global,
                          child: Row(
                            children: [
                              Icon(
                                Icons.public_rounded,
                                color: AppColors.leaderboardGreen,
                                size: 16,
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Text(
                                'Global',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: LeaderboardScope.friends,
                          child: Row(
                            children: [
                              Icon(
                                Icons.people_alt_rounded,
                                color: AppColors.leaderboardBlue600,
                                size: 16,
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Text(
                                'Friends',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: LeaderboardScope.myState,
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: AppColors.leaderboardAmber500,
                                size: 16,
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Text(
                                'My State',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.public_rounded,
                            color: Color(0xFFFFF39C),
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            switch (selectedScope) {
                              LeaderboardScope.global => 'Global',
                              LeaderboardScope.friends => 'Friends',
                              LeaderboardScope.myState => 'My State',
                            },
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ],
                      ),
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
}
