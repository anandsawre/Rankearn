import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Premium 1v1 Live Arena VS Battle Card matching the glossy esports vector template:
/// - Sky-blue → White → Blush-pink porcelain rounded card with double glass rim
/// - Bottom-left electric blue + gold silk waves & mirrored bottom-right hot magenta + gold waves
/// - Left & right players with 3D metallic gold bezels,
///   swallowtail ribbon name banners, glossy star score pills, and 5 live round dots
/// - Animated crimson-and-gold heraldic VS shield (aura pulse, float, glass shimmer sweep,
///   diagonal flare beam, floating golden embers, twinkling 4-point star flares)
/// - Crisp porcelain countdown timer ring centered below the VS shield
class BattleVersusCard extends StatefulWidget {
  final String playerName;
  final int playerScore;
  final List<bool?> playerRounds;
  final bool isPlayerLeading;
  final String? playerAvatarUrl;

  final String opponentName;
  final int opponentScore;
  final List<bool?> opponentRounds;
  final bool isOpponentLeading;
  final String? opponentAvatarUrl;

  final int remainingSeconds;
  final int totalTurnSeconds;

  const BattleVersusCard({
    super.key,
    required this.playerName,
    required this.playerScore,
    this.playerRounds = const [null, null, null, null, null],
    this.isPlayerLeading = false,
    this.playerAvatarUrl,
    required this.opponentName,
    required this.opponentScore,
    this.opponentRounds = const [null, null, null, null, null],
    this.isOpponentLeading = false,
    this.opponentAvatarUrl,
    required this.remainingSeconds,
    this.totalTurnSeconds = 15,
  });

  @override
  State<BattleVersusCard> createState() => _BattleVersusCardState();
}

