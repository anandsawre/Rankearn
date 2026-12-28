import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Victory / Draw / Defeat Celebratory Banner with Sunburst Rays,
/// glossy vector status emblem, 3D glossy ribbon pill, and confetti particles.
class VictoryBanner extends StatefulWidget {
  final bool isVictory;
  final bool isDraw;

  const VictoryBanner({super.key, this.isVictory = true, this.isDraw = false});

  @override
  State<VictoryBanner> createState() => _VictoryBannerState();
}

class _VictoryBannerState extends State<VictoryBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      // 4s cycle with exact symmetry multiples (sunburst: 1 ray-pair = 2π/8,
      // bobbing: 1 sine cycle, confetti: 1–2 full wraps) for a seamless loop.
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isVictory
        ? 'VICTORY!'
        : (widget.isDraw ? 'MATCH DRAW!' : 'DEFEAT!');

    final accentColor = widget.isVictory
        ? const Color(0xFF16A34A)
        : (widget.isDraw ? const Color(0xFF0677E8) : const Color(0xFFE11D48));
    final bannerGradient = widget.isVictory
        ? AppGlossyGradients.emerald
        : (widget.isDraw
            ? AppGlossyGradients.blue
            : AppGlossyGradients.crimson);
    final emblemIcon = widget.isVictory
        ? Icons.emoji_events_rounded
        : (widget.isDraw
            ? Icons.handshake_rounded
            : Icons.heart_broken_rounded);
    final emblemGradient = widget.isVictory
        ? AppGlossyGradients.amber
        : (widget.isDraw
            ? AppGlossyGradients.blue
            : AppGlossyGradients.crimson);
    final emblemGlowColor = widget.isVictory
        ? const Color(0xFFF59E0B)
        : (widget.isDraw ? const Color(0xFF0677E8) : const Color(0xFFE11D48));

    return SizedBox(
      height: 224,
      width: double.infinity,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            final t = _animController.value;
            final bobY = math.sin(t * 2 * math.pi) * -4.0;

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // 1. Soft Sunburst Rays / Background Glow
                // Rotates exactly 1 symmetry step (2π / 8 = 45°) per loop so
                // the 8 alternating rays wrap seamlessly with zero jump.
                CustomPaint(
                  size: const Size(double.infinity, 224),
                  painter: _SunburstPainter(
                    rotation: t * (2 * math.pi / 8),
                    color: accentColor,
                  ),
                ),

                // 2. Floating Confetti Particles (Victory)
                if (widget.isVictory)
                  CustomPaint(
                    size: const Size(double.infinity, 224),
                    painter: _ConfettiPainter(progress: t),
                  ),

                // 3. Central Glossy Vector Emblem & Ribbon Pill
                Positioned(
                  top: 18,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Soft radial halo + Glossy circular emblem pod
                      Transform.translate(
                        offset: Offset(0, bobY),
                        child: Container(
                          width: 98,
                          height: 98,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                emblemGlowColor.withValues(alpha: 0.28),
                                emblemGlowColor.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: GlossyIconPod(
                            icon: emblemIcon,
                            gradient: emblemGradient,
                            color: emblemGlowColor,
                            size: 80,
                            iconSize: 44,
                            circle: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Glossy 3D Status Ribbon Pill
                      Container(
                        decoration: BoxDecoration(
                          gradient: bannerGradient,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.65),
                            width: 1.8,
                          ),
                          boxShadow: AppGlossyShadows.glow(
                            accentColor,
                            blur: 16,
                            dy: 6,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.42,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 34,
                                  vertical: 10,
                                ),
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1.6,
                                    fontFamily: 'Inter',
                                    shadows: [
                                      Shadow(
                                        color: Color(0x55000000),
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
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
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SunburstPainter extends CustomPainter {
  final double rotation;
  final Color color;

  const _SunburstPainter({required this.rotation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 74);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    const numRays = 16;
    final angleStep = (2 * math.pi) / numRays;
    final radius = size.width * 0.72;

    for (int i = 0; i < numRays; i += 2) {
      final startAngle = rotation + (i * angleStep);
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          angleStep,
          false,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SunburstPainter oldDelegate) =>
      oldDelegate.rotation != rotation || oldDelegate.color != color;
}

class _ConfettiPainter extends CustomPainter {
  final double progress;

  const _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFFFFD54F),
      Color(0xFF00E676),
      Color(0xFFFFFFFF),
      Color(0xFFFF80AB),
      Color(0xFF40C4FF),
    ];

    final random = math.Random(42);

    for (int i = 0; i < 28; i++) {
      final baseX = random.nextDouble() * size.width;
      final startY = random.nextDouble() * 214.0;
      // Exact integer wraps per loop so particles never jump at t = 1 -> 0
      final wraps = 1 + (i % 2);
      final currentY = (startY + (progress * 214.0 * wraps)) % 214.0;
      final color = colors[i % colors.length];
      final edgeFade =
          (currentY / 20.0).clamp(0.0, 1.0) *
          ((214.0 - currentY) / 20.0).clamp(0.0, 1.0);

      final paint = Paint()..color = color.withValues(alpha: 0.8 * edgeFade);

      canvas.save();
      canvas.translate(baseX, currentY);
      canvas.rotate(progress * math.pi * (i % 2 == 0 ? 2 : -2));

      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3.5, paint);
      } else {
        canvas.drawRect(const Rect.fromLTWH(-3, -2, 6, 4), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
