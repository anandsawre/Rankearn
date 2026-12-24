import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'result_ribbon_hero.dart';

/// 3-Column Glossy Results Dashboard Hero (`1640 x 560` desktop layout +
/// responsive stacked mobile/tablet layout) driven by live [TestResultModel].
///
/// Desktop Left Column   : Star Medal + "Test Result" + Rank Card + 3 Pastel KPIs + Score/Percentile
/// Desktop Center Card   : Rounded frosted square housing the 6-slice 3D folded ribbon wheel + || & ↻
/// Desktop Right Column  : 3D Target + Purple "Topic-wise Performance" ribbon + 4 rows + Review CTA
class ResultsDashboardHero extends StatefulWidget {
  final TestResultModel result;
  final VoidCallback? onReviewAnswers;

  const ResultsDashboardHero({
    super.key,
    required this.result,
    this.onReviewAnswers,
  });

  @override
  State<ResultsDashboardHero> createState() => _ResultsDashboardHeroState();
}

class _ResultsDashboardHeroState extends State<ResultsDashboardHero>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _ambientCtrl;
  bool _isAmbientPaused = false;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _toggleAmbient() {
    setState(() {
      _isAmbientPaused = !_isAmbientPaused;
      if (_isAmbientPaused) {
        _ambientCtrl.stop(canceled: false);
      } else {
        _ambientCtrl.repeat(reverse: true);
      }
    });
  }

  void _replayIntro() {
    _introCtrl
      ..reset()
      ..forward();
  }

  static String _formatNumber(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  String get _percentileText {
    final r = widget.result;
    if (r.rank != null && r.totalParticipants > 0) {
      final pct = (((r.totalParticipants - r.rank!) / r.totalParticipants) * 100)
          .clamp(0.0, 99.9);
      return '${pct.toStringAsFixed(1)}%';
    }
    return r.formattedAccuracy;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 120) return const SizedBox.shrink();
        if (constraints.maxWidth >= 980) {
          return _buildDesktopPoster(constraints.maxWidth);
        }
        return _buildMobileStack(constraints.maxWidth);
      },
    );
  }

  // ===========================================================================
  // DESKTOP 1640 x 560 EXACT PROPORTIONAL 3-COLUMN DASHBOARD
  // ===========================================================================
  Widget _buildDesktopPoster(double availableWidth) {
    final posterWidth = availableWidth.clamp(980.0, 1520.0);
    return Center(
      child: Container(
        width: posterWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: const Color(0xFFE9EEFF),
          boxShadow: const [
            BoxShadow(
              color: Color(0x29182258),
              blurRadius: 42,
              offset: Offset(0, 18),
            ),
            BoxShadow(
              color: Color(0x14182258),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 1640.0 / 560.0,
            child: LayoutBuilder(
              builder: (context, art) {
                final w = art.maxWidth;
                final h = art.maxHeight;
                if (w <= 0 || h <= 0) return const SizedBox.shrink();
                final s = w / 1640.0;
                return _buildDesktopCanvas(w, h, s);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopCanvas(double w, double h, double s) {
    final r = widget.result;
    final total = r.totalQuestions;
    final attempted = r.correctCount + r.incorrectCount;
    final rankNum = r.rank != null ? '#${r.rank}' : 'N/A';
    final rankTotal =
        r.totalParticipants > 0 ? _formatNumber(r.totalParticipants) : '';
    final rankDelta = r.rankChange;
    final subtitle = r.testSubtitle.trim().isNotEmpty
        ? r.testSubtitle.trim()
        : r.testTitle.trim();
    final topics = r.subjectPerformances.take(4).toList();

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // 1. Pastel sky background + silk corner ribbon waves
        RepaintBoundary(
          child: CustomPaint(
            size: Size(w, h),
            painter: const _DashboardBackdropPainter(),
          ),
        ),

        // 2. Left Column (x: 34 .. 520)
        _buildDesktopLeftColumn(
          s: s,
          subtitle: subtitle,
          rankNum: rankNum,
          rankTotal: rankTotal,
          rankDelta: rankDelta,
          total: total,
          attempted: attempted,
          correct: r.correctCount,
          scoreText: r.formattedScore,
          percentileText: _percentileText,
        ),

        // 3. Center Frosted Wheel Card (x: 546 .. 1082, y: 16 .. 544)
        Positioned(
          left: 546 * s,
          top: 16 * s,
          width: 536 * s,
          height: 528 * s,
          child: _buildCenterWheelCard(s: s, r: r),
        ),

        // 4. Right Column (x: 1110 .. 1598)
        _buildDesktopRightColumn(s: s, topics: topics),
      ],
    );
  }

  Widget _buildDesktopLeftColumn({
    required double s,
    required String subtitle,
    required String rankNum,
    required String rankTotal,
    required int? rankDelta,
    required int total,
    required int attempted,
    required int correct,
    required String scoreText,
    required String percentileText,
  }) {
    return Stack(
      children: [
        // Medal icon art (centered around 92, 60)
        Positioned(
          left: 34 * s,
          top: 12 * s,
          width: 116 * s,
          height: 120 * s,
          child: AnimatedBuilder(
            animation: _ambientCtrl,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -2.5 * s * _ambientCtrl.value),
              child: child,
            ),
            child: const CustomPaint(painter: _StarMedalPainter()),
          ),
        ),

        // "Test Result" dual-color title
        Positioned(
          left: 156 * s,
          top: 24 * s,
          width: 364 * s,
          height: 62 * s,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 54 * s,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.3 * s,
                    height: 1.0,
                    fontFamily: 'Inter',
                  ),
                  children: const [
                    TextSpan(
                      text: 'Test ',
                      style: TextStyle(color: Color(0xFF063497)),
                    ),
                    TextSpan(
                      text: 'Result',
                      style: TextStyle(color: Color(0xFFE50E62)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 158 * s,
          top: 88 * s,
          width: 360 * s,
          height: 28 * s,
          child: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFF0C2147),
              fontSize: 20.5 * s,
              fontWeight: FontWeight.w800,
              fontFamily: 'Inter',
              letterSpacing: -0.2 * s,
            ),
          ),
        ),

        // "Your Rank" Floating White Card (34, 132, 486, 104)
        Positioned(
          left: 34 * s,
          top: 132 * s,
          width: 486 * s,
          height: 104 * s,
          child: _GlassCard(
            radius: 28 * s,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20 * s),
              child: Row(
                children: [
                  SizedBox(
                    width: 72 * s,
                    height: 72 * s,
                    child: const CustomPaint(painter: _RankMedallionPainter()),
                  ),
                  SizedBox(width: 18 * s),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Rank',
                          style: TextStyle(
                            color: const Color(0xFF0D1F44),
                            fontSize: 20 * s,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Inter',
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 2 * s),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 34 * s,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0A1E42),
                                letterSpacing: -0.6 * s,
                                height: 1.1,
                              ),
                              children: [
                                TextSpan(text: rankNum),
                                if (rankTotal.isNotEmpty) ...[
                                  TextSpan(
                                    text: ' / ',
                                    style: TextStyle(
                                      color: const Color(0xFF8FA2C4),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 30 * s,
                                    ),
                                  ),
                                  TextSpan(text: rankTotal),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (rankDelta != null && rankDelta != 0)
                    _GlossyRankDeltaPill(delta: rankDelta, scale: s),
                ],
              ),
            ),
          ),
        ),

        // "Performance Overview" Heading (36, 254)
        Positioned(
          left: 36 * s,
          top: 254 * s,
          width: 484 * s,
          height: 36 * s,
          child: Row(
            children: [
              SizedBox(
                width: 34 * s,
                height: 30 * s,
                child: const CustomPaint(painter: _MiniTrendBarsPainter()),
              ),
              SizedBox(width: 10 * s),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Performance Overview',
                    style: TextStyle(
                      color: const Color(0xFF0B1F44),
                      fontSize: 22.5 * s,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Inter',
                      letterSpacing: -0.3 * s,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3 Pastel Mini KPI Cards (y: 300, h: 114, w: 154 each)
        _buildPastelKpiPositioned(
          left: 34 * s,
          top: 300 * s,
          s: s,
          colors: const [Color(0xFFE6F7FF), Color(0xFFBCEAFF)],
          iconBg: const Color(0xFF0A84FF),
          icon: Icons.assignment_rounded,
          label: 'Total\nQuestions',
          value: '$total',
        ),
        _buildPastelKpiPositioned(
          left: 200 * s,
          top: 300 * s,
          s: s,
          colors: const [Color(0xFFE9FCE9), Color(0xFFC3F4C6)],
          iconBg: const Color(0xFF20B81B),
          icon: Icons.fact_check_rounded,
          label: 'Attempted',
          value: '$attempted',
        ),
        _buildPastelKpiPositioned(
          left: 366 * s,
          top: 300 * s,
          s: s,
          colors: const [Color(0xFFF6EAFF), Color(0xFFE4CCFF)],
          iconBg: const Color(0xFF8A22F2),
          icon: Icons.check_rounded,
          label: 'Correct',
          value: '$correct',
          circleBadge: true,
        ),

        // Bottom Wide Split Stat Card ("Your Score" | "Percentile")
        Positioned(
          left: 34 * s,
          top: 430 * s,
          width: 486 * s,
          height: 94 * s,
          child: _GlassCard(
            radius: 24 * s,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18 * s),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56 * s,
                          height: 56 * s,
                          child: const CustomPaint(
                            painter: _GlossyTargetDartPainter(),
                          ),
                        ),
                        SizedBox(width: 10 * s),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Score',
                                style: TextStyle(
                                  color: const Color(0xFF0C2046),
                                  fontSize: 16.5 * s,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Inter',
                                  height: 1.1,
                                ),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    scoreText,
                                    style: TextStyle(
                                      color: const Color(0xFFC8053B),
                                      fontSize: 28 * s,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'Inter',
                                      letterSpacing: -0.5 * s,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 2 * s,
                  height: 62 * s,
                  color: const Color(0xFFDCE3F2),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18 * s),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56 * s,
                          height: 56 * s,
                          child: const CustomPaint(
                            painter: _GoldenTrophyMiniPainter(),
                          ),
                        ),
                        SizedBox(width: 10 * s),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Percentile',
                                style: TextStyle(
                                  color: const Color(0xFF0C2046),
                                  fontSize: 16.5 * s,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Inter',
                                  height: 1.1,
                                ),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    percentileText,
                                    style: TextStyle(
                                      color: const Color(0xFFE0056C),
                                      fontSize: 28 * s,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'Inter',
                                      letterSpacing: -0.5 * s,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPastelKpiPositioned({
    required double left,
    required double top,
    required double s,
    required List<Color> colors,
    required Color iconBg,
    required IconData icon,
    required String label,
    required String value,
    bool circleBadge = false,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: 154 * s,
      height: 114 * s,
      child: _PastelKpiCard(
        s: s,
        colors: colors,
        iconBg: iconBg,
        icon: icon,
        label: label,
        value: value,
        circleBadge: circleBadge,
      ),
    );
  }

  Widget _buildCenterWheelCard({
    required double s,
    required TestResultModel r,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22 * s),
        gradient: const RadialGradient(
          center: Alignment(0.0, -0.72),
          radius: 1.38,
          colors: [
            Color(0xFFFFF2FC),
            Color(0xFFFFFAFE),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
        border: Border.all(color: Colors.white, width: 2.2 * s),
        boxShadow: [
          BoxShadow(
            color: const Color(0x2427346D),
            blurRadius: 24 * s,
            offset: Offset(0, 10 * s),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20 * s),
        child: ResultRibbonHero(result: r, embedded: true),
      ),
    );
  }

  Widget _buildDesktopRightColumn({
    required double s,
    required List<SubjectPerformance> topics,
  }) {
    return Stack(
      children: [
        // Purple Swallowtail Banner + overlapping 3D target dart
        Positioned(
          left: 1170 * s,
          top: 28 * s,
          width: 428 * s,
          height: 62 * s,
          child: CustomPaint(
            painter: const _TopicBannerPainter(),
            child: Padding(
              padding: EdgeInsets.only(left: 26 * s, right: 32 * s),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Topic-wise Performance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25 * s,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 1110 * s,
          top: 14 * s,
          width: 84 * s,
          height: 84 * s,
          child: const CustomPaint(painter: _GlossyTargetDartPainter()),
        ),

        // 4 Topic Rows Card (1110, 108, 488, 304)
        Positioned(
          left: 1110 * s,
          top: 108 * s,
          width: 488 * s,
          height: 304 * s,
          child: _GlassCard(
            radius: 24 * s,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24 * s),
              child: topics.isEmpty
                  ? Center(
                      child: Text(
                        'No subject breakdown available',
                        style: TextStyle(
                          color: const Color(0xFF64748B),
                          fontSize: 16 * s,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < topics.length; i++) ...[
                          if (i > 0)
                            Container(
                              height: 1.5 * s,
                              margin:
                                  EdgeInsets.symmetric(horizontal: 22 * s),
                              color: const Color(0xFFE4E9F5),
                            ),
                          Expanded(
                            child: _TopicProgressRow(
                              topic: topics[i],
                              index: i,
                              scale: s,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),

        // Bottom Royal Blue → Violet → Magenta CTA Button ("Review Your Answers")
        Positioned(
          left: 1110 * s,
          top: 430 * s,
          width: 488 * s,
          height: 94 * s,
          child: _ReviewAnswersCta(
            scale: s,
            onTap: widget.onReviewAnswers,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // RESPONSIVE MOBILE & TABLET STACKED VIEW (< 980px)
  // ===========================================================================
  Widget _buildMobileStack(double availableWidth) {
    final r = widget.result;
    final total = r.totalQuestions;
    final attempted = r.correctCount + r.incorrectCount;
    final rankNum = r.rank != null ? '#${r.rank}' : 'N/A';
    final rankTotal =
        r.totalParticipants > 0 ? _formatNumber(r.totalParticipants) : '';
    final subtitle = r.testSubtitle.trim().isNotEmpty
        ? r.testSubtitle.trim()
        : r.testTitle.trim();
    final skippedPct =
        total > 0 ? ((r.unattemptedCount / total) * 100).round() : 0;
    final topics = r.subjectPerformances.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF6F5FF), Color(0xFFEFF5FF)],
        ),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14182258),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Medal + Test Result
          Row(
            children: [
              const SizedBox(
                width: 54,
                height: 58,
                child: CustomPaint(painter: _StarMedalPainter()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Inter',
                          height: 1.05,
                        ),
                        children: [
                          TextSpan(
                            text: 'Test ',
                            style: TextStyle(color: Color(0xFF063497)),
                          ),
                          TextSpan(
                            text: 'Result',
                            style: TextStyle(color: Color(0xFFE50E62)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF0C2147),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Centered 6-Slice 3D Circular Ribbon Wheel (previous design)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1627346D),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ResultRibbonHero(result: r, embedded: true),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Your Rank Card
          _GlassCard(
            radius: 18,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CustomPaint(painter: _RankMedallionPainter()),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Rank',
                          style: TextStyle(
                            color: Color(0xFF0D1F44),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xFF0A1E42),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Inter',
                              ),
                              children: [
                                TextSpan(text: rankNum),
                                if (rankTotal.isNotEmpty) ...[
                                  const TextSpan(
                                    text: ' / ',
                                    style: TextStyle(
                                      color: Color(0xFF8FA2C4),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  TextSpan(text: rankTotal),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (r.rankChange != null && r.rankChange != 0)
                    _GlossyRankDeltaPill(delta: r.rankChange!, scale: 0.56),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 3 Pastel KPI Cards
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 82,
                  child: _PastelKpiCard(
                    s: 0.68,
                    colors: const [Color(0xFFE6F7FF), Color(0xFFBCEAFF)],
                    iconBg: const Color(0xFF0A84FF),
                    icon: Icons.assignment_rounded,
                    label: 'Total Qs',
                    value: '$total',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 82,
                  child: _PastelKpiCard(
                    s: 0.68,
                    colors: const [Color(0xFFE9FCE9), Color(0xFFC3F4C6)],
                    iconBg: const Color(0xFF20B81B),
                    icon: Icons.fact_check_rounded,
                    label: 'Attempted',
                    value: '$attempted',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 82,
                  child: _PastelKpiCard(
                    s: 0.68,
                    colors: const [Color(0xFFF6EAFF), Color(0xFFE4CCFF)],
                    iconBg: const Color(0xFF8A22F2),
                    icon: Icons.check_rounded,
                    label: 'Correct',
                    value: '${r.correctCount}',
                    circleBadge: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Split Score & Percentile Card
          _GlassCard(
            radius: 16,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Your Score',
                          style: TextStyle(
                            color: Color(0xFF0C2046),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            r.formattedScore,
                            style: const TextStyle(
                              color: Color(0xFFC8053B),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1.5,
                    height: 36,
                    color: const Color(0xFFDCE3F2),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'Percentile',
                          style: TextStyle(
                            color: Color(0xFF0C2046),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _percentileText,
                            style: const TextStyle(
                              color: Color(0xFFE0056C),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Compact Not Attempted & Time chips
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4FFFE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCCFBF1)),
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Not Attempted: ${r.unattemptedCount} ($skippedPct%)',
                      style: const TextStyle(
                        color: Color(0xFF0F4C5C),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9CC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFEF08A)),
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Time: ${r.formattedTimeTaken}',
                      style: const TextStyle(
                        color: Color(0xFF713F12),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (topics.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B3DFF), Color(0xFF580EC2)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Topic-wise Performance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _GlassCard(
              radius: 16,
              child: Column(
                children: [
                  for (int i = 0; i < topics.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: Color(0xFFE4E9F5)),
                    SizedBox(
                      height: 54,
                      child: _TopicProgressRow(
                        topic: topics[i],
                        index: i,
                        scale: 0.68,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: _ReviewAnswersCta(
              scale: 0.62,
              onTap: widget.onReviewAnswers,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Reusable Sub-Widgets
// ============================================================================

class _GlassCard extends StatelessWidget {
  final double radius;
  final Widget child;

  const _GlassCard({required this.radius, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFAFFFFFF), Color(0xF2FBFCFF), Color(0xF5F1F5FF)],
          stops: [0.0, 0.6, 1.0],
        ),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _PastelKpiCard extends StatelessWidget {
  final double s;
  final List<Color> colors;
  final Color iconBg;
  final IconData icon;
  final String label;
  final String value;
  final bool circleBadge;

  const _PastelKpiCard({
    required this.s,
    required this.colors,
    required this.iconBg,
    required this.icon,
    required this.label,
    required this.value,
    this.circleBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10 * s),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * s),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: Colors.white, width: 2.0 * s),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1E2C3E78),
            blurRadius: 12 * s,
            offset: Offset(0, 5 * s),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30 * s,
                height: 30 * s,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: circleBadge ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius:
                      circleBadge ? null : BorderRadius.circular(9 * s),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 19 * s),
              ),
              SizedBox(width: 7 * s),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 2,
                    style: TextStyle(
                      color: const Color(0xFF0C2046),
                      fontSize: 14.5 * s,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    color: const Color(0xFF0A1F44),
                    fontSize: 38 * s,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlossyRankDeltaPill extends StatelessWidget {
  final int delta;
  final double scale;

  const _GlossyRankDeltaPill({required this.delta, required this.scale});

  @override
  Widget build(BuildContext context) {
    final isUp = delta > 0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 18 * scale,
        vertical: 9 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24 * scale),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isUp
              ? const [Color(0xFF6CE824), Color(0xFF32BF11), Color(0xFF19960B)]
              : const [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFFBE123C)],
        ),
        boxShadow: [
          BoxShadow(
            color: isUp ? const Color(0x4716870A) : const Color(0x47BE123C),
            blurRadius: 10 * scale,
            offset: Offset(0, 4 * scale),
          ),
        ],
      ),
      child: Text(
        '${isUp ? '▲ +' : '▼ '}$delta',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22 * scale,
          fontWeight: FontWeight.w900,
          fontFamily: 'Inter',
          height: 1.0,
        ),
      ),
    );
  }
}

class _TopicProgressRow extends StatelessWidget {
  final SubjectPerformance topic;
  final int index;
  final double scale;

  const _TopicProgressRow({
    required this.topic,
    required this.index,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    const palettes = [
      (
        bar: [Color(0xFF63DE18), Color(0xFF36B512)],
        badge: [Color(0xFF6CE824), Color(0xFF19960B)],
        track: Color(0xFFDFF4DB),
        halo: Color(0xFFE4EFFF),
        wash: Color(0x94DCFCE7),
        icon: Icons.science_rounded,
        iconColor: Color(0xFF1864EB),
      ),
      (
        bar: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
        badge: [Color(0xFF28CBF0), Color(0xFF037AB3)],
        track: Color(0xFFDAF0FF),
        halo: Color(0xFFF0E6FF),
        wash: Color(0x9EE0F2FE),
        icon: Icons.biotech_rounded,
        iconColor: Color(0xFF7E22CE),
      ),
      (
        bar: [Color(0xFFC342FF), Color(0xFF771DE0)],
        badge: [Color(0xFFB44CFF), Color(0xFF5C0EC2)],
        track: Color(0xFFEEE2FF),
        halo: Color(0xFFE5F9E2),
        wash: Color(0x9EF3E8FF),
        icon: Icons.eco_rounded,
        iconColor: Color(0xFF1F9D17),
      ),
      (
        bar: [Color(0xFFFFB814), Color(0xFFEE6100)],
        badge: [Color(0xFFFFC124), Color(0xFFD95200)],
        track: Color(0xFFFFEDD6),
        halo: Color(0xFFFFF0D6),
        wash: Color(0xADFFEDD5),
        icon: Icons.settings_rounded,
        iconColor: Color(0xFFEA580C),
      ),
    ];

    final p = palettes[index % palettes.length];
    final pct = topic.accuracy.clamp(0.0, 100.0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.3, 0),
          end: Alignment.centerRight,
          colors: [Colors.white.withValues(alpha: 0), p.wash],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 18 * scale),
      child: Row(
        children: [
          Container(
            width: 44 * scale,
            height: 44 * scale,
            decoration: BoxDecoration(
              color: p.halo,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5 * scale),
            ),
            alignment: Alignment.center,
            child: Icon(p.icon, color: p.iconColor, size: 24 * scale),
          ),
          SizedBox(width: 12 * scale),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        topic.subjectName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF0C2046),
                          fontSize: 18.5 * scale,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Text(
                      topic.formattedRatio,
                      style: TextStyle(
                        color: const Color(0xFF0C2046),
                        fontSize: 17.5 * scale,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6 * scale),
                LayoutBuilder(
                  builder: (context, bc) {
                    if (bc.maxWidth <= 0) return const SizedBox.shrink();
                    final barW = pct > 0
                        ? math.max(12 * scale, bc.maxWidth * (pct / 100.0))
                        : 0.0;
                    return Container(
                      width: double.infinity,
                      height: 13.5 * scale,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: p.track,
                        borderRadius: BorderRadius.circular(10 * scale),
                      ),
                      child: barW > 0
                          ? Container(
                              width: barW.clamp(0.0, bc.maxWidth),
                              height: 13.5 * scale,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: p.bar),
                                borderRadius:
                                    BorderRadius.circular(10 * scale),
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(width: 14 * scale),
          Container(
            width: 80 * scale,
            height: 40 * scale,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.badge,
              ),
              borderRadius: BorderRadius.circular(20 * scale),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x33000000),
                  blurRadius: 7 * scale,
                  offset: Offset(0, 3 * scale),
                ),
              ],
            ),
            child: Text(
              '${pct.round()}%',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19.5 * scale,
                fontWeight: FontWeight.w900,
                fontFamily: 'Inter',
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewAnswersCta extends StatelessWidget {
  final double scale;
  final VoidCallback? onTap;

  const _ReviewAnswersCta({required this.scale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28 * scale),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28 * scale),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28 * scale),
            gradient: const LinearGradient(
              begin: Alignment(-1.0, -0.4),
              end: Alignment(1.0, 0.4),
              colors: [
                Color(0xFF006CF2),
                Color(0xFF2B4AE8),
                Color(0xFF8621EB),
                Color(0xFFC70DB8),
              ],
              stops: [0.0, 0.36, 0.68, 1.0],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 1.6 * scale,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x574D26C4),
                blurRadius: 18 * scale,
                offset: Offset(0, 8 * scale),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24 * scale),
            child: Row(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 40 * scale,
                ),
                SizedBox(width: 16 * scale),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Review Your Answers',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23.5 * scale,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Inter',
                            height: 1.1,
                          ),
                        ),
                      ),
                      Text(
                        'Check solutions & detailed explanations',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 13.5 * scale,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12 * scale),
                Container(
                  width: 50 * scale,
                  height: 50 * scale,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: const Color(0xFF5C14CF),
                    size: 28 * scale,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleControlBtn extends StatelessWidget {
  final double size;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleControlBtn({
    required this.size,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(
          side: BorderSide(color: Color(0xFFE2E8F4), width: 1.2),
        ),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: size * 0.56, color: const Color(0xFF0D2244)),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// Center 6-Slice Ultra-Glossy 3D Folded Ribbon Wheel
// Order: Top Red (Score), TR Green (Accuracy), BR Yellow (Time Taken),
//        Bot Teal (Not Attempted), BL Purple (Correct), TL Blue (Your Rank)
// ============================================================================
class _GlossyResultWheel extends StatelessWidget {
  final TestResultModel result;
  final Animation<double> ambientAnimation;

  const _GlossyResultWheel({
    required this.result,
    required this.ambientAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dim = math.min(constraints.maxWidth, constraints.maxHeight);
        if (dim <= 0) return const SizedBox.shrink();
        final s = dim / 1000.0;
        final total = result.totalQuestions;
        final correctPct =
            total > 0 ? ((result.correctCount / total) * 100).round() : 0;
        final skippedPct =
            total > 0 ? ((result.unattemptedCount / total) * 100).round() : 0;
        final hubTitle = result.testTitle.trim().isNotEmpty
            ? result.testTitle.trim()
            : 'Mock Test';
        final rankDelta = result.rankChange;

        return Center(
          child: SizedBox(
            width: dim,
            height: dim,
            child: Stack(
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    size: Size(dim, dim),
                    painter: const _Wheel3DGeometryPainter(),
                  ),
                ),

                // Top Red: Your Score
                _wheelLabel(
                  cx: 0,
                  cy: -332,
                  w: 220,
                  s: s,
                  text: 'Your Score',
                  size: 34,
                  color: Colors.white,
                ),
                _wheelLabel(
                  cx: 0,
                  cy: -268,
                  w: 250,
                  s: s,
                  text: result.formattedScore,
                  size: result.formattedScore.length > 7 ? 48 : 62,
                  color: const Color(0xFFFFE600),
                  weight: FontWeight.w900,
                ),

                // Top-Right Green: Accuracy
                _wheelLabel(
                  cx: 286,
                  cy: -176,
                  w: 190,
                  s: s,
                  text: 'Accuracy',
                  size: 33,
                  color: Colors.white,
                ),
                _wheelPill(
                  cx: 298,
                  cy: -116,
                  w: 184,
                  h: 60,
                  s: s,
                  bg: const Color(0xFFE8FFEA),
                  text: result.formattedAccuracy,
                  size: 40,
                ),

                // Bottom-Right Yellow: Time Taken
                _wheelLabel(
                  cx: 292,
                  cy: 140,
                  w: 205,
                  s: s,
                  text: 'Time Taken',
                  size: 30,
                  color: const Color(0xFF111927),
                ),
                _wheelPill(
                  cx: 286,
                  cy: 204,
                  w: 214,
                  h: 58,
                  s: s,
                  bg: const Color(0xFFFFF9CC),
                  text: result.formattedTimeTaken,
                  size: 30,
                ),

                // Bottom Teal: Not Attempted
                _wheelLabel(
                  cx: 0,
                  cy: 318,
                  w: 250,
                  s: s,
                  text: 'Not Attempted',
                  size: 27,
                  color: Colors.white,
                ),
                _wheelPill(
                  cx: 0,
                  cy: 374,
                  w: 210,
                  h: 56,
                  s: s,
                  bg: const Color(0xFFE4FFFE),
                  text: '${result.unattemptedCount} ($skippedPct%)',
                  size: 33,
                ),

                // Bottom-Left Purple: Correct
                _wheelLabel(
                  cx: -288,
                  cy: 140,
                  w: 190,
                  s: s,
                  text: 'Correct',
                  size: 33,
                  color: Colors.white,
                ),
                _wheelPill(
                  cx: -284,
                  cy: 204,
                  w: 214,
                  h: 58,
                  s: s,
                  bg: const Color(0xFFF9E8FF),
                  text: '${result.correctCount} ($correctPct%)',
                  size: 31,
                ),

                // Top-Left Blue: Your Rank + ▲ +delta pill
                _wheelLabel(
                  cx: -284,
                  cy: -178,
                  w: 195,
                  s: s,
                  text: 'Your Rank',
                  size: 33,
                  color: Colors.white,
                ),
                _wheelPill(
                  cx: -290,
                  cy: -120,
                  w: 220,
                  h: 48,
                  s: s,
                  bg: const Color(0xFFFFF9BC),
                  text: result.formattedRank,
                  size: result.formattedRank.length > 13 ? 21 : 27,
                ),
                if (rankDelta != null && rankDelta != 0)
                  Positioned(
                    left: (500 - 290 - 54) * s,
                    top: (500 - 66 - 17.5) * s,
                    width: 108 * s,
                    height: 35 * s,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFFEC9),
                        borderRadius: BorderRadius.circular(18 * s),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x33000000),
                            blurRadius: 6 * s,
                            offset: Offset(0, 3 * s),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${rankDelta > 0 ? '▲ +' : '▼ '}$rankDelta',
                          style: TextStyle(
                            color: const Color(0xFF0A8A00),
                            fontSize: 19 * s,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  ),

                // Center Hub: Title, "Result" Ribbon, Questions Pill, Date, 5 Dots
                _wheelLabel(
                  cx: 0,
                  cy: -34,
                  w: 320,
                  s: s,
                  text: hubTitle,
                  size: hubTitle.length > 13 ? 36 : 44,
                  color: const Color(0xFF092042),
                  weight: FontWeight.w900,
                ),
                _wheelLabel(
                  cx: 0,
                  cy: 19,
                  w: 220,
                  s: s,
                  text: 'Result',
                  size: 41,
                  color: Colors.white,
                  weight: FontWeight.w800,
                ),
                Positioned(
                  left: (500 - 110) * s,
                  top: (500 + 63) * s,
                  width: 220 * s,
                  height: 34 * s,
                  child: Center(
                    child: Container(
                      height: 34 * s,
                      padding: EdgeInsets.symmetric(horizontal: 14 * s),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBF2FA),
                        borderRadius: BorderRadius.circular(17 * s),
                        border: Border.all(
                          color: const Color(0xFFD9E4F2),
                          width: 1.2 * s,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.swap_horiz_rounded,
                              size: 18 * s,
                              color: const Color(0xFF0E2340),
                            ),
                            SizedBox(width: 6 * s),
                            Text(
                              '$total Questions',
                              style: TextStyle(
                                color: const Color(0xFF0E2340),
                                fontSize: 17 * s,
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
                Positioned(
                  left: (500 - 150) * s,
                  top: (500 + 106) * s,
                  width: 300 * s,
                  height: 28 * s,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 15 * s,
                            color: const Color(0xFF0E2340),
                          ),
                          SizedBox(width: 6 * s),
                          Text(
                            result.formattedDate,
                            style: TextStyle(
                              color: const Color(0xFF0D2240),
                              fontSize: 15.8 * s,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _wheelLabel({
    required double cx,
    required double cy,
    required double w,
    required double s,
    required String text,
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w800,
  }) {
    final h = size * 1.38;
    return Positioned(
      left: (500 + cx - w / 2) * s,
      top: (500 + cy - h / 2) * s,
      width: w * s,
      height: h * s,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: size * s,
              fontWeight: weight,
              fontFamily: 'Inter',
              height: 1.0,
              shadows: color == Colors.white
                  ? const [
                      Shadow(
                        color: Color(0x42000000),
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _wheelPill({
    required double cx,
    required double cy,
    required double w,
    required double h,
    required double s,
    required Color bg,
    required String text,
    required double size,
  }) {
    return Positioned(
      left: (500 + cx - w / 2) * s,
      top: (500 + cy - h / 2) * s,
      width: w * s,
      height: h * s,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 12 * s),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular((h / 2) * s),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.88),
            width: 1.6 * s,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33000000),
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
              color: const Color(0xFF0C203F),
              fontSize: size * s,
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

// ============================================================================
// CustomPainters
// ============================================================================

class _DashboardBackdropPainter extends CustomPainter {
  const _DashboardBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1640.0;
    canvas.save();
    canvas.scale(s, s);

    const rect = Rect.fromLTWH(0, 0, 1640, 560);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDFE8FF),
            Color(0xFFEFEAFF),
            Color(0xFFF7EEFF),
            Color(0xFFEBE8FF),
            Color(0xFFDCE7FF),
          ],
          stops: [0.0, 0.30, 0.56, 0.78, 1.0],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.44),
          radius: 0.84,
          colors: [Color(0xC7FFEFFC), Color(0x00FFFFFF)],
        ).createShader(rect),
    );

    // Translucent silk accents
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(450, 0)
        ..quadraticBezierTo(270, 115, 0, 185)
        ..close(),
      Paint()..color = const Color(0x52FFFFFF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1140, 0)
        ..lineTo(1640, 0)
        ..lineTo(1640, 218)
        ..quadraticBezierTo(1380, 128, 1140, 0)
        ..close(),
      Paint()..color = const Color(0x47FFFFFF),
    );

    // Bottom-left gold + purple + blue silk waves
    canvas.drawPath(
      Path()
        ..moveTo(0, 368)
        ..cubicTo(72, 418, 174, 510, 342, 560)
        ..lineTo(0, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xE0FF9933), Color(0xE0FFD53D), Color(0xA1FFB8B8)],
        ).createShader(const Rect.fromLTWH(0, 368, 342, 192)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 398)
        ..cubicTo(78, 446, 158, 525, 324, 560)
        ..lineTo(0, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xB8F259FF), Color(0x616926EB)],
        ).createShader(const Rect.fromLTWH(0, 398, 324, 162)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 436)
        ..cubicTo(90, 480, 174, 538, 304, 560)
        ..lineTo(0, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB429FF), Color(0xFF861EF5), Color(0xFFD418E8)],
        ).createShader(const Rect.fromLTWH(0, 436, 304, 124)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 482)
        ..cubicTo(80, 512, 148, 544, 240, 560)
        ..lineTo(0, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xF01E80FF), Color(0x947C47FF)],
        ).createShader(const Rect.fromLTWH(0, 482, 240, 78)),
    );

    // Bottom-right peach + gold waves
    canvas.drawPath(
      Path()
        ..moveTo(1190, 560)
        ..cubicTo(1365, 498, 1505, 512, 1640, 462)
        ..lineTo(1640, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x7AF9A8D4), Color(0x6BFDE047), Color(0x00FFFFFF)],
        ).createShader(const Rect.fromLTWH(1190, 462, 450, 98)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1344, 560)
        ..cubicTo(1456, 508, 1554, 514, 1640, 486)
        ..lineTo(1640, 560)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFB31A), Color(0xFFFFE14D), Color(0xFFFF9429)],
        ).createShader(const Rect.fromLTWH(1344, 486, 296, 74)),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Wheel3DGeometryPainter extends CustomPainter {
  const _Wheel3DGeometryPainter();

  Offset _polar(double r, double deg) {
    final rad = deg * math.pi / 180.0;
    return Offset(r * math.cos(rad), r * math.sin(rad));
  }

  Path _sector(double rIn, double rOut, double startDeg, double endDeg) {
    final sr = startDeg * math.pi / 180.0;
    final sw = (endDeg - startDeg) * math.pi / 180.0;
    return Path()
      ..arcTo(Rect.fromCircle(center: Offset.zero, radius: rOut), sr, sw, true)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: rIn),
        sr + sw,
        -sw,
        false,
      )
      ..close();
  }

  Path _backTab(double edgeDeg, double dir, double rInOut, double rFlapOut) {
    final rad = edgeDeg * math.pi / 180.0;
    final tx = -dir * math.sin(rad);
    final ty = dir * math.cos(rad);
    final pIn = _polar(rInOut - 22, edgeDeg);
    final pOut = _polar(rFlapOut - 0.5, edgeDeg);
    final pJoin = _polar(rFlapOut, edgeDeg + dir * 3.8);
    return Path()
      ..moveTo(pIn.dx, pIn.dy)
      ..cubicTo(
        pIn.dx + tx * 46,
        pIn.dy + ty * 46,
        pOut.dx + tx * 56,
        pOut.dy + ty * 56,
        pJoin.dx,
        pJoin.dy,
      )
      ..lineTo(pOut.dx, pOut.dy)
      ..close();
  }

  Path _outerFlap(double startDeg, double endDeg) {
    const rHole = 210.0;
    const rInOut = 446.0;
    const rFlapOut = 480.0;
    const flare = 3.2;

    final sHole = _polar(rHole, startDeg);
    final sIn = _polar(rInOut, startDeg);
    final sOut = _polar(rFlapOut, startDeg - flare);
    final eOut = _polar(rFlapOut, endDeg + flare);
    final eIn = _polar(rInOut, endDeg);
    final eHole = _polar(rHole, endDeg);

    final sRad = startDeg * math.pi / 180.0;
    final eRad = endDeg * math.pi / 180.0;
    final cs = Offset(
      (sIn.dx + sOut.dx) / 2 + math.sin(sRad) * 8,
      (sIn.dy + sOut.dy) / 2 - math.cos(sRad) * 8,
    );
    final ce = Offset(
      (eIn.dx + eOut.dx) / 2 - math.sin(eRad) * 8,
      (eIn.dy + eOut.dy) / 2 + math.cos(eRad) * 8,
    );

    return Path()
      ..moveTo(sHole.dx, sHole.dy)
      ..lineTo(sIn.dx, sIn.dy)
      ..quadraticBezierTo(cs.dx, cs.dy, sOut.dx, sOut.dy)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: rFlapOut),
        (startDeg - flare) * math.pi / 180.0,
        ((endDeg + flare) - (startDeg - flare)) * math.pi / 180.0,
        false,
      )
      ..quadraticBezierTo(ce.dx, ce.dy, eIn.dx, eIn.dy)
      ..lineTo(eHole.dx, eHole.dy)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: rHole),
        endDeg * math.pi / 180.0,
        (startDeg - endDeg) * math.pi / 180.0,
        false,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1000.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(500, 500);

    // 1. Back rolled-under glossy ear cuffs
    final tabs = [
      (edge: -120.0, dir: -1.0, colors: const [Color(0xFF2A0000), Color(0xFF8A0202), Color(0xFFE31A10), Color(0xFFFF7A6B)]),
      (edge: -60.0, dir: 1.0, colors: const [Color(0xFF2A0000), Color(0xFF8A0202), Color(0xFFE31A10), Color(0xFFFF7A6B)]),
      (edge: 0.0, dir: -1.0, colors: const [Color(0xFF452400), Color(0xFFA86800), Color(0xFFF5C200), Color(0xFFFFF490)]),
      (edge: 60.0, dir: 1.0, colors: const [Color(0xFF3C1E00), Color(0xFF945600), Color(0xFFDE9B00), Color(0xFFFFDE42)]),
      (edge: 120.0, dir: -1.0, colors: const [Color(0xFF1E002C), Color(0xFF5C007A), Color(0xFFA512CF), Color(0xFFE56EFF)]),
      (edge: 180.0, dir: 1.0, colors: const [Color(0xFF1D002A), Color(0xFF5D007D), Color(0xFFBC22EA), Color(0xFFF499FF)]),
    ];
    for (final t in tabs) {
      final path = _backTab(t.edge, t.dir, 446, 480);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(colors: t.colors)
              .createShader(path.getBounds()),
      );
    }

    // 2. Inner 3 glossy sectors: TR Green, Bot Teal, TL Blue
    final innerRect = Rect.fromCircle(center: Offset.zero, radius: 446);
    final innerSectors = [
      (
        start: -60.15,
        end: 0.15,
        colors: const [Color(0xFF147300), Color(0xFF25A000), Color(0xFF45C900), Color(0xFF64DF00), Color(0xFF35AD00), Color(0xFFBEFF4A), Color(0xFF248800)],
        arc: const Color(0xFFE0EBFFBE),
      ),
      (
        start: 59.85,
        end: 120.15,
        colors: const [Color(0xFF005D5A), Color(0xFF008580), Color(0xFF00AEA8), Color(0xFF00C9C2), Color(0xFF008D87), Color(0xFF8AFFF8), Color(0xFF006D69)],
        arc: const Color(0xDBBDFFFC),
      ),
      (
        start: 179.85,
        end: 240.15,
        colors: const [Color(0xFF0044A3), Color(0xFF0068DD), Color(0xFF0089FF), Color(0xFF00A6FF), Color(0xFF006EE0), Color(0xFF90E7FF), Color(0xFF0052BF)],
        arc: const Color(0xE0C4F2FF),
      ),
    ];
    for (final sec in innerSectors) {
      final path = _sector(210, 446, sec.start, sec.end);
      canvas.drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            colors: sec.colors,
            stops: const [0.46, 0.62, 0.80, 0.91, 0.958, 0.985, 1.0],
          ).createShader(innerRect),
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 435),
        (sec.start + 6) * math.pi / 180.0,
        (sec.end - sec.start - 12) * math.pi / 180.0,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round
          ..color = sec.arc,
      );
    }

    // 3. Outer 3 raised candy-glass ribbon flaps: Top Red, BR Yellow, BL Purple
    final outerRect = Rect.fromCircle(center: Offset.zero, radius: 480);
    final outerFlaps = [
      (
        start: -120.0,
        end: -60.0,
        colors: const [Color(0xFFA60000), Color(0xFFDC0000), Color(0xFFFA0808), Color(0xFFDC0000), Color(0xFFFF3D30), Color(0xFFFF9384), Color(0xFFB40000)],
        streak: const Color(0xDBFFFFFF),
      ),
      (
        start: 0.0,
        end: 60.0,
        colors: const [Color(0xFFCC8600), Color(0xFFF7B900), Color(0xFFFFDB08), Color(0xFFF2B800), Color(0xFFFFE540), Color(0xFFFFF8AD), Color(0xFFC48200)],
        streak: const Color(0xD6FFFCE0),
      ),
      (
        start: 120.0,
        end: 180.0,
        colors: const [Color(0xFF680091), Color(0xFF9E00CC), Color(0xFFC218F0), Color(0xFF9C00C6), Color(0xFFD742FF), Color(0xFFFAB8FF), Color(0xFF6E0094)],
        streak: const Color(0xDBFCE6FF),
      ),
    ];
    for (final f in outerFlaps) {
      final path = _outerFlap(f.start, f.end);
      canvas.drawPath(
        path.shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x66091224)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            colors: f.colors,
            stops: const [0.42, 0.58, 0.78, 0.90, 0.95, 0.984, 1.0],
          ).createShader(outerRect),
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 467),
        (f.start + 6) * math.pi / 180.0,
        (f.end - f.start - 12) * math.pi / 180.0,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round
          ..color = f.streak,
      );
    }

    // 4. Sector Icons
    _drawWheelTarget(canvas, 0, -396, const Color(0xFFDB0000)); // Red Score
    _drawWheelTarget(canvas, 274, -242, const Color(0xFF3CB800)); // Green Accuracy
    _drawStopwatch(canvas, 298, 74); // Yellow Time
    _drawProhibitIcon(canvas, 0, 260); // Teal Not Attempted
    _drawCheckCircle(canvas, -296, 70); // Purple Correct
    _drawGrowthBars(canvas, -272, -242); // Blue Rank

    // 5. Center Porcelain Hub + Laurels + Trophy + Magenta "Result" Ribbon + 5 Dots
    canvas.drawCircle(
      const Offset(0, 6),
      212,
      Paint()
        ..color = const Color(0x5709162B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
    );
    canvas.drawCircle(
      Offset.zero,
      212,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.08, -0.24),
          radius: 1.24,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFBFCFE),
            Color(0xFFEEF2F8),
            Color(0xFFDDE4F2),
          ],
          stops: [0.0, 0.78, 0.94, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 212)),
    );

    _drawLaurel(canvas, mirror: false);
    _drawLaurel(canvas, mirror: true);
    _drawTrophy(canvas, 0, -124, 1.0);

    // Swallowtail "Result" Ribbon Banner
    final tailPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFA60343), Color(0xFFCA0957), Color(0xFF96023B)],
      ).createShader(const Rect.fromLTWH(-168, -2, 336, 62));
    canvas.drawPath(
      Path()
        ..moveTo(-168, 4)
        ..lineTo(-112, -2)
        ..lineTo(-112, 50)
        ..lineTo(-165, 60)
        ..lineTo(-151, 32)
        ..close(),
      tailPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-134, 47)
        ..lineTo(-112, 40)
        ..lineTo(-112, 52)
        ..close(),
      Paint()..color = const Color(0xFF630027),
    );
    canvas.drawPath(
      Path()
        ..moveTo(168, 4)
        ..lineTo(112, -2)
        ..lineTo(112, 50)
        ..lineTo(165, 60)
        ..lineTo(151, 32)
        ..close(),
      tailPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(134, 47)
        ..lineTo(112, 40)
        ..lineTo(112, 52)
        ..close(),
      Paint()..color = const Color(0xFF630027),
    );
    final frontRibbon = Path()
      ..moveTo(-134, -6)
      ..quadraticBezierTo(0, -16, 134, -6)
      ..lineTo(134, 47)
      ..quadraticBezierTo(0, 37, -134, 47)
      ..close();
    canvas.drawPath(
      frontRibbon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF3887), Color(0xFFE80D65), Color(0xFFC40450)],
        ).createShader(frontRibbon.getBounds()),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-128, -3)
        ..quadraticBezierTo(0, -12.5, 128, -3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0xADFF9BC2),
    );

    // 5 Glossy Status Dots
    const dots = [
      Color(0xFF2FB300),
      Color(0xFFFFCE00),
      Color(0xFFED0808),
      Color(0xFFEF1674),
      Color(0xFF0B80EB),
    ];
    for (int i = 0; i < dots.length; i++) {
      final dx = -48.0 + i * 24.0;
      canvas.drawCircle(Offset(dx, 154), 7.4, Paint()..color = dots[i]);
      canvas.drawCircle(
        Offset(dx - 2.1, 151.8),
        2.0,
        Paint()..color = const Color(0x85FFFFFF),
      );
    }

    canvas.restore();
  }

  void _drawWheelTarget(Canvas canvas, double cx, double cy, Color halo) {
    canvas.save();
    canvas.translate(cx - 4, cy + 4);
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
    canvas.drawLine(
      const Offset(2, -2),
      const Offset(33, -33),
      Paint()
        ..color = halo
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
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

  void _drawStopwatch(Canvas canvas, double cx, double cy) {
    canvas.save();
    canvas.translate(cx, cy);
    const col = Color(0xFF111927);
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

  void _drawProhibitIcon(Canvas canvas, double cx, double cy) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.drawCircle(
      Offset.zero,
      29,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.8
        ..color = Colors.white,
    );
    canvas.drawLine(
      const Offset(-19, -19),
      const Offset(19, 19),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _drawCheckCircle(Canvas canvas, double cx, double cy) {
    canvas.save();
    canvas.translate(cx, cy);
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

  void _drawGrowthBars(Canvas canvas, double cx, double cy) {
    canvas.save();
    canvas.translate(cx - 40, cy - 34);
    final white = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(2, 40, 17, 26), const Radius.circular(4.2)),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(27, 26, 17, 40), const Radius.circular(4.2)),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(52, 12, 17, 54), const Radius.circular(4.2)),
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
    canvas.drawPath(
      Path()
        ..moveTo(51, -14)
        ..lineTo(72, -16)
        ..lineTo(68, 5)
        ..close(),
      white,
    );
    canvas.restore();
  }

  void _drawLaurel(Canvas canvas, {required bool mirror}) {
    canvas.save();
    if (mirror) canvas.scale(-1, 1);
    canvas.drawPath(
      Path()
        ..moveTo(-58, -72)
        ..cubicTo(-100, -84, -118, -110, -111, -156),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD99200),
    );
    final leaf = Path()
      ..moveTo(0, 0)
      ..cubicTo(-6, -8, -5, -18, 0, -24)
      ..cubicTo(5, -18, 6, -8, 0, 0)
      ..close();
    const leaves = [
      (-68.0, -76.0, -125.0, 1.05),
      (-79.0, -82.0, -65.0, 0.92),
      (-88.0, -90.0, -138.0, 1.08),
      (-97.0, -100.0, -72.0, 0.95),
      (-104.0, -110.0, -152.0, 1.04),
      (-109.0, -122.0, -82.0, 0.92),
      (-112.0, -133.0, -162.0, 0.96),
      (-112.0, -145.0, -96.0, 0.88),
      (-111.0, -156.0, -118.0, 0.82),
    ];
    for (final (x, y, a, sc) in leaves) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(a * math.pi / 180);
      canvas.scale(sc, sc);
      canvas.drawPath(leaf, Paint()..color = const Color(0xFFFFC314));
      canvas.restore();
    }
    canvas.restore();
  }

  void _drawTrophy(Canvas canvas, double cx, double cy, double scale) {
    _paintGoldenTrophy(canvas, Offset(cx, cy), scale);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _paintGoldenTrophy(Canvas canvas, Offset center, double scale) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale, scale);

  final bodyShader = const LinearGradient(
    begin: Alignment(-0.76, -1.0),
    end: Alignment(0.76, 1.0),
    colors: [
      Color(0xFFFFF8B0),
      Color(0xFFFFDB28),
      Color(0xFFF4A400),
      Color(0xFFCF6C00),
      Color(0xFF964000),
    ],
    stops: [0.0, 0.22, 0.56, 0.84, 1.0],
  ).createShader(const Rect.fromLTWH(-78, -61, 156, 117));

  final rimShader = const LinearGradient(
    colors: [
      Color(0xFFFFCF26),
      Color(0xFFFFFBD0),
      Color(0xFFFFE45C),
      Color(0xFFE59200),
      Color(0xFFBC6200),
    ],
    stops: [0.0, 0.28, 0.52, 0.78, 1.0],
  ).createShader(const Rect.fromLTWH(-54, -61, 108, 100));

  final pedestalShader = const LinearGradient(
    colors: [
      Color(0xFF451900),
      Color(0xFF873E00),
      Color(0xFFB55900),
      Color(0xFF783200),
      Color(0xFF351100),
    ],
    stops: [0.0, 0.25, 0.50, 0.75, 1.0],
  ).createShader(const Rect.fromLTWH(-40, 29, 80, 26));

  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 56), width: 92, height: 14),
    Paint()
      ..color = const Color(0x3D663400)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );

  // Handles
  canvas.drawPath(
    Path()
      ..moveTo(-47, -44)
      ..cubicTo(-78, -50, -78, -11, -41, -3)
      ..lineTo(-38, -10)
      ..cubicTo(-65, -16, -65, -42, -45, -37)
      ..close(),
    Paint()..shader = bodyShader,
  );
  canvas.drawPath(
    Path()
      ..moveTo(47, -44)
      ..cubicTo(78, -50, 78, -11, 41, -3)
      ..lineTo(38, -10)
      ..cubicTo(65, -16, 65, -42, 45, -37)
      ..close(),
    Paint()..shader = bodyShader,
  );

  // Pedestal
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-40, 40, 80, 15), const Radius.circular(3.5)),
    Paint()..shader = pedestalShader,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-28, 29, 56, 12), const Radius.circular(3)),
    Paint()..shader = pedestalShader,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-31, 27, 62, 4.5), const Radius.circular(2)),
    Paint()..shader = rimShader,
  );

  // Stem & Bowl
  canvas.drawPath(
    Path()
      ..moveTo(-12, 2)
      ..lineTo(12, 2)
      ..cubicTo(10, 12, 18, 20, 24, 28)
      ..lineTo(-24, 28)
      ..cubicTo(-18, 20, -10, 12, -12, 2)
      ..close(),
    Paint()..shader = bodyShader,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-50, -56)
      ..lineTo(50, -56)
      ..lineTo(44, -21)
      ..cubicTo(39, 1, 21, 7, 0, 7)
      ..cubicTo(-21, 7, -39, 1, -44, -21)
      ..close(),
    Paint()..shader = bodyShader,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-37, -50)
      ..lineTo(-22, -50)
      ..lineTo(-25, -17)
      ..cubicTo(-26, -8, -30, -3, -36, -6)
      ..cubicTo(-39, -12, -39, -32, -37, -50)
      ..close(),
    Paint()..color = const Color(0x85FFFCE0),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-54, -61, 108, 11.5), const Radius.circular(5.75)),
    Paint()..shader = rimShader,
  );

  // Star emblem
  canvas.drawPath(
    Path()
      ..moveTo(0, -43)
      ..lineTo(5.8, -31.2)
      ..lineTo(18.8, -29.3)
      ..lineTo(9.4, -20.2)
      ..lineTo(11.6, -7.2)
      ..lineTo(0, -13.3)
      ..lineTo(-11.6, -7.2)
      ..lineTo(-9.4, -20.2)
      ..lineTo(-18.8, -29.3)
      ..lineTo(-5.8, -31.2)
      ..close(),
    Paint()..color = const Color(0xFFFFE44D),
  );

  canvas.restore();
}