class _BattleVersusCardState extends State<BattleVersusCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Virtual canvas closely cropped around the rounded card shell (1156 x 494)
    // leaving room for the soft drop shadow.
    const virtualW = 1200.0;
    const virtualH = 548.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740),
        child: AspectRatio(
          aspectRatio: virtualW / virtualH,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: virtualW,
              height: virtualH,
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _ambient,
                  builder: (context, child) {
                    final t = _ambient.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // 1. Card Shell, Double Glass Rim & Sweeping Silk Corner Waves
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _VsCardShellPainter(),
                          ),
                        ),

                        // 2. Left Player (Blue theme)
                        _buildPlayerSide(
                          cx: 240,
                          name: widget.playerName,
                          score: widget.playerScore,
                          rounds: widget.playerRounds,
                          avatarUrl: widget.playerAvatarUrl,
                          isLeft: true,
                        ),

                        // 3. Right Player (Hot Magenta-Pink theme)
                        _buildPlayerSide(
                          cx: 960,
                          name: widget.opponentName,
                          score: widget.opponentScore,
                          rounds: widget.opponentRounds,
                          avatarUrl: widget.opponentAvatarUrl,
                          isLeft: false,
                        ),

                        // 4. Center Heraldic VS Shield + Flare + Shimmer + Timer
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _VsCenterShieldPainter(
                              t: t,
                              remainingSeconds: widget.remainingSeconds,
                              totalTurnSeconds: widget.totalTurnSeconds,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerSide({
    required double cx,
    required String name,
    required int score,
    required List<bool?> rounds,
    required String? avatarUrl,
    required bool isLeft,
  }) {
    const cy = 190.0;
    const avatarRadius = 104.0;
    final hasAvatar = avatarUrl != null && avatarUrl.trim().isNotEmpty;
    final initials = name.trim().isNotEmpty
        ? name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join()
        : (isLeft ? 'P1' : 'P2');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background golden bezel + ribbon + score pill + round dots
        Positioned.fill(
          child: CustomPaint(
            painter: _VsPlayerFramePainter(
              cx: cx,
              cy: cy,
              isLeft: isLeft,
              name: name,
              scoreText: '$score pts',
              rounds: rounds,
            ),
          ),
        ),

        // Real circular avatar photo (or glossy gradient initials fallback)
        Positioned(
          left: cx - avatarRadius,
          top: cy - avatarRadius,
          width: avatarRadius * 2,
          height: avatarRadius * 2,
          child: ClipOval(
            child: hasAvatar
                ? Image.network(
                    avatarUrl.trim(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        _buildAvatarFallback(initials, isLeft),
                  )
                : _buildAvatarFallback(initials, isLeft),
          ),
        ),

        // Crisp inner white ring separating photo from metallic gold bezel
        Positioned(
          left: cx - avatarRadius,
          top: cy - avatarRadius,
          width: avatarRadius * 2,
          height: avatarRadius * 2,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3.0),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarFallback(String initials, bool isLeft) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLeft
              ? const [Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF1D4ED8)]
              : const [Color(0xFFF472B6), Color(0xFFDB2777), Color(0xFF9D174D)],
        ),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.34),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Text(
            initials,
            style: const TextStyle(
              fontSize: 66,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1.5,
              shadows: [
                Shadow(
                  color: Color(0x450F172A),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Layer 1: Rounded Card Shell + Sky-Blue/White/Blush-Pink BG + Silk Waves
// =============================================================================
class _VsCardShellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cardRect = Rect.fromLTWH(22, 28, 1156, 494);
    final cardRRect = RRect.fromRectAndRadius(
      cardRect,
      const Radius.circular(60),
    );

    // Outer soft drop shadow
    canvas.drawRRect(
      cardRRect.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x2B4E63A3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Interior clipped gradients & bottom silk corner waves
    canvas.save();
    canvas.clipRRect(cardRRect);

    // Main horizontal Sky-Blue → White → Blush-Pink gradient
    canvas.drawRect(
      cardRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.0, -0.35),
          end: Alignment(1.0, 0.25),
          colors: [
            Color(0xFFA8D8FF),
            Color(0xFFCDE9FF),
            Color(0xFFEDF4FF),
            Color(0xFFF8F0FF),
            Color(0xFFFFDBF4),
            Color(0xFFFFC2ED),
          ],
          stops: [0.0, 0.22, 0.46, 0.56, 0.78, 1.0],
        ).createShader(cardRect),
    );

    // Top-center radiant white glow
    final topGlowRect = Rect.fromCenter(
      center: const Offset(600, 84),
      width: 880,
      height: 380,
    );
    canvas.drawOval(
      topGlowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.88),
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(topGlowRect),
    );

    // Side soft light washes
    final leftWashRect = Rect.fromCircle(
      center: const Offset(196, 168),
      radius: 210,
    );
    canvas.drawCircle(
      leftWashRect.center,
      210,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE3F4FF).withValues(alpha: 0.72),
            const Color(0xFFA8D8FF).withValues(alpha: 0.0),
          ],
        ).createShader(leftWashRect),
    );
    final rightWashRect = Rect.fromCircle(
      center: const Offset(1004, 168),
      radius: 210,
    );
    canvas.drawCircle(
      rightWashRect.center,
      210,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0FA).withValues(alpha: 0.72),
            const Color(0xFFFFC2ED).withValues(alpha: 0.0),
          ],
        ).createShader(rightWashRect),
    );

    // Top white glass edge highlight streak
    canvas.drawLine(
      const Offset(88, 38),
      const Offset(1112, 38),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.84)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // ---- Bottom-Left Gold & Electric Blue Silk Waves ----
    final leftGold = Path()
      ..moveTo(16, 376)
      ..cubicTo(138, 438, 314, 484, 560, 522)
      ..lineTo(16, 522)
      ..close();
    canvas.drawPath(
      leftGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(const Rect.fromLTWH(16, 376, 544, 146)),
    );

    // Pearl-white ribbon gap line
    final leftGap = Path()
      ..moveTo(16, 400)
      ..cubicTo(142, 454, 318, 494, 558, 526)
      ..lineTo(542, 526)
      ..cubicTo(308, 498, 136, 462, 16, 410)
      ..close();
    canvas.drawPath(
      leftGap,
      Paint()..color = Colors.white.withValues(alpha: 0.96),
    );

    // Main electric sky-to-royal blue wave
    final leftBlue = Path()
      ..moveTo(16, 410)
      ..cubicTo(140, 464, 312, 502, 540, 528)
      ..lineTo(16, 528)
      ..close();
    canvas.drawPath(
      leftBlue,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF0055C9),
            Color(0xFF027EFF),
            Color(0xFF3FA8FF),
            Color(0xFF87CDFF),
          ],
        ).createShader(const Rect.fromLTWH(16, 410, 524, 118)),
    );

    // Deeper cobalt crease
    final leftDeep = Path()
      ..moveTo(16, 470)
      ..cubicTo(110, 500, 224, 516, 360, 528)
      ..lineTo(16, 528)
      ..close();
    canvas.drawPath(
      leftDeep,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xB80066E0), Color(0xB8003F9E)],
        ).createShader(const Rect.fromLTWH(16, 470, 344, 58)),
    );

    // Blue wave crest highlight rim
    final leftRim = Path()
      ..moveTo(20, 412)
      ..cubicTo(144, 464, 308, 501, 526, 524);
    canvas.drawPath(
      leftRim,
      Paint()
        ..color = const Color(0xD89AD4FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // ---- Bottom-Right Gold & Hot Magenta-Pink Silk Waves (Mirrored) ----
    final rightGold = Path()
      ..moveTo(1184, 376)
      ..cubicTo(1062, 438, 886, 484, 640, 522)
      ..lineTo(1184, 522)
      ..close();
    canvas.drawPath(
      rightGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(const Rect.fromLTWH(640, 376, 544, 146)),
    );

    final rightGap = Path()
      ..moveTo(1184, 400)
      ..cubicTo(1058, 454, 882, 494, 642, 526)
      ..lineTo(658, 526)
      ..cubicTo(892, 498, 1064, 462, 1184, 410)
      ..close();
    canvas.drawPath(
      rightGap,
      Paint()..color = Colors.white.withValues(alpha: 0.96),
    );

    final rightPink = Path()
      ..moveTo(1184, 410)
      ..cubicTo(1060, 464, 888, 502, 660, 528)
      ..lineTo(1184, 528)
      ..close();
    canvas.drawPath(
      rightPink,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [
            Color(0xFFB80452),
            Color(0xFFE61473),
            Color(0xFFFF4C9E),
            Color(0xFFFF94C8),
          ],
        ).createShader(const Rect.fromLTWH(660, 410, 524, 118)),
    );

    final rightDeep = Path()
      ..moveTo(1184, 470)
      ..cubicTo(1090, 500, 976, 516, 840, 528)
      ..lineTo(1184, 528)
      ..close();
    canvas.drawPath(
      rightDeep,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xB8D40A62), Color(0xB88F023E)],
        ).createShader(const Rect.fromLTWH(840, 470, 344, 58)),
    );

    final rightRim = Path()
      ..moveTo(1180, 412)
      ..cubicTo(1056, 464, 892, 501, 674, 524);
    canvas.drawPath(
      rightRim,
      Paint()
        ..color = const Color(0xD8FFB3DD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Subtle white arc bridging bottom center under timer
    final centerArc = Path()
      ..moveTo(380, 518)
      ..quadraticBezierTo(600, 536, 820, 518);
    canvas.drawPath(
      centerArc,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    canvas.restore();

    // Double Glossy Rounded Rim (Sky-to-Pink Outer + Crisp White Inner Bevel)
    canvas.drawRRect(
      cardRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF5BB2FF),
            Color(0xFF9AD0FF),
            Color(0xFFE6E6FF),
            Color(0xFFF7B2E6),
            Color(0xFFF072C6),
          ],
        ).createShader(cardRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 33, 1146, 484),
        const Radius.circular(55),
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.94)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
  }

  @override
  bool shouldRepaint(covariant _VsCardShellPainter oldDelegate) => false;
}

