import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// TopRewardsCard matching the Rankearn Live Tests reference dashboard sidebar
/// powered by the centralized [glossy_theme.dart] tokens.
class TopRewardsCard extends StatelessWidget {
  final VoidCallback? onTap;
  final Function(String rewardType)? onRewardTap;

  const TopRewardsCard({super.key, this.onTap, this.onRewardTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFFF43F5E),
        topAlpha: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row: Glossy Pink Gift Icon + Title & Subtitle
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.card_giftcard_rounded,
                gradient: AppGlossyGradients.crimson,
                color: Color(0xFFF43F5E),
                size: 38,
                iconSize: 20,
                radius: 12,
                showShadow: false,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Top Rewards',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppGlossyColors.navyHeading,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Win exciting rewards in live tests!',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4 Glossy Porcelain Reward Tiles
          Row(
            children: [
              Expanded(
                child: _RewardTile(
                  icon: Icons.monetization_on_rounded,
                  accentColor: const Color(0xFFF59E0B),
                  gradient: AppGlossyGradients.amber,
                  label: 'Coins',
                  onTap: () => onRewardTap?.call('Coins'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RewardTile(
                  icon: Icons.emoji_events_rounded,
                  accentColor: const Color(0xFFEAB308),
                  gradient: AppGlossyGradients.amber,
                  label: 'Rank Badges',
                  onTap: () => onRewardTap?.call('Rank Badges'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RewardTile(
                  icon: Icons.description_rounded,
                  accentColor: const Color(0xFF2587F8),
                  gradient: AppGlossyGradients.blue,
                  label: 'Certificates',
                  onTap: () => onRewardTap?.call('Certificates'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RewardTile(
                  icon: Icons.card_giftcard_rounded,
                  accentColor: const Color(0xFFF43F5E),
                  gradient: AppGlossyGradients.crimson,
                  label: 'Exciting Prizes',
                  onTap: () => onRewardTap?.call('Exciting Prizes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RewardTile extends StatefulWidget {
  final IconData icon;
  final Color accentColor;
  final Gradient gradient;
  final String label;
  final VoidCallback onTap;

  const _RewardTile({
    required this.icon,
    required this.accentColor,
    required this.gradient,
    required this.label,
    required this.onTap,
  });

  @override
  State<_RewardTile> createState() => _RewardTileState();
}

class _RewardTileState extends State<_RewardTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 16,
            accent: widget.accentColor,
            borderWidth: 1.6,
            topAlpha: _hovering ? 40 : 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlossyIconPod(
                icon: widget.icon,
                gradient: widget.gradient,
                color: widget.accentColor,
                size: 36,
                iconSize: 19,
                radius: 11,
                showShadow: false,
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
