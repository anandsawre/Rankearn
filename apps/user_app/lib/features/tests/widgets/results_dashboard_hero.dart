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
  final String? userPhotoUrl;
  final VoidCallback? onReviewAnswers;

  const ResultsDashboardHero({
    super.key,
    required this.result,
    this.userPhotoUrl,
    this.onReviewAnswers,
  });

  @override
  State<ResultsDashboardHero> createState() => _ResultsDashboardHeroState();
}

class _ResultsDashboardHeroState extends State<ResultsDashboardHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientCtrl;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    super.dispose();
  }

  static String _formatNumber(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  String? get _resolvedPhotoUrl {
    final override = widget.userPhotoUrl?.trim();
    if (override != null && override.isNotEmpty) return override;
    final fromResult = widget.result.studentPhotoUrl?.trim();
    if (fromResult != null && fromResult.isNotEmpty) return fromResult;
    return null;
  }

  Widget _buildRankAvatarBadge({required double size}) {
    final photoUrl = _resolvedPhotoUrl;
    if (photoUrl == null) {
      return SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _RankMedallionPainter()),
      );
    }

    final borderW = (size * 0.058).clamp(2.2, 4.5);
    final innerGap = (size * 0.036).clamp(1.4, 2.8);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(borderW),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF59D),
            Color(0xFFFFCA1A),
            Color(0xFFF59E00),
            Color(0xFFC96A00),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x3D92400E),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(innerGap),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: ClipOval(
          child: Image.network(
            photoUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) =>
                const CustomPaint(painter: _RankMedallionPainter()),
          ),
        ),
      ),
    );
  }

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

        // Left Vertical Separator
        Positioned(
          left: 531.5 * s,
          top: 34 * s,
          width: 3 * s,
          height: 492 * s,
          child: _buildVerticalSeparator(s: s),
        ),

        // 3. Center 3D Ribbon Wheel (no card wrapper, floating directly on canvas)
        Positioned(
          left: 546 * s,
          top: 16 * s,
          width: 536 * s,
          height: 528 * s,
          child: _buildCenterWheelCard(s: s, r: r),
        ),

        // Right Vertical Separator
        Positioned(
          left: 1094.5 * s,
          top: 34 * s,
          width: 3 * s,
          height: 492 * s,
          child: _buildVerticalSeparator(s: s),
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
                  _buildRankAvatarBadge(size: 72 * s),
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
                SizedBox(
                  width: 3 * s,
                  height: 62 * s,
                  child: _buildVerticalSeparator(s: s),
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

  Widget _buildVerticalSeparator({required double s}) {
    return Row(
      children: [
        Container(
          width: 1.8 * s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2 * s),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00B8C7E6),
                Color(0xCCB4C5E6),
                Color(0xFFB8C9E8),
                Color(0xCCB4C5E6),
                Color(0x00B8C7E6),
              ],
              stops: [0.0, 0.14, 0.5, 0.86, 1.0],
            ),
          ),
        ),
        Container(
          width: 1.2 * s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2 * s),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00FFFFFF),
                Color(0xBFFFFFFF),
                Color(0xD9FFFFFF),
                Color(0xBFFFFFFF),
                Color(0x00FFFFFF),
              ],
              stops: [0.0, 0.14, 0.5, 0.86, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCenterWheelCard({
    required double s,
    required TestResultModel r,
  }) {
    return ResultRibbonHero(result: r, embedded: true);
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

          // Centered 6-Slice 3D Circular Ribbon Wheel (no card wrapper)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: ResultRibbonHero(result: r, embedded: true),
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
                  _buildRankAvatarBadge(size: 44),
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
    final hsl = HSLColor.fromColor(iconBg);
    final lightPod =
        hsl.withLightness((hsl.lightness + 0.16).clamp(0.0, 0.88)).toColor();
    final darkPod =
        hsl.withLightness((hsl.lightness - 0.10).clamp(0.12, 1.0)).toColor();
    final valueColor =
        hsl.withLightness((hsl.lightness - 0.24).clamp(0.10, 0.34)).toColor();

    return Container(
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
          BoxShadow(
            color: iconBg.withValues(alpha: 0.14),
            blurRadius: 10 * s,
            offset: Offset(0, 4 * s),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18 * s),
        child: Stack(
          children: [
            // Soft upper candy-glass sheen
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 46 * s,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.62),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(10 * s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 34 * s,
                    child: Row(
                      children: [
                        Container(
                          width: 32 * s,
                          height: 32 * s,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [lightPod, iconBg, darkPod],
                            ),
                            shape: circleBadge
                                ? BoxShape.circle
                                : BoxShape.rectangle,
                            borderRadius: circleBadge
                                ? null
                                : BorderRadius.circular(9.5 * s),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.72),
                              width: 1.2 * s,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: iconBg.withValues(alpha: 0.36),
                                blurRadius: 7 * s,
                                offset: Offset(0, 3 * s),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 2 * s,
                                left: 4 * s,
                                right: 4 * s,
                                height: 11 * s,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8 * s),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.55),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Icon(icon, color: Colors.white, size: 18.5 * s),
                            ],
                          ),
                        ),
                        SizedBox(width: 7 * s),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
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
                                  height: 1.06,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: TextStyle(
                            color: valueColor,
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
            ),
          ],
        ),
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
    final radius = BorderRadius.circular(24 * scale);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isUp
              ? const [Color(0xFF6CE824), Color(0xFF32BF11), Color(0xFF19960B)]
              : const [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFFBE123C)],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.55),
          width: 1.2 * scale,
        ),
        boxShadow: [
          BoxShadow(
            color: isUp ? const Color(0x4716870A) : const Color(0x47BE123C),
            blurRadius: 10 * scale,
            offset: Offset(0, 4 * scale),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 18 * scale,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.44),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 18 * scale,
                vertical: 9 * scale,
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
            ),
          ],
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
        glow: Color(0x4D1E9B10),
        wash: Color(0x94DCFCE7),
        icon: Icons.science_rounded,
      ),
      (
        bar: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
        badge: [Color(0xFF28CBF0), Color(0xFF037AB3)],
        track: Color(0xFFDAF0FF),
        glow: Color(0x4D0677E8),
        wash: Color(0x9EE0F2FE),
        icon: Icons.biotech_rounded,
      ),
      (
        bar: [Color(0xFFC342FF), Color(0xFF771DE0)],
        badge: [Color(0xFFB44CFF), Color(0xFF5C0EC2)],
        track: Color(0xFFEEE2FF),
        glow: Color(0x4D771DE0),
        wash: Color(0x9EF3E8FF),
        icon: Icons.eco_rounded,
      ),
      (
        bar: [Color(0xFFFFB814), Color(0xFFEE6100)],
        badge: [Color(0xFFFFC124), Color(0xFFD95200)],
        track: Color(0xFFFFEDD6),
        glow: Color(0x4DD95200),
        wash: Color(0xADFFEDD5),
        icon: Icons.settings_rounded,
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
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.badge,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.6 * scale,
              ),
              boxShadow: [
                BoxShadow(
                  color: p.glow,
                  blurRadius: 8 * scale,
                  offset: Offset(0, 3 * scale),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 2.5 * scale,
                  left: 6 * scale,
                  right: 6 * scale,
                  height: 16 * scale,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12 * scale),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.56),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Icon(p.icon, color: Colors.white, size: 22.5 * scale),
              ],
            ),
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
                      height: 14 * scale,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: p.track,
                        borderRadius: BorderRadius.circular(10 * scale),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.75),
                          width: 0.9 * scale,
                        ),
                      ),
                      child: barW > 0
                          ? Container(
                              width: barW.clamp(0.0, bc.maxWidth),
                              height: 14 * scale,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: p.bar),
                                borderRadius:
                                    BorderRadius.circular(10 * scale),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.glow.withValues(alpha: 0.25),
                                    blurRadius: 5 * scale,
                                    offset: Offset(0, 2 * scale),
                                  ),
                                ],
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Container(
                                  height: 5.5 * scale,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 2 * scale,
                                    vertical: 1.2 * scale,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(8 * scale),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.50),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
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
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.badge,
              ),
              borderRadius: BorderRadius.circular(20 * scale),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1.2 * scale,
              ),
              boxShadow: [
                BoxShadow(
                  color: p.glow,
                  blurRadius: 8 * scale,
                  offset: Offset(0, 3.5 * scale),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20 * scale),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 18 * scale,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.44),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '${pct.round()}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19.5 * scale,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Inter',
                      height: 1.0,
                    ),
                  ),
                ],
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
    final radius = BorderRadius.circular(28 * scale);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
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
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                // Upper candy-glass dome sheen
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 44 * scale,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.28),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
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
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFFFF), Color(0xFFF3EEFF)],
                          ),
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
              ],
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
