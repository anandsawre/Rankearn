import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';

/// Shared geometry constants mirroring the 1000 x 1020 SVG coordinate system
/// from the Mock Test Result 3D circular ribbon template (center `(500, 502)`).
class _RibbonGeo {
  _RibbonGeo._();

  static const double w = 1000.0;
  static const double h = 1020.0;
  static const double aspectRatio = w / h;

  static const double cx = 500.0;
  static const double cy = 502.0;
  static const double rHole = 207.0;
  static const double rInOuter = 448.0;
  static const double rFlapOuter = 482.0;
  static const double flareDeg = 3.0;

  static Offset polar(double r, double deg) {
    final rad = deg * math.pi / 180.0;
    return Offset(cx + r * math.cos(rad), cy + r * math.sin(rad));
  }

  static Path annularSector(
    double rIn,
    double rOut,
    double startDeg,
    double endDeg,
  ) {
    final startRad = startDeg * math.pi / 180.0;
    final sweepRad = (endDeg - startDeg) * math.pi / 180.0;
    final outerRect = Rect.fromCircle(center: const Offset(cx, cy), radius: rOut);
    final innerRect = Rect.fromCircle(center: const Offset(cx, cy), radius: rIn);
    return Path()
      ..arcTo(outerRect, startRad, sweepRad, true)
      ..arcTo(innerRect, startRad + sweepRad, -sweepRad, false)
      ..close();
  }

  static Path buildBackTab(double edgeDeg, double dir) {
    final rad = edgeDeg * math.pi / 180.0;
    final tx = -dir * math.sin(rad);
    final ty = dir * math.cos(rad);

    final pIn = polar(rInOuter - 18, edgeDeg);
    final pOut = polar(rFlapOuter - 0.5, edgeDeg);
    final pJoin = polar(rFlapOuter, edgeDeg + dir * (flareDeg + 0.6));

    final c1 = Offset(pIn.dx + tx * 42, pIn.dy + ty * 42);
    final c2 = Offset(pOut.dx + tx * 52, pOut.dy + ty * 52);

    return Path()
      ..moveTo(pIn.dx, pIn.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, pJoin.dx, pJoin.dy)
      ..lineTo(pOut.dx, pOut.dy)
      ..close();
  }

  static Path buildOuterFlap(double startDeg, double endDeg) {
    final sHole = polar(rHole - 2, startDeg);
    final sIn = polar(rInOuter, startDeg);
    final sOut = polar(rFlapOuter, startDeg - flareDeg);

    final eOut = polar(rFlapOuter, endDeg + flareDeg);
    final eIn = polar(rInOuter, endDeg);
    final eHole = polar(rHole - 2, endDeg);

    final sRad = startDeg * math.pi / 180.0;
    final eRad = endDeg * math.pi / 180.0;

    final cs = Offset(
      (sIn.dx + sOut.dx) / 2 + math.sin(sRad) * 6.5,
      (sIn.dy + sOut.dy) / 2 - math.cos(sRad) * 6.5,
    );
    final ce = Offset(
      (eIn.dx + eOut.dx) / 2 - math.sin(eRad) * 6.5,
      (eIn.dy + eOut.dy) / 2 + math.cos(eRad) * 6.5,
    );

    final outerRect =
        Rect.fromCircle(center: const Offset(cx, cy), radius: rFlapOuter);
    final innerRect =
        Rect.fromCircle(center: const Offset(cx, cy), radius: rHole - 2);

    final outStartRad = (startDeg - flareDeg) * math.pi / 180.0;
    final outSweepRad = ((endDeg + flareDeg) - (startDeg - flareDeg)) *
        math.pi /
        180.0;
    final inStartRad = endDeg * math.pi / 180.0;
    final inSweepRad = (startDeg - endDeg) * math.pi / 180.0;

    return Path()
      ..moveTo(sHole.dx, sHole.dy)
      ..lineTo(sIn.dx, sIn.dy)
      ..quadraticBezierTo(cs.dx, cs.dy, sOut.dx, sOut.dy)
      ..arcTo(outerRect, outStartRad, outSweepRad, false)
      ..quadraticBezierTo(ce.dx, ce.dy, eIn.dx, eIn.dy)
      ..lineTo(eHole.dx, eHole.dy)
      ..arcTo(innerRect, inStartRad, inSweepRad, false)
      ..close();
  }
}

/// Mock Test Result 6-Slice 3D Folded Circular Ribbon Hero Infographic.
///
/// Mirrors the pearlescent studio backdrop, continuously spinning glossy
/// Cyan/Blue/Green inner ring, 3 raised glossy Red/Yellow/Purple ribbon flaps
/// with dark curled-under ear tabs, sculpted 3D golden trophy + laurel wreaths,
/// and magenta swallowtail "Result" ribbon banner — all driven by live
/// [TestResultModel] metrics.
class ResultRibbonHero extends StatefulWidget {
  final TestResultModel result;
  final VoidCallback? onBackToTests;
  final bool embedded;

  const ResultRibbonHero({
    super.key,
    required this.result,
    this.onBackToTests,
    this.embedded = false,
  });

  @override
  State<ResultRibbonHero> createState() => _ResultRibbonHeroState();
}

