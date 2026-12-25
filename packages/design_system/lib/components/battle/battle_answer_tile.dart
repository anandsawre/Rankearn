import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

enum AnswerTileState {
  defaultState,
  selected,
  submitted,
  correct,
  incorrect,
  disabled,
}

/// 1v1 Battle Glossy Porcelain Answer Option Tile
/// Features glossy letter badge (A/B/C/D), option text, and circular status indicator.
class AnswerOptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final AnswerTileState state;
  final VoidCallback? onTap;

  const AnswerOptionTile({
    super.key,
    required this.letter,
    required this.text,
    this.state = AnswerTileState.defaultState,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected =
        state == AnswerTileState.selected || state == AnswerTileState.submitted;
    final isCorrect = state == AnswerTileState.correct;
    final isIncorrect = state == AnswerTileState.incorrect;
    final isDisabled = state == AnswerTileState.disabled;

    final bool isPositive = isSelected || isCorrect;
    final Color? accent = isPositive
        ? const Color(0xFF16A34A)
        : (isIncorrect ? const Color(0xFFE11D48) : null);

    final BoxDecoration tileDecoration = accent != null
        ? BoxDecoration(
            gradient: AppGlossyGradients.tintedPorcelain(
              accent,
              topAlpha: isCorrect ? 38 : 28,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent, width: 2.0),
            boxShadow: AppGlossyShadows.accentedCard(accent),
          )
        : AppGlossyDecorations.porcelainCard(
            radius: 18,
            borderWidth: 1.6,
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Opacity(
        opacity: isDisabled ? 0.62 : 1.0,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: isDisabled ? null : onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62.0),
              decoration: tileDecoration,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(
                      child: GlossySheenOverlay(
                        heightFraction: 0.42,
                        opacity: 0.34,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // 1. Left Glossy Circular Letter Badge (A, B, C, D)
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isPositive
                                  ? AppGlossyGradients.emerald
                                  : (isIncorrect
                                      ? AppGlossyGradients.crimson
                                      : const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFFFFFFF),
                                            Color(0xFFEAF0FA),
                                          ],
                                        )),
                              border: Border.all(
                                color: (isPositive || isIncorrect)
                                    ? Colors.white.withValues(alpha: 0.72)
                                    : AppGlossyColors.divider,
                                width: 1.3,
                              ),
                              boxShadow: (isPositive || isIncorrect)
                                  ? AppGlossyShadows.glow(
                                      accent!,
                                      blur: 7,
                                      dy: 2,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              letter,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: (isPositive || isIncorrect)
                                    ? Colors.white
                                    : AppGlossyColors.navyHeading,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // 2. Answer Text
                          Expanded(
                            child: Text(
                              text,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: (isPositive || isIncorrect)
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                color: isPositive
                                    ? const Color(0xFF047857)
                                    : (isIncorrect
                                        ? const Color(0xFFBE123C)
                                        : AppGlossyColors.navyHeading),
                                fontFamily: 'Inter',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          // 3. Right Glossy Radio / Status Indicator
                          _buildRadioIndicator(
                            isSelected,
                            isCorrect,
                            isIncorrect,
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
      ),
    );
  }

  Widget _buildRadioIndicator(
    bool isSelected,
    bool isCorrect,
    bool isIncorrect,
  ) {
    if (isCorrect) {
      return const GlossyIconPod(
        icon: Icons.check_rounded,
        gradient: AppGlossyGradients.emerald,
        color: Color(0xFF16A34A),
        size: 26,
        iconSize: 16,
        circle: true,
        showShadow: false,
      );
    }
    if (isIncorrect) {
      return const GlossyIconPod(
        icon: Icons.close_rounded,
        gradient: AppGlossyGradients.crimson,
        color: Color(0xFFE11D48),
        size: 26,
        iconSize: 16,
        circle: true,
        showShadow: false,
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isSelected
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFEEF2FA)],
              ),
        border: Border.all(
          color: isSelected ? const Color(0xFF16A34A) : AppGlossyColors.divider,
          width: isSelected ? 2.2 : 1.6,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGlossyGradients.emerald,
              ),
            )
          : null,
    );
  }
}
