import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Luxury rotating golden avatar ring for active Rankearn PRO members.
///
/// Optimized for smooth 60fps on budget mobile devices:
/// - When [isPro] is `false`, renders [fallback] (or [child]) directly with
///   zero [AnimationController] / ticker overhead.
/// - Respects [MediaQuery.disableAnimationsOf] (renders a static golden ring
///   when reduced motion / battery saver is enabled).
/// - Paints the golden [SweepGradient] ring **once** inside a [RepaintBoundary]
///   and rotates only the ring layer on the GPU via [RotationTransition].
/// - Keeps the outer golden glow static (no per-frame Gaussian blur recompute)
///   and never rebuilds or rotates the avatar image inside.
class ProAvatarRing extends StatelessWidget {
  final bool isPro;
  final Widget child;
  final Widget? fallback;
  final double ringWidth;
  final double innerGap;
  final bool showGlow;
  final Duration duration;

  const ProAvatarRing({
    super.key,
    required this.isPro,
    required this.child,
    this.fallback,
    this.ringWidth = 2.6,
    this.innerGap = 1.4,
    this.showGlow = true,
    this.duration = const Duration(milliseconds: 2800),
  });

  @override
  Widget build(BuildContext context) {
    if (!isPro) {
      return fallback ?? child;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      return _StaticProGoldenRing(
        ringWidth: ringWidth,
        innerGap: innerGap,
        showGlow: showGlow,
        child: child,
      );
    }
    return _AnimatedProGoldenRing(
      ringWidth: ringWidth,
      innerGap: innerGap,
      showGlow: showGlow,
      duration: duration,
      child: child,
    );
  }
}

class _StaticProGoldenRing extends StatelessWidget {
  final Widget child;
  final double ringWidth;
  final double innerGap;
  final bool showGlow;

  const _StaticProGoldenRing({
    required this.child,
    required this.ringWidth,
    required this.innerGap,
    required this.showGlow,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showGlow ? _kStaticGoldGlow : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _GoldenSweepRingPainter(strokeWidth: ringWidth),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(ringWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: innerGap > 0
                    ? Border.all(color: Colors.white, width: innerGap)
                    : null,
              ),
              child: Padding(
                padding: EdgeInsets.all(innerGap),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedProGoldenRing extends StatefulWidget {
  final Widget child;
  final double ringWidth;
  final double innerGap;
  final bool showGlow;
  final Duration duration;

  const _AnimatedProGoldenRing({
    required this.child,
    required this.ringWidth,
    required this.innerGap,
    required this.showGlow,
    required this.duration,
  });

  @override
  State<_AnimatedProGoldenRing> createState() => _AnimatedProGoldenRingState();
}

class _AnimatedProGoldenRingState extends State<_AnimatedProGoldenRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant _AnimatedProGoldenRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller
        ..duration = widget.duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: widget.showGlow ? _kStaticGoldGlow : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cached golden sweep ring rotated purely on the GPU compositor thread
          Positioned.fill(
            child: RepaintBoundary(
              child: RotationTransition(
                turns: _controller,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _GoldenSweepRingPainter(
                      strokeWidth: widget.ringWidth,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Static inner white bezel + avatar photo (never repaints during rotation)
          Padding(
            padding: EdgeInsets.all(widget.ringWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: widget.innerGap > 0
                    ? Border.all(color: Colors.white, width: widget.innerGap)
                    : null,
              ),
              child: Padding(
                padding: EdgeInsets.all(widget.innerGap),
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<BoxShadow> _kStaticGoldGlow = [
  BoxShadow(
    color: Color(0x52F59E0B),
    blurRadius: 8,
    spreadRadius: 0.4,
  ),
];

class _GoldenSweepRingPainter extends CustomPainter {
  final double strokeWidth;

  const _GoldenSweepRingPainter({required this.strokeWidth});

  static const List<Color> _goldColors = [
    Color(0xFFFFF7C2), // Bright champagne highlight
    Color(0xFFFACC15), // Vivid gold
    Color(0xFFD97706), // Warm amber bronze
    Color(0xFFFFE57F), // Luminous light gold
    Color(0xFFB45309), // Deep burnished gold
    Color(0xFFFFF7C2), // Seamless loop back to start
  ];

  static const List<double> _goldStops = [0.0, 0.2, 0.42, 0.65, 0.85, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = const SweepGradient(
        colors: _goldColors,
        stops: _goldStops,
      ).createShader(rect);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GoldenSweepRingPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth;
  }
}
