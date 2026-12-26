import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import '../tests/screens/test_result_screen.dart';

/// 5 Standard Question States matching TCS iON & CBT exam interface in React QuizInterface
enum QuestionStatus {
  notVisited,
  notAnswered,
  answered,
  markedForReview,
  answeredAndMarked,
}

class QuizScreen extends StatefulWidget {
  final TestModel test;
  final List<QuestionModel> questions;
  final VoidCallback onExit;
  final void Function(int score, double accuracy)? onSubmitted;
  final UserProfile? userProfile;
  final Map<String, int>? initialAnswers;
  final int? initialSecondsRemaining;
  final int? initialIndex;

  const QuizScreen({
    super.key,
    required this.test,
    required this.questions,
    required this.onExit,
    this.onSubmitted,
    this.userProfile,
    this.initialAnswers,
    this.initialSecondsRemaining,
    this.initialIndex,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
  bool _isHindi = true;
  late int _secondsRemaining;
  Timer? _countdownTimer;
  bool _isPaused = false;
  bool _isSubmitting = false;

  // Active section filter ('All', or subject names like 'Physics', 'Chemistry', etc.)
  String _activeSection = 'All';

  // Track user selections: questionId -> selectedOptionIndex (0-3)
  final Map<String, int> _userAnswers = {};

  // Track question status: questionId -> QuestionStatus
  final Map<String, QuestionStatus> _statusMap = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialSecondsRemaining != null &&
        widget.initialSecondsRemaining! > 0) {
      _secondsRemaining = widget.initialSecondsRemaining!;
    } else {
      _secondsRemaining = widget.test.durationMinutes * 60;
    }

    if (widget.initialIndex != null &&
        widget.initialIndex! >= 0 &&
        widget.initialIndex! < widget.questions.length) {
      _currentIndex = widget.initialIndex!;
    }

    if (widget.initialAnswers != null && widget.initialAnswers!.isNotEmpty) {
      _userAnswers.addAll(widget.initialAnswers!);
    }

    // Initialize all questions status
    for (int i = 0; i < widget.questions.length; i++) {
      final qId = widget.questions[i].id;
      if (_userAnswers.containsKey(qId)) {
        _statusMap[qId] = QuestionStatus.answered;
      } else {
        _statusMap[qId] = i == _currentIndex
            ? QuestionStatus.notAnswered
            : QuestionStatus.notVisited;
      }
    }

    _startTimer();
  }

  Future<void> _saveCurrentProgress() async {
    // Only save normal practice tests (not tournament/live)
    if (widget.test.isTournament ||
        widget.test.testMode == 'live' ||
        widget.test.testMode == 'tournament' ||
        widget.test.isLive ||
        widget.test.isUpcoming) {
      return;
    }

    final answered = _userAnswers.length;
    final total = widget.questions.length;
    final double prog = total > 0 ? (answered / total).clamp(0.0, 1.0) : 0.0;

    final incomplete = IncompleteTestModel(
      testId: widget.test.id,
      test: widget.test,
      questions: widget.questions,
      userAnswers: Map<String, int>.from(_userAnswers),
      secondsRemaining: _secondsRemaining,
      currentIndex: _currentIndex,
      answeredCount: answered,
      totalQuestions: total,
      progress: prog,
      lastUpdated: DateTime.now(),
    );

    await IncompleteTestsRepository().saveProgress(incomplete);
  }

