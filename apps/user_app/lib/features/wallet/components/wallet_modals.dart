import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'buy_coins_modal.dart';

class WalletModals {
  WalletModals._();

  /// "Buy Coins / Top-up" Modal Dialog / BottomSheet
  static void showBuyCoinsModal(
    BuildContext context, {
    required UserProfile profile,
    VoidCallback? onTopUpSubmitted,
  }) {
    BuyCoinsModal.show(
      context,
      profile: profile,
      onTopUpSubmitted: onTopUpSubmitted,
    );
  }

  /// "How It Works" Glossy Porcelain Dialog
  static void showHowItWorksDialog(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'How Wallet Works',
        subtitle: 'Everything about earning & withdrawing coins',
        leadingIcon: const GlossyIconPod(
          icon: Icons.help_outline_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF059669),
          size: 38,
          iconSize: 20,
          radius: 12,
        ),
        accentColor: const Color(0xFF059669),
        glossy: true,
        bottomAction: _glossyCta(
          label: 'Got It',
          gradient: AppGlossyGradients.emerald,
          glowColor: const Color(0xFF059669),
          onTap: () => Navigator.pop(ctx),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _HowItWorksRow(
              icon: Icons.monetization_on_rounded,
              color: Color(0xFFD97706),
              gradient: AppGlossyGradients.amber,
              title: 'Coin Value & Rate',
              description:
                  '1 Coin = ₹0.10 INR. 1,000 Coins equal ₹100 real money withdrawable directly to your UPI ID.',
            ),
            SizedBox(height: 12),
            _HowItWorksRow(
              icon: Icons.military_tech_rounded,
              color: Color(0xFF059669),
              gradient: AppGlossyGradients.emerald,
              title: 'How to Earn Coins',
              description:
                  'Score top ranks in Full Mock Tests, win 1v1 Battle Arenas, spin the daily lucky wheel, and complete daily study tasks.',
            ),
            SizedBox(height: 12),
            _HowItWorksRow(
              icon: Icons.account_balance_rounded,
              color: Color(0xFF0677E8),
              gradient: AppGlossyGradients.blue,
              title: 'Fast UPI Withdrawals',
              description:
                  'Minimum withdrawal is 1,000 Coins (₹100). Payouts are credited directly to your bank account via UPI within 24 hours.',
            ),
            SizedBox(height: 12),
            _HowItWorksRow(
              icon: Icons.card_giftcard_rounded,
              color: Color(0xFF7D22E8),
              gradient: AppGlossyGradients.purple,
              title: 'Referral Rewards',
              description:
                  'Invite friends using your unique referral code. Earn 200 coins immediately once your friend joins!',
            ),
          ],
        ),
      ),
    );
  }

  /// Refer & Earn Glossy BottomSheet
  static void showReferralModal(
    BuildContext context, {
    required String referralCode,
  }) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Invite Friends & Earn',
        subtitle: 'Earn 200 Coins per successful registration',
        leadingIcon: const GlossyIconPod(
          icon: Icons.card_giftcard_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7D22E8),
          size: 38,
          iconSize: 20,
          radius: 12,
        ),
        accentColor: const Color(0xFF7D22E8),
        glossy: true,
        bottomAction: _glossyCta(
          label: 'Share Invite Link',
          icon: Icons.share_rounded,
          gradient: AppGlossyGradients.emerald,
          glowColor: const Color(0xFF059669),
          onTap: () {
            Clipboard.setData(
              ClipboardData(
                text:
                    'Join Rankearn using my referral code $referralCode and earn coins to win cash prizes! https://rankearn.in/join?ref=$referralCode',
              ),
            );
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Referral link copied to clipboard!'),
                backgroundColor: Color(0xFF7D22E8),
              ),
            );
          },
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Share your unique code with fellow aspirants. Earn 200 Coins once they sign up!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppGlossyColors.navyBody,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: AppGlossyDecorations.porcelainCard(
                radius: 16,
                accent: const Color(0xFF7D22E8),
                borderWidth: 1.6,
                topAlpha: 22,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR REFERRAL CODE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyBody,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        referralCode,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF6D28D9),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: referralCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Referral code copied to clipboard!'),
                            backgroundColor: Color(0xFF7D22E8),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        decoration: AppGlossyDecorations.glossyButton(
                          color: const Color(0xFF7D22E8),
                          gradient: AppGlossyGradients.purple,
                          radius: 11,
                          blur: 8,
                          dy: 2,
                        ),
                        child: const ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.28,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.copy_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Copy',
                                      style: TextStyle(
                                        fontSize: 12,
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Redeem Offers & Coupons Glossy BottomSheet
  static void showRedeemOffersModal(
    BuildContext context, {
    required int userCoins,
  }) {
    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: 'Redeem Coin Rewards',
        subtitle: 'Available balance: $userCoins Coins',
        leadingIcon: const GlossyIconPod(
          icon: Icons.confirmation_number_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7D22E8),
          size: 38,
          iconSize: 20,
          radius: 12,
        ),
        accentColor: const Color(0xFF7D22E8),
        glossy: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOfferTile(
              ctx,
              rootContext: context,
              title: 'BPSC Prelims Mock Series Pass',
              description: 'Unlock 15 Premium Full Mocks with solutions',
              coinsRequired: 500,
              userCoins: userCoins,
            ),
            const SizedBox(height: 12),
            _buildOfferTile(
              ctx,
              rootContext: context,
              title: 'Mega Contest Free Entry Pass',
              description: 'Enter any ₹50 prize league with zero cash',
              coinsRequired: 300,
              userCoins: userCoins,
            ),
            const SizedBox(height: 12),
            _buildOfferTile(
              ctx,
              rootContext: context,
              title: '1-Month Pro Subscription',
              description: 'Unlimited 1v1 battles & detailed analytics',
              coinsRequired: 1500,
              userCoins: userCoins,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildOfferTile(
    BuildContext sheetContext, {
    required BuildContext rootContext,
    required String title,
    required String description,
    required int coinsRequired,
    required int userCoins,
  }) {
    final canAfford = userCoins >= coinsRequired;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: const Color(0xFF7D22E8),
        borderWidth: 1.5,
        topAlpha: 18,
      ),
      child: Row(
        children: [
          const GlossyIconPod(
            icon: Icons.confirmation_number_rounded,
            gradient: AppGlossyGradients.purple,
            color: Color(0xFF7D22E8),
            size: 42,
            iconSize: 21,
            radius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                Navigator.pop(sheetContext);
                if (canAfford) {
                  ScaffoldMessenger.of(rootContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Offer redeemed successfully! $coinsRequired Coins used.',
                      ),
                      backgroundColor: AppColors.walletPrimaryGreen,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(rootContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Need $coinsRequired Coins to redeem this offer.',
                      ),
                      backgroundColor: AppColors.walletErrorRed,
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: canAfford
                    ? AppGlossyDecorations.glossyButton(
                        color: const Color(0xFF00A864),
                        gradient: AppGlossyGradients.emerald,
                        radius: 10,
                        blur: 8,
                        dy: 2,
                      )
                    : BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                child: Text(
                  '$coinsRequired Coins',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: canAfford ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Transaction Details Glossy BottomSheet
  static void showTransactionDetails(
    BuildContext context,
    WalletTransactionModel tx,
  ) {
    final isPositive = tx.amount > 0 || tx.type == 'earn';
    final accent = isPositive
        ? const Color(0xFF059669)
        : AppColors.walletErrorRed;

    AppBottomSheet.show(
      context: context,
      builder: (ctx) => AppBottomSheet(
        title: tx.title,
        subtitle: '${isPositive ? '+' : '-'}${tx.amount.abs()} Coins',
        leadingIcon: GlossyIconPod(
          icon: isPositive
              ? Icons.arrow_downward_rounded
              : Icons.arrow_upward_rounded,
          gradient: isPositive
              ? AppGlossyGradients.emerald
              : AppGlossyGradients.crimson,
          color: accent,
          size: 38,
          iconSize: 20,
          radius: 12,
        ),
        accentColor: accent,
        glossy: true,
        bottomAction: _glossyCta(
          label: 'Close',
          gradient: AppGlossyGradients.blue,
          glowColor: const Color(0xFF0677E8),
          onTap: () => Navigator.pop(ctx),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 16,
            accent: accent,
            borderWidth: 1.5,
            topAlpha: 14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow(
                'Transaction ID',
                tx.id,
                icon: Icons.receipt_long_rounded,
                iconGradient: AppGlossyGradients.blue,
                iconColor: const Color(0xFF0677E8),
              ),
              const SizedBox(height: 8),
              _detailRow(
                'Coins Change',
                '${isPositive ? "+" : "-"}${tx.amount.abs()} Coins',
                valueColor: accent,
                icon: isPositive
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                iconGradient: isPositive
                    ? AppGlossyGradients.emerald
                    : AppGlossyGradients.glossyFromColor(accent),
                iconColor: accent,
              ),
              const SizedBox(height: 8),
              _detailRow(
                'INR Value',
                '≈ ₹${(tx.amount.abs() * 0.10).toStringAsFixed(2)}',
                icon: Icons.currency_rupee_rounded,
                iconGradient: AppGlossyGradients.amber,
                iconColor: const Color(0xFFF59E0B),
              ),
              const SizedBox(height: 8),
              _detailRow(
                'Balance After',
                '${tx.balanceAfter} Coins',
                icon: Icons.account_balance_wallet_rounded,
                iconGradient: AppGlossyGradients.purple,
                iconColor: const Color(0xFF7C3AED),
              ),
              const SizedBox(height: 8),
              _detailRow(
                'Category',
                tx.category,
                icon: Icons.category_rounded,
                iconGradient: AppGlossyGradients.glossyFromColor(
                  const Color(0xFF0891B2),
                ),
                iconColor: const Color(0xFF0891B2),
              ),
              const SizedBox(height: 8),
              _detailRow(
                'Date & Time',
                tx.createdAt.toLocal().toString().split('.').first,
                icon: Icons.schedule_rounded,
                iconGradient: AppGlossyGradients.glossyFromColor(
                  const Color(0xFF475569),
                ),
                iconColor: const Color(0xFF475569),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    IconData? icon,
    Gradient? iconGradient,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1E293B),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            GlossyIconPod(
              icon: icon,
              gradient: iconGradient ?? AppGlossyGradients.blue,
              color: iconColor ?? const Color(0xFF0677E8),
              size: 28,
              iconSize: 15,
              radius: 9,
            ),
            const SizedBox(width: 10),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppGlossyColors.navyBody,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppGlossyColors.navyHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _glossyCta({
    required String label,
    IconData? icon,
    required Gradient gradient,
    required Color glowColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46,
          width: double.infinity,
          decoration: AppGlossyDecorations.glossyButton(
            color: glowColor,
            gradient: gradient,
            radius: 14,
            blur: 12,
            dy: 4,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.30,
                  ),
                ),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: Colors.white),
                        const SizedBox(width: 7),
                      ],
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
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
    );
  }
}

class _HowItWorksRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Gradient gradient;
  final String title;
  final String description;

  const _HowItWorksRow({
    required this.icon,
    required this.color,
    required this.gradient,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: color,
        borderWidth: 1.4,
        topAlpha: 18,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: gradient,
            color: color,
            size: 38,
            iconSize: 20,
            radius: 11,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppGlossyColors.navyBody,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
