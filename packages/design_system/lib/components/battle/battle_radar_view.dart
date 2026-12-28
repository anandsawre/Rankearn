import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';

/// Animated Matchmaking Radar View
/// Features concentric rings, glowing orbiting dots, avatar orbiters,
/// and a pulsating central radar scanner icon.
class MatchmakingRadar extends StatefulWidget {
  final double size;
  final List<String>? avatarUrls;

  const MatchmakingRadar({super.key, this.size = 280, this.avatarUrls});

  @override
  State<MatchmakingRadar> createState() => _MatchmakingRadarState();
}

class _MatchmakingRadarState extends State<MatchmakingRadar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // 32s full cycle lets every orbiting element complete exact integer
      // revolutions (avatars: ±2, dots: ±1, ripples: 8, glow: 16) so the
      // loop wraps seamlessly with zero snap-back or pause.
      duration: const Duration(seconds: 32),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          final angle = progress * 2 * math.pi;

          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. Concentric Radial Background Circles
              CustomPaint(
                size: Size(s, s),
                painter: _RadarBackgroundPainter(progress: progress),
              ),

              // 2. Six Orbiting Player Avatars on circumference
              // Exactly ±2 revolutions per 32s (= ±0.25 rev / 4s, same speed)
              ...List.generate(6, (index) {
                final baseAngle = (index * 60) * (math.pi / 180);
                final currentAngle =
                    baseAngle + (angle * (index % 2 == 0 ? 2 : -2));
                final radius = (s * 0.42);

                final x = radius * math.cos(currentAngle);
                final y = radius * math.sin(currentAngle);

                return Transform.translate(
                  offset: Offset(x, y),
                  child: _buildAvatarOrbiter(index),
                );
              }),

              // 3. Central Pulsing Glossy Radar Scanner Orb
              Container(
                width: s * 0.34,
                height: s * 0.34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFD3F9E5),
                      const Color(0xFFE7FAF0).withValues(alpha: 0.72),
                    ],
                  ),
                  border: Border.all(color: Colors.white, width: 2.0),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.battleGreen.withAlpha(
                        (48 + 26 * math.sin(angle * 16)).round().clamp(0, 255),
                      ),
                      blurRadius: 22,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Container(
                  width: s * 0.25,
                  height: s * 0.25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGlossyGradients.emerald,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 2.0,
                    ),
                    boxShadow: AppGlossyShadows.glow(
                      const Color(0xFF16A34A),
                      blur: 14,
                      dy: 4,
                    ),
                  ),
                  child: const ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.42,
                          ),
                        ),
                        Icon(
                          Icons.search_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatarOrbiter(int index) {
    // Unique color palette and icons for the 6 demo search avatars
    final avatarColors = [
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF10B981),
      const Color(0xFF6366F1),
    ];
    final color = avatarColors[index % avatarColors.length];

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGlossyGradients.porcelainSurface,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: GlossyIconPod(
        icon: index % 2 == 0 ? Icons.face_rounded : Icons.face_3_rounded,
        color: color,
        size: 38,
        iconSize: 22,
        circle: true,
        showShadow: false,
      ),
    );
  }
}

class _RadarBackgroundPainter extends CustomPainter {
  final double progress;

  _RadarBackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // 1. Draw 3 static concentric guide rings
    final ringPaint = Paint()
      ..color = const Color(0xFFC7F3DD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, maxRadius * 0.45, ringPaint);
    canvas.drawCircle(center, maxRadius * 0.70, ringPaint);
    canvas.drawCircle(center, maxRadius * 0.95, ringPaint);

    // 2. Draw expanding radar ripple waves (8 cycles / 32s = 1 every 2s staggered)
    for (int i = 0; i < 2; i++) {
      final waveProgress = ((progress * 8.0) + (i * 0.5)) % 1.0;
      final waveRadius =
          (maxRadius * 0.35) + (waveProgress * (maxRadius * 0.65));
      // Smooth fade-in and fade-out so waves never pop abruptly
      final fadeIn = (waveProgress / 0.14).clamp(0.0, 1.0);
      final fadeOut = (1.0 - waveProgress).clamp(0.0, 1.0);
      final waveAlpha = (fadeIn * fadeOut * 82).round().clamp(0, 255);

      final wavePaint = Paint()
        ..color = AppColors.battleGreen.withAlpha(waveAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, waveRadius, wavePaint);
    }

    // 3. Draw small glowing green dots along the concentric rings
    // Exactly ±1 revolution per 32s for seamless looping with parallax vs avatars
    final dotPaint = Paint()
      ..color = const Color(0xFF00C975)
      ..style = PaintingStyle.fill;

    final dotAngles = [0.4, 1.2, 2.1, 3.4, 4.3, 5.2];
    for (int i = 0; i < dotAngles.length; i++) {
      final r = maxRadius * (i % 2 == 0 ? 0.70 : 0.45);
      final a =
          dotAngles[i] + (progress * 2 * math.pi * (i % 2 == 0 ? 1 : -1));
      final dotCenter = Offset(
        center.dx + r * math.cos(a),
        center.dy + r * math.sin(a),
      );
      canvas.drawCircle(dotCenter, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