class _StarMedalPainter extends CustomPainter {
  const _StarMedalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 116.0, size.height / 120.0);
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(58, 48);

    final ribPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFC026D3), Color(0xFF7E22CE), Color(0xFF581C87)],
      ).createShader(const Rect.fromLTWH(-40, 18, 80, 50));

    canvas.drawPath(
      Path()
        ..moveTo(-24, 18)
        ..lineTo(-38, 64)
        ..lineTo(-16, 55)
        ..lineTo(-3, 68)
        ..lineTo(0, 24)
        ..close(),
      ribPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 18)
        ..lineTo(38, 64)
        ..lineTo(16, 55)
        ..lineTo(3, 68)
        ..lineTo(0, 24)
        ..close(),
      ribPaint,
    );

    canvas.drawCircle(const Offset(0, 2.5), 38.5, Paint()..color = const Color(0xFFB85C00));
    canvas.drawCircle(
      Offset.zero,
      38.5,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.7, -1.0),
          end: Alignment(0.7, 1.0),
          colors: [Color(0xFFFFF47D), Color(0xFFFFC114), Color(0xFFE07E00)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 38.5)),
    );
    canvas.drawCircle(
      Offset.zero,
      29,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.24, -0.36),
          radius: 1.2,
          colors: [Color(0xFFFFED66), Color(0xFFF59E0B), Color(0xFFC96A00)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 29)),
    );
    canvas.drawCircle(
      Offset.zero,
      29,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFFFFF7C2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -20.5)
        ..lineTo(5.8, -8)
        ..lineTo(19.4, -6.3)
        ..lineTo(9.4, 3.2)
        ..lineTo(12, 16.5)
        ..lineTo(0, 10)
        ..lineTo(-12, 16.5)
        ..lineTo(-9.4, 3.2)
        ..lineTo(-19.4, -6.3)
        ..lineTo(-5.8, -8)
        ..close(),
      Paint()..color = const Color(0xFFFFF16E),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RankMedallionPainter extends CustomPainter {
  const _RankMedallionPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 72.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(36, 36);

    canvas.drawCircle(
      Offset.zero,
      34.5,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF47D), Color(0xFFFFC114), Color(0xFFE07E00)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 34.5)),
    );
    canvas.drawCircle(
      Offset.zero,
      27.5,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFED66), Color(0xFFF59E0B), Color(0xFFC96A00)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 27.5)),
    );
    canvas.drawCircle(
      Offset.zero,
      27.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.white,
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 26.5)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-22, 28)
        ..cubicTo(-21, 9, 21, 9, 22, 28)
        ..close(),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.drawCircle(
      const Offset(0, -3),
      9.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniTrendBarsPainter extends CustomPainter {
  const _MiniTrendBarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 34.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 17, 7.5, 13), const Radius.circular(2)), Paint()..color = const Color(0xFF185AE0));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(12.5, 11, 7.5, 19), const Radius.circular(2)), Paint()..color = const Color(0xFF0D44BA));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(23, 5, 7.5, 25), const Radius.circular(2)), Paint()..color = const Color(0xFF062E8E));
    canvas.drawLine(
      const Offset(3, 12),
      const Offset(28, 0.5),
      Paint()
        ..color = const Color(0xFF1D63ED)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlossyTargetDartPainter extends CustomPainter {
  const _GlossyTargetDartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 84.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(42, 42);

    canvas.drawCircle(const Offset(3.5, 2.5), 35.5, Paint()..color = const Color(0xFF8F020A));
    canvas.drawCircle(Offset.zero, 35, Paint()..color = const Color(0xFFE80912));
    canvas.drawCircle(Offset.zero, 26.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 19, Paint()..color = const Color(0xFFE80912));
    canvas.drawCircle(Offset.zero, 11.4, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 5.8, Paint()..color = const Color(0xFFE80812));

    canvas.drawLine(
      const Offset(-1.5, 0.5),
      const Offset(33, -33),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 4.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(18, -18)
        ..lineTo(19, -36)
        ..lineTo(28, -44)
        ..lineTo(27, -27)
        ..close(),
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawPath(
      Path()
        ..moveTo(18, -18)
        ..lineTo(36, -19)
        ..lineTo(44, -28)
        ..lineTo(27, -27)
        ..close(),
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoldenTrophyMiniPainter extends CustomPainter {
  const _GoldenTrophyMiniPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80.0;
    canvas.save();
    canvas.scale(s, s);
    _paintGoldenTrophy(canvas, const Offset(40, 42), 0.58);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopicBannerPainter extends CustomPainter {
  const _TopicBannerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w - 24 * (h / 62), h / 2)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      path.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x4D4C0FA8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B3DFF), Color(0xFF6E16DC), Color(0xFF580EC2)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawLine(
      Offset(12, h * 0.05),
      Offset(w - 14, h * 0.05),
      Paint()
        ..color = const Color(0x9ED5ADFF)
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
