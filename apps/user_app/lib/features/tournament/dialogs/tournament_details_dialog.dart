import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

/// Modal bottom sheet displaying comprehensive Tournament details, prize breakdown & action CTA.
/// Built using the centralized [AppBottomSheet] component from the Design System.
class TournamentDetailsDialog extends StatelessWidget {
  final TestModel tournament;
  final bool isRegistered;
  final VoidCallback onParticipate;

  const TournamentDetailsDialog({
    super.key,
    required this.tournament,
    required this.isRegistered,
    required this.onParticipate,
  });

  static Future<void> show(
    BuildContext context, {
    required TestModel tournament,
    required bool isRegistered,
    required VoidCallback onParticipate,
  }) {
    return AppBottomSheet.show(
      context: context,
      builder: (context) => TournamentDetailsDialog(
        tournament: tournament,
        isRegistered: isRegistered,
        onParticipate: onParticipate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entryFee = tournament.entryFeeCoins;
    final isFree = entryFee == 0;
    final prizePoolNum = tournament.prizePoolInRupees > 0
        ? tournament.prizePoolInRupees.toInt()
        : 0;
    final prizeCoins = tournament.winningRewardCoins;
    final String prizePool;
    if (prizePoolNum > 0) {
      prizePool = '₹${AppFormatters.formatNumber(prizePoolNum)}';
    } else if (prizeCoins > 0) {
      prizePool = '$prizeCoins Coins';
    } else if (entryFee > 0) {
      prizePool = '₹${entryFee * 10}';
    } else {
      prizePool = 'Rewards Pool';
    }

    return AppBottomSheet(
      glossy: true,
      accentColor: const Color(0xFF7D22E8),
      showDragHandle: true,
      showCloseButton: false,
      header: _buildHeader(),
      bottomAction: Row(
        children: [
          Expanded(
            flex: 1,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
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
                    'Close',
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
              label: (tournament.isPast || tournament.status == 'completed')
                  ? 'View Results'
                  : (tournament.isUpcoming
                      ? (isRegistered
                          ? 'Registered (Starts ${tournament.datesFormatted.isNotEmpty ? tournament.datesFormatted : "Soon"})'
                          : 'Register Now')
                      : (isRegistered
                          ? 'Start Contest Quiz'
                          : 'Participate Now')),
              onPressed: () {
                Navigator.of(context).pop();
                onParticipate();
              },
              variant: AppButtonVariant.primary,
              size: AppButtonSize.large,
              glossy: true,
              gradient: (tournament.isPast || tournament.status == 'completed')
                  ? AppGlossyGradients.purple
                  : AppGlossyGradients.emerald,
              backgroundColor:
                  (tournament.isPast || tournament.status == 'completed')
                      ? const Color(0xFF7D22E8)
                      : const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              fullWidth: true,
              height: 48,
              borderRadius: BorderRadius.circular(14),
              leadingIcon: Icon(
                (tournament.isPast || tournament.status == 'completed')
                    ? Icons.leaderboard_rounded
                    : (tournament.isUpcoming
                        ? (isRegistered
                            ? Icons.check_circle_outline_rounded
                            : Icons.how_to_reg_rounded)
                        : (isRegistered
                            ? Icons.play_arrow_rounded
                            : Icons.how_to_reg_rounded)),
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Glossy Key Specs Grid
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 10,
            ),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 14,
              borderWidth: 1.4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.calendar_today_rounded,
                    iconColor: const Color(0xFF0677E8),
                    label: 'Window',
                    value: tournament.datesFormatted,
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppGlossyColors.divider,
                ),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.group_rounded,
                    iconColor: const Color(0xFF16A34A),
                    label: 'Participants',
                    value: '${tournament.totalParticipants}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppGlossyColors.divider,
                ),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.confirmation_number_rounded,
                    iconColor: isFree
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFF59E0B),
                    label: 'Entry Fee',
                    value: isFree ? 'Free Entry' : '₹$entryFee',
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: AppGlossyColors.divider,
                ),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    label: 'Prize Pool',
                    value: prizePool,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 2. Prize Pool Distribution
          const Row(
            children: [
              GlossyIconPod(
                icon: Icons.emoji_events_rounded,
                gradient: AppGlossyGradients.amber,
                color: Color(0xFFF59E0B),
                size: 26,
                iconSize: 15,
                radius: 8,
                showShadow: false,
              ),
              SizedBox(width: 8),
              Text(
                'Prize Pool Distribution',
                style: TextStyle(
                  fontSize: 15,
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
              children: _buildPrizeBreakdown(prizePoolNum, prizeCoins, entryFee),
            ),
          ),

          const SizedBox(height: 18),

          // 3. Test Structure
          const Row(
            children: [
              GlossyIconPod(
                icon: Icons.quiz_rounded,
                gradient: AppGlossyGradients.blue,
                color: Color(0xFF0677E8),
                size: 26,
                iconSize: 15,
                radius: 8,
                showShadow: false,
              ),
              SizedBox(width: 8),
              Text(
                'Contest Structure',
                style: TextStyle(
                  fontSize: 15,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBulletPoint(
                  'Total Questions',
                  '${tournament.totalQuestions > 0 ? tournament.totalQuestions : 30} MCQs',
                  icon: Icons.help_outline_rounded,
                  iconColor: const Color(0xFF0677E8),
                ),
                const SizedBox(height: 10),
                _buildBulletPoint(
                  'Duration',
                  '${tournament.durationMinutes} Minutes',
                  icon: Icons.timer_rounded,
                  iconColor: const Color(0xFF7D22E8),
                ),
                const SizedBox(height: 10),
                _buildBulletPoint(
                  'Marking Scheme',
                  '+2.0 for Correct, -0.66 for Incorrect',
                  icon: Icons.fact_check_rounded,
                  iconColor: const Color(0xFF16A34A),
                ),
                const SizedBox(height: 10),
                _buildBulletPoint(
                  'Languages Available',
                  'English & Hindi (Bilingual)',
                  icon: Icons.translate_rounded,
                  iconColor: const Color(0xFFF59E0B),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const GlossyIconPod(
          icon: Icons.emoji_events_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7D22E8),
          size: 48,
          iconSize: 26,
          radius: 14,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tournament.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      gradient: tournament.isLive
                          ? AppGlossyGradients.crimson
                          : (tournament.isUpcoming
                              ? AppGlossyGradients.purple
                              : AppGlossyGradients.glossyFromColor(
                                  const Color(0xFF64748B),
                                )),
                      borderRadius: AppRadii.borderPill,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (tournament.isLive) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          tournament.isLive
                              ? 'Running'
                              : (tournament.isUpcoming
                                  ? 'Upcoming'
                                  : 'Completed'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (tournament.category != null &&
                      tournament.category!.isNotEmpty)
                    Flexible(
                      child: Text(
                        tournament.category!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: icon,
          color: iconColor,
          size: 28,
          iconSize: 15,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            color: AppGlossyColors.navyBody,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppGlossyColors.navyHeading,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPrizeBreakdown(int rupees, int coins, int entryFee) {
    if (rupees > 0) {
      final r1 = (rupees * 0.50).round();
      final r2 = (rupees * 0.25).round();
      final r3 = (rupees * 0.15).round();
      final r4to10 = ((rupees * 0.10) / 7).round();
      return [
        _buildPrizeRow('Rank 1', AppFormatters.formatNumber(r1), const Color(0xFFF59E0B), icon: Icons.emoji_events_rounded, isFirst: true, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 2', AppFormatters.formatNumber(r2), const Color(0xFF7D22E8), icon: Icons.military_tech_rounded, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 3', AppFormatters.formatNumber(r3), const Color(0xFFB45309), icon: Icons.workspace_premium_rounded, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 4 - 10', '${AppFormatters.formatNumber(r4to10)} each', const Color(0xFF0677E8), icon: Icons.card_giftcard_rounded, showCoinIcon: true),
      ];
    } else if (coins > 0) {
      final c1 = (coins * 0.50).round();
      final c2 = (coins * 0.25).round();
      final c3 = (coins * 0.15).round();
      final c4to10 = ((coins * 0.10) / 7).round();
      return [
        _buildPrizeRow('Rank 1', '$c1 Coins', const Color(0xFFF59E0B), icon: Icons.emoji_events_rounded, isFirst: true, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 2', '$c2 Coins', const Color(0xFF7D22E8), icon: Icons.military_tech_rounded, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 3', '$c3 Coins', const Color(0xFFB45309), icon: Icons.workspace_premium_rounded, showCoinIcon: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 4 - 10', '$c4to10 Coins each', const Color(0xFF0677E8), icon: Icons.card_giftcard_rounded, showCoinIcon: true),
      ];
    } else {
      return [
        _buildPrizeRow('Rank 1', 'Gold E-Certificate + 500 Coins', const Color(0xFFF59E0B), icon: Icons.emoji_events_rounded, isFirst: true),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 2', 'Silver E-Certificate + 250 Coins', const Color(0xFF7D22E8), icon: Icons.military_tech_rounded),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 3', 'Bronze E-Certificate + 100 Coins', const Color(0xFFB45309), icon: Icons.workspace_premium_rounded),
        const Divider(color: AppGlossyColors.divider, height: 18),
        _buildPrizeRow('Rank 4 - 10', 'Merit Certificate + 50 Coins', const Color(0xFF0677E8), icon: Icons.card_giftcard_rounded),
      ];
    }
  }

  Widget _buildPrizeRow(
    String rank,
    String reward,
    Color rankColor, {
    required IconData icon,
    bool isFirst = false,
    bool showCoinIcon = false,
  }) {
    return Row(
      children: [
        GlossyIconPod(
          icon: icon,
          color: rankColor,
          size: 26,
          iconSize: 14,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 10),
        Text(
          rank,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isFirst ? FontWeight.w800 : FontWeight.w700,
            color: AppGlossyColors.navyHeading,
          ),
        ),
        const Spacer(),
        if (showCoinIcon) ...[
          const GlossyIconPod(
            icon: Icons.monetization_on_rounded,
            gradient: AppGlossyGradients.amber,
            color: Color(0xFFF59E0B),
            size: 18,
            iconSize: 11,
            circle: true,
            showShadow: false,
          ),
          const SizedBox(width: 5),
        ],
        Text(
          reward,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            color: isFirst
                ? const Color(0xFFD97706)
                : AppGlossyColors.navyHeading,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(
    String title,
    String val, {
    required IconData icon,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
          child: Text.rich(
            TextSpan(
              text: '$title: ',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppGlossyColors.navyBody,
              ),
              children: [
                TextSpan(
                  text: val,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
