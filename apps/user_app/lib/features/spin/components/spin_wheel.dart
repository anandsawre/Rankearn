import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/spin_reward_model.dart';
import 'wheel_painter.dart';

/// Interactive Lucky Spin Wheel powered by GPU-cached CustomPainters matching
/// the red pedestal, notched metallic silver bezel, 3D gold rivets, conic
/// brushed-gold center hub, and faceted teardrop pointer design.
class SpinWheel extends StatefulWidget {
  final List<SpinRewardItem> rewards;
  final AnimationController controller;
  final Animation<double>? animation;
  final double currentAngle;
  final bool isSpinning;
  final int spinsRemaining;
  final VoidCallback? onSpin;
  final double size;

  const SpinWheel({
    super.key,
    required this.rewards,
    required this.controller,
    this.animation,
    required this.currentAngle,
    required this.isSpinning,
    required this.spinsRemaining,
    required this.onSpin,
    this.size = 340,
  });

  @override
  State<SpinWheel> createState() => _SpinWheelState();
}

class _SpinWheelState extends State<SpinWheel> {
  bool _isHubPressed = false;

  @override
  Widget build(BuildContext context) {
    final wheelWidth = widget.size;
    final wheelHeight = wheelWidth * LuckyWheelGeometry.aspectRatio;
    final canvasSize = Size(wheelWidth, wheelHeight);
    final s = LuckyWheelGeometry.scaleFor(canvasSize);
    final center = LuckyWheelGeometry.center(s);
    final hubRadius = LuckyWheelGeometry.rHubOuter * s;
    final hubDiameter = hubRadius * 2;
    final sectorCount = widget.rewards.isNotEmpty ? widget.rewards.length : 8;
    final sectorAngle = (2 * math.pi) / sectorCount;

    final canTap =
        !widget.isSpinning && widget.spinsRemaining > 0 && widget.onSpin != null;

    // Alignment of the wheel center inside the 800 x 880 canvas
    final pivotAlignment = Alignment(
      (center.dx / wheelWidth) * 2 - 1,
      (center.dy / wheelHeight) * 2 - 1,
    );

    return Center(
      child: SizedBox(
        width: wheelWidth,
        height: wheelHeight,
        child: Stack(
          alignment: Alignment.topLeft,
          clipBehavior: Clip.none,
          children: [
            // 1. Ambient floor shadows & glossy red pedestal stand (cached once)
            RepaintBoundary(
              child: CustomPaint(
                size: canvasSize,
                painter: const WheelStandPainter(),
              ),
            ),

            // 2. GPU-accelerated rotating prize disc
            AnimatedBuilder(
              animation: widget.controller,
              builder: (context, child) {
                final angle = _resolveAngle();
                return Transform.rotate(
                  angle: angle,
                  alignment: pivotAlignment,
                  child: child,
                );
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: canvasSize,
                  painter: WheelSlicesPainter(rewards: widget.rewards),
                ),
              ),
            ),

            // 3 & 4. Stationary inner shadow, red rim, silver bezel & gold rivets
            // cached together in one RepaintBoundary to minimize layer compositing
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  size: canvasSize,
                  painter: const WheelInnerShadowPainter(),
                  foregroundPainter: WheelRimPainter(sectorCount: sectorCount),
                ),
              ),
            ),

            // 5. Integrated wobbling teardrop pointer + conic brushed-gold hub
            AnimatedBuilder(
              animation: widget.controller,
              builder: (context, child) {
                final angle = _resolveAngle();
                final recoil = _computePointerRecoil(angle, sectorAngle);
                return Transform.rotate(
                  angle: recoil,
                  alignment: pivotAlignment,
                  child: child,
                );
              },
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: canvasSize,
                    painter: const WheelPointerPainter(),
                  ),
                ),
              ),
            ),

            // Center gold bezel & brushed-brass sunburst knob (stationary)
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  size: canvasSize,
                  painter: const WheelHubKnobPainter(),
                ),
              ),
            ),

            // Interactive hit target + crisp embossed SPIN label on gold knob
            Positioned(
              left: center.dx - hubRadius,
              top: center.dy - hubRadius,
              width: hubDiameter,
              height: hubDiameter,
              child: AnimatedScale(
                scale: _isHubPressed && canTap ? 0.94 : 1.0,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOutCubic,
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: canTap ? widget.onSpin : null,
                    onHighlightChanged: (pressed) {
                      if (_isHubPressed != pressed) {
                        setState(() => _isHubPressed = pressed);
                      }
                    },
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(10 * s),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.isSpinning ? '...' : 'SPIN',
                            style: TextStyle(
                              color: const Color(0xFF4B2502),
                              fontWeight: FontWeight.w900,
                              fontSize: 28 * s,
                              letterSpacing: 1.0,
                              fontFamily: 'Inter',
                              shadows: const [
                                Shadow(
                                  color: Color(0x99FFF4B8),
                                  offset: Offset(0, 1),
                                  blurRadius: 1.5,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _resolveAngle() {
    if (widget.animation != null) {
      return widget.animation!.value;
    }
    if (widget.controller.isAnimating) {
      return widget.currentAngle + (widget.controller.value * 2 * math.pi);
    }
    return widget.currentAngle;
  }

  /// Subtle damped recoil as a slice seam crosses the 12 o'clock pointer.
  /// Kept gentle so it feels crisp rather than flickery at high speed.
  double _computePointerRecoil(double angle, double sectorAngle) {
    if (!widget.controller.isAnimating || sectorAngle <= 0) return 0.0;
    final shifted = angle + sectorAngle / 2;
    final mod = ((shifted % sectorAngle) + sectorAngle) % sectorAngle;
    final phase = mod / sectorAngle;
    if (phase < 0.24) {
      final t = phase / 0.24;
      final strength = widget.animation != null
          ? (0.04 + 0.06 * widget.controller.value)
          : 0.04;
      return -strength * math.sin(t * math.pi) * (1.0 - t);
    }
    return 0.0;
  }
}
