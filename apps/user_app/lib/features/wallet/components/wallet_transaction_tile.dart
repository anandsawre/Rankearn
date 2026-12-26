import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'wallet_icons.dart';

/// Mobile Glossy Porcelain Transaction Card Tile
class WalletTransactionTile extends StatelessWidget {
  final WalletTransactionModel transaction;
  final VoidCallback? onTap;

  const WalletTransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = transaction.amount > 0 || transaction.type == 'earn';
    final isWithdrawal =
        transaction.category == 'withdrawal' || transaction.type == 'spend';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: isWithdrawal
            ? AppColors.walletErrorRed
            : const Color(0xFF059669),
        borderWidth: 1.4,
        topAlpha: 14,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildCategoryBadge(transaction),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      const SizedBox(height: 2.5),
                      Text(
                        _formatDateTime(transaction.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${isPositive ? '+ ' : '- '}${_formatCoins(transaction.amount.abs())} Coins',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: isWithdrawal
                            ? AppColors.walletErrorRed
                            : const Color(0xFF008C52),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Balance: ${_formatCoins(transaction.balanceAfter)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(WalletTransactionModel tx) {
    if (tx.category == 'withdrawal') {
      return Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: const Center(child: UpiIconBadge(size: 20)),
      );
    }

    final (icon, color, gradient) = switch (tx.category) {
      'quiz_reward' || 'tournament_prize' => (
        Icons.emoji_events_rounded,
        const Color(0xFF059669),
        AppGlossyGradients.emerald,
      ),
      'battle_win' || 'battle' => (
        Icons.sports_kabaddi_rounded,
        const Color(0xFF7D22E8),
        AppGlossyGradients.purple,
      ),
      'lucky_wheel_win' || 'spin' => (
        Icons.incomplete_circle_rounded,
        const Color(0xFFD97706),
        AppGlossyGradients.amber,
      ),
      'mock_test' || 'test_purchase' => (
        Icons.description_rounded,
        const Color(0xFF0677E8),
        AppGlossyGradients.blue,
      ),
      'referral' => (
        Icons.card_giftcard_rounded,
        const Color(0xFFD97706),
        AppGlossyGradients.amber,
      ),
      _ => (
        Icons.monetization_on_rounded,
        const Color(0xFF059669),
        AppGlossyGradients.emerald,
      ),
    };

    return GlossyIconPod(
      icon: icon,
      gradient: gradient,
      color: color,
      size: 38,
      iconSize: 20,
      circle: true,
      showShadow: true,
    );
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day;
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year, ${hour.toString().padLeft(2, '0')}:$minute $ampm';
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
