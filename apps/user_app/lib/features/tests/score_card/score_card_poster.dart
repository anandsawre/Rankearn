import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';

/// Immutable live view-model powering the 1080 × 1920 (9:16) Rankearn Score Card.
class ScoreCardData {
  final String cardTitle;
  final String studentName;
  final String roleLabel;
  final String userIdLabel;
  final String badgeText;
  final String rankText;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int accuracyPercent;
  final String scoreValueText;
  final String maxScoreText;
  final String greatTitle;
  final String footLine1;
  final String footLine2;
  final String? photoUrl;

  const ScoreCardData({
    required this.cardTitle,
    required this.studentName,
    required this.roleLabel,
    required this.userIdLabel,
    required this.badgeText,
    required this.rankText,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.accuracyPercent,
    required this.scoreValueText,
    required this.maxScoreText,
    required this.greatTitle,
    required this.footLine1,
    required this.footLine2,
    this.photoUrl,
  });

  factory ScoreCardData.fromResult({
    required TestResultModel result,
    UserProfile? profile,
  }) {
    final name = (profile?.name.trim().isNotEmpty == true)
        ? profile!.name.trim()
        : (result.studentName.trim().isNotEmpty
            ? result.studentName.trim()
            : 'Rankearn Student');

    final photo = (profile?.profilePhotoUrl?.trim().isNotEmpty == true)
        ? profile!.profilePhotoUrl!.trim()
        : (result.studentPhotoUrl?.trim().isNotEmpty == true
            ? result.studentPhotoUrl!.trim()
            : null);

    final totalQ = math.max(1, result.totalQuestions);
    final correct = result.correctCount.clamp(0, totalQ);
    final wrong = result.incorrectCount.clamp(0, totalQ);
    final accPct = result.accuracy.round().clamp(0, 100);

    final rank = result.rank;
    final rankLabel = rank != null && rank > 0 ? _ordinal(rank) : '—';

    final badge = (rank == 1 || accPct >= 80)
        ? 'Top Performer'
        : (accPct >= 60 ? 'High Achiever' : 'Rising Learner');

    final great = accPct >= 80
        ? 'Great Job!'
        : (accPct >= 50 ? 'Keep Going!' : 'Nice Effort!');

    final scoreVal = result.score % 1 == 0
        ? result.score.toInt().toString()
        : result.score.toStringAsFixed(1);
    final maxVal = result.maxScore % 1 == 0
        ? result.maxScore.toInt().toString()
        : result.maxScore.toStringAsFixed(1);

    final address = (profile?.state?.trim().isNotEmpty == true)
        ? profile!.state!.trim()
        : 'India';

    return ScoreCardData(
      cardTitle: 'Score Card',
      studentName: name,
      roleLabel: 'Rankearn Learner',
      userIdLabel: address,
      badgeText: badge,
      rankText: rankLabel,
      totalQuestions: totalQ,
      correctAnswers: correct,
      wrongAnswers: wrong,
      accuracyPercent: accPct,
      scoreValueText: scoreVal,
      maxScoreText: '/$maxVal',
      greatTitle: great,
      footLine1: 'Keep learning, keep earning',
      footLine2: 'and improve your rank!',
      photoUrl: photo,
    );
  }

  static String _ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }
}

/// Exact 1080 × 1920 (9:16) pure-Flutter glossy Score Card poster replicating
/// the HTML/SVG template layer-for-layer. Scales cleanly inside any preview box
/// via `FittedBox` while keeping exact HD export geometry.
class ScoreCardPoster extends StatelessWidget {
  final ScoreCardData data;

  const ScoreCardPoster({super.key, required this.data});

  static const double designWidth = 1080;
  static const double designHeight = 1920;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: designWidth,
        height: designHeight,
        child: ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Layer 1 & 2..9 vector background + card + brand + laurels + trophy + rocket
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScoreCardArtPainter(data: data),
                ),
              ),

              // Layer 2: Official Rankearn Brand Header Lockup (pixel-centered)
              const Positioned(
                left: 0,
                top: 38,
                width: designWidth,
                height: 150,
                child: IgnorePointer(
                  child: _BrandHeaderLockup(),
                ),
              ),

              // Layer 5b: Live uploaded circular profile photo (clipped inside ring)
              if (data.photoUrl != null && data.photoUrl!.isNotEmpty)
                Positioned(
                  left: 294 - 142,
                  top: 564 - 142,
                  width: 284,
                  height: 284,
                  child: ClipOval(
                    child: Image.network(
                      data.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),

              // Foreground overlay: crisp white avatar inner rim + "Top Performer" ribbon
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _AvatarForegroundOverlayPainter(),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: designWidth,
                height: designHeight,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _TopPerformerRibbonPainter(
                      badgeText: data.badgeText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// MAIN 1080 × 1920 PURE-FLUTTER ARTBOARD PAINTER
// =============================================================================
class _ScoreCardArtPainter extends CustomPainter {
  final ScoreCardData data;

  const _ScoreCardArtPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackdrop(canvas);
    _paintScoreCardPill(canvas, data.cardTitle);
    _paintMainGlassCard(canvas);
    _paintProfileSection(canvas, data);
    _paintRankSection(canvas, data.rankText);
    _paintKpiGrid(canvas, data);
    _paintYourScoreBanner(canvas, data);
    _paintFooterSection(canvas, data);
  }

  @override
  bool shouldRepaint(covariant _ScoreCardArtPainter oldDelegate) =>
      oldDelegate.data != data;
}

class _AvatarForegroundOverlayPainter extends CustomPainter {
  const _AvatarForegroundOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Crisp white inner circle edge over real photo
    canvas.drawCircle(
      const Offset(294, 564),
      142,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopPerformerRibbonPainter extends CustomPainter {
  final String badgeText;

  const _TopPerformerRibbonPainter({required this.badgeText});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(290, 692);

    // Shadow
    final frontPath = Path()
      ..moveTo(-166, -24)
      ..quadraticBezierTo(0, -42, 166, -24)
      ..lineTo(166, 28)
      ..quadraticBezierTo(0, 10, -166, 28)
      ..close();

    // Rear angled swallowtail wings
    final wingPaint = Paint()..color = const Color(0xFFD97706);
    canvas.drawPath(
      Path()
        ..moveTo(-192, -12)
        ..lineTo(-132, -22)
        ..lineTo(-132, 28)
        ..lineTo(-196, 36)
        ..lineTo(-174, 12)
        ..close(),
      wingPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(192, -12)
        ..lineTo(132, -22)
        ..lineTo(132, 28)
        ..lineTo(196, 36)
        ..lineTo(174, 12)
        ..close(),
      wingPaint,
    );

    canvas.drawPath(
      frontPath.shift(const Offset(0, 7)),
      Paint()
        ..color = const Color(0x3D220B54)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF45C), Color(0xFFFFD012), Color(0xFFF59E00)],
        ).createShader(const Rect.fromLTRB(-166, -42, 166, 28)),
    );
    canvas.drawPath(
      frontPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 1.6,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-154, -20)
        ..quadraticBezierTo(0, -36, 154, -20),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xCCFFFCE0)
        ..strokeWidth = 2.4,
    );

    // Hot-pink star
    canvas.save();
    canvas.translate(-128, -2);
    canvas.drawPath(_starPath(17.5, 8.2), Paint()..color = const Color(0xFFFF2E63));
    canvas.restore();

    final bFontSize = badgeText.length > 14 ? 25.0 : 30.5;
    _paintText(
      canvas,
      badgeText,
      x: 16,
      y: -1,
      style: TextStyle(
        fontSize: bFontSize,
        fontWeight: FontWeight.w800,
        fontStyle: FontStyle.italic,
        color: const Color(0xFF140B42),
        letterSpacing: -0.5,
      ),
      alignCenterX: true,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TopPerformerRibbonPainter oldDelegate) =>
      oldDelegate.badgeText != badgeText;
}

