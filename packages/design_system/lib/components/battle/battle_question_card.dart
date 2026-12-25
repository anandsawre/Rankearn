import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// 1v1 Arena Glossy Porcelain Question Card & Round Stake Header Bar
class BattleQuestionCard extends StatelessWidget {
  final int currentRound;
  final int totalRounds;
  final int stakeCoins;
  final String subject;
  final int? timeLimitSeconds;
  final String questionText;
  final VoidCallback? onHintTap;
  final bool? isHindi;
  final ValueChanged<bool>? onLanguageChanged;

  const BattleQuestionCard({
    super.key,
    required this.currentRound,
    this.totalRounds = 5,
    required this.stakeCoins,
    this.subject = 'General Science',
    this.timeLimitSeconds = 12,
    required this.questionText,
    this.onHintTap,
    this.isHindi,
    this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentRound / totalRounds).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Round Info & Stake Row (Responsive, no overflow)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: Glossy bar chart pod + Round X of Y
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GlossyIconPod(
                    icon: Icons.bar_chart_rounded,
                    gradient: AppGlossyGradients.blue,
                    color: Color(0xFF0677E8),
                    size: 24,
                    iconSize: 14,
                    radius: 7,
                    showShadow: false,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Round $currentRound of $totalRounds',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: AppGlossyColors.navyHeading,
                        fontFamily: 'Inter',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right: Glossy Stake Pill + Language Toggle (EN / HI)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(5, 3.5, 9, 3.5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFFEF3C7)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.42),
                      width: 1.1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const GlossyIconPod(
                        icon: Icons.attach_money_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFF59E0B),
                        size: 18,
                        iconSize: 12,
                        circle: true,
                        showShadow: false,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Stake: $stakeCoins Coins',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF92400E),
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onLanguageChanged != null && isHindi != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppGlossyColors.divider,
                        width: 1.1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLangButton(
                          'EN',
                          !isHindi!,
                          () => onLanguageChanged!(false),
                        ),
                        _buildLangButton(
                          'HI',
                          isHindi!,
                          () => onLanguageChanged!(true),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 9),

        // Glossy Round Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 9,
            decoration: BoxDecoration(
              color: const Color(0xFFE5ECF7),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 0.8,
              ),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.emerald,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const GlossySheenOverlay(
                  heightFraction: 0.50,
                  opacity: 0.42,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 2. Glossy Porcelain Question Card Surface
        Container(
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 20,
            borderWidth: 1.8,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.36,
                    opacity: 0.32,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Glossy Amber Bulb Hint Icon Pod (Left of Question)
                      GestureDetector(
                        onTap: onHintTap,
                        child: const GlossyIconPod(
                          icon: Icons.lightbulb_rounded,
                          gradient: AppGlossyGradients.amber,
                          color: Color(0xFFF59E0B),
                          size: 40,
                          iconSize: 21,
                          circle: true,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Question Text
                      Expanded(
                        child: Text(
                          questionText,
                          style: const TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            height: 1.35,
                            letterSpacing: -0.2,
                            fontFamily: 'Inter',
                          ),
                        ),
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

  Widget _buildLangButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1E3A8A), Color(0xFF0E1B44)],
                )
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppGlossyColors.navyBody,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
