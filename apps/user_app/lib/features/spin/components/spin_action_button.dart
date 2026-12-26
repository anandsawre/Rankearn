import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Full-width glossy emerald "Spin Now" CTA button with top glass sheen,
/// gleaming circular play pod, and glossy amber free-spin badge.
class SpinActionButton extends StatelessWidget {
  final bool isSpinning;
  final int spinsRemaining;
  final VoidCallback? onSpin;
  final String? cooldownText;

  const SpinActionButton({
    super.key,
    required this.isSpinning,
    required this.spinsRemaining,
    required this.onSpin,
    this.cooldownText,
  });

  @override
  Widget build(BuildContext context) {
    final canSpin = !isSpinning && spinsRemaining > 0 && onSpin != null;

    final badgeLabel = isSpinning
        ? 'Spinning...'
        : (spinsRemaining > 0
              ? '$spinsRemaining Free Spin${spinsRemaining == 1 ? '' : 's'}'
              : (cooldownText ?? 'Cooldown'));

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(29),
      child: InkWell(
        onTap: canSpin ? onSpin : null,
        borderRadius: BorderRadius.circular(29),
        child: Container(
          width: double.infinity,
          height: 58,
          decoration: AppGlossyDecorations.glossyButton(
            color: canSpin ? const Color(0xFF009955) : const Color(0xFF64748B),
            gradient: canSpin
                ? const LinearGradient(
                    colors: [
                      Color(0xFF14DC84),
                      Color(0xFF00B268),
                      Color(0xFF00844E),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : const LinearGradient(
                    colors: [Color(0xFF94A3B8), Color(0xFF64748B)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
            radius: 29,
            blur: canSpin ? 16 : 8,
            dy: 5,
            borderOpacity: 0.65,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.30),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left: Gleaming Play Icon Pod + "Spin Now"
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.white, Color(0xFFE8FBF2)],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.14),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: isSpinning
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.3,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Color(0xFF009D5B),
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          Icons.play_arrow_rounded,
                                          color: canSpin
                                              ? const Color(0xFF00844E)
                                              : const Color(0xFF64748B),
                                          size: 23,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 11),
                              Flexible(
                                child: Text(
                                  isSpinning ? 'Good Luck!' : 'Spin Now',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.2,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x33004D2C),
                                        offset: Offset(0, 1.2),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Right: Glossy Amber Free Spin Pill
                        Container(
                          decoration: BoxDecoration(
                            gradient: canSpin
                                ? AppGlossyGradients.amber
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFE2E8F0),
                                      Color(0xFFCBD5E1),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.72),
                              width: 1.1,
                            ),
                            boxShadow: canSpin
                                ? AppGlossyShadows.glow(
                                    const Color(0xFFD97706),
                                    blur: 8,
                                    dy: 2,
                                  )
                                : null,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(19),
                            child: Stack(
                              children: [
                                if (canSpin)
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.48,
                                      opacity: 0.34,
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 6.5,
                                  ),
                                  child: Text(
                                    badgeLabel,
                                    style: TextStyle(
                                      color: canSpin
                                          ? const Color(0xFF4E2305)
                                          : const Color(0xFF475569),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