// =============================================================================
// LAYER 1: BACKDROP, SILK DRAPES, TOP LAURELS & BOTTOM WAVES
// =============================================================================
void _paintBackdrop(Canvas canvas) {
  const full = Rect.fromLTWH(0, 0, 1080, 1920);
  canvas.drawRect(
    full,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.7, -1.0),
        end: Alignment(0.7, 1.0),
        colors: [
          Color(0xFFF3ECFF),
          Color(0xFFFFFFFF),
          Color(0xFFEDE0FF),
          Color(0xFFE3D2FF),
          Color(0xFFF8F5FF),
        ],
        stops: [0.0, 0.18, 0.48, 0.78, 1.0],
      ).createShader(full),
  );

  // Soft radial studio glows
  final topGlow = Rect.fromCenter(center: const Offset(540, 180), width: 1040, height: 520);
  canvas.drawOval(
    topGlow,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFAFFFFFF), Color(0x73FBF7FF), Color(0x00E9DCFF)],
        stops: [0.0, 0.62, 1.0],
      ).createShader(topGlow),
  );
  final botGlow = Rect.fromCenter(center: const Offset(540, 1760), width: 1160, height: 440);
  canvas.drawOval(
    botGlow,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xEBFFFFFF), Color(0x8AF7F2FF), Color(0x00DFD0FF)],
        stops: [0.0, 0.56, 1.0],
      ).createShader(botGlow),
  );

  // Top silk corner drapes
  final topSilkPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x6BC490FF), Color(0x38E2CCFF), Color(0x00FFFFFF)],
      stops: [0.0, 0.60, 1.0],
    ).createShader(const Rect.fromLTWH(0, 0, 1080, 300));
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(290, 0)
      ..cubicTo(210, 110, 120, 205, 0, 268)
      ..close(),
    topSilkPaint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(1080, 0)
      ..lineTo(820, 0)
      ..cubicTo(890, 100, 965, 180, 1080, 236)
      ..close(),
    topSilkPaint,
  );

  // Faint botanical laurel sprigs flanking top corners
  canvas.saveLayer(full, Paint()..color = const Color(0x57FFFFFF));
  _drawBgSprig(canvas, 126, 152, mirror: false);
  _drawBgSprig(canvas, 972, 92, mirror: true);
  canvas.restore();

  // Bottom sweeping golden & violet silk ribbons
  canvas.drawPath(
    Path()
      ..moveTo(0, 1742)
      ..cubicTo(130, 1802, 260, 1852, 420, 1920)
      ..lineTo(0, 1920)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEF4D), Color(0xFFFFC812), Color(0xFFFF9900)],
      ).createShader(const Rect.fromLTWH(0, 1742, 420, 178)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, 1776)
      ..cubicTo(145, 1834, 290, 1882, 456, 1920)
      ..lineTo(0, 1920)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFA84CFF), Color(0xFF7C1CF0), Color(0xFF4E08B8)],
      ).createShader(const Rect.fromLTWH(0, 1776, 456, 144)),
  );

  canvas.drawPath(
    Path()
      ..moveTo(1080, 1656)
      ..cubicTo(950, 1720, 820, 1810, 640, 1920)
      ..lineTo(1080, 1920)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xB8C482FF), Color(0x70D8B4FE), Color(0x00FFFFFF)],
      ).createShader(const Rect.fromLTWH(640, 1656, 440, 264)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(1080, 1732)
      ..cubicTo(920, 1796, 760, 1862, 566, 1920)
      ..lineTo(1080, 1920)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFFA238FF), Color(0xFF7E1CE8), Color(0xFF4F0AC4)],
      ).createShader(const Rect.fromLTWH(566, 1732, 514, 188)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(1080, 1808)
      ..cubicTo(940, 1848, 810, 1888, 668, 1920)
      ..lineTo(1080, 1920)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xE07A0CE0), Color(0xE0C026F5), Color(0xE09E20E8)],
      ).createShader(const Rect.fromLTWH(668, 1808, 412, 112)),
  );
}

