import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Glossy confirmation dialog when leaving an in-progress battle.
class BattleLeaveDialog extends StatelessWidget {
  final int entryFee;
  final VoidCallback onConfirmLeave;

  const BattleLeaveDialog({
    super.key,
    required this.entryFee,
    required this.onConfirmLeave,
  });

  static const Color _crimson = Color(0xFFE11D48);
  static const Color _emerald = Color(0xFF16A34A);
  static const Color _emeraldText = Color(0xFF047857);
  static const Color _amber = Color(0xFFF57C08);

  static Future<bool?> show(BuildContext context, {required int entryFee}) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Leave Battle',
      barrierColor: const Color(0x730F172A),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) => BattleLeaveDialog(
        entryFee: entryFee,
        onConfirmLeave: () => Navigator.of(ctx).pop(true),
      ),
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curve),
          child: FadeTransition(opacity: curve, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(26);
    final hasStake = entryFee > 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 26,
            accent: _crimson,
            borderWidth: 2.0,
            topAlpha: 22,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                // Top softbox glass specular sheen
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.36,
                    opacity: 0.52,
                  ),
                ),
                // Soft ambient crimson halo behind the top icon
                Positioned(
                  top: -42,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 170,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _crimson.withValues(alpha: 0.16),
                              _crimson.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Compact close button
                Positioned(
                  top: 14,
                  right: 14,
                  child: _GlossyCloseButton(
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ),
                // Main content
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 3D glossy warning medallion (with optical vertical centering for triangle icon)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _crimson.withValues(alpha: 0.10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.90),
                            width: 1.5,
                          ),
                        ),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: AppGlossyGradients.crimson,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 1.0,
                            ),
                            boxShadow: AppGlossyShadows.glow(
                              _crimson,
                              blur: 8,
                              dy: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Transform.translate(
                            offset: const Offset(0, -2.0),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Leave Battle?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 21,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: -0.3,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Are you sure you want to surrender?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                          height: 1.35,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Frosted stake warning callout
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFFF1F2), Color(0xFFFFFFFF)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _crimson.withValues(alpha: 0.20),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _crimson.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            GlossyIconPod(
                              icon: hasStake
                                  ? Icons.monetization_on_rounded
                                  : Icons.flag_rounded,
                              gradient: hasStake
                                  ? AppGlossyGradients.amber
                                  : AppGlossyGradients.crimson,
                              color: hasStake ? _amber : _crimson,
                              size: 34,
                              iconSize: 19,
                              circle: true,
                              showShadow: true,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: hasStake
                                  ? Text.rich(
                                      TextSpan(
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppGlossyColors.navyBody,
                                          height: 1.38,
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w500,
                                        ),
                                        children: [
                                          const TextSpan(
                                            text:
                                                'You will forfeit this match and lose your ',
                                          ),
                                          TextSpan(
                                            text: '$entryFee coins',
                                            style: const TextStyle(
                                              color: _crimson,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const TextSpan(text: ' stake.'),
                                        ],
                                      ),
                                    )
                                  : const Text(
                                      'You will forfeit this match and it will be recorded as a loss.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppGlossyColors.navyBody,
                                        height: 1.38,
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Equal-height glossy action buttons
                      Row(
                        children: [
                          Expanded(
                            child: _GlossyDialogActionButton(
                              label: 'Keep Playing',
                              onTap: () => Navigator.of(context).pop(false),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFDCFCE7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _emerald.withValues(alpha: 0.34),
                                  width: 1.3,
                                ),
                                boxShadow:
                                    AppGlossyShadows.accentedCard(_emerald),
                              ),
                              sheenOpacity: 0.44,
                              textColor: _emeraldText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlossyDialogActionButton(
                              label: 'Leave Match',
                              onTap: onConfirmLeave,
                              decoration: AppGlossyDecorations.glossyButton(
                                color: _crimson,
                                gradient: AppGlossyGradients.crimson,
                                radius: 14,
                                blur: 12,
                                dy: 4,
                                borderOpacity: 0.50,
                              ),
                              sheenOpacity: 0.34,
                              textColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _GlossyCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GlossyCloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
            ),
            border: Border.all(
              color: const Color(0xFFCBD5E1).withValues(alpha: 0.70),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.close_rounded,
            size: 16,
            color: Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

class _GlossyDialogActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final BoxDecoration decoration;
  final double sheenOpacity;
  final Color textColor;

  const _GlossyDialogActionButton({
    required this.label,
    required this.onTap,
    required this.decoration,
    required this.sheenOpacity,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final radius = decoration.borderRadius as BorderRadius? ??
        BorderRadius.circular(14);
    return DecoratedBox(
      decoration: decoration,
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: SizedBox(
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: sheenOpacity,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          letterSpacing: 0.1,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
