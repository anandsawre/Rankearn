import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Glossy exit-confirmation modal.
///
/// Renders as a centered porcelain [Dialog] (`maxWidth: 400`) on desktop/tablet
/// (`>= 650px`) and as a flush-bottom modal sheet on mobile (`< 650px`).
/// Returns `true` if the user confirms exiting, `false`/`null` otherwise.
class ExitAppModal extends StatelessWidget {
  final bool isBottomSheet;

  const ExitAppModal({
    super.key,
    this.isBottomSheet = false,
  });

  static Future<bool?> show(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 650;
    if (isMobile) {
      return showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x8A0F172A),
        builder: (_) => const SafeArea(
          top: false,
          child: ExitAppModal(isBottomSheet: true),
        ),
      );
    }

    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: const Color(0x8A0F172A),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const ExitAppModal(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = isBottomSheet
        ? const BorderRadius.vertical(top: Radius.circular(28))
        : BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFF8F9),
            Color(0xFFF3F6FF),
          ],
        ),
        borderRadius: borderRadius,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Color(0x1AE11D48),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            // Soft upper candy-glass dome sheen
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 82,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.78),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                isBottomSheet ? 10 : 24,
                22,
                isBottomSheet ? 24 : 22,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isBottomSheet) ...[
                    Center(
                      child: Container(
                        width: 42,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Header: Glowing ruby icon pod + navy heading
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFF6B81),
                              Color(0xFFE11D48),
                              Color(0xFFBE123C),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.75),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x4DE11D48),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14.5),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height: 22,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white.withValues(alpha: 0.48),
                                          Colors.white.withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.exit_to_app_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Exit Rankearn?',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                                letterSpacing: -0.3,
                                height: 1.15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Are you sure you want to close the app?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Action Buttons: Glossy Porcelain Stay + Glossy Ruby Exit App
                  Row(
                    children: [
                      Expanded(
                        child: _buildStayButton(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildExitButton(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStayButton(BuildContext context) {
    final radius = BorderRadius.circular(15);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
        ),
        borderRadius: radius,
        border: Border.all(
          color: const Color(0xFFD5E0F5),
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E293B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(false),
          borderRadius: radius,
          child: const Center(
            child: Text(
              'Stay',
              style: TextStyle(
                color: Color(0xFF334155),
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExitButton(BuildContext context) {
    final radius = BorderRadius.circular(15);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFF5D73),
            Color(0xFFE11D48),
            Color(0xFFBE123C),
          ],
        ),
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.58),
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4DE11D48),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(true),
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 20,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.36),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.exit_to_app_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Exit App',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