void _drawBgSprig(Canvas canvas, double cx, double cy, {required bool mirror}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (mirror) canvas.scale(-1, 1);
  canvas.rotate(-12 * math.pi / 180);

  canvas.drawPath(
    Path()
      ..moveTo(0, 78)
      ..cubicTo(-10, 26, -14, -28, -4, -78),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF8B5CF6)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round,
  );
  final leaf = Path()
    ..moveTo(0, 0)
    ..cubicTo(-9, -14, -8, -30, 0, -38)
    ..cubicTo(8, -30, 9, -14, 0, 0)
    ..close();
  final leafPaint = Paint()..color = const Color(0xFFA78BFA);
  for (final (x, y, a, s) in const [
    (-5.0, 54.0, -42.0, 1.05),
    (4.0, 46.0, 40.0, 0.96),
    (-10.0, 20.0, -38.0, 1.15),
    (2.0, 12.0, 42.0, 1.08),
    (-12.0, -18.0, -32.0, 1.1),
    (0.0, -24.0, 36.0, 1.0),
    (-8.0, -52.0, -22.0, 0.92),
    (-2.0, -74.0, 10.0, 0.85),
  ]) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(a * math.pi / 180);
    canvas.scale(s);
    canvas.drawPath(leaf, leafPaint);
    canvas.restore();
  }
  canvas.restore();
}

// =============================================================================
// LAYER 2: PROFESSIONAL CENTERED RANKEARN BRAND HEADER LOCKUP
// =============================================================================
class _BrandHeaderLockup extends StatelessWidget {
  const _BrandHeaderLockup();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Glossy white rounded-square badge framing official Rankearn R logo
          Container(
            width: 126,
            height: 126,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFF6F4FF)],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x222E1065),
                  blurRadius: 22,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x10182258),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/rankearn_logo.png',
              fit: BoxFit.contain,
              gaplessPlayback: true,
            ),
          ),
          const SizedBox(width: 24),

          // Crisp upright wordmark + tight subtitle row
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF00AD43), Color(0xFF007530)],
                    ).createShader(bounds),
                    child: const Text(
                      'Rank',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 80,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2.6,
                        height: 0.98,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFA800), Color(0xFFE64A00)],
                    ).createShader(bounds),
                    child: const Text(
                      'earn',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 80,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2.6,
                        height: 0.98,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "India's 1st Learning with",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF28315A),
                      letterSpacing: -0.2,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFFFE761),
                          Color(0xFFFFC814),
                          Color(0xFFF59E00),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFFFF3A1),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x2BD97706),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Earning',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF331B00),
                        letterSpacing: -0.1,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Platform',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF28315A),
                      letterSpacing: -0.2,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// LAYER 3: GLOSSY PURPLE "SCORE CARD" CAPSULE + 3D CLIPBOARD
// =============================================================================
void _paintScoreCardPill(Canvas canvas, String title) {
  final pill = RRect.fromRectAndRadius(const Rect.fromLTWH(162, 214, 756, 132), const Radius.circular(66));
  canvas.drawRRect(
    pill.shift(const Offset(0, 12)),
    Paint()
      ..color = const Color(0x57580EC4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
  canvas.drawRRect(
    pill,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFA83BFF), Color(0xFF7E1CE8), Color(0xFF5B0EC4), Color(0xFF7C1CF0)],
        stops: [0.0, 0.30, 0.68, 1.0],
      ).createShader(pill.outerRect),
  );
  canvas.drawRRect(
    pill,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..shader = const LinearGradient(
        colors: [Color(0xFFF5C7FF), Color(0xFFFFFFFF), Color(0xFFE0A8FF), Color(0xFFFFD966)],
      ).createShader(pill.outerRect),
  );

  // Soft top sheen dome
  canvas.save();
  canvas.clipRRect(pill);
  canvas.drawPath(
    Path()
      ..moveTo(162, 214)
      ..lineTo(918, 214)
      ..lineTo(918, 260)
      ..quadraticBezierTo(540, 286, 162, 260)
      ..close(),
    Paint()..color = const Color(0x33FFFFFF),
  );
  canvas.restore();

  // Tilted 3D glossy purple clipboard
  canvas.save();
  canvas.translate(274, 274);
  canvas.rotate(-10 * math.pi / 180);
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-62, -56, 116, 134), const Radius.circular(16)),
    Paint()..color = const Color(0xFF3C078A),
  );
  final board = RRect.fromRectAndRadius(const Rect.fromLTWH(-58, -62, 116, 134), const Radius.circular(15));
  canvas.drawRRect(
    board,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFBD6BFF), Color(0xFF7C1CF0), Color(0xFF4E08AB)],
      ).createShader(board.outerRect),
  );
  canvas.drawRRect(
    board,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFE9D5FF)
      ..strokeWidth = 2.4,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-46, -48, 92, 108), const Radius.circular(8)),
    Paint()..color = const Color(0xFFF8F4FF),
  );
  // Clasp
  canvas.drawPath(
    Path()
      ..moveTo(-24, -60)
      ..cubicTo(-20, -78, 20, -78, 24, -60)
      ..lineTo(28, -44)
      ..lineTo(-28, -44)
      ..close(),
    Paint()..color = const Color(0xFFB06AFF),
  );
  // 3 checklist rows
  for (final ry in const [-28.0, 0.0, 28.0]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-34, ry - 10, 20, 20), const Radius.circular(5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFF6D28D9)
        ..strokeWidth = 3,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-30, ry)
        ..lineTo(-25, ry + 5)
        ..lineTo(-16, ry - 6),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFF8B1CF0)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawLine(
      Offset(-6, ry - 2),
      Offset(34, ry - 2),
      Paint()
        ..color = const Color(0xFF6B21A8)
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(-6, ry + 7),
      Offset(20, ry + 7),
      Paint()
        ..color = const Color(0xFFC084FC)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }
  canvas.restore();

  _paintText(
    canvas,
    title,
    x: 616,
    y: 282,
    style: const TextStyle(
      fontSize: 74,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: Colors.white,
      letterSpacing: -1.4,
      shadows: [Shadow(color: Color(0x61280566), blurRadius: 8, offset: Offset(0, 4))],
    ),
    alignCenterX: true,
  );

  _drawGoldenBursts(canvas, 906, 240, scale: 0.95, rotDeg: 22);
  _drawSparkle(canvas, const Offset(536, 346), 18, const Color(0xFFFFF8C4));
  _drawSparkle(canvas, const Offset(168, 286), 14, Colors.white);
}

