import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Wide glossy purple "Spin Now | N Free Spin" CTA bar matching the 1600×700 design:
/// - Soft glowing outer halo rim
/// - Glossy purple gradient bar with upper glass sheen
/// - Left white circular play triangle button (#4F08AB)
/// - Crisp white "Spin Now" text + white vertical divider
/// - Right canary-yellow pill badge with dark navy remaining spins count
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
              ? '$spinsRemaining Free Spin'
              : (cooldownText ?? 'Cooldown'));

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;
        final barHeight = compact ? 58.0 : 64.0;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFF5E6FF),
                borderRadius: BorderRadius.circular((barHeight + 10) / 2),
                border: Border.all(color: Colors.white, width: 2.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x52530CA8),
                    blurRadius: 22,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(barHeight / 2),
                child: InkWell(
                  onTap: canSpin ? onSpin : null,
                  borderRadius: BorderRadius.circular(barHeight / 2),
                  child: Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      gradient: canSpin
                          ? const LinearGradient(
                              colors: [
                                Color(0xFF7312E6),
                                Color(0xFF8B1FF0),
                                Color(0xFF7814DF),
                                Color(0xFF600CC9),
                              ],
                              stops: [0.0, 0.32, 0.68, 1.0],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF94A3B8), Color(0xFF64748B)],
                            ),
                      borderRadius: BorderRadius.circular(barHeight / 2),
                      border: Border.all(
                        color: const Color(0xFFE8B8FF),
                        width: 1.6,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(barHeight / 2 - 1),
                      child: Stack(
                        children: [
                          const Positioned.fill(
                            child: GlossySheenOverlay(
                              heightFraction: 0.44,
                              opacity: 0.24,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 10 : 18,
                            ),
                            child: Center(
                              child: Row(
                                children: [
                                  // Left Play Circle
                                  Container(
                                    width: compact ? 38 : 44,
                                    height: compact ? 38 : 44,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0x33310D66),
                                          blurRadius: 8,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: isSpinning
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Color(0xFF600CC9)),
                                              ),
                                            )
                                          : Icon(
                                              Icons.play_arrow_rounded,
                                              color: canSpin
                                                  ? const Color(0xFF4F08AB)
                                                  : const Color(0xFF64748B),
                                              size: compact ? 26 : 30,
                                            ),
                                    ),
                                  ),
                                  SizedBox(width: compact ? 10 : 18),

                                  // "Spin Now" text
                                  Expanded(
                                    child: Text(
                                      isSpinning ? 'Good Luck!' : 'Spin Now',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: compact ? 19 : 24,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        shadows: const [
                                          Shadow(
                                            color: Color(0x662C0566),
                                            offset: Offset(0, 2),
                                            blurRadius: 2.5,
                                          ),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                  // Vertical divider
                                  Container(
                                    width: 1.6,
                                    height: compact ? 28 : 34,
                                    margin: EdgeInsets.symmetric(
                                      horizontal: compact ? 10 : 20,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.62,
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),

                                  // Canary-Yellow Free Spin Pill
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 13 : 20,
                                      vertical: compact ? 7 : 9,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: canSpin
                                          ? const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFFFFF35C),
                                                Color(0xFFFFCF12),
                                                Color(0xFFF59E00),
                                              ],
                                            )
                                          : const LinearGradient(
                                              colors: [
                                                Color(0xFFE2E8F0),
                                                Color(0xFFCBD5E1),
                                              ],
                                            ),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: canSpin
                                            ? const Color(0xFFFFF7B8)
                                            : Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      badgeLabel,
                                      style: TextStyle(
                                        color: canSpin
                                            ? const Color(0xFF140B42)
                                            : const Color(0xFF475569),
                                        fontSize: compact ? 13 : 16,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.2,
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
              ),
            ),
          ),
        );
      },
    );
  }
}
