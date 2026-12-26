import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Modal bottom sheet displaying Contest Rules & Eligibility Guidelines.
/// Built using the centralized [AppBottomSheet] component from the Design System.
class TournamentRulesDialog extends StatelessWidget {
  const TournamentRulesDialog({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show(
      context: context,
      builder: (context) => const TournamentRulesDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      glossy: true,
      accentColor: const Color(0xFF7D22E8),
      showDragHandle: true,
      showCloseButton: false,
      header: _buildHeader(),
      bottomAction: AppButton(
        label: 'I Understand & Agree',
        onPressed: () => Navigator.of(context).pop(),
        variant: AppButtonVariant.primary,
        size: AppButtonSize.large,
        glossy: true,
        gradient: AppGlossyGradients.emerald,
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        fullWidth: true,
        height: 48,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRuleItem(
            number: '1',
            title: 'Eligibility & Entry',
            description:
                'Open to all verified registered users. Free contests require zero coins. Paid contests require the designated entry fee in Rankearn coins at the time of joining.',
          ),
          _buildRuleItem(
            number: '2',
            title: 'Scoring & Accuracy',
            description:
                'Each correct response awards standard question marks (+2). Incorrect responses incur negative marking (-0.66) as per exam standards. Ties are resolved by fastest completion time.',
          ),
          _buildRuleItem(
            number: '3',
            title: 'Single Official Attempt',
            description:
                'Only your first submitted attempt during the active contest window counts toward the All-India leaderboard ranking and reward distribution.',
          ),
          _buildRuleItem(
            number: '4',
            title: 'Fair Play & Anti-Cheat',
            description:
                'Switching tabs, minimizing the app, or abnormal background activity triggers automated warnings. Excessive violations result in immediate disqualification and forfeiture of prizes.',
          ),
          _buildRuleItem(
            number: '5',
            title: 'Prize Pool Distribution',
            description:
                'Official ranks are locked at contest completion. Winning coins and cash vouchers are credited automatically to your Rankearn wallet within 2 hours of results verification.',
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const GlossyIconPod(
          icon: Icons.gavel_rounded,
          gradient: AppGlossyGradients.purple,
          color: Color(0xFF7D22E8),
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
                'Contest Rules & Eligibility',
                style: AppTypography.bottomSheetTitle.copyWith(
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Fair play guidelines and reward criteria',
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

  Widget _buildRuleItem({
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 14,
        borderWidth: 1.4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: AppGlossyGradients.emerald,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppGlossyColors.navyBody,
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