// =============================================================================
// LAYER 4: FROSTED PORCELAIN MAIN CARD
// =============================================================================
void _paintMainGlassCard(Canvas canvas) {
  final card = RRect.fromRectAndRadius(const Rect.fromLTWH(48, 388, 984, 1236), const Radius.circular(58));
  canvas.drawRRect(
    card.shift(const Offset(0, 16)),
    Paint()
      ..color = const Color(0x246026C4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
  );
  canvas.drawRRect(
    card,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF0FFFFFF), Color(0xEBFBF9FF), Color(0xEBEFE8FF)],
        stops: [0.0, 0.34, 1.0],
      ).createShader(card.outerRect),
  );
  canvas.drawRRect(
    card,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 4.5,
  );
  // Subtle frosted inner zone behind trophy & KPIs
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(64, 726, 952, 880), const Radius.circular(46)),
    Paint()..color = const Color(0x45FFFFFF),
  );
}

// =============================================================================
// LAYER 5: PROFILE ROW (Ring, Fallback Avatar, Name, Verified Seal, Role, ID)
// =============================================================================
void _paintProfileSection(Canvas canvas, ScoreCardData data) {
  const c = Offset(294, 564);
  canvas.drawCircle(
    c.translate(0, 8),
    151,
    Paint()
      ..color = const Color(0x3D220B54)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
  );
  canvas.drawCircle(
    c,
    151,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFC084FC), Color(0xFF8B2CF5), Color(0xFFA855F7)],
      ).createShader(Rect.fromCircle(center: c, radius: 151)),
  );
  canvas.drawCircle(c, 144, Paint()..color = Colors.white);
  // Clean studio fallback avatar (visible when no uploaded photo or image fails)
  canvas.drawCircle(
    c,
    142,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF3ECFF), Color(0xFFDCD0FF)],
      ).createShader(Rect.fromCircle(center: c, radius: 142)),
  );
  canvas.drawCircle(Offset(c.dx, c.dy - 34), 48, Paint()..color = const Color(0xFF8B2CF5));
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: 142)));
  canvas.drawOval(
    Rect.fromCenter(center: Offset(c.dx, c.dy + 98), width: 178, height: 158),
    Paint()..color = const Color(0xFF6D19D9),
  );
  canvas.restore();

  // Vertical divider
  canvas.drawLine(
    const Offset(498, 448),
    const Offset(498, 676),
    Paint()
      ..color = const Color(0xFFD4BDFA)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round,
  );

  // Student Name + Scalloped Verified Seal
  final nameSize = data.studentName.length > 13 ? 48.0 : (data.studentName.length > 10 ? 56.0 : 66.0);
  final nameTp = TextPainter(
    text: TextSpan(
      text: data.studentName,
      style: TextStyle(
        fontSize: nameSize,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF120A3D),
        letterSpacing: -1.2,
        height: 1.0,
      ),
    ),
    maxLines: 1,
    ellipsis: '…',
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 400);
  nameTp.paint(canvas, Offset(538, 498 - nameTp.height / 2));

  final badgeX = math.min(980.0, 538.0 + nameTp.width + 42.0);
  canvas.save();
  canvas.translate(badgeX, 498);
  canvas.drawPath(
    _sealPath(31, 25.5, 10),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFBD6BFF), Color(0xFF7C1CF0), Color(0xFF4E08AB)],
      ).createShader(const Rect.fromLTWH(-31, -31, 62, 62)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-11, 1)
      ..lineTo(-3, 9)
      ..lineTo(12, -8),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
  canvas.restore();

  // Mini Graduation Cap + Role Label
  canvas.save();
  canvas.translate(574, 566);
  canvas.drawPath(
    Path()
      ..moveTo(0, -16)
      ..lineTo(32, -2)
      ..lineTo(0, 12)
      ..lineTo(-32, -2)
      ..close(),
    Paint()..color = const Color(0xFF7C1CF0),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-18, 5)
      ..lineTo(-18, 17)
      ..cubicTo(-18, 25, 18, 25, 18, 17)
      ..lineTo(18, 5)
      ..lineTo(0, 13)
      ..close(),
    Paint()..color = const Color(0xFF5B0EC4),
  );
  canvas.restore();

  _paintText(
    canvas,
    data.roleLabel,
    x: 622,
    y: 566,
    style: const TextStyle(
      fontFamily: 'Inter',
      fontSize: 30,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1F244A),
      letterSpacing: -0.3,
    ),
  );

  // Student Address (clean no-pill row aligned directly under cap + Rankearn Learner)
  canvas.save();
  canvas.translate(574, 629);
  final pinPath = Path()
    ..moveTo(0, 20)
    ..cubicTo(-11.5, 7, -17, -2, -17, -8.5)
    ..cubicTo(-17, -18, -9.5, -24, 0, -24)
    ..cubicTo(9.5, -24, 17, -18, 17, -8.5)
    ..cubicTo(17, -2, 11.5, 7, 0, 20)
    ..close();
  canvas.drawPath(
    pinPath,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF9333EA), Color(0xFF5B0EC4)],
      ).createShader(const Rect.fromLTWH(-17, -24, 34, 44)),
  );
  canvas.drawCircle(
    const Offset(0, -8.5),
    6.2,
    Paint()..color = Colors.white,
  );
  canvas.restore();

  final addrPainter = TextPainter(
    text: TextSpan(
      text: data.userIdLabel,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4C14B5),
        letterSpacing: -0.2,
      ),
    ),
    maxLines: 1,
    ellipsis: '…',
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 364);
  addrPainter.paint(canvas, Offset(622, 628 - addrPainter.height / 2));
}

