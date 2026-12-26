import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'wallet_icons.dart';
import 'wallet_transaction_filters.dart';

/// Desktop Glossy Porcelain Full-Width Transaction Table Component
class WalletTransactionTable extends StatelessWidget {
  final List<WalletTransactionModel> transactions;
  final bool isLoading;
  final void Function(WalletTransactionModel)? onRowTap;
  final WalletFilterCategory? activeFilter;
  final ValueChanged<WalletFilterCategory>? onFilterSelected;
  final bool showWithdrawals;

  const WalletTransactionTable({
    super.key,
    required this.transactions,
    this.isLoading = false,
    this.onRowTap,
    this.activeFilter,
    this.onFilterSelected,
    this.showWithdrawals = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasFilters = activeFilter != null && onFilterSelected != null;

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF0677E8),
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Card Header with Glossy Icon Pod + Title + Filter Tabs
            if (hasFilters)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 640;
                    final filterWidget = WalletTransactionFilters(
                      activeFilter: activeFilter!,
                      onFilterSelected: onFilterSelected!,
                      isDesktop: true,
                      showWithdrawals: showWithdrawals,
                    );

                    final titleRow = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const GlossyIconPod(
                          icon: Icons.receipt_long_rounded,
                          gradient: AppGlossyGradients.blue,
                          color: Color(0xFF0677E8),
                          size: 30,
                          iconSize: 16,
                          radius: 9,
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'Transactions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            '${transactions.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyBody,
                            ),
                          ),
                        ),
                      ],
                    );

                    if (isWide) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          titleRow,
                          const SizedBox(width: 12),
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: filterWidget,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleRow,
                        const SizedBox(height: 12),
                        filterWidget,
                      ],
                    );
                  },
                ),
              ),

            // Table Column Headers
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FE),
                border: Border(
                  top: hasFilters
                      ? const BorderSide(
                          color: AppGlossyColors.divider,
                          width: 1,
                        )
                      : BorderSide.none,
                  bottom: const BorderSide(
                    color: AppGlossyColors.divider,
                    width: 1,
                  ),
                ),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text(
                      '#',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Type',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Date & Time',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      'Coins',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      'Balance',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading, Empty, or Table Rows
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.walletPrimaryGreen,
                  ),
                ),
              )
            else if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlossyIconPod(
                      icon: Icons.receipt_long_outlined,
                      gradient: AppGlossyGradients.blue,
                      color: Color(0xFF0677E8),
                      size: 52,
                      iconSize: 26,
                      circle: true,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No transactions in this category',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppGlossyColors.divider,
                ),
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  final isPositive = tx.amount > 0 || tx.type == 'earn';
                  final isWithdrawal =
                      tx.category == 'withdrawal' || tx.type == 'spend';

                  return InkWell(
                    onTap: () => onRowTap?.call(tx),
                    hoverColor: const Color(0xFFF3F7FF),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 36,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                _buildCategoryBadge(tx),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    tx.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              _getTxDescription(tx),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              _formatDateTime(tx.createdAt),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              '${isPositive ? '+ ' : '- '}${_formatCoins(tx.amount.abs())}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: isWithdrawal
                                    ? AppColors.walletErrorRed
                                    : const Color(0xFF008C52),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              _formatCoins(tx.balanceAfter),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppGlossyColors.navyHeading,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(WalletTransactionModel tx) {
    if (tx.category == 'withdrawal') {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        child: const Center(child: UpiIconBadge(size: 16)),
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
      'daily_login' => (
        Icons.verified_rounded,
        const Color(0xFFE11D48),
        AppGlossyGradients.crimson,
      ),
      'offer' || 'special' => (
        Icons.redeem_rounded,
        const Color(0xFFE11D48),
        AppGlossyGradients.crimson,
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
      size: 30,
      iconSize: 16,
      circle: true,
      showShadow: false,
    );
  }

  String _getTxDescription(WalletTransactionModel tx) {
    if (tx.referenceId != null && tx.referenceId!.isNotEmpty) {
      return tx.referenceId!;
    }
    return switch (tx.category) {
      'quiz_reward' => 'Completed Full Test (RRB)',
      'battle_win' => 'Won against Rohit',
      'lucky_wheel_win' => 'Daily Spin Reward',
      'mock_test' => 'Scored 80% in Mock Test',
      'referral' => 'Your friend joined',
      'withdrawal' => 'UPI: vikram@upi',
      'daily_login' => 'Login Bonus',
      'offer' => 'Special Event Reward',
      _ => 'Coin Activity',
    };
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
