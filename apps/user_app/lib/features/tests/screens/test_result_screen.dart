import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import '../widgets/test_result_widgets.dart';
import '../widgets/results_dashboard_hero.dart';
import '../score_card/score_card_preview_modal.dart';
import 'answer_review_screen.dart';

/// Test Result Screen - Responsive Desktop & Mobile UI
/// Direct pixel-faithful match with both Desktop and Mobile reference images.
/// Features full-width responsive desktop layout (1366px, 1440px, 1920px+),
/// single-column mobile layout, celebration hero with 3D mascot & confetti,
/// 4 summary metrics, 5 answer stats, 4 interactive analysis tabs,
/// 10-column question grid with status filters, subject performance table,
/// intelligent performance insights, and complete working action flows.
class TestResultScreen extends StatefulWidget {
  final TestResultModel result;
  final UserProfile? userProfile;
  final int userCoins;
  final VoidCallback? onBackToTests;
  final VoidCallback? onPracticeAgain;
  final VoidCallback? onMoreTests;
  final ValueChanged<UserNavTab>? onNavTabSelected;

  const TestResultScreen({
    super.key,
    required this.result,
    this.userProfile,
    this.userCoins = 1250,
    this.onBackToTests,
    this.onPracticeAgain,
    this.onMoreTests,
    this.onNavTabSelected,
  });

  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}

class _TestResultScreenState extends State<TestResultScreen> {
  ResultAnalysisTab _activeTab = ResultAnalysisTab.questions;

