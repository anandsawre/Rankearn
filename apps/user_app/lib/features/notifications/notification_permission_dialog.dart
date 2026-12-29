import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Custom Glossy Porcelain Notification Permission Pre-Prompt ("Soft Ask").
///
/// Shown AFTER login (never over the auth screen) when browser/OS permission
/// is `notDetermined`. If the user taps "Enable Alerts", the native browser/OS
/// permission prompt is triggered. If they tap "Not Now", they avoid
/// accidentally clicking "Block" permanently.
class NotificationPermissionDialog extends StatelessWidget {
  const NotificationPermissionDialog({super.key});

  /// Returns `true` when user taps **Enable Alerts**, `false` on **Not Now**
  /// or backdrop dismiss.
  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const NotificationPermissionDialog(),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: Alignment.center,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      elevation: 0,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 388),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF6F4FF),
                  Color(0xFFEEF5FF),
                ],
              ),
              border: Border.all(color: Colors.white, width: 2.6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2E4F46E5),
                  blurRadius: 32,
                  offset: Offset(0, 14),
                ),
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23.5),
              child: Stack(
                children: [
                  // Soft ambient top-right orb
                  Positioned(
                    top: -48,
                    right: -42,
                    child: IgnorePointer(
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF7C3AED).withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.34,
                      opacity: 0.36,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Glossy white-rimmed Bell Icon Pod
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withValues(alpha: 0.24),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const GlossyIconPod(
                            icon: Icons.notifications_active_rounded,
                            gradient: AppGlossyGradients.purple,
                            color: Color(0xFF7C3AED),
                            size: 56,
                            iconSize: 28,
                            circle: true,
                            showShadow: false,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Heading
                        const Text(
                          'Turn On Alerts?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.4,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Stay ahead with instant updates right when it matters.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody.withValues(alpha: 0.9),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Clean perk rows
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE9E4FF),
                              width: 1.2,
                            ),
                          ),
                          child: const Column(
                            children: [
                              _PerkRow(
                                icon: Icons.bolt_rounded,
                                gradient: AppGlossyGradients.amber,
                                color: Color(0xFFD97706),
                                title: 'Live Tests & Contests',
                                subtitle: 'Get notified before contests begin',
                              ),
                              SizedBox(height: 10),
                              _PerkRow(
                                icon: Icons.sports_esports_rounded,
                                gradient: AppGlossyGradients.blue,
                                color: Color(0xFF2563EB),
                                title: '1v1 Battles & Rank Updates',
                                subtitle: 'Instant results & leaderboard climbs',
                              ),
                              SizedBox(height: 10),
                              _PerkRow(
                                icon: Icons.monetization_on_rounded,
                                gradient: AppGlossyGradients.emerald,
                                color: Color(0xFF059669),
                                title: 'Coins, Spins & Rewards',
                                subtitle: 'Never miss free spins or bonus drops',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons: Not Now (left) + Enable Alerts (right)
                        Row(
                          children: [
                            Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).pop(false),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    height: 46,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFFFFFFFF),
                                          Color(0xFFF1F5FD),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFDCE4F5),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: const Text(
                                      'Not Now',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyBody,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).pop(true),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    height: 46,
                                    decoration: AppGlossyDecorations.glossyButton(
                                      color: const Color(0xFF7C3AED),
                                      gradient: AppGlossyGradients.primaryCta,
                                      radius: 14,
                                      blur: 14,
                                      dy: 4,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(13),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          const Positioned.fill(
                                            child: GlossySheenOverlay(
                                              heightFraction: 0.48,
                                              opacity: 0.30,
                                            ),
                                          ),
                                          const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.notifications_rounded,
                                                color: Colors.white,
                                                size: 17,
                                              ),
                                              SizedBox(width: 7),
                                              Text(
                                                'Enable Alerts',
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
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
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final IconData icon;
  final Gradient gradient;
  final Color color;
  final String title;
  final String subtitle;

  const _PerkRow({
    required this.icon,
    required this.gradient,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlossyIconPod(
          icon: icon,
          gradient: gradient,
          color: color,
          size: 32,
          iconSize: 16,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w800,
                  color: AppGlossyColors.navyHeading,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.2,
                  fontWeight: FontWeight.w600,
                  color: AppGlossyColors.navyBody,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
