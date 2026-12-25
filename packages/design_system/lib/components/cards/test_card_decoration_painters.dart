import 'package:flutter/material.dart';

/// Pure Vector CustomPainter for Free Test Card illustration
/// (Full-card ambient waves + geometric watermark + tilted document sheet with checkmark)
/// NO raster image files used.
class FreeTestCardDecorationPainter extends CustomPainter {
  final bool isMobile;
  final double? customDocY;
  final bool drawBackground;

  const FreeTestCardDecorationPainter({
    this.isMobile = false,
    this.customDocY,
    this.drawBackground = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (drawBackground) {
      // 1. Ambient Left Corner Geometric Rings Watermark (Top-Left)
      final ringPaint = Paint()
        ..color = const Color(0xFF10B981).withAlpha(14)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(const Offset(-12, -12), 70, ringPaint);

      final ringStrokePaint = Paint()
        ..color = const Color(0xFF10B981).withAlpha(25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawCircle(const Offset(-12, -12), 92, ringStrokePaint);

      // 2. Full-Card Sweeping Ambient Waves (flowing from left across the card)
      final wavePaint = Paint()
        ..color = const Color(0xFFD1FAE5).withAlpha(isMobile ? 55 : 70)
        ..style = PaintingStyle.fill;

      final wavePath = Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width * 0.25, size.height)
        ..cubicTo(
          size.width * 0.45,
          size.height * 0.95,
          size.width * 0.60,
          size.height * 0.35,
          size.width,
          size.height * 0.15,
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(wavePath, wavePaint);

      final waveInnerPaint = Paint()
        ..color = const Color(0xFFA7F3D0).withAlpha(isMobile ? 35 : 45)
        ..style = PaintingStyle.fill;

      final waveInnerPath = Path()
        ..moveTo(size.width * 0.40, size.height)
        ..cubicTo(
          size.width * 0.60,
          size.height * 0.90,
          size.width * 0.72,
          size.height * 0.25,
          size.width,
          size.height * 0.40,
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(waveInnerPath, waveInnerPaint);

      // 3. Subtle floating particles / accent dots
      final dotPaint1 = Paint()
        ..color = const Color(0xFF34D399).withAlpha(isMobile ? 100 : 140)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width * 0.48, size.height * 0.28),
        3.0,
        dotPaint1,
      );

      final dotPaint2 = Paint()
        ..color = const Color(0xFF10B981).withAlpha(isMobile ? 80 : 120)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width * 0.18, size.height * 0.78),
        2.5,
        dotPaint2,
      );
    }

    // 4. Glossy 3D Tilted Document Sheet (Right side)
    final docCenter = Offset(
      size.width - (isMobile ? 56 : 95),
      customDocY ?? (size.height * (isMobile ? 0.42 : 0.45)),
    );