  void _openAnswerReview([int questionIndex = 0]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AnswerReviewScreen(
          result: widget.result,
          initialQuestionIndex: questionIndex,
        ),
      ),
    );
  }

  void _handleBack() {
    if (widget.onBackToTests != null) {
      widget.onBackToTests!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isDesktop = screenWidth >= 1000;
        final isTablet = screenWidth >= 650 && screenWidth < 1000;

        return Scaffold(
          backgroundColor: const Color(0xFFF2F8FF),
          appBar: TestResultHeader(
            coins: widget.userCoins,
            studentName: widget.userProfile?.name ?? widget.result.studentName,
            studentPhotoUrl:
                widget.userProfile?.profilePhotoUrl ??
                widget.result.studentPhotoUrl,
            onBack: _handleBack,
            onNavTabSelected: widget.onNavTabSelected,
          ),
          body: SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 28.0 : (isTablet ? 20.0 : 16.0),
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. 3-Column Glossy Results Dashboard Hero
                    ResultsDashboardHero(
                      result: widget.result,
                      userPhotoUrl:
                          widget.userProfile?.profilePhotoUrl ??
                          widget.result.studentPhotoUrl,
                      onReviewAnswers: () => _openAnswerReview(0),
                    ),
                    const SizedBox(height: 16),

                    // 1b. Glossy Score Card Preview & HD Download Strip
                    _buildScoreCardBanner(isDesktop: isDesktop),
                    const SizedBox(height: 16),

                    // 2. Interactive Analysis Navigation Tabs
                    ResultAnalysisTabs(
                      activeTab: _activeTab,
                      onTabChanged: (tab) => setState(() => _activeTab = tab),
                    ),
                    const SizedBox(height: 16),

                    // 4. Main Analysis Content Area
                    if (isDesktop)
                      _buildDesktopMainAnalysisGrid()
                    else
                      _buildMobileMainAnalysisStack(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Section 4: Desktop 3-Column Responsive Analysis Grid
  // ==========================================================================
  Widget _buildDesktopMainAnalysisGrid() {
    // When specific tabs are chosen, we still keep the balanced 3-column layout
    // but highlight or adapt the middle/right content!
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Question-wise Analysis (Numbered Grid 1 to 50)
        Expanded(
          flex: 4,
          child: QuestionAnalysisGrid(
            questions: widget.result.questionItems,
            onQuestionTap: (index) => _openAnswerReview(index),
          ),
        ),
        const SizedBox(width: 16),

        // Middle Column: Subject-wise Performance (or Tab-Specific Deep Dive)
        Expanded(flex: 4, child: _buildMiddleAnalysisColumn()),
        const SizedBox(width: 16),

        // Right Column: Performance Insights & Next Steps Action Cards
        Expanded(
          flex: 3,
          child: Column(
            children: [
              PerformanceInsightCard(insights: widget.result.insights),
              const SizedBox(height: 16),
              _buildDesktopNextStepsCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiddleAnalysisColumn() {
    switch (_activeTab) {
      case ResultAnalysisTab.questions:
      case ResultAnalysisTab.subjects:
        return SubjectPerformanceCard(
          subjects: widget.result.subjectPerformances,
          onSubjectTap: (subj) => _openAnswerReview(0),
        );
      case ResultAnalysisTab.time:
        return _buildTimeAnalysisCard();
      case ResultAnalysisTab.rankRewards:
        return _buildRankAndRewardsCard();
    }
  }

  Widget _buildDesktopNextStepsCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF4D6D), Color(0xFFC70453)],
                  ),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40C70453),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.track_changes_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'Next Steps',
                style: TextStyle(
                  color: Color(0xFF0A1F44),
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Primary: Review Answers
          ResultActionButtons(
            onReviewAnswers: () => _openAnswerReview(0),
            onPracticeAgain: widget.onPracticeAgain ?? _handleBack,
            onMoreTests: widget.onMoreTests ?? _handleBack,
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Section 4: Mobile Single-Column Stack
  // ==========================================================================
  Widget _buildMobileMainAnalysisStack() {
    return Column(
      children: [
        // Tab-dependent primary view
        if (_activeTab == ResultAnalysisTab.questions) ...[
          QuestionAnalysisGrid(
            questions: widget.result.questionItems,
            onQuestionTap: (index) => _openAnswerReview(index),
          ),
          const SizedBox(height: 16),
          SubjectPerformanceCard(
            subjects: widget.result.subjectPerformances,
            onSubjectTap: (subj) => _openAnswerReview(0),
          ),
        ] else if (_activeTab == ResultAnalysisTab.subjects) ...[
          SubjectPerformanceCard(
            subjects: widget.result.subjectPerformances,
            onSubjectTap: (subj) => _openAnswerReview(0),
          ),
        ] else if (_activeTab == ResultAnalysisTab.time) ...[
          _buildTimeAnalysisCard(),
        ] else if (_activeTab == ResultAnalysisTab.rankRewards) ...[
          _buildRankAndRewardsCard(),
        ],

        const SizedBox(height: 16),

        // Performance Insights Card
        PerformanceInsightCard(insights: widget.result.insights),
        const SizedBox(height: 16),

        // Action Buttons
        ResultActionButtons(
          onReviewAnswers: () => _openAnswerReview(0),
          onPracticeAgain: widget.onPracticeAgain ?? _handleBack,
          onMoreTests: widget.onMoreTests ?? _handleBack,
        ),
      ],
    );
  }

  // ==========================================================================
  // Custom Tab Cards: Time Analysis & Rank/Rewards
  // ==========================================================================
  Widget _buildTimeAnalysisCard() {
    final avgTimePerQ = widget.result.totalQuestions > 0
        ? (widget.result.timeTakenSeconds / widget.result.totalQuestions)
              .round()
        : 0;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3D0677E8),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.schedule_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Time Management Analysis',
                  style: TextStyle(
                    color: Color(0xFF0A1F44),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildStatRow(
            'Total Exam Duration',
            '${widget.result.totalDurationSeconds ~/ 60} mins',
          ),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow('Your Total Time', widget.result.formattedTimeTaken),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow('Average Time / Question', '${avgTimePerQ}s'),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow('Pacing Rating', 'Fast & Accurate (Top 5%)'),
        ],
      ),
    );
  }

  Widget _buildRankAndRewardsCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFD524), Color(0xFFF57C08)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40D97706),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Rank & Reward Standing',
                  style: TextStyle(
                    color: Color(0xFF0A1F44),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildStatRow('Leaderboard Rank', widget.result.formattedRank),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow('Percentile Standing', 'Top 1.2% Aspirants'),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow(
            'Class Average Score',
            '${widget.result.classAverageScore.toInt()} / ${widget.result.maxScore.toInt()}',
          ),
          const Divider(height: 16, color: Color(0xFFE2ECFA)),
          _buildStatRow(
            'Coins Earned For Test',
            '+${widget.result.coinsEarned} Coins',
            valueColor: const Color(0xFF00B96B),
          ),
        ],
      ),
    );
  }

  void _openScoreCardPreview() {
    ScoreCardPreviewModal.show(
      context: context,
      result: widget.result,
      profile: widget.userProfile,
    );
  }

  Widget _buildScoreCardBanner({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFAF6FF), Color(0xFFF0E8FF)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x215B21B6),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 22 : 16,
        vertical: isDesktop ? 16 : 14,
      ),
      child: isDesktop
          ? Row(
              children: [
                _buildScoreCardIconPod(),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Rankearn Score Card is Ready!',
                        style: TextStyle(
                          color: Color(0xFF0E1B42),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Preview your 9:16 portrait score card and download it in crisp 1080 × 1920 HD PNG.',
                        style: TextStyle(
                          color: Color(0xFF56658A),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _buildScoreCardButton(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildScoreCardIconPod(),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Score Card is Ready!',
                            style: TextStyle(
                              color: Color(0xFF0E1B42),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Preview & download in 1080 × 1920 HD PNG',
                            style: TextStyle(
                              color: Color(0xFF56658A),
                              fontSize: 12.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: _buildScoreCardButton(),
                ),
              ],
            ),
    );
  }

  Widget _buildScoreCardIconPod() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9333EA), Color(0xFF5D11C4)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.72),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x456D28D9),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.workspace_premium_rounded,
        color: Color(0xFFFFE566),
        size: 26,
      ),
    );
  }

  Widget _buildScoreCardButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openScoreCardPreview,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF8B2CF5), Color(0xFF5D11C4)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x425D11C4),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.download_rounded,
                color: Colors.white,
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Score Card',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF586B9B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? const Color(0xFF10194F),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