class _ResultRibbonHeroState extends State<ResultRibbonHero>
    with TickerProviderStateMixin {
  late final AnimationController _wheelCtrl;
  late final AnimationController _targetCtrl;
  late final AnimationController _minusCtrl;
  late final AnimationController _chartCtrl;
  late final AnimationController _introCtrl;

  bool _isSpinPaused = false;

  @override
  void initState() {
    super.initState();

    _wheelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();

    _targetCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

    _minusCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500),
    )..repeat();

    _chartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    )..forward();
  }

  @override
  void dispose() {
    _wheelCtrl.dispose();
    _targetCtrl.dispose();
    _minusCtrl.dispose();
    _chartCtrl.dispose();
    _introCtrl.dispose();
    super.dispose();
  }

  void _toggleSpin() {
    setState(() {
      _isSpinPaused = !_isSpinPaused;
      if (_isSpinPaused) {
        _wheelCtrl.stop(canceled: false);
        _targetCtrl.stop(canceled: false);
        _minusCtrl.stop(canceled: false);
        _chartCtrl.stop(canceled: false);
      } else {
        _wheelCtrl.repeat();
        _targetCtrl.repeat();
        _minusCtrl.repeat();
        _chartCtrl.repeat();
      }
    });
  }

  void _replayIntro() {
    if (_isSpinPaused) {
      _toggleSpin();
    }
    _introCtrl
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return Center(
        child: AspectRatio(
          aspectRatio: _RibbonGeo.aspectRatio,
          child: LayoutBuilder(
            builder: (context, artConstraints) {
              final w = artConstraints.maxWidth;
              final h = artConstraints.maxHeight;
              if (w <= 0 || h <= 0) return const SizedBox.shrink();
              final s = w / _RibbonGeo.w;
              return _buildArtboard(w, h, s);
            },
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 120) return const SizedBox.shrink();

        final availableW = constraints.maxWidth;
        final double cardWidth = availableW >= 1000
            ? 460.0
            : (availableW >= 650 ? 420.0 : availableW.clamp(240.0, 420.0));

        return Center(
          child: Container(
            width: cardWidth,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F0F1C34),
                  blurRadius: 34,
                  offset: Offset(0, 14),
                ),
                BoxShadow(
                  color: Color(0x0D0F1C34),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: _RibbonGeo.aspectRatio,
                child: LayoutBuilder(
                  builder: (context, artConstraints) {
                    final w = artConstraints.maxWidth;
                    final h = artConstraints.maxHeight;
                    if (w <= 0 || h <= 0) return const SizedBox.shrink();
                    final s = w / _RibbonGeo.w;
                    return _buildArtboard(w, h, s);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildArtboard(double w, double h, double s) {
    final result = widget.result;
    final total = result.totalQuestions;
    final correctPct =
        total > 0 ? ((result.correctCount / total) * 100).round() : 0;
    final skippedPct =
        total > 0 ? ((result.unattemptedCount / total) * 100).round() : 0;

    final scoreText = result.formattedScore;
    final accuracyText = result.formattedAccuracy;
    final timeText = result.formattedTimeTaken;
    final skippedText = '${result.unattemptedCount} ($skippedPct%)';
    final correctText = '${result.correctCount} ($correctPct%)';
    final rankText = result.formattedRank;
    final rankDelta = result.rankChange;
    final hubTitle =
        result.testTitle.trim().isNotEmpty ? result.testTitle.trim() : 'Mock Test';
    final questionsLabel = '$total Questions';
    final dateTimeLabel = result.formattedDate;

    final pivotAlign = Alignment(
      (_RibbonGeo.cx / _RibbonGeo.w) * 2 - 1,
      (_RibbonGeo.cy / _RibbonGeo.h) * 2 - 1,
    );

    final size = Size(w, h);

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // 1. Pearlescent lavender/white studio background + ambient floor shadow
        RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: _RibbonBackdropPainter(showStudioBg: !widget.embedded),
          ),
        ),

        // 2. 6 Dark glossy rolled-under ear curl tabs (behind inner ring)
        RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: const _RibbonBackTabsPainter(),
          ),
        ),

        // 3. Continuously spinning 3 glossy inner sectors (Cyan, Blue, Green)
        AnimatedBuilder(
          animation: Listenable.merge([_wheelCtrl, _introCtrl]),
          builder: (context, child) {
            final introT = Curves.easeOutQuart.transform(_introCtrl.value);
            final introAngle = (1.0 - introT) * (-2 * math.pi);
            final introScale = 0.72 + 0.28 * introT;
            final spinAngle = _wheelCtrl.value * 2 * math.pi;
            return Transform.scale(
              scale: introScale,
              alignment: pivotAlign,
              child: Transform.rotate(
                angle: spinAngle + introAngle,
                alignment: pivotAlign,
                child: child,
              ),
            );
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: const _RibbonInnerWheelPainter(),
            ),
          ),
        ),

        // 4. Stationary recessed bowl lighting above spinning inner wheel
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: const _RibbonBowlLightingPainter(),
            ),
          ),
        ),

        // 5. 3 Raised glossy outer folded ribbon flaps (Red, Yellow, Purple)
        RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: const _RibbonOuterFlapsPainter(),
          ),
        ),

        // 6. Vector icons inside all 6 slices (with smooth ambient motion)
        _buildSliceIcons(w, h, s),

        // 7. Native Flutter text labels, glossy pills & rank delta badge
        _buildSliceMetrics(
          s: s,
          scoreText: scoreText,
          accuracyText: accuracyText,
          timeText: timeText,
          skippedText: skippedText,
          correctText: correctText,
          rankText: rankText,
          rankDelta: rankDelta,
        ),

        // 8. Elevated white center hub: Laurel wreaths, 3D trophy, ribbon banner
        ScaleTransition(
          scale: Tween<double>(begin: 0.78, end: 1.0).animate(
            CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutBack),
          ),
          alignment: pivotAlign,
          child: Stack(
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: const _RibbonHubArtPainter(),
                ),
              ),
              _buildHubContent(
                s: s,
                hubTitle: hubTitle,
                questionsLabel: questionsLabel,
                dateTimeLabel: dateTimeLabel,
              ),
            ],
          ),
        ),

        // 9. Compact unobtrusive bottom-right animation controls
        Positioned(
          right: 12 * s,
          bottom: 12 * s,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniControlButton(
                tooltip: _isSpinPaused ? 'Resume Spin' : 'Pause Spin',
                icon: _isSpinPaused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                onTap: _toggleSpin,
              ),
              const SizedBox(width: 6),
              _MiniControlButton(
                tooltip: 'Replay Intro',
                icon: Icons.refresh_rounded,
                onTap: _replayIntro,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliceIcons(double w, double h, double s) {
    return IgnorePointer(
      child: Stack(
        children: [
          // Red Score: Static target + arrow
          Positioned(
            left: (500 - 52) * s,
            top: (112 - 52) * s,
            width: 104 * s,
            height: 104 * s,
            child: CustomPaint(
              painter: const _TargetArrowPainter(haloColor: Color(0xFFDF0000)),
            ),
          ),

          // Cyan Accuracy: Gently rotating target + cutout arrow
          Positioned(
            left: (774 - 52) * s,
            top: (266 - 52) * s,
            width: 104 * s,
            height: 104 * s,
            child: AnimatedBuilder(
              animation: _targetCtrl,
              builder: (context, child) => Transform.rotate(
                angle: _targetCtrl.value * 2 * math.pi,
                child: child,
              ),
              child: const CustomPaint(
                painter: _TargetArrowPainter(haloColor: null),
              ),
            ),
          ),

          // Yellow Time Taken: Crisp dark charcoal stopwatch
          Positioned(
            left: (802 - 48) * s,
            top: (572 - 48) * s,
            width: 96 * s,
            height: 96 * s,
            child: const CustomPaint(painter: _StopwatchPainter()),
          ),

          // Blue Not Attempted: Gently rotating minus circle
          Positioned(
            left: (500 - 40) * s,
            top: (752 - 40) * s,
            width: 80 * s,
            height: 80 * s,
            child: AnimatedBuilder(
              animation: _minusCtrl,
              builder: (context, child) => Transform.rotate(
                angle: _minusCtrl.value * 2 * math.pi,
                child: child,
              ),
              child: const CustomPaint(painter: _MinusCirclePainter()),
            ),
          ),

          // Purple Correct: Crisp white check circle
          Positioned(
            left: (206 - 44) * s,
            top: (574 - 44) * s,
            width: 88 * s,
            height: 88 * s,
            child: const CustomPaint(painter: _CheckCirclePainter()),
          ),

          // Green Your Rank: Ascending bar chart with smooth flip pulse
          Positioned(
            left: (230 - 44) * s,
            top: (266 - 44) * s,
            width: 88 * s,
            height: 88 * s,
            child: AnimatedBuilder(
              animation: _chartCtrl,
              builder: (context, child) {
                final v = _chartCtrl.value;
                double sx = 1.0;
                if (v > 0.28 && v < 0.72) {
                  final local = (v - 0.28) / 0.44;
                  sx = math.cos(local * 2 * math.pi);
                  if (sx.abs() < 0.04) sx = 0.04;
                }
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(sx, 1.0, 1.0),
                  child: child,
                );
              },
              child: const CustomPaint(painter: _GrowthChartPainter()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliceMetrics({
    required double s,
    required String scoreText,
    required String accuracyText,
    required String timeText,
    required String skippedText,
    required String correctText,
    required String rankText,
    required int? rankDelta,
  }) {
    return Stack(
      children: [
        // --- 1. Top Red Flap: Your Score ---
        _centeredText(
          cx: 500,
          cy: 175,
          width: 240,
          s: s,
          text: 'Your Score',
          fontSize: 33,
          color: Colors.white,
          shadow: const [
            Shadow(color: Color(0x38000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        _centeredText(
          cx: 500,
          cy: 238,
          width: 270,
          s: s,
          text: scoreText,
          fontSize: scoreText.length > 6 ? 52 : 66,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFFFF200),
          shadow: const [
            Shadow(color: Color(0x61690000), offset: Offset(0, 3), blurRadius: 5),
          ],
        ),

        // --- 2. Top-Right Cyan: Accuracy ---
        _centeredText(
          cx: 786,
          cy: 332,
          width: 200,
          s: s,
          text: 'Accuracy',
          fontSize: 32,
          color: Colors.white,
          shadow: const [
            Shadow(color: Color(0x38000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        _valuePill(
          cx: 800,
          cy: 392,
          width: 176,
          height: 58,
          s: s,
          bg: const Color(0xFFE4FBFF),
          text: accuracyText,
          textColor: const Color(0xFF0C2240),
          fontSize: accuracyText.length > 4 ? 32 : 40,
        ),

        // --- 3. Bottom-Right Yellow: Time Taken ---
        _centeredText(
          cx: 794,
          cy: 644,
          width: 220,
          s: s,
          text: 'Time Taken',
          fontSize: 31,
          color: const Color(0xFF141923),
        ),
        _valuePill(
          cx: 786,
          cy: 706,
          width: 204,
          height: 58,
          s: s,
          bg: const Color(0xFFFFF9C2),
          text: timeText,
          textColor: const Color(0xFF0C1420),
          fontSize: timeText.length > 7 ? 27 : 34,
        ),

        // --- 4. Bottom Blue: Not Attempted ---
        _centeredText(
          cx: 500,
          cy: 808,
          width: 260,
          s: s,
          text: 'Not Attempted',
          fontSize: 28,
          color: Colors.white,
          shadow: const [
            Shadow(color: Color(0x38000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        _valuePill(
          cx: 500,
          cy: 866,
          width: 214,
          height: 56,
          s: s,
          bg: const Color(0xFFE1F0FF),
          text: skippedText,
          textColor: const Color(0xFF0C203F),
          fontSize: skippedText.length > 8 ? 26 : 33,
        ),

        // --- 5. Bottom-Left Purple: Correct ---
        _centeredText(
          cx: 214,
          cy: 644,
          width: 200,
          s: s,
          text: 'Correct',
          fontSize: 34,
          color: Colors.white,
          shadow: const [
            Shadow(color: Color(0x38000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        _valuePill(
          cx: 222,
          cy: 706,
          width: 198,
          height: 58,
          s: s,
          bg: const Color(0xFFFDEEFF),
          text: correctText,
          textColor: const Color(0xFF0D1F3C),
          fontSize: correctText.length > 8 ? 26 : 34,
        ),

        // --- 6. Top-Left Green: Your Rank ---
        _centeredText(
          cx: 214,
          cy: 328,
          width: 210,
          s: s,
          text: 'Your Rank',
          fontSize: 32,
          color: Colors.white,
          shadow: const [
            Shadow(color: Color(0x38000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        _valuePill(
          cx: 206,
          cy: 382,
          width: 216,
          height: 48,
          s: s,
          bg: const Color(0xFFF2FFBC),
          text: rankText,
          textColor: const Color(0xFF0F2014),
          fontSize: rankText.length > 13 ? 21 : 26,
        ),
        if (rankDelta != null && rankDelta != 0)
          Positioned(
            left: (200 - 58) * s,
            top: (434 - 17) * s,
            width: 116 * s,
            height: 34 * s,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE6FFDC),
                borderRadius: BorderRadius.circular(17 * s),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x29000000),
                    blurRadius: 6 * s,
                    offset: Offset(0, 3 * s),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 10 * s),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rankDelta > 0 ? '▲ ' : '▼ ',
                      style: TextStyle(
                        color: rankDelta > 0
                            ? const Color(0xFF0B8200)
                            : const Color(0xFFDC2626),
                        fontSize: 19 * s,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      rankDelta > 0 ? '+$rankDelta' : '$rankDelta',
                      style: TextStyle(
                        color: const Color(0xFF0F2414),
                        fontSize: 19 * s,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHubContent({
    required double s,
    required String hubTitle,
    required String questionsLabel,
    required String dateTimeLabel,
  }) {
    const dots = [
      Color(0xFF2EA800),
      Color(0xFFFFD000),
      Color(0xFFE90000),
      Color(0xFFEE1D77),
      Color(0xFF007BE5),
    ];

    return Stack(
      children: [
        // Bold dark navy test title inside white hub
        _centeredText(
          cx: _RibbonGeo.cx,
          cy: 468,
          width: 310,
          s: s,
          text: hubTitle,
          fontSize: hubTitle.length > 11 ? 39 : 46,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF0A2042),
          letterSpacing: -0.6,
        ),

        // Bold white "Result" inside magenta swallowtail ribbon
        _centeredText(
          cx: _RibbonGeo.cx,
          cy: 519,
          width: 240,
          s: s,
          text: 'Result',
          fontSize: 42,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),

        // Rounded icy gray-blue pill: "N Questions"
        Positioned(
          left: (_RibbonGeo.cx - 108) * s,
          top: 564 * s,
          width: 216 * s,
          height: 34 * s,
          child: Center(
            child: Container(
              height: 34 * s,
              padding: EdgeInsets.symmetric(horizontal: 14 * s),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF1F8),
                borderRadius: BorderRadius.circular(17 * s),
                border: Border.all(
                  color: const Color(0xFFDDE6F2),
                  width: 1.1 * s,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.checklist_rounded,
                      size: 19 * s,
                      color: const Color(0xFF0E2340),
                    ),
                    SizedBox(width: 7 * s),
                    Text(
                      questionsLabel,
                      style: TextStyle(
                        color: const Color(0xFF0E2340),
                        fontSize: 17.2 * s,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Calendar icon + Date & Time line
        Positioned(
          left: (_RibbonGeo.cx - 155) * s,
          top: 608 * s,
          width: 310 * s,
          height: 28 * s,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16 * s,
                    color: const Color(0xFF0E2340),
                  ),
                  SizedBox(width: 7 * s),
                  Text(
                    dateTimeLabel,
                    style: TextStyle(
                      color: const Color(0xFF0D2240),
                      fontSize: 16 * s,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 5 Exact Colored Status Dots
        Positioned(
          left: (_RibbonGeo.cx - 75) * s,
          top: 650 * s,
          width: 150 * s,
          height: 16 * s,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < dots.length; i++) ...[
                if (i > 0) SizedBox(width: 9.4 * s),
                Container(
                  width: 13.6 * s,
                  height: 13.6 * s,
                  decoration: BoxDecoration(
                    color: dots[i],
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _centeredText({
    required double cx,
    required double cy,
    required double width,
    required double s,
    required String text,
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w800,
    double letterSpacing = 0.0,
    List<Shadow>? shadow,
  }) {
    final boxH = fontSize * 1.4;
    return Positioned(
      left: (cx - width / 2) * s,
      top: (cy - boxH / 2) * s,
      width: width * s,
      height: boxH * s,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: fontSize * s,
              fontWeight: fontWeight,
              fontFamily: 'Inter',
              height: 1.0,
              letterSpacing: letterSpacing * s,
              shadows: shadow,
            ),
          ),
        ),
      ),
    );
  }

  Widget _valuePill({
    required double cx,
    required double cy,
    required double width,
    required double height,
    required double s,
    required Color bg,
    required String text,
    required Color textColor,
    required double fontSize,
  }) {
    return Positioned(
      left: (cx - width / 2) * s,
      top: (cy - height / 2) * s,
      width: width * s,
      height: height * s,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 14 * s),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular((height / 2) * s),
          boxShadow: [
            BoxShadow(
              color: const Color(0x29000000),
              blurRadius: 7 * s,
              offset: Offset(0, 3.5 * s),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize * s,
              fontWeight: FontWeight.w900,
              fontFamily: 'Inter',
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniControlButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _MiniControlButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.88),
        shape: const CircleBorder(
          side: BorderSide(color: Color(0xFFE2E8F0), width: 1.0),
        ),
        elevation: 1.5,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Icon(icon, size: 16, color: const Color(0xFF334155)),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CustomPainters mirroring the 1000 x 1020 HTML SVG 1:1
// ============================================================================

class _RibbonBackdropPainter extends CustomPainter {
  final bool showStudioBg;

  const _RibbonBackdropPainter({this.showStudioBg = true});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    if (showStudioBg) {
      final fullRect = const Rect.fromLTWH(0, 0, _RibbonGeo.w, _RibbonGeo.h);
      canvas.drawRect(
        fullRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8F2FF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFF0F4FC),
            ],
            stops: [0.0, 0.32, 0.70, 1.0],
          ).createShader(fullRect),
      );

      canvas.drawRect(
        fullRect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.88, -0.88),
            radius: 0.96,
            colors: [Color(0xB8ECDFFF), Color(0x00FFFFFF)],
          ).createShader(fullRect),
      );

      canvas.drawRect(
        fullRect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0.90, -0.84),
            radius: 0.90,
            colors: [Color(0xADF0E4FF), Color(0x00FFFFFF)],
          ).createShader(fullRect),
      );
    }

    // Soft grounded ambient shadow circle centered safely inside bounds
    canvas.drawCircle(
      const Offset(500, 506),
      446,
      Paint()
        ..color = const Color(0x1C1D2C46)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RibbonBackdropPainter oldDelegate) =>
      oldDelegate.showStudioBg != showStudioBg;
}

class _RibbonInnerWheelPainter extends CustomPainter {
  const _RibbonInnerWheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    const center = Offset(_RibbonGeo.cx, _RibbonGeo.cy);
    final circleRect = Rect.fromCircle(center: center, radius: _RibbonGeo.rInOuter);

    // Solid backing ring preventing subpixel hairline cracks while rotating
    canvas.drawPath(
      _RibbonGeo.annularSector(_RibbonGeo.rHole - 2, _RibbonGeo.rInOuter, -180, 179.9),
      Paint()..color = const Color(0xFF0074E8),
    );

    final sectors = [
      (
        start: -90.25,
        end: 30.25,
        grad: const RadialGradient(
          colors: [
            Color(0xFF00899C),
            Color(0xFF00A4B7),
            Color(0xFF00BCCD),
            Color(0xFF00A1B5),
            Color(0xFF007E90),
            Color(0xFF6BF9FF),
            Color(0xFF00A0B4),
          ],
          stops: [0.0, 0.52, 0.76, 0.88, 0.94, 0.98, 1.0],
        ),
        sheen: const LinearGradient(
          begin: Alignment(0.6, -1.0),
          end: Alignment(-0.6, 1.0),
          colors: [Color(0x529EFFFF), Color(0x0F00D8EA), Color(0x47004D5C)],
          stops: [0.0, 0.42, 1.0],
        ),
      ),
      (
        start: 29.75,
        end: 150.25,
        grad: const RadialGradient(
          colors: [
            Color(0xFF0060CC),
            Color(0xFF0074E8),
            Color(0xFF0082F7),
            Color(0xFF0068D8),
            Color(0xFF0055BF),
            Color(0xFF60D5FF),
            Color(0xFF0070E5),
          ],
          stops: [0.0, 0.55, 0.78, 0.90, 0.95, 0.982, 1.0],
        ),
        sheen: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0x5787E5FF), Color(0x0F008CFF), Color(0x42002B70)],
          stops: [0.0, 0.42, 1.0],
        ),
      ),
      (
        start: 149.75,
        end: 270.25,
        grad: const RadialGradient(
          colors: [
            Color(0xFF198200),
            Color(0xFF229900),
            Color(0xFF2EB100),
            Color(0xFF45C800),
            Color(0xFF279500),
            Color(0xFF9CF21A),
            Color(0xFF299C00),
          ],
          stops: [0.0, 0.52, 0.74, 0.86, 0.935, 0.978, 1.0],
        ),
        sheen: const LinearGradient(
          begin: Alignment(-0.7, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [Color(0x57D2FF4D), Color(0x0F6EE500), Color(0x52074200)],
          stops: [0.0, 0.40, 1.0],
        ),
      ),
    ];

    for (final sec in sectors) {
      final path = _RibbonGeo.annularSector(
        _RibbonGeo.rHole - 2,
        _RibbonGeo.rInOuter,
        sec.start,
        sec.end,
      );
      canvas.drawPath(path, Paint()..shader = sec.grad.createShader(circleRect));
      canvas.drawPath(path, Paint()..shader = sec.sheen.createShader(circleRect));
    }

    // Soft radial bevel seams between sectors (subtle sheen, no dark black line)
    for (final deg in const [-90.0, 30.0, 150.0]) {
      final pIn = _RibbonGeo.polar(_RibbonGeo.rHole - 2, deg);
      final pOut = _RibbonGeo.polar(_RibbonGeo.rInOuter, deg);
      canvas.drawLine(
        pIn,
        pOut,
        Paint()
          ..color = const Color(0x12000000)
          ..strokeWidth = 1.8,
      );
      canvas.drawLine(
        pIn,
        pOut,
        Paint()
          ..color = const Color(0x42FFFFFF)
          ..strokeWidth = 1.2,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RibbonBowlLightingPainter extends CustomPainter {
  const _RibbonBowlLightingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    const c = Offset(_RibbonGeo.cx, _RibbonGeo.cy);
    final rect = Rect.fromCircle(center: c, radius: _RibbonGeo.rInOuter);

    canvas.drawCircle(
      c,
      _RibbonGeo.rInOuter,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x29000000),
            Color(0x00FFFFFF),
            Color(0x0F000000),
            Color(0x38FFFFFF),
            Color(0x1A000000),
          ],
          stops: [0.46, 0.68, 0.93, 0.982, 1.0],
        ).createShader(rect),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RibbonBackTabsPainter extends CustomPainter {
  const _RibbonBackTabsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    final tabs = [
      (
        edge: -120.0,
        dir: -1.0,
        colors: const [Color(0xFF360000), Color(0xFF8A0202), Color(0xFFDB1E14), Color(0xFFFF5A47)],
        stops: const [0.0, 0.46, 0.82, 1.0],
        begin: const Alignment(-0.5, 1.0),
        end: const Alignment(0.6, -1.0),
      ),
      (
        edge: -60.0,
        dir: 1.0,
        colors: const [Color(0xFF360000), Color(0xFF8A0202), Color(0xFFDB1E14), Color(0xFFFF5A47)],
        stops: const [0.0, 0.46, 0.82, 1.0],
        begin: const Alignment(0.5, 1.0),
        end: const Alignment(-0.6, -1.0),
      ),
      (
        edge: 0.0,
        dir: -1.0,
        colors: const [Color(0xFF4D2C00), Color(0xFFA86A00), Color(0xFFF2BD00), Color(0xFFFFF07A)],
        stops: const [0.0, 0.48, 0.80, 1.0],
        begin: const Alignment(-0.6, 1.0),
        end: const Alignment(0.8, -1.0),
      ),
      (
        edge: 60.0,
        dir: 1.0,
        colors: const [Color(0xFF452500), Color(0xFF965A00), Color(0xFFD89700), Color(0xFFF7C800)],
        stops: const [0.0, 0.52, 0.85, 1.0],
        begin: const Alignment(-0.8, -1.0),
        end: const Alignment(0.8, 1.0),
      ),
      (
        edge: 120.0,
        dir: -1.0,
        colors: const [Color(0xFF220030), Color(0xFF5C007A), Color(0xFF9C0EC4), Color(0xFFCE36F2)],
        stops: const [0.0, 0.52, 0.86, 1.0],
        begin: const Alignment(0.8, -1.0),
        end: const Alignment(-0.8, 1.0),
      ),
      (
        edge: 180.0,
        dir: 1.0,
        colors: const [Color(0xFF220030), Color(0xFF600080), Color(0xFFB41DE0), Color(0xFFF08AFF)],
        stops: const [0.0, 0.48, 0.82, 1.0],
        begin: const Alignment(0.6, 1.0),
        end: const Alignment(-0.8, -1.0),
      ),
    ];

    for (final t in tabs) {
      final path = _RibbonGeo.buildBackTab(t.edge, t.dir);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: t.begin,
            end: t.end,
            colors: t.colors,
            stops: t.stops,
          ).createShader(path.getBounds()),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0x47FFFFFF),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RibbonOuterFlapsPainter extends CustomPainter {
  const _RibbonOuterFlapsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    const center = Offset(_RibbonGeo.cx, _RibbonGeo.cy);
    final flapRect =
        Rect.fromCircle(center: center, radius: _RibbonGeo.rFlapOuter);

    final flaps = [
      (
        start: -120.0,
        end: -60.0,
        grad: const RadialGradient(
          colors: [
            Color(0xFFCB0000),
            Color(0xFFEA0000),
            Color(0xFFF70505),
            Color(0xFFD80000),
            Color(0xFFFF3428),
            Color(0xFFFF6A56),
            Color(0xFFC40000),
          ],
          stops: [0.0, 0.56, 0.78, 0.885, 0.945, 0.982, 1.0],
        ),
        lip: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0x755C0000),
            Color(0x299E0000),
            Color(0x33FF907A),
            Color(0x299E0000),
            Color(0x755C0000),
          ],
          stops: [0.0, 0.14, 0.50, 0.86, 1.0],
        ),
      ),
      (
        start: 0.0,
        end: 60.0,
        grad: const RadialGradient(
          colors: [
            Color(0xFFE8AC00),
            Color(0xFFFFD000),
            Color(0xFFFFDA0D),
            Color(0xFFF4BA00),
            Color(0xFFFFDB28),
            Color(0xFFFFF188),
            Color(0xFFD69500),
          ],
          stops: [0.0, 0.55, 0.78, 0.89, 0.948, 0.984, 1.0],
        ),
        lip: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x667A4E00),
            Color(0x1FC78500),
            Color(0x2EFFF8A8),
            Color(0x33AA6D00),
            Color(0x705F3800),
          ],
          stops: [0.0, 0.16, 0.54, 0.88, 1.0],
        ),
      ),
      (
        start: 120.0,
        end: 180.0,
        grad: const RadialGradient(
          colors: [
            Color(0xFF8B00B8),
            Color(0xFFA800D6),
            Color(0xFFBC14E8),
            Color(0xFF9B00C4),
            Color(0xFFCB30F5),
            Color(0xFFF28CFF),
            Color(0xFF7A00A1),
          ],
          stops: [0.0, 0.56, 0.79, 0.89, 0.948, 0.983, 1.0],
        ),
        lip: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x7A310042),
            Color(0x24650087),
            Color(0x33FFAFFF),
            Color(0x385C007A),
            Color(0x7A2B003B),
          ],
          stops: [0.0, 0.16, 0.54, 0.88, 1.0],
        ),
      ),
    ];

    for (final f in flaps) {
      final flapPath = _RibbonGeo.buildOuterFlap(f.start, f.end);

      // Lift shadow over neighboring inner sectors
      canvas.drawPath(
        flapPath.shift(const Offset(0, 2)),
        Paint()
          ..color = const Color(0x570B1324)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Main vivid glossy radial gradient fill
      canvas.drawPath(
        flapPath,
        Paint()..shader = f.grad.createShader(flapRect),
      );

      // Clipped cylinder lip shading + glossy white bend crest arc streak
      canvas.save();
      canvas.clipPath(flapPath);
      final lipBand = _RibbonGeo.annularSector(
        _RibbonGeo.rInOuter - 8,
        _RibbonGeo.rFlapOuter + 6,
        f.start - 8,
        f.end + 8,
      );
      canvas.drawPath(
        lipBand,
        Paint()..shader = f.lip.createShader(lipBand.getBounds()),
      );
      final streakBand = _RibbonGeo.annularSector(
        _RibbonGeo.rFlapOuter - 12,
        _RibbonGeo.rFlapOuter - 8.5,
        f.start - 4,
        f.end + 4,
      );
      canvas.drawPath(streakBand, Paint()..color = const Color(0x24FFFFFF));
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RibbonHubArtPainter extends CustomPainter {
  const _RibbonHubArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _RibbonGeo.w;
    canvas.save();
    canvas.scale(s, s);

    const c = Offset(_RibbonGeo.cx, _RibbonGeo.cy);
    final hubRect = Rect.fromCircle(center: c, radius: _RibbonGeo.rHole);

    // Elevated white center hub shadow + porcelain radial fill
    canvas.drawCircle(
      c + const Offset(0, 4),
      _RibbonGeo.rHole,
      Paint()
        ..color = const Color(0x470C1A30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      c,
      _RibbonGeo.rHole,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.04, -0.20),
          radius: 1.2,
          colors: [Color(0xFFFFFFFF), Color(0xFFFDFDFF), Color(0xFFF2F4FA)],
          stops: [0.0, 0.78, 1.0],
        ).createShader(hubRect),
    );

    // Golden laurel branches (left & right mirrored)
    _drawLaurelBranch(canvas, mirror: false);
    _drawLaurelBranch(canvas, mirror: true);

    // Sculpted 3D golden trophy cup with embossed 5-point star
    _drawGoldenTrophy(canvas);

    // Magenta 3D folded swallowtail "Result" ribbon banner
    final leftTail = Path()
      ..moveTo(332, 508)
      ..lineTo(388, 502)
      ..lineTo(388, 552)
      ..lineTo(335, 562)
      ..lineTo(348, 534)
      ..close();
    final tailPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFAD0447), Color(0xFFCC0A59), Color(0xFF9E033F)],
      ).createShader(const Rect.fromLTWH(332, 502, 336, 60));
    canvas.drawPath(leftTail, tailPaint);
    canvas.drawPath(
      Path()
        ..moveTo(366, 549)
        ..lineTo(388, 542)
        ..lineTo(388, 554)
        ..close(),
      Paint()..color = const Color(0xFF69002A),
    );

    final rightTail = Path()
      ..moveTo(668, 508)
      ..lineTo(612, 502)
      ..lineTo(612, 552)
      ..lineTo(665, 562)
      ..lineTo(652, 534)
      ..close();
    canvas.drawPath(rightTail, tailPaint);
    canvas.drawPath(
      Path()
        ..moveTo(634, 549)
        ..lineTo(612, 542)
        ..lineTo(612, 554)
        ..close(),
      Paint()..color = const Color(0xFF69002A),
    );

    final frontRibbon = Path()
      ..moveTo(366, 496)
      ..quadraticBezierTo(500, 486, 634, 496)
      ..lineTo(634, 548)
      ..quadraticBezierTo(500, 538, 366, 548)
      ..close();

    canvas.drawPath(
      frontRibbon.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x4268022B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );
    canvas.drawPath(
      frontRibbon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF2E7D), Color(0xFFE90F67), Color(0xFFC70453)],
          stops: [0.0, 0.48, 1.0],
        ).createShader(frontRibbon.getBounds()),
    );

    // Glossy top crest highlight along front ribbon
    canvas.drawPath(
      Path()
        ..moveTo(372, 498.5)
        ..quadraticBezierTo(500, 489, 628, 498.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0x8CFF8AB8),
    );

    canvas.restore();
  }

  void _drawLaurelBranch(Canvas canvas, {required bool mirror}) {
    canvas.save();
    if (mirror) {
      canvas.translate(1000, 0);
      canvas.scale(-1, 1);
    }

    // Smooth elliptical wreath curve framing the trophy handles cleanly
    const cx = 500.0;
    const cy = 362.0;
    const rx = 114.0;
    const ry = 80.0;
    const startDeg = 122.0;
    const endDeg = 200.0;

    Offset ptAt(double deg) {
      final t = deg * math.pi / 180;
      return Offset(cx + rx * math.cos(t), cy + ry * math.sin(t));
    }

    double tangentRot(double deg) {
      final t = deg * math.pi / 180;
      // Tangent moving upward along the branch (increasing theta)
      final dx = -rx * math.sin(t);
      final dy = ry * math.cos(t);
      // Leaf shape points toward (0, -1) at angle 0
      return math.atan2(dy, dx) + math.pi / 2;
    }

    final stem = Path();
    final p0 = ptAt(startDeg);
    stem.moveTo(p0.dx, p0.dy);
    for (double d = startDeg + 4; d <= endDeg; d += 4) {
      final p = ptAt(d);
      stem.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFD98A00),
    );

    // Sculpted teardrop laurel leaf pointing upward along -Y
    final leafShape = Path()
      ..moveTo(0, 0)
      ..cubicTo(-7.2, -7.5, -6.5, -17.5, 0, -24.5)
      ..cubicTo(6.5, -17.5, 7.2, -7.5, 0, 0)
      ..close();

    final outerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFD98200), Color(0xFFFBBF24), Color(0xFFFFE761)],
      ).createShader(const Rect.fromLTWH(-7.5, -25, 15, 25));

    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFEA9800), Color(0xFFFFCE26), Color(0xFFFFF08A)],
      ).createShader(const Rect.fromLTWH(-7.5, -25, 15, 25));

    // 6 balanced, upward-flowing leaf pairs tapering gently toward the top
    const pairs = [
      (128.0, 1.06),
      (142.0, 1.04),
      (156.0, 0.99),
      (170.0, 0.92),
      (184.0, 0.84),
      (196.0, 0.72),
    ];

    for (final (deg, sc) in pairs) {
      final pos = ptAt(deg);
      final baseRot = tangentRot(deg);

      // Outer leaf fanning gently outward & upward
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(baseRot - 0.50);
      canvas.scale(sc, sc);
      canvas.drawPath(leafShape, outerPaint);
      canvas.restore();

      // Inner leaf fanning gently inward & upward
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(baseRot + 0.44);
      canvas.scale(sc * 0.88, sc * 0.88);
      canvas.drawPath(leafShape, innerPaint);
      canvas.restore();
    }

    // Crisp crown tip leaf terminating the arc cleanly
    final tipPos = ptAt(endDeg);
    canvas.save();
    canvas.translate(tipPos.dx, tipPos.dy);
    canvas.rotate(tangentRot(endDeg) - 0.06);
    canvas.scale(0.80, 0.86);
    canvas.drawPath(leafShape, innerPaint);
    canvas.restore();

    canvas.restore();
  }

  void _drawGoldenTrophy(Canvas canvas) {
    final bodyShader = const LinearGradient(
      begin: Alignment(-0.7, -1.0),
      end: Alignment(0.76, 1.0),
      colors: [
        Color(0xFFFFF59D),
        Color(0xFFFFD524),
        Color(0xFFF5A600),
        Color(0xFFCF6F00),
        Color(0xFF9E4700),
      ],
      stops: [0.0, 0.22, 0.55, 0.84, 1.0],
    ).createShader(const Rect.fromLTWH(424, 317, 152, 95));

    final rimShader = const LinearGradient(
      colors: [
        Color(0xFFFFCF26),
        Color(0xFFFFF9C4),
        Color(0xFFFFE156),
        Color(0xFFE59200),
        Color(0xFFC46A00),
      ],
      stops: [0.0, 0.28, 0.52, 0.78, 1.0],
    ).createShader(const Rect.fromLTWH(447, 317, 106, 92));

    final pedestalShader = const LinearGradient(
      colors: [
        Color(0xFF4E1E00),
        Color(0xFF8C4200),
        Color(0xFFB25900),
        Color(0xFF7C3500),
        Color(0xFF3C1500),
      ],
      stops: [0.0, 0.24, 0.50, 0.76, 1.0],
    ).createShader(const Rect.fromLTWH(461, 406, 78, 25));

    // Soft base shadow beneath trophy pedestal
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 432), width: 92, height: 13),
      Paint()
        ..color = const Color(0x426B3800)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
    );

    final handleStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFF9C5200);

    // Left & right curled hollow handles
    final leftHandle = Path()
      ..moveTo(454, 334)
      ..cubicTo(424, 328, 424, 366, 460, 374)
      ..lineTo(463, 367)
      ..cubicTo(436, 361, 436, 336, 456, 341)
      ..close();
    canvas.drawPath(leftHandle, Paint()..shader = bodyShader);
    canvas.drawPath(leftHandle, handleStroke);

    final rightHandle = Path()
      ..moveTo(546, 334)
      ..cubicTo(576, 328, 576, 366, 540, 374)
      ..lineTo(537, 367)
      ..cubicTo(564, 361, 564, 336, 544, 341)
      ..close();
    canvas.drawPath(rightHandle, Paint()..shader = bodyShader);
    canvas.drawPath(rightHandle, handleStroke);

    // Tiered mahogany / bronze pedestal base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(461, 416, 78, 15),
        const Radius.circular(3.5),
      ),
      Paint()..shader = pedestalShader,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(472, 406, 56, 12),
        const Radius.circular(3),
      ),
      Paint()..shader = pedestalShader,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(470, 404, 60, 4.5),
        const Radius.circular(2),
      ),
      Paint()..shader = rimShader,
    );

    // Golden stem & collar knob
    final stem = Path()
      ..moveTo(488, 380)
      ..lineTo(512, 380)
      ..cubicTo(510, 390, 518, 398, 524, 405)
      ..lineTo(476, 405)
      ..cubicTo(482, 398, 490, 390, 488, 380)
      ..close();
    canvas.drawPath(stem, Paint()..shader = bodyShader);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF9C5200),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 387), width: 29, height: 9.6),
      Paint()..shader = rimShader,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(500, 387), width: 29, height: 9.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFF9C5200),
    );

    // Main gleaming goblet bowl
    final bowl = Path()
      ..moveTo(451, 322)
      ..lineTo(549, 322)
      ..lineTo(543, 356)
      ..cubicTo(538, 378, 521, 384, 500, 384)
      ..cubicTo(479, 384, 462, 378, 457, 356)
      ..close();
    canvas.drawPath(bowl, Paint()..shader = bodyShader);
    canvas.drawPath(
      bowl,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFF9E5400),
    );

    // Specular shine & subtle right shadow inside bowl
    canvas.drawPath(
      Path()
        ..moveTo(464, 328)
        ..lineTo(478, 328)
        ..lineTo(475, 360)
        ..cubicTo(474, 369, 470, 374, 465, 371)
        ..cubicTo(462, 365, 462, 346, 464, 328)
        ..close(),
      Paint()..color = const Color(0x75FFFAD1),
    );
    canvas.drawPath(
      Path()
        ..moveTo(531, 328)
        ..lineTo(537, 328)
        ..lineTo(533, 360)
        ..cubicTo(531, 368, 528, 372, 524, 373)
        ..lineTo(528, 358)
        ..close(),
      Paint()..color = const Color(0x3D7C3200),
    );

    // Thick rounded top rim collar
    final rimRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(447, 317, 106, 11),
      const Radius.circular(5.5),
    );
    canvas.drawRRect(rimRect, Paint()..shader = rimShader);
    canvas.drawRRect(
      rimRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFA85C00),
    );

    // Embossed 5-point star centered on trophy belly
    final star = Path()
      ..moveTo(500, 335)
      ..lineTo(505.8, 346.8)
      ..lineTo(518.8, 348.7)
      ..lineTo(509.4, 357.8)
      ..lineTo(511.6, 370.8)
      ..lineTo(500, 364.7)
      ..lineTo(488.4, 370.8)
      ..lineTo(490.6, 357.8)
      ..lineTo(481.2, 348.7)
      ..lineTo(494.2, 346.8)
      ..close();
    canvas.drawPath(
      star,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.6, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [Color(0xFFFFFCE0), Color(0xFFFFDE3B), Color(0xFFE08900)],
        ).createShader(star.getBounds()),
    );
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFC06C00),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// Crisp Sector Vector Icon Painters
// ============================================================================