// =============================================================================
// LAYER 6: TROPHY + PURPLE LAURELS + "YOUR RANK" + 3D "1st" RIBBON
// =============================================================================
void _paintRankSection(Canvas canvas, String rankText) {
  _drawPurpleLaurel(canvas, 300, 862, mirror: false);
  _drawPurpleLaurel(canvas, 300, 862, mirror: true);
  _drawGoldenTrophy(canvas, 300, 870, scale: 1.38);
  _drawGoldenBursts(canvas, 409, 782, scale: 1.0, rotDeg: -8);

  // "Your Rank" lavender pill
  final rankPill = RRect.fromRectAndRadius(const Rect.fromLTWH(574, 766, 314, 68), const Radius.circular(34));
  canvas.drawRRect(rankPill, Paint()..color = const Color(0xFFDFD0FF));
  canvas.drawRRect(
    rankPill,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 2.2,
  );
  _paintText(
    canvas,
    'Your Rank',
    x: 731,
    y: 801,
    style: const TextStyle(
      fontSize: 38,
      fontWeight: FontWeight.w800,
      color: Color(0xFF140B42),
      letterSpacing: -0.6,
    ),
    alignCenterX: true,
  );

  // Giant 3D folded royal-purple swallowtail ribbon
  canvas.save();
  canvas.translate(722, 916);
  final wingPaint = Paint()
    ..shader = const LinearGradient(
      colors: [Color(0xFF7E22CE), Color(0xFF4C09A3)],
    ).createShader(const Rect.fromLTRB(-212, -48, 204, 68));
  canvas.drawPath(
    Path()
      ..moveTo(-212, -38)
      ..lineTo(-142, -48)
      ..lineTo(-142, 54)
      ..lineTo(-212, 68)
      ..lineTo(-184, 14)
      ..close(),
    wingPaint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(204, -38)
      ..lineTo(138, -48)
      ..lineTo(138, 54)
      ..lineTo(204, 68)
      ..lineTo(178, 14)
      ..close(),
    wingPaint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-166, 46)
      ..lineTo(-142, 38)
      ..lineTo(-142, 56)
      ..close(),
    Paint()..color = const Color(0xFF2E056E),
  );
  canvas.drawPath(
    Path()
      ..moveTo(162, 46)
      ..lineTo(138, 38)
      ..lineTo(138, 56)
      ..close(),
    Paint()..color = const Color(0xFF2E056E),
  );

  final front = Path()
    ..moveTo(-166, -58)
    ..quadraticBezierTo(-2, -70, 162, -58)
    ..cubicTo(174, -30, 174, 26, 162, 52)
    ..quadraticBezierTo(-2, 40, -166, 52)
    ..cubicTo(-178, 26, -178, -30, -166, -58)
    ..close();
  canvas.drawPath(
    front.shift(const Offset(0, 12)),
    Paint()
      ..color = const Color(0x57580EC4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
  canvas.drawPath(
    front,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF9B3DFF), Color(0xFF7714E8), Color(0xFF5308B8)],
      ).createShader(const Rect.fromLTRB(-178, -70, 174, 52)),
  );
  canvas.drawPath(
    front,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFD89CFF)
      ..strokeWidth = 2.4,
  );
  _paintText(
    canvas,
    rankText,
    x: -2,
    y: -4,
    style: TextStyle(
      fontSize: rankText.length > 4 ? 72 : 112,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: Colors.white,
      letterSpacing: -2.5,
      shadows: const [Shadow(color: Color(0x61280566), blurRadius: 8, offset: Offset(0, 4))],
    ),
    alignCenterX: true,
  );
  canvas.restore();
}

// =============================================================================
// LAYER 7: 2×2 GLOSSY PASTEL KPI GRID
// =============================================================================
void _paintKpiGrid(Canvas canvas, ScoreCardData data) {
  final tiles = [
    (
      x: 86.0,
      y: 1036.0,
      colors: const [Color(0xFFFFFFFF), Color(0xFFF3EBFF), Color(0xFFDFD0FF)],
      label: 'Total Questions',
      val: '${data.totalQuestions}',
      valColor: const Color(0xFF2B0888),
      kind: 'questions',
    ),
    (
      x: 554.0,
      y: 1036.0,
      colors: const [Color(0xFFFFFFFF), Color(0xFFE3FCED), Color(0xFFBCF2D4)],
      label: 'Correct Answers',
      val: '${data.correctAnswers}',
      valColor: const Color(0xFF111B44),
      kind: 'correct',
    ),
    (
      x: 86.0,
      y: 1204.0,
      colors: const [Color(0xFFFFFFFF), Color(0xFFFFEDF5), Color(0xFFFFD1E6)],
      label: 'Wrong Answers',
      val: '${data.wrongAnswers}',
      valColor: const Color(0xFF160A42),
      kind: 'wrong',
    ),
    (
      x: 554.0,
      y: 1204.0,
      colors: const [Color(0xFFFFFEF5), Color(0xFFFFF4C8), Color(0xFFFFE599)],
      label: 'Accuracy',
      val: '${data.accuracyPercent}%',
      valColor: const Color(0xFF140B42),
      kind: 'accuracy',
    ),
  ];

  for (final t in tiles) {
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(t.x, t.y, 440, 144), const Radius.circular(34));
    canvas.drawRRect(
      rect.shift(const Offset(0, 8)),
      Paint()
        ..color = const Color(0x2452269E)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: t.colors,
          stops: const [0.0, 0.52, 1.0],
        ).createShader(rect.outerRect),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 3.4,
    );
    // Subtle top porcelain glass sheen inside each KPI card
    canvas.save();
    canvas.clipRRect(rect);
    canvas.drawRect(
      Rect.fromLTWH(t.x, t.y, 440, 56),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(t.x, t.y, 440, 56)),
    );
    canvas.restore();
    _drawKpiIcon(canvas, t.kind, t.x + 80, t.y + 72);
    _paintText(
      canvas,
      t.label,
      x: t.x + 150,
      y: t.y + 46,
      style: const TextStyle(
        fontSize: 27.5,
        fontWeight: FontWeight.w800,
        color: Color(0xFF120B42),
        letterSpacing: -0.5,
      ),
    );
    _paintText(
      canvas,
      t.val,
      x: t.x + 150,
      y: t.y + 102,
      style: TextStyle(
        fontSize: 66,
        fontWeight: FontWeight.w900,
        color: t.valColor,
        letterSpacing: -1.6,
      ),
    );
  }
}

