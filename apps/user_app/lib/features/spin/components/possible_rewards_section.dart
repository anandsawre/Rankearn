import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/spin_reward_model.dart';
import 'reward_art.dart';

/// Glossy porcelain bottom showcase of possible Lucky Wheel rewards.
class PossibleRewardsSection extends StatelessWidget {
  final List<SpinRewardItem> rewards;
  final ValueChanged<SpinRewardItem>? onRewardTap;

  const PossibleRewardsSection({
    super.key,
    this.rewards = const [],
    this.onRewardTap,
  });

  @override
  Widget build(BuildContext context) {
    if (rewards.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF059669),
        borderWidth: 2.0,
        topAlpha: 20,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.36, opacity: 0.26),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      GlossyIconPod(
                        icon: Icons.card_giftcard_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFD97706),
                        size: 30,
                        iconSize: 16,
                        radius: 9,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Possible Rewards',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 640;

                      if (isWide) {
                        return Row(
                          children: rewards.map((r) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: _buildRewardCard(r),
                              ),
                            );
                          }).toList(),
                        );
                      }

                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: rewards.map((r) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: SizedBox(
                                width: 76,
                                child: _buildRewardCard(r),
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardCard(SpinRewardItem item) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(
          item.accentColor,
          topAlpha: 28,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: item.accentColor.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 38,
                    height: 38,
                    child: RewardArtWidget(rewardId: item.id, size: 34),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                      letterSpacing: -0.2,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppGlossyColors.navyBody,
                      height: 1.15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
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
