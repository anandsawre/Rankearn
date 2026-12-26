import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Quick Actions & Rewards sidebar card styled in glossy porcelain.
class QuickActionsRewardsCard extends StatelessWidget {
  final VoidCallback? onSpinWheel;
  final VoidCallback? onQuizBattle;

  const QuickActionsRewardsCard({
    super.key,
    this.onSpinWheel,
    this.onQuizBattle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossySectionHeader(
          icon: Icons.bolt_rounded,
          gradient: AppGlossyGradients.amber,
          accentColor: Color(0xFFF59E0B),
          title: 'Quick Actions & Rewards',
        ),
        const SizedBox(height: 12),

        _buildActionTile(
          title: 'Spin Lucky Wheel',
          subtitle: 'Win up to 500 Coins today',
          accentColor: const Color(0xFFF59E0B),
          iconWidget: _buildRainbowWheelIcon(),
          onTap: onSpinWheel,
        ),
        const SizedBox(height: 10),

        _buildActionTile(
          title: '1v1 Quiz Battle',
          subtitle: 'Challenge live aspirants now',
          accentColor: const Color(0xFF8B5CF6),
          iconWidget: const GlossyIconPod(
            icon: Icons.sports_esports_rounded,
            gradient: AppGlossyGradients.purple,
            color: Color(0xFF8B5CF6),
            size: 42,
            iconSize: 22,
            radius: 13,
            showShadow: true,
          ),
          onTap: onQuizBattle,
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required Color accentColor,
    required Widget iconWidget,
    required VoidCallback? onTap,
  }) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: accentColor,
        borderWidth: 1.8,
        topAlpha: 26,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                iconWidget,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGlossyGradients.glossyFromColor(accentColor),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.78),
                      width: 1.1,
                    ),
                    boxShadow: AppGlossyShadows.glow(
                      accentColor,
                      blur: 6,
                      dy: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRainbowWheelIcon() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.0),
        gradient: const SweepGradient(
          colors: [
            Color(0xFFEF4444),
            Color(0xFFF59E0B),
            Color(0xFF10B981),
            Color(0xFF06B6D4),
            Color(0xFF3B82F6),
            Color(0xFF8B5CF6),
            Color(0xFFEC4899),
            Color(0xFFEF4444),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.36),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: const Center(
            child: Icon(
              Icons.stars_rounded,
              color: Color(0xFFF59E0B),
              size: 13,
            ),
          ),
        ),
      ),
    );
  }
}