class _TargetArrowPainter extends CustomPainter {
  final Color? haloColor;

  const _TargetArrowPainter({required this.haloColor});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 104.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(48, 56);

    void drawRings() {
      canvas.drawCircle(
        Offset.zero,
        32,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = Colors.white,
      );
      canvas.drawCircle(
        Offset.zero,
        19,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5
          ..color = Colors.white,
      );
      canvas.drawCircle(Offset.zero, 7.5, Paint()..color = Colors.white);
    }

    if (haloColor == null) {
      // Transparent cutout shaft knockout so spinning colors show underneath
      canvas.saveLayer(const Rect.fromLTWH(-48, -56, 104, 104), Paint());
      drawRings();
      canvas.drawLine(
        const Offset(2, -2),
        const Offset(33, -33),
        Paint()
          ..blendMode = BlendMode.clear
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    } else {
      drawRings();
      canvas.drawLine(
        const Offset(2, -2),
        const Offset(33, -33),
        Paint()
          ..color = haloColor!
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round,
      );
    }

    // White arrow shaft & tail fin
    canvas.drawLine(
      const Offset(1, -1),
      const Offset(34, -34),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(22, -22)
        ..lineTo(22, -36)
        ..lineTo(31, -43)
        ..lineTo(31, -31)
        ..lineTo(43, -31)
        ..lineTo(36, -22)
        ..close(),
      Paint()..color = Colors.white,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TargetArrowPainter oldDelegate) =>
      oldDelegate.haloColor != haloColor;
}

class _StopwatchPainter extends CustomPainter {
  const _StopwatchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 96.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(48, 54);

