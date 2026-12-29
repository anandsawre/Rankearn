import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Single Glossy Porcelain Wallet Summary Stat Card
class WalletSummaryCard extends StatelessWidget {
  final String title;
  final int coins;
  final Widget iconWidget;
  final Color? accentColor;
  final IconData? watermarkIcon;
  final bool showInfoIcon;
  final VoidCallback? onInfoTap;
  final Widget? trailing;

  const WalletSummaryCard({
    super.key,
    required this.title,
    required this.coins,
    required this.iconWidget,
    this.accentColor,
    this.watermarkIcon,
    this.showInfoIcon = false,
    this.onInfoTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final rupeeValue = (coins * 0.10).toStringAsFixed(2);
    final decoColor = accentColor ?? const Color(0xFF0677E8);

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: accentColor,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.28),
            ),
            // Home-tab matched decorative background (halo + arc + tilted watermark)
            Positioned(
              top: -20,
              right: -20,
              child: IgnorePointer(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: decoColor.withAlpha(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -30,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: decoColor.withAlpha(18),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            ),
            if (watermarkIcon != null)
              Positioned(
                right: trailing != null ? 16 : -2,
                bottom: -6,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -0.12,
                    child: Icon(
                      watermarkIcon,
                      size: 52,
                      color: decoColor.withAlpha(22),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  iconWidget,
                  const SizedBox(width: 11),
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
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        const SizedBox(height: 2.5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatCoins(coins),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppGlossyColors.navyHeading,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        InkWell(
                          onTap: onInfoTap,
                          borderRadius: BorderRadius.circular(4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '≈ ₹$rupeeValue',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppGlossyColors.navyBody,
                                  ),
                                ),
                              ),
                              if (showInfoIcon) ...[
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 13,
                                  color: AppGlossyColors.navyBody,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCoins(int amount) {
    if (amount >= 1000) {
      final s = amount.toString();
      final lastThree = s.substring(s.length - 3);
      final remaining = s.substring(0, s.length - 3);
      return '$remaining,$lastThree';
    }
    return amount.toString();
  }
}

/// 3-Card Glossy Summary Row for Desktop / Tablet
class DesktopWalletSummaryRow extends StatelessWidget {
  final int currentCoins;
  final int totalEarned;
  final int totalWithdrawn;
  final VoidCallback? onInfoTap;
  final VoidCallback? onBuyCoinsTap;

  const DesktopWalletSummaryRow({
    super.key,
    required this.currentCoins,
    required this.totalEarned,
    required this.totalWithdrawn,
    this.onInfoTap,
    this.onBuyCoinsTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 620;

        if (isSmall) {
          return Column(
            children: [
              _buildCoinsCard(),
              const SizedBox(height: 10),
              _buildEarnedCard(),
              const SizedBox(height: 10),
              _buildWithdrawnCard(),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: _buildCoinsCard()),
            const SizedBox(width: 14),
            Expanded(child: _buildEarnedCard()),
            const SizedBox(width: 14),
            Expanded(child: _buildWithdrawnCard()),
          ],
        );
      },
    );
  }

  Widget _buildCoinsCard() {
    return WalletSummaryCard(
      title: 'Total Coins',
      coins: currentCoins,
      accentColor: const Color(0xFFD97706),
      watermarkIcon: Icons.monetization_on_rounded,
      showInfoIcon: true,
      onInfoTap: onInfoTap,
      trailing: onBuyCoinsTap != null
          ? Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: onBuyCoinsTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: AppGlossyDecorations.glossyButton(
                    color: const Color(0xFF00A864),
                    gradient: AppGlossyGradients.emerald,
                    radius: 10,
                    blur: 8,
                    dy: 3,
                    borderOpacity: 0.60,
                  ),
                  child: const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(9)),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.30,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6.5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Add Coins',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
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
            )
          : null,
      iconWidget: const GlossyIconPod(
        icon: Icons.monetization_on_rounded,
        gradient: AppGlossyGradients.amber,
        color: Color(0xFFD97706),
        size: 46,
        iconSize: 25,
        circle: true,
        showShadow: true,
      ),
    );
  }

  Widget _buildEarnedCard() {
    return WalletSummaryCard(
      title: 'Total Earned',
      coins: totalEarned,
      accentColor: const Color(0xFF059669),
      watermarkIcon: Icons.card_giftcard_rounded,
      iconWidget: const GlossyIconPod(
        icon: Icons.card_giftcard_rounded,
        gradient: AppGlossyGradients.emerald,
        color: Color(0xFF059669),
        size: 46,
        iconSize: 24,
        radius: 14,
        showShadow: true,
      ),
    );
  }

  Widget _buildWithdrawnCard() {
    return WalletSummaryCard(
      title: 'Total Withdrawn',
      coins: totalWithdrawn,
      accentColor: const Color(0xFFE11D48),
      watermarkIcon: Icons.account_balance_wallet_rounded,
      iconWidget: const GlossyIconPod(
        icon: Icons.account_balance_wallet_rounded,
        gradient: AppGlossyGradients.crimson,
        color: Color(0xFFE11D48),
        size: 46,
        iconSize: 24,
        radius: 14,
        showShadow: true,
      ),
    );
  }
}
