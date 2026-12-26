import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/spin_reward_model.dart';

/// Refined glossy porcelain "You Can Win" Prize Pool card:
/// - Clean integrated header with glowing amber trophy pod, title & "PRIZE POOL" badge
/// - Dynamic stacked reward rows with glossy icon pods, title + subtitle, and compact value pills
/// - Subtle porcelain surface sheen, crisp white bevel border, and soft purple-tinted shadow
class SpinYouCanWinCard extends StatelessWidget {
  final List<SpinRewardItem> rewards;
  final ValueChanged<String>? onPillTap;

  const SpinYouCanWinCard({
    super.key,
    required this.rewards,
    this.onPillTap,
  });

  ({String title, String badge}) _coinInfo() {
    final coinAmounts = rewards
        .where((r) => r.type == SpinRewardType.coins && r.coins > 0)
        .map((r) => r.coins)
        .toList()
      ..sort();
    if (coinAmounts.isEmpty) {
      return (title: 'Bonus Coins', badge: 'COINS');
    }
    if (coinAmounts.first == coinAmounts.last) {
      return (title: 'Bonus Coins', badge: '${coinAmounts.first}');
    }
    return (
      title: 'Bonus Coins',
      badge: '${coinAmounts.first}–${coinAmounts.last}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAttempt = rewards.any((r) => r.type == SpinRewardType.extraAttempt);
    final hasBooster = rewards.any((r) => r.type == SpinRewardType.rankBooster);
    final hasGift = rewards.any((r) => r.type == SpinRewardType.surpriseGift);
    final coin = _coinInfo();

    final items = <_RewardRowData>[
      _RewardRowData(
        title: coin.title,
        subtitle: 'Instant wallet credit',
        badge: coin.badge,
        accent: const Color(0xFFD97706),
        badgeBg: const Color(0xFFFEF3C7),
        badgeTextColor: const Color(0xFF92400E),
        icon: Icons.monetization_on_rounded,
        iconGradient: AppGlossyGradients.amber,
      ),
      if (hasAttempt || rewards.isEmpty)
        const _RewardRowData(
          title: 'Extra Attempt',
          subtitle: 'Bonus free spin pass',
          badge: '+1 PASS',
          accent: Color(0xFF7D22E8),
          badgeBg: Color(0xFFF3E8FF),
          badgeTextColor: Color(0xFF6B21A8),
          icon: Icons.bolt_rounded,
          iconGradient: AppGlossyGradients.purple,
        ),
      if (hasBooster || rewards.isEmpty)
        const _RewardRowData(
          title: 'Rank Booster',
          subtitle: '2× leaderboard points',
          badge: '2× PTS',
          accent: Color(0xFF0677E8),
          badgeBg: Color(0xFFE0F2FE),
          badgeTextColor: Color(0xFF075985),
          icon: Icons.workspace_premium_rounded,
          iconGradient: AppGlossyGradients.blue,
        ),
      if (hasGift || rewards.isEmpty)
        const _RewardRowData(
          title: 'Surprise Gift',
          subtitle: 'Mystery bonus reward',
          badge: 'MYSTERY',
          accent: Color(0xFFE11D48),
          badgeBg: Color(0xFFFFE4E6),
          badgeTextColor: Color(0xFF9F1239),
          icon: Icons.card_giftcard_rounded,
          iconGradient: AppGlossyGradients.crimson,
        ),
    ];

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 26,
        accent: const Color(0xFF7C1CF0),
        borderWidth: 2.0,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.28, opacity: 0.34),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Clean Integrated Glossy Purple Header Band
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF9333EA),
                        Color(0xFF7C1CF0),
                        Color(0xFF5B10C9),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.50,
                          opacity: 0.22,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x331E0648),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const GlossyIconPod(
                                icon: Icons.emoji_events_rounded,
                                gradient: AppGlossyGradients.amber,
                                color: Color(0xFFD97706),
                                size: 36,
                                iconSize: 20,
                                circle: true,
                                showShadow: false,
                              ),
                            ),
                            const SizedBox(width: 11),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'You Can Win',
                                    style: TextStyle(
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -0.3,
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(height: 1.5),
                                  Text(
                                    'Spin rewards & instant perks',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFE9D5FF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.36),
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                '${items.length} PRIZES',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Stacked Reward Rows
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < items.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _buildRow(items[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(_RewardRowData data) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPillTap == null ? null : () => onPillTap!(data.title),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.tintedPorcelain(
              data.accent,
              topAlpha: 22,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: data.accent.withValues(alpha: 0.10),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              GlossyIconPod(
                icon: data.icon,
                gradient: data.iconGradient,
                color: data.accent,
                size: 38,
                iconSize: 20,
                circle: true,
                showShadow: true,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyHeading,
                        letterSpacing: -0.2,
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      data.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                decoration: BoxDecoration(
                  color: data.badgeBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: data.accent.withValues(alpha: 0.22),
                    width: 1.0,
                  ),
                ),
                child: Text(
                  data.badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: data.badgeTextColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardRowData {
  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final Color badgeBg;
  final Color badgeTextColor;
  final IconData icon;
  final Gradient iconGradient;

  const _RewardRowData({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.icon,
    required this.iconGradient,
  });
}
