import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'glossy_hero_banner_template.dart';

/// Bright lavender-violet glossy Tests Hero Banner powered by
/// [GlossyHeroBannerTemplate].
class TestsHeroBanner extends StatelessWidget {
  final String? imageAssetPath;
  final VoidCallback? onBannerTap;
  final VoidCallback? onStartPracticing;
  final BorderRadius? borderRadius;

  const TestsHeroBanner({
    super.key,
    this.imageAssetPath = 'assets/images/hero_student_cutout.png',
    this.onBannerTap,
    this.onStartPracticing,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyHeroBannerTemplate(
      leadingText: 'Practice Smart',
      pillText: 'Tests',
      subtitle: 'Practice smarter, score higher\nand earn real rewards.',
      ctaLabel: 'Start Practicing',
      desktopCtaFontSize: 34,
      imageAssetPath: imageAssetPath,
      onCtaTap: onStartPracticing ?? onBannerTap,
      borderRadius: borderRadius,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Mock',
          line2: 'Tests',
          icon: Icons.quiz_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'PYQ',
          line2: 'Papers',
          icon: Icons.menu_book_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Track',
          line2: 'Score',
          icon: Icons.analytics_rounded,
        ),
      ],
      scenePainter: _paintTestsClipboardScene,
    );
  }
}

void _paintTestsClipboardScene(Canvas canvas, double cx) {
  paintGlossyHeroLaurel(canvas, cx - 2, 116, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 116, mirror: true);

  canvas.drawCircle(
    Offset(cx, 116),
    108,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF5B8).withValues(alpha: 0.85),
          const Color(0xFFFFD84D).withValues(alpha: 0.30),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, 116), radius: 108)),
  );

  // 3D Glossy Exam Clipboard
  canvas.save();
  canvas.translate(cx - 4, 114);
  canvas.rotate(-0.08);

  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-72, -92, 148, 194),
      const Radius.circular(24),
    ),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB45309), Color(0xFF92400E)],
      ).createShader(const Rect.fromLTWH(-72, -92, 148, 194)),
  );

  final boardRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-76, -98, 148, 194),
    const Radius.circular(24),
  );
  canvas.drawRRect(
    boardRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFEE58), Color(0xFFFFC107), Color(0xFFF57C00)],
        stops: [0.0, 0.48, 1.0],
      ).createShader(const Rect.fromLTWH(-76, -98, 148, 194)),
  );
  canvas.drawRRect(
    boardRect,
    Paint()
      ..color = const Color(0xFFFFF8C4).withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6,
  );

  final sheetRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-62, -78, 120, 158),
    const Radius.circular(14),
  );
  canvas.drawRRect(
    sheetRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFF3F6FF)],
      ).createShader(const Rect.fromLTWH(-62, -78, 120, 158)),
  );
  canvas.drawRRect(
    sheetRect,
    Paint()
      ..color = const Color(0xFFE0E7FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );

  // Top metallic purple clip clasp
  final clipBody = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-32, -108, 60, 32),
    const Radius.circular(10),
  );
  canvas.drawRRect(
    clipBody,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBC70FF), Color(0xFF7D22E8), Color(0xFF4C0AA8)],
      ).createShader(const Rect.fromLTWH(-32, -108, 60, 32)),
  );
  canvas.drawRRect(
    clipBody,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
  canvas.drawCircle(
    const Offset(-2, -96),
    5.5,
    Paint()..color = const Color(0xFFFFF8C4),
  );

  _drawQuizCheckRow(
    canvas,
    y: -46,
    checked: true,
    accent: const Color(0xFF10B981),
    lineWidth: 64,
  );
  _drawQuizCheckRow(
    canvas,
    y: -2,
    checked: true,
    accent: const Color(0xFF10B981),
    lineWidth: 58,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-52, 26, 100, 34),
      const Radius.circular(10),
    ),
    Paint()..color = const Color(0xFFEDE9FE),
  );
  _drawQuizCheckRow(
    canvas,
    y: 43,
    checked: false,
    accent: const Color(0xFF7D22E8),
    lineWidth: 52,
  );

  canvas.save();
  canvas.clipRRect(boardRect);
  canvas.drawPath(
    Path()
      ..moveTo(-76, -98)
      ..lineTo(72, -98)
      ..lineTo(-76, 14)
      ..close(),
    Paint()..color = Colors.white.withValues(alpha: 0.14),
  );
  canvas.restore();
  canvas.restore();

  _drawAPlusSealBadge(canvas, Offset(cx + 68, 34), 34);
  _drawGlossyPencil(canvas, Offset(cx + 62, 166));
  paintGlossyHeroSparkle(canvas, Offset(cx - 102, 28), 16);
  paintGlossyHeroSparkle(canvas, Offset(cx + 114, 72), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx - 92, 168), 11);
  paintGlossyHeroSparkle(canvas, Offset(cx + 96, 206), 12);
}