void _drawKpiIcon(Canvas canvas, String kind, double cx, double cy) {
  canvas.save();
  canvas.translate(cx, cy);
  if (kind == 'questions') {
    final board = RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -32, 68, 74), const Radius.circular(14));
    canvas.drawRRect(
      board.shift(const Offset(0, 7)),
      Paint()
        ..color = const Color(0x3D6D28D9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      board,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC87AFF), Color(0xFF7C1CF0), Color(0xFF4E08AB)],
        ).createShader(board.outerRect),
    );
    canvas.drawRRect(
      board,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x88FFFFFF)
        ..strokeWidth = 2.0,
    );
    canvas.save();
    canvas.clipRRect(board);
    canvas.drawOval(
      const Rect.fromLTWH(-42, -48, 84, 52),
      Paint()..color = const Color(0x40FFFFFF),
    );
    canvas.restore();
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -42, 32, 15), const Radius.circular(6)),
      Paint()..color = const Color(0xFF9333EA),
    );
    _paintText(
      canvas,
      '?',
      x: 0,
      y: 7,
      style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w900, color: Colors.white),
      alignCenterX: true,
    );
  } else if (kind == 'correct') {
    canvas.drawCircle(
      const Offset(0, 7),
      37,
      Paint()
        ..color = const Color(0x3D059669)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      Offset.zero,
      38,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.45),
          colors: [Color(0xFF8CFF6A), Color(0xFF19BD2C), Color(0xFF057A17)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 38)),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 36)));
    canvas.drawOval(
      const Rect.fromLTWH(-36, -42, 72, 40),
      Paint()..color = const Color(0x45FFFFFF),
    );
    canvas.restore();
    canvas.drawCircle(Offset.zero, 38, Paint()..style = PaintingStyle.stroke..color = const Color(0xFFD9FFE0)..strokeWidth = 2.4);
    canvas.drawPath(
      Path()
        ..moveTo(-16, 2)
        ..lineTo(-4, 14)
        ..lineTo(18, -12),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  } else if (kind == 'wrong') {
    canvas.drawCircle(
      const Offset(0, 7),
      37,
      Paint()
        ..color = const Color(0x3DD91C42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      Offset.zero,
      38,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.45),
          colors: [Color(0xFFFF7A8A), Color(0xFFF22949), Color(0xFFB8062A)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 38)),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 36)));
    canvas.drawOval(
      const Rect.fromLTWH(-36, -42, 72, 40),
      Paint()..color = const Color(0x42FFFFFF),
    );
    canvas.restore();
    canvas.drawCircle(Offset.zero, 38, Paint()..style = PaintingStyle.stroke..color = const Color(0xFFFFE0E6)..strokeWidth = 2.4);
    final xp = Paint()
      ..color = Colors.white
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-13, -13), const Offset(13, 13), xp);
    canvas.drawLine(const Offset(13, -13), const Offset(-13, 13), xp);
  } else {
    canvas.drawCircle(
      const Offset(0, 7),
      38,
      Paint()
        ..color = const Color(0x38D91C42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(Offset.zero, 39, Paint()..color = const Color(0xFFE81442));
    canvas.drawCircle(Offset.zero, 29, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 20, Paint()..color = const Color(0xFFE81442));
    canvas.drawCircle(Offset.zero, 11, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 5.5, Paint()..color = const Color(0xFFE81442));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 38)));
    canvas.drawOval(
      const Rect.fromLTWH(-38, -42, 76, 38),
      Paint()..color = const Color(0x36FFFFFF),
    );
    canvas.restore();
    canvas.drawLine(
      const Offset(2, -2),
      const Offset(34, -34),
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }
  canvas.restore();
}

// =============================================================================
// LAYER 8: GIANT GLOSSY PURPLE "YOUR SCORE" BANNER
// =============================================================================
void _paintYourScoreBanner(Canvas canvas, ScoreCardData data) {
  final rect = RRect.fromRectAndRadius(const Rect.fromLTWH(86, 1384, 908, 212), const Radius.circular(56));
  canvas.drawRRect(
    rect.shift(const Offset(0, 12)),
    Paint()
      ..color = const Color(0x57580EC4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
  canvas.drawRRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9E3AFF), Color(0xFF7719E8), Color(0xFF5A0CC4), Color(0xFF8522F2)],
        stops: [0.0, 0.34, 0.68, 1.0],
      ).createShader(rect.outerRect),
  );
  canvas.drawRRect(
    rect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..shader = const LinearGradient(
        colors: [Color(0xFFF5C7FF), Color(0xFFFFFFFF), Color(0xFFE0A8FF), Color(0xFFFFD966)],
      ).createShader(rect.outerRect),
  );

  // Smooth curved glossy glass sheen + radial gold medal backlight
  canvas.save();
  canvas.clipRRect(rect);
  canvas.drawPath(
    Path()
      ..moveTo(86, 1384)
      ..lineTo(994, 1384)
      ..lineTo(994, 1468)
      ..quadraticBezierTo(540, 1512, 86, 1468)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x36FFFFFF), Color(0x0BFFFFFF)],
      ).createShader(const Rect.fromLTWH(86, 1384, 908, 128)),
  );
  final medalGlowRect = Rect.fromCircle(center: const Offset(264, 1478), radius: 132);
  canvas.drawOval(
    medalGlowRect,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x52FFE066), Color(0x1AFFB800), Color(0x00FFB800)],
      ).createShader(medalGlowRect),
  );
  canvas.restore();

  // Left golden star medal + hot-pink swallowtail ribbons
  canvas.save();
  canvas.translate(264, 1476);
  final ribP = Paint()
    ..shader = const LinearGradient(
      colors: [Color(0xFFFF4D88), Color(0xFFEA1C60), Color(0xFFB50B42)],
    ).createShader(const Rect.fromLTRB(-52, 24, 52, 100));
  canvas.drawPath(
    Path()..moveTo(-28, 24)..lineTo(-50, 96)..lineTo(-20, 82)..lineTo(-4, 100)..lineTo(2, 34)..close(),
    ribP,
  );
  canvas.drawPath(
    Path()..moveTo(28, 24)..lineTo(52, 96)..lineTo(20, 82)..lineTo(4, 100)..lineTo(-2, 34)..close(),
    ribP,
  );
  canvas.drawCircle(const Offset(0, 4), 62, Paint()..color = const Color(0xFFB85C00));
  canvas.drawCircle(
    Offset.zero,
    62,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF8A8), Color(0xFFFFDD26), Color(0xFFF5A500), Color(0xFFC46000)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 62)),
  );
  canvas.drawCircle(Offset.zero, 43, Paint()..color = const Color(0xFFFFD012));
  canvas.drawPath(_starPath(31, 14.5), Paint()..color = const Color(0xFFFFF26E));
  canvas.restore();

  canvas.drawLine(
    const Offset(392, 1422),
    const Offset(392, 1560),
    Paint()
      ..color = const Color(0xA6E9D5FF)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round,
  );

  _paintText(
    canvas,
    'Your Score',
    x: 616,
    y: 1438,
    style: const TextStyle(
      fontSize: 43,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      color: Colors.white,
      letterSpacing: -0.6,
    ),
    alignCenterX: true,
  );

  final scoreTp = TextPainter(
    text: TextSpan(
      text: data.scoreValueText,
      style: TextStyle(
        fontSize: data.scoreValueText.length > 3 ? 96 : 122,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: -3.2,
        height: 1.0,
        foreground: Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF97A), Color(0xFFFFD812), Color(0xFFFF9900)],
          ).createShader(const Rect.fromLTWH(460, 1470, 220, 110)),
        shadows: const [Shadow(color: Color(0x61280566), blurRadius: 8, offset: Offset(0, 4))],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  scoreTp.paint(canvas, Offset(618 - scoreTp.width, 1524 - scoreTp.height / 2));

  _paintText(
    canvas,
    data.maxScoreText,
    x: 632,
    y: 1528,
    style: const TextStyle(
      fontSize: 74,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      color: Color(0xFFF5EDFF),
      letterSpacing: -1.6,
      shadows: [Shadow(color: Color(0x61280566), blurRadius: 8, offset: Offset(0, 4))],
    ),
  );
  _drawSparkle(canvas, const Offset(818, 1384), 16, Colors.white);
}