  void _confirmAndExit() {
    setState(() => _isPaused = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 24,
              accent: const Color(0xFF0677E8),
              borderWidth: 2.0,
              topAlpha: 20,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.34,
                      opacity: 0.34,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: const [
                            GlossyIconPod(
                              icon: Icons.save_rounded,
                              gradient: AppGlossyGradients.blue,
                              color: Color(0xFF0677E8),
                              size: 46,
                              iconSize: 23,
                              radius: 13,
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Leave Test?',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Progress will be saved safely',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppGlossyColors.navyBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: AppGlossyDecorations.porcelainCard(
                            radius: 14,
                            accent: const Color(0xFF0677E8),
                            borderWidth: 1.4,
                            topAlpha: 18,
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlossyIconPod(
                                icon: Icons.bookmark_added_rounded,
                                gradient: AppGlossyGradients.blue,
                                color: Color(0xFF0677E8),
                                size: 28,
                                iconSize: 15,
                                circle: true,
                                showShadow: false,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Your answered questions and remaining time will be saved in Continue Learning so you can resume anytime.',
                                  style: TextStyle(
                                    color: AppGlossyColors.navyBody,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.42,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(dlgCtx).pop();
                                    setState(() => _isPaused = false);
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    height: 46,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFFFFFFFF),
                                          Color(0xFFEDF2FA),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppGlossyColors.divider,
                                        width: 1.4,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Resume Test',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: AppButton(
                                label: 'Save & Exit',
                                variant: AppButtonVariant.primary,
                                size: AppButtonSize.large,
                                glossy: true,
                                gradient: AppGlossyGradients.blue,
                                backgroundColor: const Color(0xFF0677E8),
                                foregroundColor: Colors.white,
                                fullWidth: true,
                                height: 46,
                                borderRadius: BorderRadius.circular(14),
                                onPressed: () async {
                                  await _saveCurrentProgress();
                                  if (dlgCtx.mounted) Navigator.of(dlgCtx).pop();
                                  widget.onExit();
                                },
                              ),
                            ),
                          ],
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
    );
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;

      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _countdownTimer?.cancel();
        _handleTimeUp();
      }
    });
  }

  Future<void> _handleTimeUp() async {
    final shouldProceed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Time is Up! ⏰',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Your exam time has expired. Submitting your test automatically now.',
          style: TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          AppButton(
            label: 'View Results',
            variant: AppButtonVariant.primary,
            size: AppButtonSize.medium,
            backgroundColor: const Color(0xFF007BFF),
            foregroundColor: Colors.white,
            borderRadius: AppRadii.borderMd,
            customTextStyle: const TextStyle(fontWeight: FontWeight.w700),
            onPressed: () => Navigator.of(dlgCtx).pop(true),
          ),
        ],
      ),
    );

    if (shouldProceed == true && mounted) {
      _submitTest();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int _getStatusCount(QuestionStatus status, [String? section]) {
    final targetSection = section ?? _activeSection;
    if (targetSection == 'All') {
      return _statusMap.values.where((s) => s == status).length;
    }
    return widget.questions.where((q) {
      if ((q.subject ?? 'General') != targetSection) return false;
      return (_statusMap[q.id] ?? QuestionStatus.notVisited) == status;
    }).length;
  }

  List<String> get _sections {
    final set = <String>{'All'};
    for (final q in widget.questions) {
      set.add(q.subject ?? 'General');
    }
    return set.toList();
  }

  void _selectOption(int optionIndex) {
    final currentQ = widget.questions[_currentIndex];
    setState(() {
      _userAnswers[currentQ.id] = optionIndex;
    });
  }

  void _clearResponse() {
    final currentQ = widget.questions[_currentIndex];
    setState(() {
      _userAnswers.remove(currentQ.id);
      _statusMap[currentQ.id] = QuestionStatus.notAnswered;
    });
  }

  void _markForReviewAndNext() {
    final currentQ = widget.questions[_currentIndex];
    final hasAnswer = _userAnswers.containsKey(currentQ.id);

    setState(() {
      _statusMap[currentQ.id] = hasAnswer
          ? QuestionStatus.answeredAndMarked
          : QuestionStatus.markedForReview;
    });

    _moveToNext();
  }

  void _saveAndNext() {
    final currentQ = widget.questions[_currentIndex];
    final hasAnswer = _userAnswers.containsKey(currentQ.id);

    setState(() {
      _statusMap[currentQ.id] = hasAnswer
          ? QuestionStatus.answered
          : QuestionStatus.notAnswered;
    });

    if (_currentIndex < widget.questions.length - 1) {
      _moveToNext();
    } else {
      _showSubmitConfirmation();
    }
  }

  void _moveToNext() {
    if (_activeSection == 'All') {
      if (_currentIndex < widget.questions.length - 1) {
        _goToQuestion(_currentIndex + 1);
      }
    } else {
      // Find next question in the active section
      final nextIdx = widget.questions.indexWhere(
        (q) => (q.subject ?? 'General') == _activeSection,
        _currentIndex + 1,
      );
      if (nextIdx != -1) {
        _goToQuestion(nextIdx);
      } else {
        // End of this section, stay or go to next
        if (_currentIndex < widget.questions.length - 1) {
          _goToQuestion(_currentIndex + 1);
        }
      }
    }
  }

  void _moveToPrevious() {
    if (_activeSection == 'All') {
      if (_currentIndex > 0) {
        _goToQuestion(_currentIndex - 1);
      }
    } else {
      // Find previous question in the active section
      for (int i = _currentIndex - 1; i >= 0; i--) {
        if ((widget.questions[i].subject ?? 'General') == _activeSection) {
          _goToQuestion(i);
          return;
        }
      }
      if (_currentIndex > 0) {
        _goToQuestion(_currentIndex - 1);
      }
    }
  }

  void _goToQuestion(int index, [String? targetSection]) {
    if (index < 0 || index >= widget.questions.length) return;
    setState(() {
      _currentIndex = index;
      final qId = widget.questions[_currentIndex].id;
      if (_statusMap[qId] == QuestionStatus.notVisited) {
        _statusMap[qId] = QuestionStatus.notAnswered;
      }
      if (targetSection != null) {
        _activeSection = targetSection;
      }
    });
  }

  void _handleSectionChange(String section) {
    setState(() => _activeSection = section);
    if (section == 'All') {
      _goToQuestion(0, 'All');
    } else {
      final firstIdx = widget.questions.indexWhere(
        (q) => (q.subject ?? 'General') == section,
      );
      if (firstIdx != -1) {
        _goToQuestion(firstIdx, section);
      }
    }
  }

  Future<void> _submitTest() async {
    if (!mounted || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    _countdownTimer?.cancel();

    int correct = 0;
    for (final q in widget.questions) {
      if (_userAnswers[q.id] == q.correctAnswer) {
        correct++;
      }
    }
    final double accuracy = widget.questions.isNotEmpty
        ? (correct / widget.questions.length) * 100
        : 0.0;
    final int timeTaken =
        (widget.test.durationMinutes * 60) - _secondsRemaining;
    final safeTimeTaken = timeTaken > 0 ? timeTaken : 1;

    final result = TestResultModel.fromSubmission(
      test: widget.test,
      questions: widget.questions,
      userAnswers: _userAnswers,
      timeTakenSeconds: safeTimeTaken,
      profile: widget.userProfile,
    );

    // Record attempt via server-authoritative Edge Function when authenticated
    if (widget.userProfile != null && widget.userProfile!.id.isNotEmpty) {
      final submitRes = await ContestsRepository().submitAttempt(
        testId: widget.test.id,
        userId: widget.userProfile!.id,
        answers: _userAnswers,
        startTime: DateTime.now().subtract(Duration(seconds: safeTimeTaken)),
        endTime: DateTime.now(),
        timeTakenSeconds: safeTimeTaken,
        score: result.score,
        accuracy: result.accuracy,
        isTournament: widget.test.isTournament,
      );
      if (!mounted) return;
      if (submitRes case Failure(:final message)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Warning: Server sync issue ($message)'),
            backgroundColor: Colors.orange.shade700,
          ),
        );
      }
    }

    // Clear any saved in-progress state since test is now submitted
    IncompleteTestsRepository().clearProgress(widget.test.id);

    widget.onSubmitted?.call(correct, accuracy);

    if (!mounted) return;
    // Navigate to TestResultScreen replacing QuizScreen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (resultCtx) => TestResultScreen(
          result: result,
          userProfile: widget.userProfile,
          userCoins: widget.userProfile?.coins ?? 0,
          onBackToTests: () {
            if (Navigator.of(resultCtx).canPop()) {
              Navigator.of(resultCtx).pop();
            } else {
              widget.onExit();
            }
          },
          onPracticeAgain: () {
            Navigator.of(resultCtx).pushReplacement(
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  test: widget.test,
                  questions: widget.questions,
                  onExit: widget.onExit,
                  onSubmitted: widget.onSubmitted,
                  userProfile: widget.userProfile,
                ),
              ),
            );
          },
          onMoreTests: () {
            if (Navigator.of(resultCtx).canPop()) {
              Navigator.of(resultCtx).pop();
            } else {
              widget.onExit();
            }
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // Dialog 1: Instructions Modal
  // ==========================================================================
  void _showInstructionsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final isMobile = MediaQuery.of(ctx).size.width < 480;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 440,
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
            ),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 24,
              accent: const Color(0xFF0677E8),
              borderWidth: 2.0,
              topAlpha: 18,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.22,
                      opacity: 0.34,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: isMobile ? 18 : 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 18 : 24,
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 1. Centered Glossy Circular Icon Badge
                              GlossyIconPod(
                                icon: Icons.info_outline_rounded,
                                gradient: AppGlossyGradients.blue,
                                color: Color(0xFF0677E8),
                                size: 62,
                                iconSize: 30,
                                circle: true,
                              ),
                              SizedBox(height: 16),

                              // 2. Centered Title
                              Text(
                                'Exam Instructions',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                  color: AppGlossyColors.navyHeading,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 8),

                              // 3. Centered Subtitle
                              Text(
                                'Please read all examination guidelines and scoring rules carefully before proceeding.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppGlossyColors.navyBody,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 4. Scrollable Content Body (horizontal padding inside scroll view prevents shadow clipping)
                        Flexible(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              isMobile ? 18 : 24,
                              8,
                              isMobile ? 18 : 24,
                              12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Overview Table Card
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration:
                                      AppGlossyDecorations.porcelainCard(
                                    radius: 16,
                                    borderWidth: 1.4,
                                  ),
                                  child: Column(
                                    children: [
                                      _buildSummaryRow(
                                        'Duration',
                                        '${widget.test.durationMinutes} Minutes',
                                        AppGlossyColors.navyHeading,
                                        icon: Icons.timer_rounded,
                                        iconColor: const Color(0xFF0677E8),
                                        iconGradient: AppGlossyGradients.blue,
                                      ),
                                      const Divider(
                                        height: 18,
                                        color: AppGlossyColors.divider,
                                      ),
                                      _buildSummaryRow(
                                        'Total Questions',
                                        '${widget.questions.length}',
                                        AppGlossyColors.navyHeading,
                                        icon: Icons.quiz_rounded,
                                        iconColor: const Color(0xFF7C3AED),
                                        iconGradient: AppGlossyGradients.purple,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Marking Scheme Section
                                Row(
                                  children: [
                                    const GlossyIconPod(
                                      icon: Icons.rule_rounded,
                                      gradient: AppGlossyGradients.emerald,
                                      color: Color(0xFF16A34A),
                                      size: 24,
                                      iconSize: 13.5,
                                      radius: 7,
                                      showShadow: false,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Marking Scheme',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration:
                                      AppGlossyDecorations.porcelainCard(
                                    radius: 16,
                                    accent: const Color(0xFF16A34A),
                                    borderWidth: 1.4,
                                    topAlpha: 12,
                                  ),
                                  child: Column(
                                    children: [
                                      _buildSummaryRow(
                                        'Correct Answer',
                                        '+1.0 Mark',
                                        const Color(0xFF15803D),
                                        icon: Icons.check_circle_rounded,
                                        iconColor: const Color(0xFF16A34A),
                                        iconGradient:
                                            AppGlossyGradients.emerald,
                                      ),
                                      const Divider(
                                        height: 18,
                                        color: AppGlossyColors.divider,
                                      ),
                                      _buildSummaryRow(
                                        'Wrong Answer',
                                        '-${widget.test.negativeMarking} Mark',
                                        const Color(0xFFDC2626),
                                        icon: Icons.cancel_rounded,
                                        iconColor: const Color(0xFFE11D48),
                                        iconGradient:
                                            AppGlossyGradients.crimson,
                                      ),
                                      const Divider(
                                        height: 18,
                                        color: AppGlossyColors.divider,
                                      ),
                                      _buildSummaryRow(
                                        'Unattempted',
                                        '0.0 Mark',
                                        AppGlossyColors.navyBody,
                                        icon: Icons
                                            .remove_circle_outline_rounded,
                                        iconColor: const Color(0xFF64748B),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // General Instructions Section
                                Row(
                                  children: [
                                    const GlossyIconPod(
                                      icon: Icons.menu_book_rounded,
                                      gradient: AppGlossyGradients.blue,
                                      color: Color(0xFF0677E8),
                                      size: 24,
                                      iconSize: 13.5,
                                      radius: 7,
                                      showShadow: false,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'General Instructions',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ...[
                                  'The countdown timer at the top right displays remaining test time.',
                                  'When the timer reaches zero, the examination ends and submits automatically.',
                                  'The Question Palette on the right displays the status of each question.',
                                  'You can tap any question number in the palette to navigate directly.',
                                  'Review all answered and marked questions before final submission.',
                                ].asMap().entries.map(
                                  (entry) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFFFFFFFF),
                                                Color(0xFFE0ECFF),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFF2563EB)
                                                  .withValues(alpha: 0.28),
                                              width: 1.0,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${entry.key + 1}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF1D4ED8),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            entry.value,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              height: 1.45,
                                              color: AppGlossyColors.navyBody,
                                            ),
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
                        const SizedBox(height: 10),

                        // 5. Bottom Glossy Blue Action Button
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 18 : 24,
                          ),
                          child: AppButton(
                            label: 'I Have Read All Instructions',
                            variant: AppButtonVariant.primary,
                            size: AppButtonSize.large,
                            fullWidth: true,
                            glossy: true,
                            height: 48,
                            backgroundColor: const Color(0xFF0677E8),
                            foregroundColor: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            customTextStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    },
  );
}

  // ==========================================================================
  // Dialog 2: Pause Exam Modal
  // ==========================================================================
  void _showPauseDialog() {
    setState(() => _isPaused = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isMobile = MediaQuery.of(ctx).size.width < 480;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 440),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 24,
              accent: const Color(0xFF0677E8),
              borderWidth: 2.0,
              topAlpha: 18,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.28,
                      opacity: 0.34,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(isMobile ? 18 : 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const GlossyIconPod(
                          icon: Icons.pause_rounded,
                          gradient: AppGlossyGradients.blue,
                          color: Color(0xFF0677E8),
                          size: 62,
                          iconSize: 32,
                          circle: true,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'EXAM PAUSED',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your exam timer is currently paused. Resume when you are ready to continue.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppGlossyColors.navyBody,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: AppGlossyDecorations.porcelainCard(
                            radius: 16,
                            borderWidth: 1.4,
                          ),
                          child: Column(
                            children: [
                              _buildSummaryRow(
                                'Time Remaining',
                                _formatTimer(_secondsRemaining),
                                const Color(0xFF0677E8),
                                icon: Icons.timer_rounded,
                                iconColor: const Color(0xFF0677E8),
                                iconGradient: AppGlossyGradients.blue,
                              ),
                              const Divider(
                                height: 18,
                                color: AppGlossyColors.divider,
                              ),
                              _buildSummaryRow(
                                'Total Questions',
                                '${widget.questions.length}',
                                AppGlossyColors.navyHeading,
                                icon: Icons.quiz_rounded,
                                iconColor: const Color(0xFF7C3AED),
                                iconGradient: AppGlossyGradients.purple,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'RESUME EXAM',
                          variant: AppButtonVariant.primary,
                          size: AppButtonSize.large,
                          fullWidth: true,
                          glossy: true,
                          height: 48,
                          backgroundColor: const Color(0xFF0677E8),
                          foregroundColor: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          customTextStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            setState(() => _isPaused = false);
                          },
                        ),
                        const SizedBox(height: 10),
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () async {
                              await _saveCurrentProgress();
                              if (ctx.mounted) Navigator.of(ctx).pop();
                              widget.onExit();
                            },
                            child: Container(
                              height: 48,
                              width: double.infinity,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFF1F5FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppGlossyColors.divider,
                                  width: 1.4,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x10182258),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    size: 16,
                                    color: AppGlossyColors.navyBody,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'SAVE & EXIT EXAM',
                                    style: TextStyle(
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    },
  );
}

  // ==========================================================================
  // Dialog 3: Submit Confirmation Modal
  // ==========================================================================
  Future<void> _showSubmitConfirmation() async {
    final answered =
        _getStatusCount(QuestionStatus.answered, 'All') +
        _getStatusCount(QuestionStatus.answeredAndMarked, 'All');
    final total = widget.questions.length;
    final notAnswered = _getStatusCount(QuestionStatus.notAnswered, 'All');
    final marked =
        _getStatusCount(QuestionStatus.markedForReview, 'All') +
        _getStatusCount(QuestionStatus.answeredAndMarked, 'All');
    final notVisited = _getStatusCount(QuestionStatus.notVisited, 'All');

    final shouldSubmit = await AppBottomSheet.show<bool>(
      context: context,
      builder: (ctx) => AppBottomSheet(
        glossy: true,
        accentColor: const Color(0xFF0677E8),
        title: 'Submit Test?',
        subtitle: 'You will not be able to change your answers after submission.',
        leadingIcon: const GlossyIconPod(
          icon: Icons.help_outline_rounded,
          gradient: AppGlossyGradients.blue,
          color: Color(0xFF0677E8),
          size: 40,
          iconSize: 21,
          radius: 12,
        ),
        showCloseButton: false,
        bottomAction: Row(
          children: [
            Expanded(
              child: Material(
                color: Colors.transparent,
                borderRadius: AppRadii.borderMd,
                child: InkWell(
                  borderRadius: AppRadii.borderMd,
                  onTap: () => Navigator.of(ctx).pop(false),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                      ),
                      borderRadius: AppRadii.borderMd,
                      border: Border.all(
                        color: AppGlossyColors.divider,
                        width: 1.3,
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'Yes, Submit',
                variant: AppButtonVariant.primary,
                fullWidth: true,
                glossy: true,
                backgroundColor: const Color(0xFF0677E8),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.porcelainSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                'Total Questions',
                '$total',
                AppGlossyColors.navyHeading,
                icon: Icons.quiz_rounded,
                iconColor: const Color(0xFF7C3AED),
                iconGradient: AppGlossyGradients.purple,
              ),
              const Divider(height: 16, color: AppGlossyColors.divider),
              _buildSummaryRow(
                'Answered',
                '$answered',
                const Color(0xFF15803D),
                icon: Icons.check_circle_rounded,
                iconColor: const Color(0xFF16A34A),
                iconGradient: AppGlossyGradients.emerald,
              ),
              const Divider(height: 16, color: AppGlossyColors.divider),
              _buildSummaryRow(
                'Not Answered',
                '$notAnswered',
                const Color(0xFFDC2626),
                icon: Icons.cancel_rounded,
                iconColor: const Color(0xFFE11D48),
                iconGradient: AppGlossyGradients.crimson,
              ),
              const Divider(height: 16, color: AppGlossyColors.divider),
              _buildSummaryRow(
                'Marked for Review',
                '$marked',
                const Color(0xFF6D28D9),
                icon: Icons.bookmark_rounded,
                iconColor: const Color(0xFF7C3AED),
                iconGradient: AppGlossyGradients.purple,
              ),
              const Divider(height: 16, color: AppGlossyColors.divider),
              _buildSummaryRow(
                'Not Visited',
                '$notVisited',
                AppGlossyColors.navyBody,
                icon: Icons.visibility_off_rounded,
                iconColor: const Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldSubmit == true && mounted) {
      _submitTest();
    }
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color color, {
    IconData? icon,
    Color? iconColor,
    Gradient? iconGradient,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          GlossyIconPod(
            icon: icon,
            color: iconColor ?? color,
            gradient: iconGradient,
            size: 26,
            iconSize: 13.5,
            circle: true,
            showShadow: false,
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppGlossyColors.navyBody,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // Main Build Method (Responsive Desktop & Mobile Layout)
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF0F2F5),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFDC3545),
              ),
              const SizedBox(height: 12),
              const Text(
                'No Questions Found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'We couldn\'t find any questions for this test.',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Go Back',
                variant: AppButtonVariant.primary,
                size: AppButtonSize.medium,
                backgroundColor: const Color(0xFF007BFF),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                onPressed: widget.onExit,
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Protect against transient zero / miniature layout frames during devtools toggle or browser resizing
        if (constraints.maxHeight < 200 || constraints.maxWidth < 200) {
          return const Scaffold(
            backgroundColor: Color(0xFFF3F6FC),
          );
        }

        final isDesktop = constraints.maxWidth >= 960;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _confirmAndExit();
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Color(0xFF172554),
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
            child: Scaffold(
          key: _scaffoldKey,
          resizeToAvoidBottomInset: false,
          backgroundColor: const Color(0xFFF3F6FC),
          endDrawer: isDesktop
              ? null
              : Drawer(
                  width: 300,
                  backgroundColor: const Color(0xFFEEF3FB),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Container(
                          height: 50,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF172554),
                                Color(0xFF1E3A5F),
                                Color(0xFF0F172A),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'QUESTION PALETTE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _buildQuestionPaletteContent(isDrawer: true),
                        ),
                      ],
                    ),
                  ),
                ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Glossy Navy Header Bar with matching status bar background
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF172554),
                      Color(0xFF1E3A5F),
                      Color(0xFF0F172A),
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: _buildTopBar(isDesktop),
                ),
              ),

              // 2. Remaining body inside SafeArea(top: false)
              Expanded(
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Section Tabs Bar
                      _buildSectionTabsBar(),

                      // Main Exam Viewport (Split 2-Column on Desktop, Full Width on Mobile)
                      Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left Column: Question Content & Action Buttons
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Question Subheader
                            _buildQuestionSubheader(isDesktop),

                            // Scrollable Question & Options
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 880,
                                    ),
                                    child: _buildQuestionAndOptions(),
                                  ),
                                ),
                              ),
                            ),

                            // Bottom Controls Bar
                            _buildBottomControlsBar(),
                          ],
                        ),
                      ),

                      // Right Column: Persistent Palette Sidebar (Desktop)
                      if (isDesktop)
                        Container(
                          width: 300,
                          decoration: const BoxDecoration(
                            gradient: AppGlossyGradients.porcelainSurface,
                            border: Border(
                              left: BorderSide(
                                color: AppGlossyColors.divider,
                                width: 1.2,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x0D182258),
                                blurRadius: 12,
                                offset: Offset(-4, 0),
                              ),
                            ],
                          ),
                          child: _buildQuestionPaletteContent(),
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
    );
    },
    );
  }

  // ==========================================================================
  // Section 1: Glossy Navy Top Bar
  // ==========================================================================
  Widget _buildTopBar(bool isDesktop) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.0),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.14),
            width: 1.0,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          // Left: Glossy Amber "R" Emblem & Test Title
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 27,
                  height: 27,
                  decoration: BoxDecoration(
                    gradient: AppGlossyGradients.amber,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 1.0,
                    ),
                    boxShadow: AppGlossyShadows.glow(
                      const Color(0xFFF59E0B),
                      blur: 8,
                      dy: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'R',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.test.title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),

          // Right: Glossy Uniform-Height Controls (Close + Pause + Timer + Language + Mobile Palette)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Save & Exit / Close Button (44x44 touch target, 30x30 visual capsule)
              InkWell(
                onTap: _confirmAndExit,
                borderRadius: BorderRadius.circular(9),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                  child: Center(
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.22),
                            Colors.white.withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 1.1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: const [
                            Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.48,
                                opacity: 0.24,
                              ),
                            ),
                            Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // 2. Glossy Pause Button
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: _showPauseDialog,
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                        width: 1.1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(
                            child: GlossySheenOverlay(
                              heightFraction: 0.48,
                              opacity: 0.24,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 8 : 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GlossyIconPod(
                                  icon: Icons.pause_rounded,
                                  gradient: AppGlossyGradients.amber,
                                  color: Color(0xFFF59E0B),
                                  size: 18,
                                  iconSize: 11,
                                  circle: true,
                                  showShadow: false,
                                ),
                                if (isDesktop) ...[
                                  const SizedBox(width: 6),
                                  const Text(
                                    'PAUSE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // 3. Glossy Timer Capsule
              Container(
                height: 30,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A294B), Color(0xFF0A142B)],
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: const Color(0xFF60A5FA).withValues(alpha: 0.35),
                    width: 1.1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.45,
                          opacity: 0.16,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 0, 9, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GlossyIconPod(
                              icon: Icons.schedule_rounded,
                              gradient: AppGlossyGradients.blue,
                              color: Color(0xFF0677E8),
                              size: 18,
                              iconSize: 11,
                              circle: true,
                              showShadow: false,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatTimer(_secondsRemaining),
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // 4. Glossy Language Toggle (EN / HI)
              Container(
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                    width: 1.1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.48,
                          opacity: 0.20,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildLangButton(
                              'EN',
                              !_isHindi,
                              () => setState(() => _isHindi = false),
                            ),
                            _buildLangButton(
                              'HI',
                              _isHindi,
                              () => setState(() => _isHindi = true),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Mobile Question Palette Trigger Button
              if (!isDesktop) ...[
                const SizedBox(width: 6),
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    key: const Key('mobile_palette_button'),
                    onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.24),
                            Colors.white.withValues(alpha: 0.09),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.30),
                          width: 1.1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: const [
                            Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.48,
                                opacity: 0.24,
                              ),
                            ),
                            Icon(
                              Icons.help_outline_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLangButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 23,
        padding: const EdgeInsets.symmetric(horizontal: 7.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFE6EEFA)],
                )
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppGlossyColors.navyHeading : Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // Section 2: Glossy Porcelain Section Tabs Bar
  // ==========================================================================
  Widget _buildSectionTabsBar() {
    return Container(
      width: double.infinity,
      height: 44,
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEAF0FA), Color(0xFFE2EAF6)],
        ),
        border: Border(
          bottom: BorderSide(color: AppGlossyColors.divider, width: 1.2),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: _sections.map((sec) {
            final isActive = _activeSection == sec;

            return InkWell(
              onTap: () => _handleSectionChange(sec),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: isActive
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFFFF), Color(0xFFF5F8FF)],
                        )
                      : null,
                  border: Border(
                    top: BorderSide(
                      color: isActive
                          ? const Color(0xFF006CF2)
                          : Colors.transparent,
                      width: 3.0,
                    ),
                    right: const BorderSide(
                      color: AppGlossyColors.divider,
                      width: 1.0,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  sec.toUpperCase(),
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFF006CF2)
                        : AppGlossyColors.navyBody,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ==========================================================================
  // Section 3: Glossy Porcelain Question Subheader Bar
  // ==========================================================================
  Widget _buildQuestionSubheader(bool isDesktop) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        gradient: AppGlossyGradients.porcelainSurface,
        border: Border(
          bottom: BorderSide(color: AppGlossyColors.divider, width: 1.1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Q. ${_currentIndex + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Subtitle for test parity
                  Text(
                    'Question ${_currentIndex + 1} of ${widget.questions.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: AppGlossyColors.navyBody,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // +1.0 Glossy Mark Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.30),
                      ),
                    ),
                    child: const Text(
                      '+1.0',
                      style: TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Negative Glossy Mark Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFFEE2E2)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.28),
                      ),
                    ),
                    child: Text(
                      '-${widget.test.negativeMarking}',
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // View Instructions Glossy Pill (Icon only on mobile, Icon + Text on desktop)
          Tooltip(
            message: 'View Instructions',
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _showInstructionsDialog,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFEFF6FF)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.28),
                      width: 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 10 : 6,
                      vertical: 4.5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFF2563EB),
                          size: 16,
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 4),
                          const Text(
                            'View Instructions',
                            style: TextStyle(
                              color: Color(0xFF2563EB),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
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

  // ==========================================================================
  // Section 4: Glossy Porcelain Question Text & Options Cards
  // ==========================================================================
  Widget _buildQuestionAndOptions() {
    final currentQ = widget.questions[_currentIndex];
    final selectedOption = _userAnswers[currentQ.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Question Text Porcelain Card
        Container(
          width: double.infinity,
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 18,
            borderWidth: 1.8,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.34,
                    opacity: 0.30,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentQ.getDisplayText(_isHindi),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                      if (currentQ.imageUrl != null &&
                          currentQ.imageUrl!.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            currentQ.imageUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Options List
        for (int i = 0; i < currentQ.options.length; i++) ...[
          _buildOptionTile(
            index: i,
            letter: String.fromCharCode(65 + i),
            text: currentQ.options[i].getDisplay(_isHindi),
            isSelected: selectedOption == i,
            onTap: () => _selectOption(i),
          ),
          const SizedBox(height: 11),
        ],
      ],
    );
  }

  Widget _buildOptionTile({
    required int index,
    required String letter,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const selectedAccent = Color(0xFF0677E8);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: isSelected
              ? BoxDecoration(
                  gradient: AppGlossyGradients.tintedPorcelain(
                    selectedAccent,
                    topAlpha: 28,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selectedAccent,
                    width: 1.9,
                  ),
                  boxShadow: AppGlossyShadows.accentedCard(selectedAccent),
                )
              : AppGlossyDecorations.porcelainCard(
                  radius: 16,
                  borderWidth: 1.5,
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.42,
                    opacity: 0.30,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      // Circular Glossy Letter Badge
                      Container(
                        width: 31,
                        height: 31,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isSelected
                              ? AppGlossyGradients.blue
                              : const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFEDF2FA),
                                  ],
                                ),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.7)
                                : AppGlossyColors.divider,
                            width: 1.2,
                          ),
                          boxShadow: isSelected
                              ? AppGlossyShadows.glow(
                                  selectedAccent,
                                  blur: 7,
                                  dy: 2,
                                )
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppGlossyColors.navyBody,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Option Text
                      Expanded(
                        child: Text(
                          text,
                          style: TextStyle(
                            color: AppGlossyColors.navyHeading,
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                            height: 1.4,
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
      ),
    );
  }

  // ==========================================================================
  // Section 5: Glossy Porcelain Bottom Controls Bar
  // ==========================================================================
  Widget _buildBottomControlsBar() {
    final isLastQuestion = _currentIndex == widget.questions.length - 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final markReviewBtn = _buildSecondaryActionButton(
          label: 'Mark Review',
          onPressed: _markForReviewAndNext,
        );
        final clearBtn = _buildSecondaryActionButton(
          label: 'Clear',
          onPressed: _clearResponse,
        );
        final prevBtn = _buildSecondaryActionButton(
          label: 'Previous',
          onPressed: _currentIndex > 0 ? _moveToPrevious : null,
        );
        final nextOrSubmitBtn = isLastQuestion
            ? AppButton(
                label: 'Submit Test',
                variant: AppButtonVariant.primary,
                size: AppButtonSize.medium,
                height: 42,
                glossy: true,
                backgroundColor: const Color(0xFF0677E8),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                customTextStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                onPressed: () {
                  final currentQ = widget.questions[_currentIndex];
                  final isAnswered = _userAnswers.containsKey(currentQ.id);
                  setState(() {
                    _statusMap[currentQ.id] = isAnswered
                        ? QuestionStatus.answered
                        : QuestionStatus.notAnswered;
                  });
                  _showSubmitConfirmation();
                },
              )
            : AppButton(
                label: 'Save & Next',
                variant: AppButtonVariant.primary,
                size: AppButtonSize.medium,
                height: 42,
                glossy: true,
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                borderRadius: AppRadii.borderMd,
                customTextStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                onPressed: _saveAndNext,
              );

        const barDecoration = BoxDecoration(
          gradient: AppGlossyGradients.porcelainSurface,
          border: Border(
            top: BorderSide(color: AppGlossyColors.divider, width: 1.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0D182258),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        );

        if (isMobile) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: barDecoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: markReviewBtn),
                    const SizedBox(width: 8),
                    Expanded(child: clearBtn),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: prevBtn),
                    const SizedBox(width: 8),
                    Expanded(child: nextOrSubmitBtn),
                  ],
                ),
              ],
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: barDecoration,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Mark Review & Clear Buttons
              Row(
                children: [markReviewBtn, const SizedBox(width: 8), clearBtn],
              ),

              // Right: Previous & Save & Next / Submit Test
              Row(
                children: [prevBtn, const SizedBox(width: 10), nextOrSubmitBtn],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSecondaryActionButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    final isDisabled = onPressed == null;
    return Opacity(
      opacity: isDisabled ? 0.55 : 1.0,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.borderMd,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadii.borderMd,
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
              ),
              borderRadius: AppRadii.borderMd,
              border: Border.all(
                color: AppGlossyColors.divider,
                width: 1.3,
              ),
              boxShadow: isDisabled
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x12182258),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AppGlossyColors.navyHeading,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // Section 6: Question Palette Content (Sidebar & Drawer)
  // ==========================================================================
  Widget _buildQuestionPaletteContent({bool isDrawer = false}) {
    final candidateName = widget.userProfile?.name ?? 'Candidate';
    final candidateId = widget.userProfile?.id != null
        ? 'ID: ${widget.userProfile!.id.length > 8 ? widget.userProfile!.id.substring(0, 8).toUpperCase() : widget.userProfile!.id.toUpperCase()}'
        : 'ID: CANDIDATE';

    return Column(
      children: [
        // 1. Candidate Info Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            gradient: AppGlossyGradients.porcelainSurface,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFFFF), Color(0xFFEAF0FA)],
                  ),
                  border: Border.all(color: Colors.white, width: 2.0),
                  boxShadow: AppGlossyShadows.porcelainCard,
                ),
                alignment: Alignment.center,
                child: widget.userProfile?.profilePhotoUrl != null
                    ? ClipOval(
                        child: Image.network(
                          widget.userProfile!.profilePhotoUrl!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.person,
                                color: AppGlossyColors.navyBody,
                                size: 22,
                              ),
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        color: AppGlossyColors.navyBody,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidateName.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        color: AppGlossyColors.navyHeading,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      candidateId,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppGlossyColors.navyBody,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppGlossyColors.divider),

        // 2. 5-State Status Summary Grid
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          color: Colors.white.withValues(alpha: 0.72),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatusBadge(
                      const Color(0xFF16A34A),
                      '${_getStatusCount(QuestionStatus.answered)}',
                      'Answered',
                      false,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatusBadge(
                      const Color(0xFFE11D48),
                      '${_getStatusCount(QuestionStatus.notAnswered)}',
                      'Not Answered',
                      false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusBadge(
                      Colors.white,
                      '${_getStatusCount(QuestionStatus.notVisited)}',
                      'Not Visited',
                      false,
                      borderColor: AppGlossyColors.divider,
                      textColor: AppGlossyColors.navyBody,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatusBadge(
                      const Color(0xFF7C3AED),
                      '${_getStatusCount(QuestionStatus.markedForReview)}',
                      'Marked Review',
                      false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: _buildStatusBadge(
                  const Color(0xFF7C3AED),
                  '${_getStatusCount(QuestionStatus.answeredAndMarked)}',
                  'Ans & Marked Review',
                  true,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppGlossyColors.divider),

        // 3. Question Numbers Grid
        Expanded(
          child: Container(
            color: const Color(0xFFEEF3FB),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CHOOSE A QUESTION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppGlossyColors.navyBody,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Builder(
                  builder: (context) {
                    final List<({int originalIndex, QuestionModel question})>
                        filteredQuestions = [];
                    for (int i = 0; i < widget.questions.length; i++) {
                      final q = widget.questions[i];
                      if (_activeSection == 'All' ||
                          (q.subject ?? 'General') == _activeSection) {
                        filteredQuestions.add((originalIndex: i, question: q));
                      }
                    }

                    return Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 1.0,
                            ),
                        itemCount: filteredQuestions.length,
                        itemBuilder: (context, gridIndex) {
                          final item = filteredQuestions[gridIndex];
                          final index = item.originalIndex;
                          final q = item.question;

                          final status =
                              _statusMap[q.id] ?? QuestionStatus.notVisited;
                          final isCurrent = index == _currentIndex;

                          return _buildPaletteQuestionBox(
                            questionIndex: index,
                            status: status,
                            isCurrent: isCurrent,
                            onTap: () {
                              _goToQuestion(index);
                              if (isDrawer) {
                                Navigator.of(context).pop();
                              }
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. Sticky Bottom Submit Test Button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            gradient: AppGlossyGradients.porcelainSurface,
            border: Border(
              top: BorderSide(color: AppGlossyColors.divider, width: 1.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x0D182258),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: AppButton(
            label: 'SUBMIT TEST',
            variant: AppButtonVariant.primary,
            size: AppButtonSize.medium,
            height: 42,
            fullWidth: true,
            glossy: true,
            backgroundColor: const Color(0xFF0677E8),
            foregroundColor: Colors.white,
            borderRadius: AppRadii.borderMd,
            customTextStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 0.8,
            ),
            onPressed: _showSubmitConfirmation,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(
    Color boxColor,
    String count,
    String label,
    bool isCircleWithDot, {
    Color? borderColor,
    Color textColor = Colors.white,
  }) {
    final isPlainWhite = boxColor == Colors.white;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                gradient: isPlainWhite
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                      )
                    : AppGlossyGradients.glossyFromColor(boxColor),
                shape: isCircleWithDot ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: isCircleWithDot ? null : BorderRadius.circular(6),
                border: Border.all(
                  color: isPlainWhite
                      ? (borderColor ?? AppGlossyColors.divider)
                      : Colors.white.withValues(alpha: 0.55),
                  width: 1.1,
                ),
                boxShadow: isPlainWhite
                    ? null
                    : AppGlossyShadows.glow(boxColor, blur: 5, dy: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                count,
                style: TextStyle(
                  color: textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (isCircleWithDot)
              Positioned(
                bottom: -1,
                right: -1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: AppGlossyGradients.emerald,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.0),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppGlossyColors.navyBody,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPaletteQuestionBox({
    required int questionIndex,
    required QuestionStatus status,
    required bool isCurrent,
    required VoidCallback onTap,
  }) {
    Color bgColor = Colors.white;
    Color textColor = AppGlossyColors.navyHeading;
    bool isCircle = false;
    bool hasGreenDot = false;

    switch (status) {
      case QuestionStatus.answered:
        bgColor = const Color(0xFF16A34A);
        textColor = Colors.white;
        break;
      case QuestionStatus.notAnswered:
        bgColor = const Color(0xFFE11D48);
        textColor = Colors.white;
        break;
      case QuestionStatus.markedForReview:
        bgColor = const Color(0xFF7C3AED);
        textColor = Colors.white;
        break;
      case QuestionStatus.answeredAndMarked:
        bgColor = const Color(0xFF7C3AED);
        textColor = Colors.white;
        isCircle = true;
        hasGreenDot = true;
        break;
      case QuestionStatus.notVisited:
        bgColor = Colors.white;
        textColor = AppGlossyColors.navyHeading;
        break;
    }

    final isPlainWhite = bgColor == Colors.white;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(isCircle ? 22 : 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isCircle ? 22 : 10),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: isPlainWhite
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                      )
                    : AppGlossyGradients.glossyFromColor(bgColor),
                shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: isCircle ? null : BorderRadius.circular(10),
                border: Border.all(
                  color: isCurrent
                      ? const Color(0xFF006CF2)
                      : (isPlainWhite
                            ? AppGlossyColors.divider
                            : Colors.white.withValues(alpha: 0.65)),
                  width: isCurrent ? 2.4 : 1.2,
                ),
                boxShadow: isCurrent
                    ? AppGlossyShadows.glow(
                        const Color(0xFF006CF2),
                        blur: 8,
                        dy: 2,
                      )
                    : (isPlainWhite
                          ? const [
                              BoxShadow(
                                color: Color(0x0D182258),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : AppGlossyShadows.glow(bgColor, blur: 6, dy: 2)),
              ),
              alignment: Alignment.center,
              child: Text(
                '${questionIndex + 1}',
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (hasGreenDot)
              Positioned(
                bottom: 1,
                right: 1,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    gradient: AppGlossyGradients.emerald,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
