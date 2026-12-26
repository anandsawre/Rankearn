import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Bright lavender-violet glossy Leaderboard Hero Banner powered by
/// [GlossyHeroBannerTemplate].
class LeaderboardHeroBanner extends StatelessWidget {
  final BorderRadius? borderRadius;
  final VoidCallback? onExploreTap;

  const LeaderboardHeroBanner({
    super.key,
    this.borderRadius,
    this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyHeroBannerTemplate(
      leadingText: 'Top',
      pillText: 'Learners',
      desktopHeadlineFontSize: 52,
      subtitle:
          'Compete • Improve • Earn More\nClimb the All-India rankings every week!',
      ctaLabel: 'View Rankings',
      showCta: onExploreTap != null,
      onCtaTap: onExploreTap,
      borderRadius: borderRadius,
      badge: const GlossyHeroBadgeData(
        label: 'TOP RANKINGS',
        color: Color(0xFFD97706),
        icon: Icons.leaderboard_rounded,
      ),
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Weekly',
          line2: 'Ranks',
          icon: Icons.trending_up_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Win',
          line2: 'Badges',
          icon: Icons.workspace_premium_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'All India',
          line2: 'Board',
          icon: Icons.public_rounded,
        ),
      ],
      scenePainter: _paintLeaderboardPodiumScene,
    );
  }
}

void _paintLeaderboardPodiumScene(Canvas canvas, double cx) {
  paintGlossyHeroLaurel(canvas, cx - 2, 118, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 118, mirror: true);

  canvas.drawCircle(
    Offset(cx, 118),
    108,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF5B8).withValues(alpha: 0.85),
          const Color(0xFFFFD84D).withValues(alpha: 0.28),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, 118), radius: 108)),
  );

  // 3D 2nd Place (Silver - left)
  _drawRankBlock(
    canvas,
    rect: Rect.fromLTWH(cx - 94, 128, 56, 86),
    colors: const [Color(0xFFF1F5F9), Color(0xFFCBD5E1), Color(0xFF64748B)],
    rank: '2',
  );
  // 3D 3rd Place (Bronze - right)
  _drawRankBlock(
    canvas,
    rect: Rect.fromLTWH(cx + 38, 142, 56, 72),
    colors: const [Color(0xFFFDBA74), Color(0xFFEA580C), Color(0xFF9A3412)],
    rank: '3',
  );
  // 3D 1st Place (Gold - center)
  _drawRankBlock(
    canvas,
    rect: Rect.fromLTWH(cx - 34, 92, 68, 122),
    colors: const [Color(0xFFFFF176), Color(0xFFFFC107), Color(0xFFD97706)],
    rank: '1',
    highlighted: true,
  );

  // Floating Glossy Golden Crown above #1
  _drawGlossyCrown(canvas, Offset(cx, 54));

  paintGlossyHeroSparkle(canvas, Offset(cx - 102, 34), 15);
  paintGlossyHeroSparkle(canvas, Offset(cx + 106, 46), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx - 92, 186), 11);
  paintGlossyHeroSparkle(canvas, Offset(cx + 98, 196), 12);
}

void _drawRankBlock(
  Canvas canvas, {
  required Rect rect,
  required List<Color> colors,
  required String rank,
  bool highlighted = false,
}) {
  final rrect = RRect.fromRectAndCorners(
    rect,
    topLeft: const Radius.circular(14),
    topRight: const Radius.circular(14),
    bottomLeft: const Radius.circular(6),
    bottomRight: const Radius.circular(6),
  );
  canvas.drawRRect(
    rrect.shift(const Offset(0, 6)),
    Paint()
      ..color = const Color(0xFF2E086E).withValues(alpha: 0.34)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 6),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = Colors.white.withValues(alpha: highlighted ? 0.90 : 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 2.6 : 1.8,
  );

  final tp = TextPainter(
    text: TextSpan(
      text: rank,
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: highlighted ? 44 : 32,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        height: 1.0,
        shadows: const [
          Shadow(
            color: Color(0x551E1B4B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(
    canvas,
    Offset(
      rect.center.dx - tp.width / 2,
      rect.top + (highlighted ? 24 : 18),
    ),
  );
}

void _drawGlossyCrown(Canvas canvas, Offset center) {
  canvas.save();
  canvas.translate(center.dx, center.dy);

  final crownPath = Path()
    ..moveTo(-34, 18)
    ..lineTo(-42, -16)
    ..lineTo(-16, 0)
    ..lineTo(0, -26)
    ..lineTo(16, 0)
    ..lineTo(42, -16)
    ..lineTo(34, 18)
    ..close();

  canvas.drawPath(
    crownPath.shift(const Offset(0, 5)),
    Paint()
      ..color = const Color(0xFF92400E).withValues(alpha: 0.42)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 5),
  );
  canvas.drawPath(
    crownPath,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFF57C00)],
      ).createShader(const Rect.fromLTWH(-42, -26, 84, 44)),
  );
  canvas.drawPath(
    crownPath,
    Paint()
      ..color = const Color(0xFFFFFDE7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round,
  );
  for (final pt in const [Offset(-42, -16), Offset(0, -26), Offset(42, -16)]) {
    canvas.drawCircle(pt, 5.5, Paint()..color = const Color(0xFFFFFDE7));
  }
  canvas.drawCircle(
    const Offset(0, 6),
    5.5,
    Paint()..color = const Color(0xFFFA1D87),
  );
  canvas.restore();
}