// =============================================================================
// LAYER 9: ROCKET + "GREAT JOB!" + 2-LINE FOOTER
// =============================================================================
void _paintFooterSection(Canvas canvas, ScoreCardData data) {
  canvas.save();
  canvas.translate(292, 1698);
  canvas.rotate(50 * math.pi / 180);

  // Flame trail
  canvas.drawPath(
    Path()..moveTo(-20, 44)..quadraticBezierTo(-26, 86, 0, 118)..quadraticBezierTo(26, 86, 20, 44)..close(),
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF04D), Color(0xFFFF8C00), Color(0x33FF2E00)],
      ).createShader(const Rect.fromLTWH(-26, 44, 52, 74)),
  );
  // Pink-magenta fins
  final finP = Paint()
    ..shader = const LinearGradient(
      colors: [Color(0xFFFF4DB8), Color(0xFFE0127C), Color(0xFF9C088A)],
    ).createShader(const Rect.fromLTWH(-46, 10, 92, 40));
  canvas.drawPath(Path()..moveTo(-22, 10)..lineTo(-46, 36)..lineTo(-40, 50)..lineTo(-18, 38)..close(), finP);
  canvas.drawPath(Path()..moveTo(22, 10)..lineTo(46, 36)..lineTo(40, 50)..lineTo(18, 38)..close(), finP);
  // Fuselage
  canvas.drawPath(
    Path()
      ..moveTo(0, -64)
      ..cubicTo(24, -38, 30, 0, 24, 44)
      ..lineTo(-24, 44)
      ..cubicTo(-30, 0, -24, -38, 0, -64)
      ..close(),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF0ECFF), Color(0xFFC4B5FD)],
      ).createShader(const Rect.fromLTWH(-30, -64, 60, 108)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, -64)
      ..cubicTo(12, -50, 20, -34, 22, -24)
      ..quadraticBezierTo(0, -16, -22, -24)
      ..cubicTo(-20, -34, -12, -50, 0, -64)
      ..close(),
    finP,
  );
  canvas.drawCircle(const Offset(0, 2), 14, Paint()..color = const Color(0xFF6D28D9));
  canvas.drawCircle(const Offset(0, 2), 10.5, Paint()..color = const Color(0xFF60A5FA));
  canvas.drawCircle(const Offset(-3.5, -1.5), 3.4, Paint()..color = const Color(0xBFFFFFFF));
  canvas.restore();

  // Yellow brush smear
  canvas.save();
  canvas.translate(578, 1712);
  canvas.rotate(-3 * math.pi / 180);
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-220, -40, 440, 80), const Radius.circular(36)),
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEC42), Color(0xFFFFE126), Color(0x2EFFE878)],
      ).createShader(const Rect.fromLTWH(-220, -40, 440, 80)),
  );
  canvas.restore();

  _paintText(
    canvas,
    data.greatTitle,
    x: 582,
    y: 1708,
    style: const TextStyle(
      fontSize: 70,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: Color(0xFF3724BA),
      letterSpacing: -1.6,
    ),
    alignCenterX: true,
  );
  _drawGoldenBursts(canvas, 796, 1702, scale: 0.92, rotDeg: 46);

  _paintText(
    canvas,
    data.footLine1,
    x: 540,
    y: 1796,
    style: const TextStyle(
      fontSize: 34.5,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      color: Color(0xFF180D48),
      letterSpacing: -0.5,
    ),
    alignCenterX: true,
  );
  _paintText(
    canvas,
    data.footLine2,
    x: 540,
    y: 1842,
    style: const TextStyle(
      fontSize: 34.5,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      color: Color(0xFF180D48),
      letterSpacing: -0.5,
    ),
    alignCenterX: true,
  );
}

