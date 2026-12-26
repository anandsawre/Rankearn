import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

/// Modal bottom sheet confirming entry & coin deduction for a tournament/contest.
/// Built using the centralized [AppBottomSheet] component from the Design System.
class TournamentJoinDialog extends StatelessWidget {
  final TestModel tournament;
  final int userCoins;

  const TournamentJoinDialog({
    super.key,
    required this.tournament,
    required this.userCoins,
  });

  static Future<bool?> show(
    BuildContext context, {
    required TestModel tournament,
    required int userCoins,
  }) {
    return AppBottomSheet.show<bool>(
      context: context,
      builder: (context) => TournamentJoinDialog(
        tournament: tournament,
        userCoins: userCoins,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entryFee = tournament.entryFeeCoins;
    final isFree = entryFee == 0;
    final isEnded = tournament.isPast || tournament.status == 'completed';
    final hasInsufficientCoins = !isFree && userCoins < entryFee;

    return AppBottomSheet(
      glossy: true,
      accentColor: isFree ? const Color(0xFF16A34A) : const Color(0xFFF59E0B),
      showDragHandle: true,
      showCloseButton: false,
      header: _buildHeader(isFree),
      bottomAction: Row(
        children: [
          Expanded(
            flex: 1,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(false),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppGlossyColors.divider,
                      width: 1.4,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: AppButton(
              label: isEnded
                  ? 'Contest Ended'
                  : (isFree
                      ? 'Confirm & Join'
                      : 'Pay $entryFee Coins & Join'),
              onPressed: (hasInsufficientCoins || isEnded)
                  ? null
                  : () => Navigator.of(context).pop(true),
              variant: AppButtonVariant.primary,
              size: AppButtonSize.large,
              glossy: true,
              gradient: AppGlossyGradients.emerald,
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              disabled: hasInsufficientCoins || isEnded,
              fullWidth: true,
              height: 48,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Glossy Contest Specs Container
          Container(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 14,
              borderWidth: 1.4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSpecPill(
                    icon: Icons.help_outline_rounded,
                    label: 'Questions',
                    value: '${tournament.totalQuestions > 0 ? tournament.totalQuestions : 10} Qs',
                    color: const Color(0xFF0677E8),
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppGlossyColors.divider,
                ),
                Expanded(
                  child: _buildSpecPill(
                    icon: Icons.timer_outlined,
                    label: 'Duration',
                    value: '${tournament.durationMinutes > 0 ? tournament.durationMinutes : 15} Mins',
                    color: const Color(0xFF7D22E8),
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppGlossyColors.divider,
                ),
                Expanded(
                  child: _buildSpecPill(
                    icon: Icons.emoji_events_outlined,
                    label: 'Prize Pool',
                    value: tournament.prizePoolInRupees > 0
                        ? '₹${tournament.prizePoolInRupees.toInt()}'
                        : '${tournament.winningRewardCoins > 0 ? tournament.winningRewardCoins : 1000} Coins',
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Fee & Balance Breakdown Card
          const Row(
            children: [
              GlossyIconPod(
                icon: Icons.account_balance_wallet_rounded,
                gradient: AppGlossyGradients.amber,
                color: Color(0xFFF59E0B),
                size: 26,
                iconSize: 15,
                radius: 8,
                showShadow: false,
              ),
              SizedBox(width: 8),
              Text(
                'Payment & Wallet Details',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 14,
              borderWidth: 1.4,
            ),
            child: Column(
              children: [
                _buildFeeRow(
                  icon: Icons.confirmation_number_rounded,
                  iconColor: isFree
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFF59E0B),
                  label: 'Contest Entry Fee',
                  value: isFree ? 'FREE (0 Coins)' : '$entryFee Coins',
                  valueColor: isFree
                      ? const Color(0xFF047857)
                      : AppGlossyColors.navyHeading,
                  isHighlight: true,
                ),
                const Divider(color: AppGlossyColors.divider, height: 18),
                _buildFeeRow(
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: const Color(0xFF0677E8),
                  label: 'Your Current Balance',
                  value: '$userCoins Coins',
                  valueColor: AppGlossyColors.navyBody,
                ),
                if (!isFree) ...[
                  const Divider(color: AppGlossyColors.divider, height: 18),
                  _buildFeeRow(
                    icon: Icons.savings_rounded,
                    iconColor: (userCoins >= entryFee)
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFE11D48),
                    label: 'Remaining Balance After Joining',
                    value:
                        '${(userCoins - entryFee).clamp(0, 999999999)} Coins',
                    valueColor: (userCoins >= entryFee)
                        ? const Color(0xFF047857)
                        : const Color(0xFFBE123C),
                    isBold: true,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 3. Status Note or Warning
          if (isEnded)
            _buildStatusBanner(
              accent: const Color(0xFFE11D48),
              gradient: AppGlossyGradients.crimson,
              icon: Icons.event_busy_rounded,
              text:
                  'This contest has already ended and is no longer open for registration.',
              textColor: const Color(0xFF9F1239),
            )
          else if (isFree)
            _buildStatusBanner(
              accent: const Color(0xFF16A34A),
              gradient: AppGlossyGradients.emerald,
              icon: Icons.check_rounded,
              text:
                  'Registration is completely FREE! Compete for the All-India leaderboard rank and prize pool.',
              textColor: const Color(0xFF065F46),
            )
          else if (hasInsufficientCoins)
            _buildStatusBanner(
              accent: const Color(0xFFE11D48),
              gradient: AppGlossyGradients.crimson,
              icon: Icons.error_outline_rounded,
              text:
                  'Insufficient coin balance! You need ${entryFee - userCoins} more coins to join. Earn coins or top up your wallet.',
              textColor: const Color(0xFF9F1239),
            )
          else
            _buildStatusBanner(
              accent: const Color(0xFF16A34A),
              gradient: AppGlossyGradients.emerald,
              icon: Icons.verified_user_rounded,
              text:
                  '$entryFee Coins will be securely deducted from your wallet upon confirmation.',
              textColor: const Color(0xFF065F46),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isFree) {
    return Row(
      children: [
        GlossyIconPod(
          icon: isFree
              ? Icons.celebration_rounded
              : Icons.monetization_on_rounded,
          gradient: isFree
              ? AppGlossyGradients.emerald
              : AppGlossyGradients.amber,
          color: isFree ? const Color(0xFF16A34A) : const Color(0xFFF59E0B),
          size: 46,
          iconSize: 23,
          radius: 13,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFree ? 'Join Free Contest' : 'Confirm Contest Entry',
                style: AppTypography.bottomSheetTitle.copyWith(
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                tournament.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bottomSheetSubtitle.copyWith(
                  color: AppGlossyColors.navyBody,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        GlossyIconPod(
          icon: icon,
          color: color,
          size: 28,
          iconSize: 15,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: AppGlossyColors.navyHeading,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppGlossyColors.navyBody,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBanner({
    required Color accent,
    required LinearGradient gradient,
    required IconData icon,
    required String text,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(accent, topAlpha: 30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.34),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: gradient,
            color: accent,
            size: 28,
            iconSize: 15,
            circle: true,
            showShadow: false,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                color: textColor,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeeRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
    bool isHighlight = false,
    bool isBold = false,
  }) {
    return Row(
      children: [
        GlossyIconPod(
          icon: icon,
          color: iconColor,
          size: 26,
          iconSize: 14,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: isBold
                  ? AppGlossyColors.navyHeading
                  : AppGlossyColors.navyBody,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 14.5 : 13.5,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
