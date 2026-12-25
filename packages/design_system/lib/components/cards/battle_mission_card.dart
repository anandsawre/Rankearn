import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import 'themed_card_background.dart';

/// Individual mission card for the "Daily Battle Mission" section.
class BattleMissionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final int currentProgress;
  final int targetProgress;
  final int rewardCoins;
  final bool isClaimed;
  final VoidCallback? onClaim;

  const BattleMissionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.currentProgress,
    required this.targetProgress,
    required this.rewardCoins,
    this.isClaimed = false,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = targetProgress > 0
        ? (currentProgress / targetProgress).clamp(0.0, 1.0)
        : 0.0;
    final isCompleted = currentProgress >= targetProgress;

    final effectiveAccent = isCompleted ? const Color(0xFF10B981) : iconColor;

    return ThemedCardBackground(
      accentColor: effectiveAccent,
      watermarkIcon: icon,
      watermarkSize: 40,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white, width: 1.8),
      boxShadow: AppGlossyShadows.accentedCard(effectiveAccent),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Top row: Icon box + Title & Progress counter
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlossyIconPod(
                icon: icon,
                color: effectiveAccent,
                size: 32,
                iconSize: 16,
                radius: 10,
                showShadow: false,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111A4B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$currentProgress/$targetProgress',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF566797),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 2. Progress Indicator Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? const Color(0xFF10B981) : iconColor,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 3. Bottom Row: Coin reward + optional Claim button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: Color(0xFFF59E0B),
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '+$rewardCoins Coins',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111A4B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isCompleted && !isClaimed && onClaim != null)
                GestureDetector(
                  onTap: onClaim,
                  child: Container(
                    decoration: AppGlossyDecorations.glossyButton(
                      color: const Color(0xFF10B981),
                      gradient: AppGlossyGradients.emerald,
                      radius: 10,
                      blur: 6,
                      dy: 2,
                      borderOpacity: 0.62,
                    ),
                    child: const ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(9)),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: GlossySheenOverlay(
                              heightFraction: 0.48,
                              opacity: 0.34,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            child: Text(
                              'Claim',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (isClaimed)
                const Text(
                  'Claimed ✓',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF10B981),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