// =============================================================================
// SHARED VECTOR PRIMITIVES
// =============================================================================
void _drawPurpleLaurel(Canvas canvas, double cx, double cy, {required bool mirror}) {
  canvas.save();
  canvas.translate(cx, cy);
  if (mirror) canvas.scale(-1, 1);

  const arcR = 112.0;
  const startDeg = 122.0;
  const endDeg = 216.0;
  final arcRect = Rect.fromCircle(center: Offset.zero, radius: arcR);
  canvas.drawArc(
    arcRect,
    startDeg * math.pi / 180,
    (endDeg - startDeg) * math.pi / 180,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF6D14D9)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round,
  );
  final leaf = Path()
    ..moveTo(0, 0)
    ..cubicTo(-8.5, -10, -7.5, -22, 0, -29)
    ..cubicTo(7.5, -22, 8.5, -10, 0, 0)
    ..close();
  final fillOuter = Paint()..color = const Color(0xFF8B2CF5);
  final fillInner = Paint()..color = const Color(0xFFB84CFF);
  for (final (deg, sc) in const [
    (128.0, 1.18),
    (145.0, 1.12),
    (162.0, 1.04),
    (179.0, 0.96),
    (195.0, 0.88),
    (210.0, 0.78),
  ]) {
    final th = deg * math.pi / 180;
    final x = math.cos(th) * arcR;
    final y = math.sin(th) * arcR;
    final rot = th - math.pi;
    for (final (dAngle, s, p) in [(rot - 0.56, sc, fillOuter), (rot + 0.42, sc * 0.86, fillInner)]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(dAngle);
      canvas.scale(s);
      canvas.drawPath(leaf, p);
      canvas.restore();
    }
  }
  canvas.restore();
}

void _drawGoldenTrophy(Canvas canvas, double cx, double cy, {required double scale}) {
  canvas.save();
  canvas.translate(cx, cy);
  canvas.scale(scale);
  final gold = const LinearGradient(
    begin: Alignment(-0.75, -1.0),
    end: Alignment(0.75, 1.0),
    colors: [Color(0xFFFFF8A8), Color(0xFFFFDD26), Color(0xFFF5A500), Color(0xFFC46000)],
  ).createShader(const Rect.fromLTWH(-64, -68, 128, 140));
  final goldPaint = Paint()..shader = gold;
  final stroke = Paint()..style = PaintingStyle.stroke..color = const Color(0xFFA85200)..strokeWidth = 1.4;

  // Handles
  canvas.drawPath(
    Path()..moveTo(-48, -46)..cubicTo(-86, -52, -86, -2, -39, 8)..lineTo(-35, 0)..cubicTo(-68, -8, -68, -40, -45, -36)..close(),
    goldPaint,
  );
  canvas.drawPath(
    Path()..moveTo(48, -46)..cubicTo(86, -52, 86, -2, 39, 8)..lineTo(35, 0)..cubicTo(68, -8, 68, -40, 45, -36)..close(),
    goldPaint,
  );
  // Dark navy base
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-46, 58, 92, 18), const Radius.circular(5)), Paint()..color = const Color(0xFF19163A));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-34, 44, 68, 16), const Radius.circular(4)), Paint()..color = const Color(0xFF282454));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-38, 41, 76, 6.5), const Radius.circular(3)), goldPaint);
  // Stem
  canvas.drawPath(
    Path()..moveTo(-14, 10)..lineTo(14, 10)..cubicTo(12, 22, 20, 33, 28, 42)..lineTo(-28, 42)..cubicTo(-20, 33, -12, 22, -14, 10)..close(),
    goldPaint,
  );
  // Goblet bowl
  final bowl = Path()
    ..moveTo(-54, -62)
    ..lineTo(54, -62)
    ..lineTo(46, -18)
    ..cubicTo(40, 10, 23, 18, 0, 18)
    ..cubicTo(-23, 18, -40, 10, -46, -18)
    ..close();
  canvas.drawPath(bowl, goldPaint);
  canvas.drawPath(bowl, stroke);
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-59, -68, 118, 13.5), const Radius.circular(6.75)), goldPaint);
  canvas.save();
  canvas.translate(0, -21);
  canvas.drawPath(_starPath(24, 11), Paint()..color = const Color(0xFFFFE44D));
  canvas.restore();
  canvas.restore();
}

void _drawGoldenBursts(
  Canvas canvas,
  double x,
  double y, {
  required double scale,
  required double rotDeg,
}) {
  canvas.save();
  canvas.translate(x, y);
  canvas.rotate(rotDeg * math.pi / 180);
  canvas.scale(scale);
  // True outward-fanning radial burst rays centered around -45° (top-right normal)
  for (final (angleDeg, rStart, len, thickness, cStart, cEnd) in const [
    (-76.0, 12.0, 28.0, 8.5, Color(0xFFFFD83B), Color(0xFFFFA000)),
    (-45.0, 12.0, 38.0, 9.5, Color(0xFFFFE55C), Color(0xFFFFB000)),
    (-14.0, 12.0, 26.0, 8.5, Color(0xFFFFD026), Color(0xFFFF9500)),
  ]) {
    canvas.save();
    canvas.rotate(angleDeg * math.pi / 180);
    final rayRect = Rect.fromLTWH(rStart, -thickness / 2, len, thickness);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rayRect, Radius.circular(thickness / 2)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [cStart, cEnd],
        ).createShader(rayRect),
    );
    canvas.restore();
  }
  canvas.restore();
}

void _drawSparkle(Canvas canvas, Offset center, double r, Color color) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.drawPath(
    Path()
      ..moveTo(0, -r)
      ..lineTo(r * 0.18, -r * 0.18)
      ..lineTo(r, 0)
      ..lineTo(r * 0.18, r * 0.18)
      ..lineTo(0, r)
      ..lineTo(-r * 0.18, r * 0.18)
      ..lineTo(-r, 0)
      ..lineTo(-r * 0.18, -r * 0.18)
      ..close(),
    Paint()..color = color,
  );
  canvas.restore();
}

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

Path _sealPath(double rOut, double rIn, int lobes) {
  final path = Path();
  final total = lobes * 2;
  for (int i = 0; i < total; i++) {
    final a = -math.pi / 2 + (i * math.pi) / lobes;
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

void _paintText(
  Canvas canvas,
  String text, {
  required double x,
  required double y,
  required TextStyle style,
  bool alignCenterX = false,
}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final dx = alignCenterX ? x - tp.width / 2 : x;
  tp.paint(canvas, Offset(dx, y - tp.height / 2));
}
