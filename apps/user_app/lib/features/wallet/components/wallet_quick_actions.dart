import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

class QuickActionItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Gradient iconGradient;
  final VoidCallback onTap;

  const QuickActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconGradient,
    required this.onTap,
  });
}

List<QuickActionItem> _buildQuickActions({
  required VoidCallback onWithdraw,
  required VoidCallback onHistory,
  required VoidCallback onEarnMore,
  required VoidCallback onRedeem,
  VoidCallback? onAddCoins,
  required bool showWithdraw,
}) {
  return [
    if (onAddCoins != null)
      QuickActionItem(
        title: 'Add Coins',
        subtitle: 'Buy Packs',
        icon: Icons.add_circle_rounded,
        iconColor: const Color(0xFF059669),
        iconGradient: AppGlossyGradients.emerald,
        onTap: onAddCoins,
      ),
    if (showWithdraw)
      QuickActionItem(
        title: 'Withdraw',
        subtitle: 'To UPI',
        icon: Icons.account_balance_wallet_rounded,
        iconColor: const Color(0xFF059669),
        iconGradient: AppGlossyGradients.emerald,
        onTap: onWithdraw,
      ),
    QuickActionItem(
      title: 'History',
      subtitle: 'View all',
      icon: Icons.access_time_rounded,
      iconColor: const Color(0xFF0677E8),
      iconGradient: AppGlossyGradients.blue,
      onTap: onHistory,
    ),
    if (onAddCoins == null || !showWithdraw)
      QuickActionItem(
        title: 'Earn More',
        subtitle: 'Play & Earn',
        icon: Icons.card_giftcard_rounded,
        iconColor: const Color(0xFFD97706),
        iconGradient: AppGlossyGradients.amber,
        onTap: onEarnMore,
      ),
    QuickActionItem(
      title: 'Redeem',
      subtitle: 'Offers',
      icon: Icons.confirmation_number_rounded,
      iconColor: const Color(0xFF7D22E8),
      iconGradient: AppGlossyGradients.purple,
      onTap: onRedeem,
    ),
  ];
}

/// Mobile Glossy Porcelain Quick Actions Row (no duplicate Redeem!)
class MobileQuickActionsRow extends StatelessWidget {
  final VoidCallback onWithdraw;
  final VoidCallback onHistory;
  final VoidCallback onEarnMore;
  final VoidCallback onRedeem;
  final VoidCallback? onHowItWorks;
  final VoidCallback? onAddCoins;
  final bool showWithdraw;

  const MobileQuickActionsRow({
    super.key,
    required this.onWithdraw,
    required this.onHistory,
    required this.onEarnMore,
    required this.onRedeem,
    this.onHowItWorks,
    this.onAddCoins,
    this.showWithdraw = true,
  });

  @override
  Widget build(BuildContext context) {
    final items = _buildQuickActions(
      onWithdraw: onWithdraw,
      onHistory: onHistory,
      onEarnMore: onEarnMore,
      onRedeem: onRedeem,
      onAddCoins: onAddCoins,
      showWithdraw: showWithdraw,
    );

    return Row(
      children: items.map((item) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 16,
                    accent: item.iconColor,
                    borderWidth: 1.6,
                    topAlpha: 26,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.45,
                            opacity: 0.30,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 5,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GlossyIconPod(
                                  icon: item.icon,
                                  gradient: item.iconGradient,
                                  color: item.iconColor,
                                  size: 36,
                                  iconSize: 19,
                                  radius: 11,
                                  showShadow: true,
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppGlossyColors.navyHeading,
                                  ),
                                ),
                                const SizedBox(height: 1.5),
                                Text(
                                  item.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppGlossyColors.navyBody,
                                  ),
                                ),
                              ],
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
        );
      }).toList(),
    );
  }
}

/// Desktop Glossy Porcelain Quick Actions Card Container
class DesktopQuickActionsCard extends StatelessWidget {
  final VoidCallback onWithdraw;
  final VoidCallback onHistory;
  final VoidCallback onEarnMore;
  final VoidCallback onRedeem;
  final VoidCallback? onHowItWorks;
  final VoidCallback? onAddCoins;
  final bool showWithdraw;

  const DesktopQuickActionsCard({
    super.key,
    required this.onWithdraw,
    required this.onHistory,
    required this.onEarnMore,
    required this.onRedeem,
    this.onHowItWorks,
    this.onAddCoins,
    this.showWithdraw = true,
  });

  @override
  Widget build(BuildContext context) {
    final items = _buildQuickActions(
      onWithdraw: onWithdraw,
      onHistory: onHistory,
      onEarnMore: onEarnMore,
      onRedeem: onRedeem,
      onAddCoins: onAddCoins,
      showWithdraw: showWithdraw,
    );

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF2587F8),
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.36, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GlossySectionHeader(
                    icon: Icons.near_me_rounded,
                    gradient: AppGlossyGradients.blue,
                    accentColor: Color(0xFF2587F8),
                    title: 'Quick Actions',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: items.map((item) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: item.onTap,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 6,
                                ),
                                decoration: AppGlossyDecorations.porcelainCard(
                                  radius: 16,
                                  accent: item.iconColor,
                                  borderWidth: 1.6,
                                  topAlpha: 26,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GlossyIconPod(
                                      icon: item.icon,
                                      gradient: item.iconGradient,
                                      color: item.iconColor,
                                      size: 38,
                                      iconSize: 20,
                                      radius: 12,
                                      showShadow: true,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppGlossyColors.navyBody,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