void _drawQuizCheckRow(
  Canvas canvas, {
  required double y,
  required bool checked,
  required Color accent,
  required double lineWidth,
}) {
  final c = Offset(-36, y);
  canvas.drawCircle(
    c,
    12,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: checked
            ? [const Color(0xFF6CE824), const Color(0xFF19960B)]
            : [const Color(0xFFB44CFF), const Color(0xFF6D19D9)],
      ).createShader(Rect.fromCircle(center: c, radius: 12)),
  );
  if (checked) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 5, c.dy + 0.5)
        ..lineTo(c.dx - 1.2, c.dy + 4.2)
        ..lineTo(c.dx + 5.4, c.dy - 3.8),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  } else {
    canvas.drawCircle(c, 4.5, Paint()..color = Colors.white);
  }

  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(-16, y - 6, lineWidth, 6.5),
      const Radius.circular(4),
    ),
    Paint()..color = accent.withValues(alpha: checked ? 0.28 : 0.45),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(-16, y + 4, lineWidth * 0.66, 5),
      const Radius.circular(4),
    ),
    Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.36),
  );
}

void _drawAPlusSealBadge(Canvas canvas, Offset center, double r) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(0.14);

  canvas.drawCircle(
    const Offset(0, 5),
    r,
    Paint()
      ..color = const Color(0xFFB45309).withValues(alpha: 0.42)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 7),
  );
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF6EBB), Color(0xFFFA1D87), Color(0xFFC8005E)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
  );
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2,
  );
  final tp = TextPainter(
    text: const TextSpan(
      text: 'A+',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 30,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  canvas.restore();
}

void _drawGlossyPencil(Canvas canvas, Offset center) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(-0.68);

  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-12, -52, 24, 96),
      const Radius.circular(6),
    ),
    Paint()
      ..color = const Color(0xFF4C1D95).withValues(alpha: 0.30)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 6),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -56, 22, 18),
      const Radius.circular(6),
    ),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF8AC6), Color(0xFFEC177F)],
      ).createShader(const Rect.fromLTWH(-11, -56, 22, 18)),
  );
  canvas.drawRect(
    const Rect.fromLTWH(-11, -41, 22, 10),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE2E8F0), Color(0xFFFFFFFF), Color(0xFF94A3B8)],
      ).createShader(const Rect.fromLTWH(-11, -41, 22, 10)),
  );
  canvas.drawRect(
    const Rect.fromLTWH(-11, -31, 22, 62),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF176), Color(0xFFFFC107), Color(0xFFE67E00)],
      ).createShader(const Rect.fromLTWH(-11, -31, 22, 62)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-11, 31)
      ..lineTo(11, 31)
      ..lineTo(0, 56)
      ..close(),
    Paint()..color = const Color(0xFFFFDFBA),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-4, 46)
      ..lineTo(4, 46)
      ..lineTo(0, 56)
      ..close(),
    Paint()..color = const Color(0xFF1E1B4B),
  );
  canvas.restore();
}
