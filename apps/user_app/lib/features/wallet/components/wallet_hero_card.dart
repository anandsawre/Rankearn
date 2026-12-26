import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'wallet_icons.dart';

/// Desktop Wallet Hero Banner (Glossy Emerald Porcelain)
class DesktopWalletHeroBanner extends StatelessWidget {
  final VoidCallback? onBuyCoinsTap;

  const DesktopWalletHeroBanner({super.key, this.onBuyCoinsTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.walletHeroGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF00B96B)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.34),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'My Wallet',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Your coins, earnings and rewards in one place.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        if (onBuyCoinsTap != null) ...[
                          const SizedBox(height: 14),
                          Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: onBuyCoinsTap,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                decoration: AppGlossyDecorations.glossyButton(
                                  color: const Color(0xFF00A864),
                                  gradient: AppGlossyGradients.emerald,
                                  radius: 14,
                                  blur: 12,
                                  dy: 4,
                                  borderOpacity: 0.65,
                                ),
                                child: const ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(13),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: GlossySheenOverlay(
                                          heightFraction: 0.48,
                                          opacity: 0.32,
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.add_circle_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                            SizedBox(width: 7),
                                            Text(
                                              'Buy / Top-up Coins',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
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
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const WalletIllustration(width: 150, height: 95),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mobile Wallet Hero Card & Header (Glossy Emerald Porcelain)
class MobileWalletHeroSection extends StatelessWidget {
  final int coins;
  final VoidCallback? onHowItWorksTap;
  final VoidCallback? onInfoTap;
  final VoidCallback? onBuyCoinsTap;
  final bool showWithdrawalInfo;

  const MobileWalletHeroSection({
    super.key,
    required this.coins,
    this.onHowItWorksTap,
    this.onInfoTap,
    this.onBuyCoinsTap,
    this.showWithdrawalInfo = true,
  });

  @override
  Widget build(BuildContext context) {
    final rupeeValue = (coins * 0.10).toStringAsFixed(2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Row with frosted glossy "How it works?" pill
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Wallet',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'View your coins, earnings and history',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppGlossyColors.navyBody,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onHowItWorksTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6.5,
                  ),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 20,
                    borderWidth: 1.5,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.help_outline_rounded,
                        size: 15,
                        color: AppColors.walletPrimaryGreen,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'How it works?',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Glossy Mint Total Coins Hero Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: AppColors.walletHeroGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2.0),
            boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF00B96B)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.34),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left side: Total Coins amount & INR value
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Total Coins',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const RankearnCurrencyCoin(size: 28),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _formatCoins(coins),
                                      style: const TextStyle(
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF007A43),
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            InkWell(
                              onTap: onInfoTap,
                              borderRadius: BorderRadius.circular(6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '≈ ₹$rupeeValue',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppGlossyColors.navyBody,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 13.5,
                                    color: AppGlossyColors.navyBody,
                                  ),
                                ],
                              ),
                            ),
                            if (onBuyCoinsTap != null) ...[
                              const SizedBox(height: 11),
                              Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                                child: InkWell(
                                  onTap: onBuyCoinsTap,
                                  borderRadius: BorderRadius.circular(11),
                                  child: Container(
                                    decoration:
                                        AppGlossyDecorations.glossyButton(
                                      color: const Color(0xFF00A864),
                                      gradient: AppGlossyGradients.emerald,
                                      radius: 11,
                                      blur: 9,
                                      dy: 3,
                                      borderOpacity: 0.62,
                                    ),
                                    child: const ClipRRect(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(10),
                                      ),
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
                                              horizontal: 13,
                                              vertical: 7.5,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.add_circle_rounded,
                                                  color: Colors.white,
                                                  size: 15,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  'Add Coins',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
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
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Right side: Coins illustration + Glossy Rate Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const MobileCoinsIllustration(size: 62),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppGlossyGradients.amber,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.78),
                                width: 1.0,
                              ),
                            ),
                            child: const Text(
                              '1 Coin = ₹0.10',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF4E2305),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            showWithdrawalInfo
                                ? 'Minimum withdrawal'
                                : 'Redeem for rewards',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppGlossyColors.navyBody,
                            ),
                          ),
                          Text(
                            showWithdrawalInfo
                                ? '1,000 Coins (₹100)'
                                : 'Unlock Test Series',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF007A43),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
