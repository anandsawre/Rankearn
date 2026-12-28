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
                    size: 26,
                    iconSize: 15,
                    radius: 8,
                  ),
                  const SizedBox(width: 8),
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
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFBEB), Color(0xFFFDE68A)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.50),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1FF59E0B),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.50,
                            opacity: 0.48,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(5, 3.5, 10, 3.5),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const GlossyIconPod(
                                icon: Icons.monetization_on_rounded,
                                gradient: AppGlossyGradients.amber,
                                color: Color(0xFFF59E0B),
                                size: 19,
                                iconSize: 13,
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
                      ],
                    ),
                  ),
                ),
                if (onLanguageChanged != null && isHindi != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFE7EEF9)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 1.4,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x181E3A8A),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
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
        Container(
          height: 11,
          decoration: BoxDecoration(
            color: const Color(0xFFE2EBF7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x141E3A8A),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppGlossyGradients.emerald,
                borderRadius: BorderRadius.circular(7),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4516A34A),
                    blurRadius: 7,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: const ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(7)),
                child: GlossySheenOverlay(
                  heightFraction: 0.50,
                  opacity: 0.48,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 2. Glossy Porcelain Question Card Surface
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFF6FAFF),
                Color(0xFFFDF5FF),
              ],
              stops: [0.0, 0.55, 1.0],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white,
              width: 2.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x223B82F6),
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
              BoxShadow(
                color: Color(0x121E3A8A),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Subtle glossy corner glow behind bulb
                Positioned(
                  left: -26,
                  top: -26,
                  child: IgnorePointer(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFBBF24).withValues(alpha: 0.16),
                            const Color(0xFFFBBF24).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Soft sky-violet right corner wash
                Positioned(
                  right: -30,
                  bottom: -36,
                  child: IgnorePointer(
                    child: Container(
                      width: 140,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF60A5FA).withValues(alpha: 0.14),
                            const Color(0xFF60A5FA).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.40,
                    opacity: 0.46,
                  ),
                ),
                // Crisp subtle inner hairline accent border
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF60A5FA).withValues(alpha: 0.22),
                          width: 1.0,
                        ),
                      ),
                    ),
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
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const GlossyIconPod(
                            icon: Icons.lightbulb_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: Color(0xFFF59E0B),
                            size: 38,
                            iconSize: 20,
                            circle: true,
                            showShadow: false,
                          ),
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
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          gradient: isSelected ? AppGlossyGradients.blue : null,
          borderRadius: BorderRadius.circular(7),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x380677E8),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppGlossyColors.navyBody,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