// =============================================================================
// Layer 2: Player Golden Bezel, Ribbon Banner, Score Pill, Dots
// =============================================================================
class _VsPlayerFramePainter extends CustomPainter {
  final double cx;
  final double cy;
  final bool isLeft;
  final String name;
  final String scoreText;
  final List<bool?> rounds;

  const _VsPlayerFramePainter({
    required this.cx,
    required this.cy,
    required this.isLeft,
    required this.name,
    required this.scoreText,
    required this.rounds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Soft shadow + 3D metallic golden circular bezel
    canvas.drawCircle(
      Offset(cx, cy + 9),
      118,
      Paint()
        ..color = const Color(0x38223269)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    final bezelRect = Rect.fromCircle(center: Offset(cx, cy), radius: 118);
    canvas.drawCircle(
      Offset(cx, cy),
      118,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.8, -1.0),
          end: Alignment(0.8, 1.0),
          colors: [
            Color(0xFFFFF7AB),
            Color(0xFFFFCB1A),
            Color(0xFFFFE878),
            Color(0xFFDF8C00),
            Color(0xFFA85600),
          ],
        ).createShader(bezelRect),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      118,
      Paint()
        ..color = const Color(0xFFFFF7B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(Offset(cx, cy), 110, Paint()..color = Colors.white);

    // 2. 3D Folded Swallowtail Name Ribbon Banner
    _drawNameRibbon(canvas, cx, 322, name, isLeft);

    // 5. Porcelain Score Pill with Glowing Green/Pink Star Orb
    _drawScorePill(canvas, cx, 404, scoreText, isLeft);

    // 6. 5 Live Round Indicator Dots inside frosted porcelain pill capsule
    const dotSpacing = 26.0;
    const capsuleY = 466.0;
    final capsuleRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, capsuleY),
        width: 144,
        height: 28,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      capsuleRRect.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x280F172A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(
      capsuleRRect,
      Paint()..color = Colors.white.withValues(alpha: 0.90),
    );
    canvas.drawRRect(
      capsuleRRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final startX = cx - (dotSpacing * 2);
    for (int i = 0; i < 5; i++) {
      final result = i < rounds.length ? rounds[i] : null;
      final Color dotColor;
      if (result == true) {
        dotColor = const Color(0xFF22C55E);
      } else if (result == false) {
        dotColor = const Color(0xFFEF4444);
      } else {
        dotColor = const Color(0xFFCBD5E1);
      }
      final dc = Offset(startX + i * dotSpacing, capsuleY);
      canvas.drawCircle(dc, 7.6, Paint()..color = dotColor);
      canvas.drawCircle(
        dc,
        7.6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
  }

  void _drawNameRibbon(
    Canvas canvas,
    double rcx,
    double rcy,
    String label,
    bool isBlue,
  ) {
    canvas.save();
    canvas.translate(rcx, rcy);

    final tailGrad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isBlue
          ? const [Color(0xFF0459C4), Color(0xFF00388A)]
          : const [Color(0xFFBA0958), Color(0xFF7C023A)],
    ).createShader(const Rect.fromLTWH(-186, -26, 372, 68));
    final foldDark = isBlue ? const Color(0xFF002D73) : const Color(0xFF690030);
    final rimStroke = isBlue ? const Color(0xFF7DC4FF) : const Color(0xFFFF9AD0);

    // Left tail flap + shadow
    final leftTail = Path()
      ..moveTo(-186, -18)
      ..lineTo(-116, -26)
      ..lineTo(-116, 32)
      ..lineTo(-186, 42)
      ..lineTo(-162, 12)
      ..close();
    final rightTail = Path()
      ..moveTo(186, -18)
      ..lineTo(116, -26)
      ..lineTo(116, 32)
      ..lineTo(186, 42)
      ..lineTo(162, 12)
      ..close();

    // Main arched front banner
    final frontPath = Path()
      ..moveTo(-148, -32)
      ..quadraticBezierTo(0, -46, 148, -32)
      ..cubicTo(158, -14, 158, 14, 148, 30)
      ..quadraticBezierTo(0, 18, -148, 30)
      ..cubicTo(-158, 14, -158, -14, -148, -32)
      ..close();

    // Soft drop shadow beneath entire ribbon
    final shadowPaint = Paint()
      ..color = const Color(0x42172452)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    canvas.drawPath(leftTail.shift(const Offset(0, 8)), shadowPaint);
    canvas.drawPath(rightTail.shift(const Offset(0, 8)), shadowPaint);
    canvas.drawPath(frontPath.shift(const Offset(0, 8)), shadowPaint);

    // Tail flaps + dark recessed fold triangles
    canvas.drawPath(leftTail, Paint()..shader = tailGrad);
    canvas.drawPath(rightTail, Paint()..shader = tailGrad);
    canvas.drawPath(
      Path()
        ..moveTo(-148, 26)
        ..lineTo(-116, 18)
        ..lineTo(-116, 35)
        ..close(),
      Paint()..color = foldDark.withValues(alpha: 0.88),
    );
    canvas.drawPath(
      Path()
        ..moveTo(148, 26)
        ..lineTo(116, 18)
        ..lineTo(116, 35)
        ..close(),
      Paint()..color = foldDark.withValues(alpha: 0.88),
    );

    // Front glossy ribbon body
    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isBlue
              ? const [Color(0xFF2299FF), Color(0xFF0570E0), Color(0xFF004EB0)]
              : const [Color(0xFFF2358C), Color(0xFFD40E68), Color(0xFF9E024A)],
          stops: const [0.0, 0.44, 1.0],
        ).createShader(const Rect.fromLTWH(-158, -46, 316, 76)),
    );
    canvas.drawPath(
      frontPath,
      Paint()
        ..color = rimStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Top specular glass highlight curve
    canvas.drawPath(
      Path()
        ..moveTo(-138, -27)
        ..quadraticBezierTo(0, -40, 138, -27),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.56)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    // Crisp player name (auto-fits longer names cleanly)
    final display = label.length > 14 ? '${label.substring(0, 13)}…' : label;
    final fontSize = display.length > 10
        ? 34.0
        : display.length > 7
            ? 40.0
            : 45.0;
    final tp = TextPainter(
      text: TextSpan(
        text: display,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          shadows: const [
            Shadow(
              color: Color(0x5A0B1F54),
              blurRadius: 4,
              offset: Offset(0, 2.5),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 270);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 - 4));

    canvas.restore();
  }

  void _drawScorePill(
    Canvas canvas,
    double pcx,
    double pcy,
    String pts,
    bool isBlue,
  ) {
    const w = 236.0;
    const h = 72.0;
    canvas.save();
    canvas.translate(pcx, pcy);

    final pillRect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final pillRRect = RRect.fromRectAndRadius(
      pillRect,
      const Radius.circular(h / 2),
    );

    canvas.drawRRect(
      pillRRect.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x2E243269)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      pillRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isBlue
              ? const [Color(0xFFFFFFFF), Color(0xFFF3F8FF), Color(0xFFDCEAFF)]
              : const [Color(0xFFFFFFFF), Color(0xFFFFF4FA), Color(0xFFFFDCF0)],
          stops: const [0.0, 0.66, 1.0],
        ).createShader(pillRect),
    );
    canvas.drawRRect(
      pillRRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Top inner porcelain gloss line
    canvas.drawLine(
      const Offset(-w / 2 + 40, -h / 2 + 4),
      const Offset(w / 2 - 40, -h / 2 + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Glowing Green (left) or Hot Pink (right) Star Orb
    const orbX = -w / 2 + 40;
    final orbRect = Rect.fromCircle(
      center: const Offset(orbX, 0),
      radius: 27,
    );
    canvas.drawCircle(
      const Offset(orbX, 0),
      27,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.44),
          radius: 0.92,
          colors: isBlue
              ? const [Color(0xFF5FF542), Color(0xFF0CB828), Color(0xFF047A18)]
              : const [Color(0xFFFF5E94), Color(0xFFE8115C), Color(0xFF9E023C)],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(orbRect),
    );
    canvas.drawCircle(
      const Offset(orbX, 0),
      27,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Tiny glossy oval sheen inside star orb
    canvas.save();
    canvas.translate(orbX - 6, -12);
    canvas.rotate(-0.44);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 20, height: 8),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );
    canvas.restore();

    // 5-point crisp cream star centered in orb
    final star = _starPath(15.5, 7.2).shift(const Offset(orbX, 0.5));
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFF9CC));
    canvas.drawPath(
      star,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    );

    // Bold Navy score text
    final tp = TextPainter(
      text: TextSpan(
        text: pts,
        style: TextStyle(
          color: const Color(0xFF0E1B44),
          fontSize: pts.length > 7 ? 31 : 38,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(24 - tp.width / 2, -tp.height / 2 + 1));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VsPlayerFramePainter oldDelegate) {
    return oldDelegate.name != name ||
        oldDelegate.scoreText != scoreText ||
        oldDelegate.rounds != rounds;
  }
}

// =============================================================================
// Layer 3: Animated Center Heraldic VS Shield + Diagonal Flare + Timer Ring
// =============================================================================
class _VsCenterShieldPainter extends CustomPainter {
  final double t;
  final int remainingSeconds;
  final int totalTurnSeconds;

  const _VsCenterShieldPainter({
    required this.t,
    required this.remainingSeconds,
    required this.totalTurnSeconds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const cx = 600.0;
    final sinT = math.sin(t * 2 * math.pi);
    final shieldBob = sinT * -4.0;
    final auraScale = 0.94 + 0.10 * ((sinT + 1) / 2);

    // 1. Soft pulsing golden-crimson radiant battle aura behind shield
    canvas.save();
    canvas.translate(cx, 174);
    canvas.scale(auraScale);
    final auraRect = Rect.fromCenter(
      center: Offset.zero,
      width: 244,
      height: 248,
    );
    canvas.drawOval(
      auraRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE047).withValues(alpha: 0.72),
            const Color(0xFFFF5722).withValues(alpha: 0.34),
            const Color(0xFFFF1744).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.46, 1.0],
        ).createShader(auraRect),
    );
    canvas.restore();

    // 2. Diagonal radiant lens flare beam sweeping across shield
    canvas.save();
    canvas.translate(cx, 162);
    canvas.rotate(0.453); // ~26 deg
    final beamRect = Rect.fromCenter(
      center: Offset.zero,
      width: 22,
      height: 332,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(beamRect, const Radius.circular(11)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFFFFE66D).withValues(alpha: 0.0),
            const Color(0xFFFFDD4A).withValues(alpha: 0.50),
            Colors.white.withValues(alpha: 0.85 + 0.14 * ((sinT + 1) / 2)),
            const Color(0xFFFFDD4A).withValues(alpha: 0.46),
            const Color(0xFFFFE66D).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.28, 0.50, 0.72, 1.0],
        ).createShader(beamRect),
    );
    canvas.restore();

    // 4. Rising golden embers around shield
    const embers = [
      (x: 518.0, y: 222.0, r: 3.4, c: Color(0xFFFFE55C), d: 0.0),
      (x: 682.0, y: 214.0, r: 3.0, c: Color(0xFFFF9E80), d: 0.25),
      (x: 540.0, y: 118.0, r: 2.6, c: Colors.white, d: 0.50),
      (x: 668.0, y: 106.0, r: 3.2, c: Color(0xFFFFDA26), d: 0.72),
      (x: 600.0, y: 256.0, r: 2.8, c: Color(0xFFFFE082), d: 0.36),
    ];
    for (final em in embers) {
      final ep = (t + em.d) % 1.0;
      final ea = ep < 0.25
          ? ep / 0.25
          : ep > 0.75
              ? (1.0 - ep) / 0.25
              : 1.0;
      canvas.drawCircle(
        Offset(em.x, em.y + 16 - ep * 56),
        em.r * (0.65 + 0.55 * ep),
        Paint()..color = em.c.withValues(alpha: ea.clamp(0.0, 1.0) * 0.9),
      );
    }

    // 5. Heraldic Shield Assembly (float + 3D gold rim + red face + shimmer sweep)
    canvas.save();
    canvas.translate(0, shieldBob);

    final shieldOuter = Path()
      ..moveTo(600, 62)
      ..quadraticBezierTo(642, 86, 696, 87)
      ..lineTo(693, 162)
      ..cubicTo(689, 220, 646, 252, 600, 274)
      ..cubicTo(554, 252, 511, 220, 507, 162)
      ..lineTo(504, 87)
      ..quadraticBezierTo(558, 86, 600, 62)
      ..close();

    final shieldInner = Path()
      ..moveTo(600, 79)
      ..quadraticBezierTo(636, 99, 681, 100)
      ..lineTo(678, 160)
      ..cubicTo(675, 210, 638, 236, 600, 256)
      ..cubicTo(562, 236, 525, 210, 522, 160)
      ..lineTo(519, 100)
      ..quadraticBezierTo(564, 99, 600, 79)
      ..close();

    // Soft glow shadow under shield
    canvas.drawPath(
      shieldOuter.shift(const Offset(0, 12)),
      Paint()
        ..color = const Color(0x52CC4400)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    // 3D extruded amber thickness
    canvas.drawPath(
      shieldOuter.shift(const Offset(0, 6)),
      Paint()..color = const Color(0xFFA84E00),
    );
    // Thick beveled metallic gold outer frame
    canvas.drawPath(
      shieldOuter,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.8, -1.0),
          end: Alignment(0.8, 1.0),
          colors: [
            Color(0xFFFFF7AB),
            Color(0xFFFFCB1A),
            Color(0xFFFFE878),
            Color(0xFFDF8C00),
            Color(0xFFA85600),
          ],
        ).createShader(const Rect.fromLTWH(504, 62, 192, 212)),
    );
    canvas.drawPath(
      shieldOuter,
      Paint()
        ..color = const Color(0xFFFFF7B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Deep bronze groove
    canvas.drawPath(
      shieldInner,
      Paint()
        ..color = const Color(0xFF7A0008)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0,
    );

    // Vivid glossy crimson-red inner face
    canvas.drawPath(
      shieldInner,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.6, -1.0),
          end: Alignment(0.6, 1.0),
          colors: [
            Color(0xFFFF4545),
            Color(0xFFE30B14),
            Color(0xFFB0000C),
            Color(0xFF7C0008),
          ],
          stops: [0.0, 0.46, 0.84, 1.0],
        ).createShader(const Rect.fromLTWH(519, 79, 162, 177)),
    );
    canvas.drawPath(
      shieldInner,
      Paint()
        ..color = const Color(0xFFFF8C94)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Glass reflection & animated shimmer sweep inside red shield face
    canvas.save();
    canvas.clipPath(shieldInner);
    canvas.drawPath(
      Path()
        ..moveTo(506, 74)
        ..lineTo(616, 74)
        ..lineTo(544, 268)
        ..lineTo(506, 268)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );
    final sweepProgress = (t * 1.15).clamp(0.0, 1.0);
    final sx = 430.0 + sweepProgress * 360.0;
    final sweepAlpha = math.sin(sweepProgress * math.pi).clamp(0.0, 1.0) * 0.72;
    if (sweepAlpha > 0.02) {
      canvas.drawPath(
        Path()
          ..moveTo(sx, 70)
          ..lineTo(sx + 54, 70)
          ..lineTo(sx - 24, 274)
          ..lineTo(sx - 78, 274)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: sweepAlpha),
              const Color(0xFFFFE57F).withValues(alpha: sweepAlpha * 0.55),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(sx - 78, 70, 132, 204)),
      );
    }
    canvas.restore();

    // Bold 3D extruded Cream-White "VS" Typography
    final vsBack = TextPainter(
      text: const TextSpan(
        text: 'VS',
        style: TextStyle(
          color: Color(0xFF690007),
          fontSize: 82,
          fontWeight: FontWeight.w900,
          letterSpacing: -2.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    vsBack.paint(canvas, Offset(cx - vsBack.width / 2, 170 - vsBack.height / 2));

    final vsFront = TextPainter(
      text: TextSpan(
        text: 'VS',
        style: TextStyle(
          fontSize: 82,
          fontWeight: FontWeight.w900,
          letterSpacing: -2.5,
          foreground: Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFFFF7D6), Color(0xFFFFE38A)],
            ).createShader(const Rect.fromLTWH(540, 128, 120, 86)),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    vsFront.paint(
      canvas,
      Offset(cx - vsFront.width / 2, 165 - vsFront.height / 2),
    );

    // Corner 4-point twinkling star flare glints
    _drawStarFlare(canvas, 626, 76, 20, 0.78 + 0.22 * math.sin(t * 2 * math.pi));
    _drawStarFlare(
      canvas,
      566,
      254,
      15,
      0.72 + 0.28 * math.sin((t + 0.33) * 2 * math.pi),
    );
    _drawStarFlare(
      canvas,
      686,
      96,
      12,
      0.70 + 0.30 * math.sin((t + 0.66) * 2 * math.pi),
    );

    canvas.restore(); // end shield bob

    // 6. Glossy 3D Porcelain Countdown Timer Ring centered below shield
    const tCy = 392.0;
    const tRadius = 81.0;
    const discRadius = 103.0;
    final timerCenter = const Offset(cx, tCy);
    final timerRect = Rect.fromCircle(center: timerCenter, radius: discRadius);

    final progress = (remainingSeconds / math.max(1, totalTurnSeconds)).clamp(
      0.0,
      1.0,
    );
    final isLowTime = remainingSeconds <= 4;
    final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
    final glowColor = isLowTime
        ? const Color(0xFFE11D48)
        : const Color(0xFF05B832);

    // Soft elevated drop shadow + ambient accent halo (pulses on low time)
    canvas.drawCircle(
      const Offset(cx, tCy + 8),
      discRadius + (isLowTime ? 5 + pulse * 5 : 2),
      Paint()
        ..color = glowColor.withValues(
          alpha: isLowTime ? 0.24 + pulse * 0.16 : 0.14,
        )
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          isLowTime ? 16 + pulse * 4 : 13,
        ),
    );
    canvas.drawCircle(
      const Offset(cx, tCy + 9),
      discRadius,
      Paint()
        ..color = const Color(0x3024346B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // 3D glossy domed glass medallion backing plate (high-contrast pearl bevel)
    canvas.drawCircle(
      timerCenter,
      discRadius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLowTime
              ? const [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFE4E9),
                  Color(0xFFF6BCC7),
                  Color(0xFFFFEBEF),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFE6F0FF),
                  Color(0xFFC2D7F5),
                  Color(0xFFEAF3FF),
                ],
          stops: const [0.0, 0.36, 0.78, 1.0],
        ).createShader(timerRect),
    );

    // Subtle colored radial inner dome glow behind the track
    canvas.drawCircle(
      timerCenter,
      discRadius - 3.5,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.38),
          radius: 1.0,
          colors: isLowTime
              ? const [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFF0F3),
                  Color(0xFFFAD3DC),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFEEF6FF),
                  Color(0xFFCFE2FA),
                ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(timerRect),
    );

    // Prominent glossy softbox glass reflections clipped to the backing disc
    canvas.save();
    canvas.clipPath(Path()..addOval(timerRect));
    // Upper broad curved specular sheen
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(cx - 10, tCy - 60),
        width: discRadius * 1.82,
        height: discRadius * 0.96,
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.32),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(
          Rect.fromCenter(
            center: const Offset(cx - 10, tCy - 60),
            width: discRadius * 1.82,
            height: discRadius * 0.96,
          ),
        ),
    );
    // Subtle bottom bounce light (frosted glass rim reflection)
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(cx, tCy + 86),
        width: discRadius * 1.38,
        height: discRadius * 0.44,
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.white.withValues(alpha: 0.72),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCenter(
            center: const Offset(cx, tCy + 86),
            width: discRadius * 1.38,
            height: discRadius * 0.44,
          ),
        ),
    );
    canvas.restore();

    // Crisp 3D double glass bevel rim around backing disc
    canvas.drawCircle(
      timerCenter,
      discRadius - 0.8,
      Paint()
        ..color = isLowTime
            ? const Color(0x80E11D48)
            : const Color(0x807CA7E3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      timerCenter,
      discRadius - 2.6,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.98),
            Colors.white.withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.88),
          ],
        ).createShader(timerRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    // Bright top-left crescent glint on bezel edge
    canvas.drawArc(
      Rect.fromCircle(center: timerCenter, radius: discRadius - 2.8),
      -math.pi * 0.82,
      math.pi * 0.56,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Recessed groove track with top-down shading
    final trackRect = Rect.fromCircle(center: timerCenter, radius: tRadius);
    canvas.drawCircle(
      timerCenter,
      tRadius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isLowTime
              ? const [Color(0xFFF4DFE4), Color(0xFFFBF1F3)]
              : const [Color(0xFFD6E2F3), Color(0xFFF0F5FC)],
        ).createShader(trackRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17.5,
    );
    // Subtle groove inner shadow & outer bevel highlight
    canvas.drawCircle(
      timerCenter,
      tRadius - 8.2,
      Paint()
        ..color = const Color(0x140F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      timerCenter,
      tRadius + 8.4,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Glossy glowing countdown progress arc
    if (progress > 0) {
      final sweep = 2 * math.pi * progress;
      const startAngle = -math.pi / 2;

      // Soft luminous outer glow under arc
      canvas.drawArc(
        trackRect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = glowColor.withValues(alpha: isLowTime ? 0.42 : 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20.5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.5),
      );

      // Rich glossy SweepGradient arc rotated to start at 12 o'clock
      canvas.drawArc(
        trackRect,
        startAngle,
        sweep,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: 0.0,
            endAngle: 2 * math.pi,
            transform: const GradientRotation(-math.pi / 2),
            colors: isLowTime
                ? const [
                    Color(0xFFFF6B7B),
                    Color(0xFFF41738),
                    Color(0xFFC10F2E),
                    Color(0xFFFF5A6E),
                  ]
                : const [
                    Color(0xFF4BF066),
                    Color(0xFF07BE35),
                    Color(0xFF038C28),
                    Color(0xFF39E355),
                  ],
            stops: const [0.0, 0.38, 0.76, 1.0],
          ).createShader(trackRect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 17.5
          ..strokeCap = StrokeCap.round,
      );

      // Specular glass ribbon along the outer ridge of the active arc
      if (sweep > 0.14) {
        canvas.drawArc(
          Rect.fromCircle(center: timerCenter, radius: tRadius + 3.6),
          startAngle + 0.04,
          sweep - 0.08,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.46)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
      }

      // Luminous leading-edge specular bead at arc head
      final endAngle = startAngle + sweep;
      final tip = Offset(
        cx + math.cos(endAngle) * tRadius,
        tCy + math.sin(endAngle) * tRadius,
      );
      canvas.drawCircle(
        tip,
        5.8,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.50)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      canvas.drawCircle(
        tip,
        3.2,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
    }

    // Elevated glossy inner crystal dome well
    const wellRadius = 64.5;
    final wellRect = Rect.fromCircle(center: timerCenter, radius: wellRadius);
    canvas.drawCircle(
      timerCenter,
      wellRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.22, -0.35),
          radius: 1.05,
          colors: isLowTime
              ? const [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFF1F4),
                  Color(0xFFFCD8E0),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFF2F7FF),
                  Color(0xFFDAE8FA),
                ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(wellRect),
    );
    // Curved glossy specular reflection inside the center well
    canvas.save();
    canvas.clipPath(Path()..addOval(wellRect));
    final wellSheenRect = Rect.fromCenter(
      center: const Offset(cx - 4, tCy - 30),
      width: wellRadius * 1.62,
      height: wellRadius * 0.88,
    );
    canvas.drawOval(
      wellSheenRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.90),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(wellSheenRect),
    );
    canvas.restore();
    // Crisp inner glass rim + top-left glint
    canvas.drawCircle(
      timerCenter,
      wellRadius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      timerCenter,
      wellRadius + 0.9,
      Paint()
        ..color = isLowTime
            ? const Color(0x38E11D48)
            : const Color(0x365B8BD6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Crisp optically centered bold dark-navy (or crimson) countdown number
    final numStr = '$remainingSeconds';
    final numColor = isLowTime
        ? const Color(0xFFD91032)
        : const Color(0xFF0E1B44);
    final numTp = TextPainter(
      text: TextSpan(
        text: numStr,
        style: TextStyle(
          color: numColor,
          fontSize: numStr.length > 2 ? 60 : 78,
          fontWeight: FontWeight.w900,
          fontFamily: 'Inter',
          height: 1.0,
          leadingDistribution: TextLeadingDistribution.even,
          letterSpacing: -2.0,
          fontFeatures: const [FontFeature.tabularFigures()],
          shadows: [
            Shadow(
              color: (isLowTime
                      ? const Color(0xFFE11D48)
                      : const Color(0xFF1E3A8A))
                  .withValues(alpha: 0.16),
              blurRadius: 6,
              offset: const Offset(0, 2.5),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    numTp.paint(canvas, Offset(cx - numTp.width / 2, tCy - numTp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _VsCenterShieldPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.remainingSeconds != remainingSeconds ||
        oldDelegate.totalTurnSeconds != totalTurnSeconds;
  }
}

// =============================================================================
// Shared Pure-Vector Helpers: Star Path & Star Flare
// =============================================================================
Path _starPath(double rOut, double rIn) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final a = -math.pi / 2 + (i * math.pi) / 5;
    final r = i.isEven ? rOut : rIn;
    final pt = Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}

void _drawStarFlare(
  Canvas canvas,
  double cx,
  double cy,
  double r,
  double scale,
) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);
  final glowRect = Rect.fromCircle(center: Offset.zero, radius: r * 1.5);
  canvas.drawCircle(
    Offset.zero,
    r * 1.5,
    Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          const Color(0xFFFFF2AD).withValues(alpha: 0.68),
          const Color(0xFFFFBA00).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.36, 1.0],
      ).createShader(glowRect),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, -r)
      ..lineTo(r * 0.16, -r * 0.16)
      ..lineTo(r, 0)
      ..lineTo(r * 0.16, r * 0.16)
      ..lineTo(0, r)
      ..lineTo(-r * 0.16, r * 0.16)
      ..lineTo(-r, 0)
      ..lineTo(-r * 0.16, -r * 0.16)
      ..close(),
    Paint()..color = Colors.white,
  );
  canvas.restore();
}