    const col = Color(0xFF141923);
    final fill = Paint()..color = col;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -44, 26, 6.5),
        const Radius.circular(3),
      ),
      fill,
    );
    canvas.drawRect(const Rect.fromLTWH(-5, -38, 10, 8), fill);

    canvas.drawLine(
      const Offset(24, -27),
      const Offset(31, -34),
      Paint()
        ..color = col
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset.zero,
      32,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.2
        ..color = col,
    );
    canvas.drawLine(
      const Offset(0, -24),
      const Offset(0, -19),
      Paint()
        ..color = col
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset.zero,
      const Offset(14, -14),
      Paint()
        ..color = col
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset.zero, 4.8, fill);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MinusCirclePainter extends CustomPainter {
  const _MinusCirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(40, 40);

    canvas.drawCircle(
      Offset.zero,
      28,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.2
        ..color = Colors.white,
    );
    canvas.drawLine(
      const Offset(-14, 0),
      const Offset(14, 0),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CheckCirclePainter extends CustomPainter {
  const _CheckCirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 88.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(44, 44);

    canvas.drawCircle(
      Offset.zero,
      34,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..color = Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-14, 1)
        ..lineTo(-4, 11)
        ..lineTo(15, -10),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GrowthChartPainter extends CustomPainter {
  const _GrowthChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 88.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(4, 10);

    final white = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(2, 40, 17, 26), const Radius.circular(4)),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(27, 26, 17, 40), const Radius.circular(4)),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(52, 12, 17, 54), const Radius.circular(4)),
      white,
    );
    canvas.drawLine(
      const Offset(3, 32),
      const Offset(66, -12),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    final arrowHead = Path()
      ..moveTo(51, -14)
      ..lineTo(72, -16)
      ..lineTo(68, 5)
      ..close();
    canvas.drawPath(arrowHead, white);
    canvas.drawPath(
      arrowHead,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