    // Ambient radial glow behind the document
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF34D399).withAlpha(isMobile ? 58 : 72),
          const Color(0xFF6EE7B7).withAlpha(0),
        ],
      ).createShader(
        Rect.fromCircle(center: docCenter, radius: isMobile ? 42 : 54),
      );
    canvas.drawCircle(docCenter, isMobile ? 42 : 54, glowPaint);

    canvas.save();
    canvas.translate(docCenter.dx, docCenter.dy);
    if (isMobile) {
      canvas.scale(0.68);
    }
    canvas.rotate(-0.18); // ~ -10.5 degrees

    const docWidth = 66.0;
    const docHeight = 86.0;
    final docBounds = Rect.fromCenter(
      center: Offset.zero,
      width: docWidth,
      height: docHeight,
    );
    final docRect = RRect.fromRectAndRadius(
      docBounds,
      const Radius.circular(12),
    );

    // Dual-layer soft drop shadow
    canvas.drawRRect(
      docRect.shift(const Offset(0, 7)),
      Paint()
        ..color = const Color(0x28059669)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(
      docRect.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0x160F172A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Subtle 3D extruded back thickness
    final backDocRect = docRect.shift(const Offset(2.2, 3.0));
    canvas.drawRRect(
      backDocRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA7F3D0), Color(0xFF34D399)],
        ).createShader(backDocRect.outerRect),
    );

    // Porcelain-to-mint glossy document body
    canvas.drawRRect(
      docRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF6FFFA), Color(0xFFDDF7EA)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(docBounds),
    );

    // Top softbox glass sheen clipped inside document
    canvas.save();
    canvas.clipRRect(docRect);
    canvas.drawRect(
      Rect.fromLTWH(docBounds.left, docBounds.top, docWidth, docHeight * 0.45),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withAlpha(220),
            Colors.white.withAlpha(0),
          ],
        ).createShader(
          Rect.fromLTWH(docBounds.left, docBounds.top, docWidth, docHeight * 0.45),
        ),
    );
    canvas.restore();

    // Crisp white outer bevel border + delicate emerald inner edge
    canvas.drawRRect(
      docRect,
      Paint()
        ..color = Colors.white.withAlpha(240)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRRect(
      docRect.deflate(1.2),
      Paint()
        ..color = const Color(0xFF86EFAC).withAlpha(115)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke,
    );

    // Glossy top accent header bar + clean document lines
    final headerLinePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF34D399), Color(0xFF6EE7B7)],
      ).createShader(const Rect.fromLTWH(-20, -29, 36, 6))
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-20, -26), const Offset(14, -26), headerLinePaint);

    final linePaint = Paint()
      ..color = const Color(0xFFCBD5E1).withAlpha(195)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(-20, -14), const Offset(18, -14), linePaint);
    canvas.drawLine(const Offset(-20, -3), const Offset(11, -3), linePaint);
    canvas.drawLine(const Offset(-20, 8), const Offset(2, 8), linePaint);

    // Circular 3D Glossy Emerald Checkmark Badge at bottom-right
    const badgeCenter = Offset(21, 26);
    const badgeRadius = 14.5;
    final badgeRect = Rect.fromCircle(center: badgeCenter, radius: badgeRadius);

    // Luminous emerald glow beneath badge
    canvas.drawCircle(
      badgeCenter + const Offset(0, 3),
      badgeRadius,
      Paint()
        ..color = const Color(0xFF10B981).withAlpha(110)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // 3-stop glossy emerald sphere gradient
    canvas.drawCircle(
      badgeCenter,
      badgeRadius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6CE824), Color(0xFF22C55E), Color(0xFF059669)],
        ).createShader(badgeRect),
    );

    // Top specular glass highlight on badge
    canvas.save();
    canvas.clipPath(Path()..addOval(badgeRect));
    final sheenRect = Rect.fromCenter(
      center: badgeCenter + const Offset(0, -6.5),
      width: badgeRadius * 1.45,
      height: badgeRadius * 0.85,
    );
    canvas.drawOval(
      sheenRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withAlpha(175), Colors.white.withAlpha(0)],
        ).createShader(sheenRect),
    );
    canvas.restore();

    // White bevel ring border
    canvas.drawCircle(
      badgeCenter,
      badgeRadius,
      Paint()
        ..color = Colors.white.withAlpha(235)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );

    // Bold white checkmark with subtle depth shadow
    final checkPath = Path()
      ..moveTo(badgeCenter.dx - 5.0, badgeCenter.dy - 0.3)
      ..lineTo(badgeCenter.dx - 1.2, badgeCenter.dy + 3.8)
      ..lineTo(badgeCenter.dx + 5.2, badgeCenter.dy - 3.3);
    canvas.drawPath(
      checkPath.shift(const Offset(0, 1.0)),
      Paint()
        ..color = const Color(0x40054E2B)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FreeTestCardDecorationPainter oldDelegate) =>
      oldDelegate.isMobile != isMobile ||
      oldDelegate.customDocY != customDocY ||
      oldDelegate.drawBackground != drawBackground;
}

/// Pure Vector CustomPainter for Paid/Coins Test Card illustration
/// (Full-card ambient waves + golden watermark + 3D isometric coin stack + front upright coin with ₹)
/// NO raster image files used.
class CoinsTestCardDecorationPainter extends CustomPainter {
  final bool isMobile;
  final double? customStackY;
  final bool drawBackground;

