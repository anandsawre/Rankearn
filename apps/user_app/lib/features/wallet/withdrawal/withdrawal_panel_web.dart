import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../components/wallet_icons.dart';

class WithdrawalPreset {
  final int coins;
  final int rupees;

  const WithdrawalPreset({required this.coins, required this.rupees});
}

/// Web-Only Glossy Porcelain Withdrawal Panel with UPI conversion.
class WithdrawalPanel extends StatefulWidget {
  final int userCoins;
  final Future<bool> Function({
    required int coins,
    required double payoutAmount,
    required String upiId,
  }) onWithdraw;

  const WithdrawalPanel({
    super.key,
    required this.userCoins,
    required this.onWithdraw,
  });

  @override
  State<WithdrawalPanel> createState() => _WithdrawalPanelState();
}

class _WithdrawalPanelState extends State<WithdrawalPanel> {
  static const List<WithdrawalPreset> presets = [
    WithdrawalPreset(coins: 1000, rupees: 100),
    WithdrawalPreset(coins: 2500, rupees: 250),
    WithdrawalPreset(coins: 5000, rupees: 500),
    WithdrawalPreset(coins: 10000, rupees: 1000),
  ];

  late int _selectedCoins;
  final TextEditingController _upiController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedCoins = presets.first.coins;
  }

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  bool _isValidUpi(String upi) {
    final trimmed = upi.trim();
    if (trimmed.isEmpty) return false;
    final upiRegex = RegExp(r'^[\w.\-_]{2,256}@[\w]{2,64}$');
    return upiRegex.hasMatch(trimmed);
  }

  Future<void> _handleWithdraw() async {
    setState(() => _errorMessage = null);
    final upiId = _upiController.text.trim();

    if (!_isValidUpi(upiId)) {
      setState(
        () => _errorMessage = 'Please enter a valid UPI ID (e.g. yourname@upi)',
      );
      return;
    }

    if (widget.userCoins < _selectedCoins) {
      setState(
        () => _errorMessage =
            'Insufficient coins. You have ${widget.userCoins} coins, but $_selectedCoins are required.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final payout = _selectedCoins * 0.10;
    final success = await widget.onWithdraw(
      coins: _selectedCoins,
      payoutAmount: payout,
      upiId: upiId,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (success) {
      _upiController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF059669),
        borderWidth: 1.8,
        topAlpha: 20,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.34, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            UpiIconBadge(size: 28),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Withdraw to UPI',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                  SizedBox(height: 1),
                                  Text(
                                    'Convert your coins to real money',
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
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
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
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Presets 2x2 Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = (constraints.maxWidth - 10) / 2;

                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: presets.map((preset) {
                          final isSelected = _selectedCoins == preset.coins;
                          return Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _selectedCoins = preset.coins),
                              borderRadius: BorderRadius.circular(14),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: itemWidth,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                  horizontal: 8,
                                ),
                                decoration: isSelected
                                    ? AppGlossyDecorations.porcelainCard(
                                        radius: 14,
                                        accent: const Color(0xFF059669),
                                        borderWidth: 2.0,
                                        topAlpha: 42,
                                      )
                                    : BoxDecoration(
                                        color: const Color(0xFFF6F8FE),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.4,
                                        ),
                                      ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${_formatCoins(preset.coins)} Coins',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? const Color(0xFF007A43)
                                            : AppGlossyColors.navyBody,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '₹${preset.rupees}',
                                      style: TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w900,
                                        color: isSelected
                                            ? const Color(0xFF007A43)
                                            : AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // UPI ID Input Field
                  TextField(
                    controller: _upiController,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppGlossyColors.navyHeading,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter UPI ID (e.g. yourname@upi)',
                      hintStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppGlossyColors.navyBody,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.92),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 10),
                        child: UpiIconBadge(size: 18),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 42,
                        minHeight: 20,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _errorMessage != null
                              ? AppColors.walletErrorRed
                              : AppGlossyColors.divider,
                          width: 1.4,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _errorMessage != null
                              ? AppColors.walletErrorRed
                              : AppGlossyColors.divider,
                          width: 1.4,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.walletPrimaryGreen,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.walletErrorRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // Glossy Emerald Withdraw Now Button
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _isSubmitting ? null : _handleWithdraw,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: double.infinity,
                        height: 46,
                        decoration: AppGlossyDecorations.glossyButton(
                          color: const Color(0xFF00A864),
                          gradient: AppGlossyGradients.emerald,
                          radius: 14,
                          blur: 12,
                          dy: 4,
                          borderOpacity: 0.65,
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
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Withdraw Now',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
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
