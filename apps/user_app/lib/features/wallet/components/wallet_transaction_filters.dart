import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

enum WalletFilterCategory {
  all('All Transactions'),
  earned('Earned'),
  withdrawals('Withdrawals'),
  rewards('Rewards'),
  offers('Offers');

  final String label;
  const WalletFilterCategory(this.label);
}

class WalletTransactionFilters extends StatelessWidget {
  final WalletFilterCategory activeFilter;
  final ValueChanged<WalletFilterCategory> onFilterSelected;
  final bool isDesktop;
  final bool showWithdrawals;

  const WalletTransactionFilters({
    super.key,
    required this.activeFilter,
    required this.onFilterSelected,
    this.isDesktop = true,
    this.showWithdrawals = true,
  });

  @override
  Widget build(BuildContext context) {
    var availableCategories = isDesktop
        ? WalletFilterCategory.values
        : [
            WalletFilterCategory.all,
            WalletFilterCategory.earned,
            WalletFilterCategory.withdrawals,
            WalletFilterCategory.rewards,
          ];

    if (!showWithdrawals) {
      availableCategories = availableCategories
          .where((c) => c != WalletFilterCategory.withdrawals)
          .toList();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: availableCategories.map((category) {
          final isSelected = activeFilter == category;

          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => onFilterSelected(category),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: isSelected
                      ? AppGlossyDecorations.glossyButton(
                          color: const Color(0xFF00A864),
                          gradient: AppGlossyGradients.emerald,
                          radius: 12,
                          blur: 8,
                          dy: 2,
                          borderOpacity: 0.60,
                        )
                      : BoxDecoration(
                          color: const Color(0xFFF3F6FD),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white,
                            width: 1.2,
                          ),
                        ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Stack(
                      children: [
                        if (isSelected)
                          const Positioned.fill(
                            child: GlossySheenOverlay(
                              heightFraction: 0.48,
                              opacity: 0.28,
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 15 : 12,
                            vertical: 7,
                          ),
                          child: Text(
                            category.label,
                            style: TextStyle(
                              fontSize: isDesktop ? 12.5 : 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : AppGlossyColors.navyBody,
                            ),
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
    );
  }
}
