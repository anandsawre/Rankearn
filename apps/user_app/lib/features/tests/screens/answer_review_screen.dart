import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Comprehensive, glossy porcelain Answer Review Screen.
/// Supports desktop & mobile layouts, jumping to any question,
/// English/Hindi toggling, semantic option statuses, and detailed explanations.
class AnswerReviewScreen extends StatefulWidget {
  final TestResultModel result;
  final int initialQuestionIndex;

  const AnswerReviewScreen({
    super.key,
    required this.result,
    this.initialQuestionIndex = 0,
  });

  @override
  State<AnswerReviewScreen> createState() => _AnswerReviewScreenState();
}

class _AnswerReviewScreenState extends State<AnswerReviewScreen> {
  late int _currentIndex;
  bool _isHindi = false;
  String _activeFilter = 'all'; // 'all', 'correct', 'incorrect', 'unattempted'
  final ScrollController _jumperScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialQuestionIndex.clamp(
      0,
      widget.result.questionItems.length - 1,
    );
  }

  @override
  void dispose() {
    _jumperScrollController.dispose();
    super.dispose();
  }

  List<QuestionAnalysisItem> get _filteredQuestions {
    return widget.result.questionItems.where((q) {
      if (_activeFilter == 'correct') return q.isCorrect;
      if (_activeFilter == 'incorrect' || _activeFilter == 'negative') {
        return q.isIncorrect;
      }
      if (_activeFilter == 'unattempted') return !q.isAttempted;
      return true;
    }).toList();
  }

  void _goToQuestion(int index) {
    if (index >= 0 && index < widget.result.questionItems.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 850;
    final currentItem = widget.result.questionItems.isNotEmpty
        ? widget.result.questionItems[_currentIndex]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F6FF),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF7FAFF)],
            ),
            border: Border(
              bottom: BorderSide(color: Color(0xFFE2ECFA), width: 1.0),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x0E182258),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  // Glossy circular back button
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGlossyGradients.porcelainSurface,
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x16182258),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        customBorder: const CircleBorder(),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppGlossyColors.navyHeading,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Answer Review',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: AppGlossyColors.navyHeading,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          '${widget.result.testTitle} • ${widget.result.testSubtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: AppGlossyColors.navyBody,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Glossy EN / HI Switcher
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      gradient: AppGlossyGradients.porcelainSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x16182258),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLangPill('EN', active: !_isHindi, onTap: () {
                          setState(() => _isHindi = false);
                        }),
                        _buildLangPill('HI', active: _isHindi, onTap: () {
                          setState(() => _isHindi = true);
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: currentItem == null
          ? const Center(child: Text('No questions available to review.'))
          : SafeArea(
              top: false,
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left Column: Glossy Persistent Question Palette Sidebar (Desktop)
                        Container(
                          width: 332,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFAFCFF), Color(0xFFEEF4FF)],
                            ),
                            border: Border(
                              right: BorderSide(
                                color: Color(0xFFDCE7F9),
                                width: 1.2,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x0A182258),
                                blurRadius: 12,
                                offset: Offset(3, 0),
                              ),
                            ],
                          ),
                          child: _buildDesktopReviewPalette(),
                        ),

                        // Right Column: Scrollable Question Review & Bottom Controls
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 880,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildQuestionCard(currentItem),
                                          const SizedBox(height: 16),
                                          _buildOptionsList(currentItem),
                                          const SizedBox(height: 16),
                                          _buildExplanationCard(currentItem),
                                          const SizedBox(height: 24),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _buildBottomNavigationControls(),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        // Mobile: Glossy Horizontal Question Number Strip / Jumper
                        _buildQuestionJumperBar(),

                        // Main Question & Options Body
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildQuestionCard(currentItem),
                                const SizedBox(height: 16),
                                _buildOptionsList(currentItem),
                                const SizedBox(height: 16),
                                _buildExplanationCard(currentItem),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),

                        // Bottom Navigation Controls
                        _buildBottomNavigationControls(),
                      ],
                    ),
            ),
    );
  }

  Widget _buildLangPill(
    String label, {
    required bool active,
    required VoidCallback onTap,
  }) {
    final radius = BorderRadius.circular(18);
    return Container(
      decoration: active
          ? AppGlossyDecorations.glossyButton(
              color: const Color(0xFF10B981),
              gradient: AppGlossyGradients.emerald,
              radius: 18,
              blur: 6,
              dy: 2,
              borderOpacity: 0.6,
            )
          : null,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: active ? Colors.white : AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // Desktop Question Palette Sidebar
  // ==========================================================================
  Widget _buildDesktopReviewPalette() {
    final scoreVal = widget.result.score % 1 == 0
        ? widget.result.score.toInt()
        : widget.result.score.toStringAsFixed(1);

    return Column(
      children: [
        // 1. Performance Summary Header
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'SUMMARY',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w900,
                        fontSize: 11.5,
                        color: AppGlossyColors.navyHeading,
                        letterSpacing: 0.6,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFE0EEFF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1C2563EB),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'Score: $scoreVal/${widget.result.maxScore.toInt()}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Filter Badges Grid (Glossy Porcelain Pills)
              Row(
                children: [
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'all',
                      const Color(0xFF2563EB),
                      '${widget.result.questionItems.length}',
                      'All',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'correct',
                      const Color(0xFF16A34A),
                      '${widget.result.correctCount}',
                      'Correct',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'incorrect',
                      const Color(0xFFDC2626),
                      '${widget.result.incorrectCount}',
                      'Incorrect',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'unattempted',
                      const Color(0xFF64748B),
                      '${widget.result.unattemptedCount}',
                      'Unattempted',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'negative',
                      const Color(0xFFEA580C),
                      widget.result.formattedNegativeMarks,
                      'Negative',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPaletteFilterBadge(
                      'final_score',
                      const Color(0xFF7C3AED),
                      widget.result.formattedFinalScore,
                      'Final Score',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFDCE7F9)),

        // 2. Question Numbers Grid (Glossy 3D Tiles)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'CHOOSE A QUESTION',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyBody,
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (_activeFilter != 'all')
                      InkWell(
                        onTap: () => setState(() => _activeFilter = 'all'),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'Show All',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 14, top: 2),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 9,
                      mainAxisSpacing: 9,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: _filteredQuestions.length,
                    itemBuilder: (context, index) {
                      final item = _filteredQuestions[index];
                      final isSelected =
                          item.questionNumber - 1 == _currentIndex;

                      final Color accent = !item.isAttempted
                          ? const Color(0xFF94A3B8)
                          : (item.isCorrect
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFDC2626));

                      final BoxDecoration decoration = !item.isAttempted
                          ? BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
                              ),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                    : Colors.white,
                                width: isSelected ? 2.4 : 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected
                                      ? const Color(0x452563EB)
                                      : const Color(0x16182258),
                                  blurRadius: isSelected ? 10 : 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            )
                          : BoxDecoration(
                              gradient: AppGlossyGradients.glossyFromColor(
                                accent,
                              ),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.42),
                                width: isSelected ? 2.6 : 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(
                                    alpha: isSelected ? 0.50 : 0.28,
                                  ),
                                  blurRadius: isSelected ? 11 : 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            );

                      return Container(
                        decoration: decoration,
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            onTap: () => _goToQuestion(item.questionNumber - 1),
                            borderRadius: BorderRadius.circular(11),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(9.5),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.46,
                                      opacity: 0.30,
                                    ),
                                  ),
                                  Text(
                                    '${item.questionNumber}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: item.isAttempted
                                          ? Colors.white
                                          : AppGlossyColors.navyHeading,
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w900
                                          : FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // 3. Bottom Sticky Glossy Action Button
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFF3F7FF)],
            ),
            border: Border(
              top: BorderSide(color: Color(0xFFDCE7F9), width: 1.0),
            ),
          ),
          child: Container(
            height: 44,
            width: double.infinity,
            decoration: AppGlossyDecorations.glossyButton(
              color: const Color(0xFF1E2B6B),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF283A8A), Color(0xFF0F1948)],
              ),
              radius: 13,
              blur: 10,
              dy: 4,
              borderOpacity: 0.45,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(13),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.46,
                          opacity: 0.24,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'BACK TO RESULT',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaletteFilterBadge(
    String filterKey,
    Color color,
    String count,
    String label,
  ) {
    final isSelected = _activeFilter == filterKey;
    final radius = BorderRadius.circular(12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        gradient: isSelected
            ? AppGlossyGradients.tintedPorcelain(color, topAlpha: 34)
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFF6F9FF)],
              ),
        borderRadius: radius,
        border: Border.all(
          color: isSelected ? color.withValues(alpha: 0.78) : Colors.white,
          width: isSelected ? 1.8 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? color.withValues(alpha: 0.20)
                : const Color(0x0E182258),
            blurRadius: isSelected ? 10 : 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () => setState(() => _activeFilter = filterKey),
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: Row(
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 32),
                  height: 25,
                  decoration: AppGlossyDecorations.glossyButton(
                    color: color,
                    gradient: AppGlossyGradients.glossyFromColor(color),
                    radius: 8,
                    blur: 5,
                    dy: 2,
                    borderOpacity: 0.45,
                  ),
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5.0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        count,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: isSelected ? color : AppGlossyColors.navyHeading,
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionJumperBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2ECFA))),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A182258),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        children: [
          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip(
                  'all',
                  'All (${widget.result.questionItems.length})',
                  const Color(0xFF2563EB),
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  'correct',
                  'Correct (${widget.result.correctCount})',
                  const Color(0xFF16A34A),
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  'incorrect',
                  'Incorrect (${widget.result.incorrectCount})',
                  const Color(0xFFDC2626),
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  'unattempted',
                  'Unattempted (${widget.result.unattemptedCount})',
                  const Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  'negative',
                  'Negative (${widget.result.formattedNegativeMarks})',
                  const Color(0xFFEA580C),
                ),
                const SizedBox(width: 6),
                _buildFilterChip(
                  'final_score',
                  'Score (${widget.result.formattedFinalScore}/${widget.result.maxScore.toInt()})',
                  const Color(0xFF7C3AED),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Horizontal Glossy Number Buttons
          SizedBox(
            height: 40,
            child: ListView.separated(
              controller: _jumperScrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _filteredQuestions.length,
              separatorBuilder: (ctx, i) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final item = _filteredQuestions[index];
                final isSelected = item.questionNumber - 1 == _currentIndex;

                final Color accent = !item.isAttempted
                    ? const Color(0xFF94A3B8)
                    : (item.isCorrect
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFDC2626));

                return Container(
                  width: 40,
                  height: 40,
                  decoration: !item.isAttempted
                      ? BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFFFF), Color(0xFFEDF3FB)],
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFD5E2F5),
                            width: isSelected ? 2.2 : 1.2,
                          ),
                        )
                      : BoxDecoration(
                          gradient: AppGlossyGradients.glossyFromColor(accent),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.4),
                            width: isSelected ? 2.4 : 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(
                                alpha: isSelected ? 0.46 : 0.24,
                              ),
                              blurRadius: isSelected ? 8 : 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: () => _goToQuestion(item.questionNumber - 1),
                      borderRadius: BorderRadius.circular(11),
                      child: Center(
                        child: Text(
                          '${item.questionNumber}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: item.isAttempted
                                ? Colors.white
                                : AppGlossyColors.navyHeading,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, Color accent) {
    final isSelected = _activeFilter == key;
    final radius = BorderRadius.circular(14);

    return Container(
      decoration: isSelected
          ? AppGlossyDecorations.glossyButton(
              color: accent,
              gradient: AppGlossyGradients.glossyFromColor(accent),
              radius: 14,
              blur: 6,
              dy: 2,
              borderOpacity: 0.5,
            )
          : BoxDecoration(
              gradient: AppGlossyGradients.porcelainSurface,
              borderRadius: radius,
              border: Border.all(
                color: accent.withValues(alpha: 0.22),
                width: 1.1,
              ),
            ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () => setState(() => _activeFilter = key),
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: isSelected ? Colors.white : AppGlossyColors.navyHeading,
                fontSize: 11.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(QuestionAnalysisItem item) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: const Color(0xFF2563EB),
        borderWidth: 2.0,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.40, opacity: 0.26),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Question number pod, Subject pill, Status pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: AppGlossyDecorations.glossyButton(
                                color: const Color(0xFF1E2B6B),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF2B3D94),
                                    Color(0xFF101A4A),
                                  ],
                                ),
                                radius: 10,
                                blur: 6,
                                dy: 2,
                                borderOpacity: 0.45,
                              ),
                              child: Text(
                                'Q${item.questionNumber}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            if (item.question.subject != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFE0EEFF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF2563EB)
                                        .withValues(alpha: 0.22),
                                  ),
                                ),
                                child: Text(
                                  item.question.subject!,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    color: Color(0xFF1D4ED8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildQuestionStatusPill(item),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Question Text
                  Text(
                    item.question.getDisplayText(_isHindi),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppGlossyColors.navyHeading,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.45,
                      letterSpacing: -0.1,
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

  Widget _buildQuestionStatusPill(QuestionAnalysisItem item) {
    final Color accent;
    final Color textColor;
    final IconData icon;
    final String label;

    if (!item.isAttempted) {
      accent = const Color(0xFF64748B);
      textColor = const Color(0xFF475569);
      icon = Icons.remove_circle_outline_rounded;
      label = 'Not Attempted';
    } else if (item.isCorrect) {
      accent = const Color(0xFF10B981);
      textColor = const Color(0xFF047857);
      icon = Icons.check_circle_rounded;
      label = 'Correct (+1.0)';
    } else {
      accent = const Color(0xFFEF4444);
      textColor = const Color(0xFFDC2626);
      icon = Icons.cancel_rounded;
      label = 'Incorrect (-0.33)';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            accent.withValues(alpha: 0.14),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: 0.55),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accent, size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: textColor,
              fontSize: 11.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsList(QuestionAnalysisItem item) {
    const letters = ['A', 'B', 'C', 'D'];

    return Column(
      children: List.generate(item.question.options.length, (optIndex) {
        final opt = item.question.options[optIndex];
        final isCorrectOpt = optIndex == item.correctOptionIndex;
        final isUserSelected = optIndex == item.selectedOptionIndex;
        final isWrongSelected = isUserSelected && !isCorrectOpt;

        final Color accent = isCorrectOpt
            ? const Color(0xFF10B981)
            : (isWrongSelected
                ? const Color(0xFFEF4444)
                : const Color(0xFF64748B));

        Widget? trailingBadge;
        if (isCorrectOpt) {
          trailingBadge = _buildOptionBadge(
            icon: Icons.check_rounded,
            label: 'Correct Answer',
            color: const Color(0xFF10B981),
            gradient: AppGlossyGradients.emerald,
          );
        } else if (isWrongSelected) {
          trailingBadge = _buildOptionBadge(
            icon: Icons.close_rounded,
            label: 'Your Answer',
            color: const Color(0xFFEF4444),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF6B6B), Color(0xFFDC2626)],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 11),
          decoration: BoxDecoration(
            gradient: (isCorrectOpt || isWrongSelected)
                ? AppGlossyGradients.tintedPorcelain(accent, topAlpha: 28)
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFF)],
                  ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (isCorrectOpt || isWrongSelected)
                  ? accent.withValues(alpha: 0.72)
                  : Colors.white,
              width: (isCorrectOpt || isWrongSelected) ? 1.8 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (isCorrectOpt || isWrongSelected)
                    ? accent.withValues(alpha: 0.18)
                    : const Color(0x0E182258),
                blurRadius: (isCorrectOpt || isWrongSelected) ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.5),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.44,
                    opacity: 0.28,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: (isCorrectOpt || isWrongSelected)
                            ? AppGlossyDecorations.glossyButton(
                                color: accent,
                                gradient:
                                    AppGlossyGradients.glossyFromColor(accent),
                                radius: 99,
                                blur: 6,
                                dy: 2,
                                borderOpacity: 0.55,
                              )
                            : BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFEDF3FB),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xFFD5E2F5),
                                  width: 1.2,
                                ),
                              ),
                        alignment: Alignment.center,
                        child: Text(
                          letters[optIndex],
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: (isCorrectOpt || isWrongSelected)
                                ? Colors.white
                                : AppGlossyColors.navyBody,
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          opt.getDisplay(_isHindi),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: AppGlossyColors.navyHeading,
                            fontSize: 14.2,
                            fontWeight: isCorrectOpt || isWrongSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (trailingBadge != null) ...[
                        const SizedBox(width: 8),
                        trailingBadge,
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildOptionBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: AppGlossyDecorations.glossyButton(
        color: color,
        gradient: gradient,
        radius: 14,
        blur: 6,
        dy: 2,
        borderOpacity: 0.5,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12.5),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationCard(QuestionAnalysisItem item) {
    final explanation =
        item.question.getDisplayExplanation(_isHindi) ??
        'The correct answer is Option ${_getOptionLetter(item.correctOptionIndex)}. Please review fundamental concepts of ${item.question.subject ?? 'this topic'}.';

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: const Color(0xFF2563EB),
        borderWidth: 1.8,
        topAlpha: 26,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.40, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      GlossyIconPod(
                        icon: Icons.lightbulb_rounded,
                        gradient: AppGlossyGradients.blue,
                        color: Color(0xFF2563EB),
                        size: 32,
                        iconSize: 17,
                        radius: 10,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Explanation',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: Color(0xFF1E40AF),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Text(
                    explanation,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: Color(0xFF1E3A8A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.52,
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

  Widget _buildBottomNavigationControls() {
    final canGoPrev = _currentIndex > 0;
    final canGoNext = _currentIndex < widget.result.questionItems.length - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF3F7FF)],
        ),
        border: Border(top: BorderSide(color: Color(0xFFDCE7F9))),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Glossy Porcelain Previous Button
          Opacity(
            opacity: canGoPrev ? 1.0 : 0.48,
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                gradient: AppGlossyGradients.porcelainSurface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: canGoPrev
                      ? const Color(0xFF10B981).withValues(alpha: 0.45)
                      : Colors.white,
                  width: 1.4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14182258),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  onTap: canGoPrev
                      ? () => _goToQuestion(_currentIndex - 1)
                      : null,
                  borderRadius: BorderRadius.circular(13),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 20,
                          color: AppGlossyColors.navyHeading,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Previous',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Soft Glossy Counter Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFEAF2FF)],
              ),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: Colors.white, width: 1.4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12182258),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              '${_currentIndex + 1} of ${widget.result.questionItems.length}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyHeading,
                fontSize: 12.5,
              ),
            ),
          ),

          // Glossy Emerald Next Button
          Opacity(
            opacity: canGoNext ? 1.0 : 0.48,
            child: Container(
              height: 42,
              decoration: AppGlossyDecorations.glossyButton(
                color: const Color(0xFF10B981),
                gradient: AppGlossyGradients.emerald,
                radius: 13,
                blur: 10,
                dy: 3,
                borderOpacity: 0.62,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  onTap: canGoNext
                      ? () => _goToQuestion(_currentIndex + 1)
                      : null,
                  borderRadius: BorderRadius.circular(13),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.32,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Next',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getOptionLetter(int index) {
    const letters = ['A', 'B', 'C', 'D'];
    return (index >= 0 && index < letters.length) ? letters[index] : 'A';
  }
}
