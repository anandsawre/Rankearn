import 'package:flutter/material.dart';

/// Frosted white pill stat chips matching the 1600×700 Spin & Win design:
/// 1. "Today's Spins" (pink target/swirl icon circle)
/// 2. Vertical lavender divider
/// 3. "Next Spin In" (purple clock icon circle)
class SpinStatsRow extends StatelessWidget {
  final int spinsUsedToday;
  final int maxSpinsPerDay;
  final String formattedCooldown;

  const SpinStatsRow({
    super.key,
    required this.spinsUsedToday,
    this.maxSpinsPerDay = 5,
    required this.formattedCooldown,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 460;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: _buildChip(
                compact: compact,
                circleBg: const Color(0xFFFFE4F4),
                iconWidget: _PinkSwirlIcon(size: compact ? 22 : 28),
                label: "Today's Spins",
                value: '$spinsUsedToday / $maxSpinsPerDay',
              ),
            ),
            Container(
              width: 2.0,
              height: compact ? 32 : 42,
              margin: EdgeInsets.symmetric(horizontal: compact ? 8 : 14),
              decoration: BoxDecoration(
                color: const Color(0xFFB48CF7).withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Flexible(
              child: _buildChip(
                compact: compact,
                circleBg: const Color(0xFFEDE2FF),
                iconWidget: Container(
                  width: compact ? 24 : 30,
                  height: compact ? 24 : 30,
                  decoration: const BoxDecoration(
                    color: Color(0xFF7C1CF0),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.access_time_filled_rounded,
                    size: compact ? 16 : 20,
                    color: Colors.white,
                  ),
                ),
                label: 'Next Spin In',
                value: formattedCooldown,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChip({
    required bool compact,
    required Color circleBg,
    required Widget iconWidget,
    required String label,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 270),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 16,
        vertical: compact ? 9 : 11,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x245A26B8),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 36 : 44,
            height: compact ? 36 : 44,
            decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: iconWidget,
          ),
          SizedBox(width: compact ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF180A4A),
                    height: 1.15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: compact ? 15 : 19.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF140B42),
                    letterSpacing: -0.3,
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PinkSwirlIcon extends StatelessWidget {
  final double size;

  const _PinkSwirlIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PinkSwirlPainter()),
    );
  }
}

class _PinkSwirlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF0148A)
        ..strokeWidth = size.width * 0.14,
    );
    canvas.drawCircle(
      c,
      r * 0.42,
      Paint()..color = const Color(0xFFF0148A),
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -1.57,
      1.57,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFFF7AC4)
        ..strokeWidth = size.width * 0.12
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PinkSwirlPainter oldDelegate) => false;
}