  const CoinsTestCardDecorationPainter({
    this.isMobile = false,
    this.customStackY,
    this.drawBackground = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (drawBackground) {
      // 1. Ambient Left Corner Geometric Rings Watermark (Top-Left)
      final ringPaint = Paint()
        ..color = const Color(0xFFF59E0B).withAlpha(14)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(const Offset(-12, -12), 70, ringPaint);

      final ringStrokePaint = Paint()
        ..color = const Color(0xFFF59E0B).withAlpha(25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawCircle(const Offset(-12, -12), 92, ringStrokePaint);

      // 2. Full-Card Sweeping Ambient Waves (flowing from left across the card)
      final wavePaint = Paint()
        ..color = const Color(0xFFFEF3C7).withAlpha(isMobile ? 65 : 85)
        ..style = PaintingStyle.fill;

      final wavePath = Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width * 0.25, size.height)
        ..cubicTo(
          size.width * 0.45,
          size.height * 0.95,
          size.width * 0.60,
          size.height * 0.35,
          size.width,
          size.height * 0.15,
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(wavePath, wavePaint);

      final waveInnerPaint = Paint()
        ..color = const Color(0xFFFDE68A).withAlpha(isMobile ? 35 : 50)
        ..style = PaintingStyle.fill;

      final waveInnerPath = Path()
        ..moveTo(size.width * 0.40, size.height)
        ..cubicTo(
          size.width * 0.60,
          size.height * 0.90,
          size.width * 0.72,
          size.height * 0.25,
          size.width,
          size.height * 0.40,
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(waveInnerPath, waveInnerPaint);

      // 3. Subtle floating sparkle dots
      final dotPaint1 = Paint()
        ..color = const Color(0xFFF59E0B).withAlpha(isMobile ? 90 : 130)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width * 0.48, size.height * 0.28),
        3.0,
        dotPaint1,
      );

      final dotPaint2 = Paint()
        ..color = const Color(0xFFFBBF24).withAlpha(isMobile ? 80 : 120)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(size.width * 0.18, size.height * 0.78),
        2.5,
        dotPaint2,
      );
    }

    // 4. Glossy 3D Isometric Coins Stack (Right side)
    final stackBase = Offset(
      size.width - (isMobile ? 58 : 95),
      customStackY ?? (size.height * (isMobile ? 0.58 : 0.64)),
    );

    // Ambient radial glow behind coins
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFBBF24).withAlpha(isMobile ? 75 : 100),
          const Color(0xFFFDE68A).withAlpha(0),
        ],
      ).createShader(
        Rect.fromCircle(center: stackBase, radius: isMobile ? 42 : 54),
      );
    canvas.drawCircle(stackBase, isMobile ? 42 : 54, glowPaint);

    canvas.save();
    if (isMobile) {
      canvas.translate(stackBase.dx, stackBase.dy);
      canvas.scale(0.68);
      canvas.translate(-stackBase.dx, -stackBase.dy);
    }

    void drawFlatCoin(Offset center, double width, double height) {
      final rect = Rect.fromCenter(center: center, width: width, height: height);
      final edgeRect = Rect.fromCenter(
        center: center + const Offset(0, 4.5),
        width: width,
        height: height,
      );

      canvas.drawOval(
        edgeRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFB45309), Color(0xFFF59E0B), Color(0xFFD97706)],
          ).createShader(edgeRect),
      );

      canvas.drawOval(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFBEB), Color(0xFFFDE047), Color(0xFFF59E0B)],
          ).createShader(rect),
      );

      canvas.drawOval(
        rect,
        Paint()
          ..color = Colors.white.withAlpha(200)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
    }

    drawFlatCoin(stackBase + const Offset(-16, 8), 40, 17);
    drawFlatCoin(stackBase + const Offset(-16, 0), 40, 17);
    drawFlatCoin(stackBase + const Offset(-16, -8), 40, 17);

    // 5. Upright Front Glossy Coin with ₹ symbol
    final frontCoinCenter = stackBase + const Offset(12, -8);
    const radius = 23.5;
    final coinRect = Rect.fromCircle(center: frontCoinCenter, radius: radius);

    // Drop shadow
    canvas.drawCircle(
      frontCoinCenter + const Offset(0, 5),
      radius,
      Paint()
        ..color = const Color(0x45D97706)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // Outer metallic coin rim
    canvas.drawCircle(
      frontCoinCenter,
      radius,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFEF9C3), Color(0xFFF59E0B), Color(0xFFB45309)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(coinRect),
    );

    // Inner glossy coin face
    final innerRect = Rect.fromCircle(
      center: frontCoinCenter,
      radius: radius - 3.2,
    );
    canvas.drawCircle(
      frontCoinCenter,
      radius - 3.2,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFEF08A), Color(0xFFFACC15), Color(0xFFEA580C)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(innerRect),
    );

    // Curved white glass sheen highlight
    canvas.save();
    canvas.clipPath(Path()..addOval(innerRect));
    final sheenRect = Rect.fromCenter(
      center: frontCoinCenter + const Offset(0, -10.5),
      width: radius * 1.45,
      height: radius * 0.9,
    );
    canvas.drawOval(
      sheenRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withAlpha(185), Colors.white.withAlpha(0)],
        ).createShader(sheenRect),
    );
    canvas.restore();

    // Inner bevel ring
    canvas.drawCircle(
      frontCoinCenter,
      radius - 3.5,
      Paint()
        ..color = Colors.white.withAlpha(205)
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke,
    );

    // Rupee symbol with subtle highlight
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '₹',
        style: TextStyle(
          color: Color(0xFF92400E),
          fontSize: 21,
          fontWeight: FontWeight.w900,
          fontFamily: 'sans-serif',
          shadows: [
            Shadow(
              color: Color(0x66FFFBEB),
              blurRadius: 1.5,
              offset: Offset(0, 0.8),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      frontCoinCenter - Offset(textPainter.width / 2, textPainter.height / 2),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CoinsTestCardDecorationPainter oldDelegate) =>
      oldDelegate.isMobile != isMobile ||
      oldDelegate.customStackY != customStackY ||
      oldDelegate.drawBackground != drawBackground;
}

/// Pure Vector CustomPainter for Cards with Themed Ambient Waves & Accents (NO Coins/Sheets)
/// Matches the exact test list wave & ring geometry, colored dynamically:
/// - Red for Live Contests
/// - Blue for Upcoming / Mega Contests
class ThemedWaveCardDecorationPainter extends CustomPainter {
  final Color accentColor;
  final bool isMobile;

  const ThemedWaveCardDecorationPainter({
    required this.accentColor,
    this.isMobile = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Ambient Left Corner Geometric Rings Watermark (Top-Left)
    final ringPaint = Paint()
      ..color = accentColor.withAlpha(14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(-12, -12), 70, ringPaint);

    final ringStrokePaint = Paint()
      ..color = accentColor.withAlpha(25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(const Offset(-12, -12), 92, ringStrokePaint);

    // 2. Full-Card Sweeping Ambient Waves (flowing from left across the card in theme color)
    final wavePaint = Paint()
      ..color = accentColor.withAlpha(isMobile ? 24 : 32)
      ..style = PaintingStyle.fill;

    final wavePath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.25, size.height)
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.95,
        size.width * 0.60,
        size.height * 0.35,
        size.width,
        size.height * 0.15,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(wavePath, wavePaint);

    final waveInnerPaint = Paint()
      ..color = accentColor.withAlpha(isMobile ? 14 : 20)
      ..style = PaintingStyle.fill;

    final waveInnerPath = Path()
      ..moveTo(size.width * 0.40, size.height)
      ..cubicTo(
        size.width * 0.60,
        size.height * 0.90,
        size.width * 0.72,
        size.height * 0.25,
        size.width,
        size.height * 0.40,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(waveInnerPath, waveInnerPaint);

    // 3. Top-Right Concentric Geometric Rings
    final ring1 = Paint()
      ..color = accentColor.withAlpha(22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(Offset(size.width - 24, 30), 45, ring1);

    final ring2 = Paint()
      ..color = accentColor.withAlpha(14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(size.width - 24, 30), 75, ring2);

    // 4. Subtle floating sparkle dots
    final dotPaint1 = Paint()
      ..color = accentColor.withAlpha(isMobile ? 90 : 130)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.48, size.height * 0.28), 3.0, dotPaint1);

    final dotPaint2 = Paint()
      ..color = accentColor.withAlpha(isMobile ? 80 : 120)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.78), 2.5, dotPaint2);
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.58), 2.2, dotPaint2);
  }

  @override
  bool shouldRepaint(covariant ThemedWaveCardDecorationPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor || oldDelegate.isMobile != isMobile;
}

