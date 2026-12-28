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
  final double bottomSpacing;

  const AnswerOptionTile({
    super.key,
    required this.letter,
    required this.text,
    this.state = AnswerTileState.defaultState,
    this.onTap,
    this.bottomSpacing = 12.0,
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
        : BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFF7FAFF),
                Color(0xFFEEF4FF),
              ],
              stops: [0.0, 0.58, 1.0],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 1.8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1E2563EB),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
              BoxShadow(
                color: Color(0x0E1E3A8A),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          );

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Opacity(
        opacity: isDisabled ? 0.62 : 1.0,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: isDisabled ? null : onTap,
            borderRadius: BorderRadius.circular(18),
            hoverColor: const Color(0xFF0677E8).withValues(alpha: 0.05),
            splashColor: const Color(0xFF0677E8).withValues(alpha: 0.10),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64.0),
              decoration: tileDecoration,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(
                      child: GlossySheenOverlay(
                        heightFraction: 0.46,
                        opacity: 0.46,
                      ),
                    ),
                    // Crisp inner hairline rim on default porcelain tiles
                    if (accent == null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF60A5FA)
                                    .withValues(alpha: 0.22),
                                width: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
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
                                            Color(0xFFE3EEFF),
                                          ],
                                        )),
                              border: Border.all(
                                color: (isPositive || isIncorrect)
                                    ? Colors.white.withValues(alpha: 0.78)
                                    : const Color(0xFF93C5FD)
                                        .withValues(alpha: 0.65),
                                width: 1.4,
                              ),
                              boxShadow: (isPositive || isIncorrect)
                                  ? AppGlossyShadows.glow(
                                      accent!,
                                      blur: 8,
                                      dy: 2,
                                    )
                                  : const [
                                      BoxShadow(
                                        color: Color(0x1F2563EB),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                            ),
                            alignment: Alignment.center,
                            child: ClipOval(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.48,
                                      opacity: 0.44,
                                    ),
                                  ),
                                  Text(
                                    letter,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: (isPositive || isIncorrect)
                                          ? Colors.white
                                          : const Color(0xFF1D4ED8),
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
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
                          const SizedBox(width: 10),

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
