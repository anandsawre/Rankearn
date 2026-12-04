import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

enum _ArenaPhase { joining, waiting, playing, cancelled, completed }

class MultiplayerArenaScreen extends StatefulWidget {
  final String arenaTitle;
  final String subject;
  final int totalPlayers;
  final int entryFee;
  final int minPlayers;
  final int commissionPercent;
  final UserProfile profile;
  final int userCoins;
  final void Function(int coinsDelta)? onCoinUpdate;

  const MultiplayerArenaScreen({
    super.key,
    required this.arenaTitle,
    required this.subject,
    this.totalPlayers = 50,
    this.entryFee = 50,
    this.minPlayers = 3,
    this.commissionPercent = 10,
    required this.profile,
    required this.userCoins,
    this.onCoinUpdate,
  });

  @override
  State<MultiplayerArenaScreen> createState() => _MultiplayerArenaScreenState();
}

class _MultiplayerArenaScreenState extends State<MultiplayerArenaScreen> {
  final BattleRepository _repository = BattleRepository();

  _ArenaPhase _phase = _ArenaPhase.joining;
  String? _arenaId;
  String? _errorMessage;

  int _secondsRemaining = 45;
  int _playerCount = 1;
  int _prizePool = 0;
  bool _entryDeducted = false;
  bool _isLeaving = false;

  List<Map<String, dynamic>> _participants = [];
  List<BattleQuestion> _questions = [];

  int _currentQuestionIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int _turnSeconds = 15;
  int? _selectedOption;
  bool _isAnswerLocked = false;
  bool _isHindi = true;
  int _myPrizeWon = 0;
  int _myFinalRank = 1;

  Timer? _lobbyPollTimer;
  Timer? _lobbyTickTimer;
  Timer? _turnTimer;
  Timer? _liveLeaderboardTimer;
  Timer? _advanceQuestionTimer;

  @override
  void initState() {
    super.initState();
    _joinLobby();
  }

  @override
  void dispose() {
    _lobbyPollTimer?.cancel();
    _lobbyTickTimer?.cancel();
    _turnTimer?.cancel();
    _liveLeaderboardTimer?.cancel();
    _advanceQuestionTimer?.cancel();
    super.dispose();
  }

  Future<void> _joinLobby() async {
    final res = await _repository.joinMultiplayerArena(
      title: widget.arenaTitle,
      subject: widget.subject,
      entryFee: widget.entryFee,
      minPlayers: widget.minPlayers,
      maxPlayers: widget.totalPlayers,
      questionCount: 5,
      timerSeconds: 15,
      commissionPercent: widget.commissionPercent,
      playerName: widget.profile.name,
    );

    if (!mounted) return;
    if (res is Failure<Map<String, dynamic>>) {
      setState(() {
        _errorMessage = res.message;
      });
      return;
    }

    final data = (res as Success<Map<String, dynamic>>).data;
    _arenaId = data['arena_id'] as String?;
    _playerCount = (data['player_count'] as num?)?.toInt() ?? 1;
    _prizePool = (data['prize_pool'] as num?)?.toInt() ?? 0;

    if (!_entryDeducted && widget.entryFee > 0) {
      _entryDeducted = true;
      widget.onCoinUpdate?.call(-widget.entryFee);
    }

    final rawIds = (data['question_ids'] as List?) ?? const [];
    final qIds = rawIds.map((e) => e.toString()).toList();
    final qRes = await _repository.getMultiplayerQuestionsByIds(qIds);

    if (!mounted) return;
    if (qRes is Failure<List<BattleQuestion>>) {
      await _leaveAndRefund(silent: true);
      if (!mounted) return;
      setState(() => _errorMessage = qRes.message);
      return;
    }

    _questions = (qRes as Success<List<BattleQuestion>>).data;
    final status = data['status'] as String? ?? 'waiting';

    if (status == 'live') {
      _enterPlayingPhase();
    } else {
      setState(() => _phase = _ArenaPhase.waiting);
      _pollLobby();
      _lobbyPollTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _pollLobby(),
      );
      _lobbyTickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _phase != _ArenaPhase.waiting) return;
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        }
      });
    }
  }

  Future<void> _pollLobby() async {
    final arenaId = _arenaId;
    if (arenaId == null || _phase != _ArenaPhase.waiting) return;

    final res = await _repository.checkAndAdvanceMultiplayerLobby(arenaId);
    if (!mounted || res is! Success<Map<String, dynamic>>) return;

    final data = res.data;
    final status = data['status'] as String? ?? 'waiting';
    final rawParts = (data['participants'] as List?) ?? const [];

    setState(() {
      _playerCount = (data['player_count'] as num?)?.toInt() ?? _playerCount;
      _prizePool = (data['prize_pool'] as num?)?.toInt() ?? _prizePool;
      _secondsRemaining =
          (data['seconds_remaining'] as num?)?.toInt() ?? _secondsRemaining;
      _participants = rawParts
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    });

    if (status == 'live') {
      _enterPlayingPhase();
    } else if (status == 'cancelled') {
      _lobbyPollTimer?.cancel();
      _lobbyTickTimer?.cancel();
      if (_entryDeducted && widget.entryFee > 0) {
        _entryDeducted = false;
        widget.onCoinUpdate?.call(widget.entryFee);
      }
      setState(() => _phase = _ArenaPhase.cancelled);
    }
  }

  void _enterPlayingPhase() {
    _lobbyPollTimer?.cancel();
    _lobbyTickTimer?.cancel();
    setState(() {
      _phase = _ArenaPhase.playing;
      _currentQuestionIndex = 0;
    });
    _startQuestionTimer();
    _liveLeaderboardTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _refreshLiveStandings(),
    );
  }

  Future<void> _refreshLiveStandings() async {
    final arenaId = _arenaId;
    if (arenaId == null || _phase != _ArenaPhase.playing) return;
    final res = await _repository.checkAndAdvanceMultiplayerLobby(arenaId);
    if (!mounted || res is! Success<Map<String, dynamic>>) return;
    final rawParts = (res.data['participants'] as List?) ?? const [];
    setState(() {
      _participants = rawParts
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _prizePool = (res.data['prize_pool'] as num?)?.toInt() ?? _prizePool;
    });
  }

  Future<void> _leaveAndRefund({bool silent = false}) async {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    _lobbyPollTimer?.cancel();
    _lobbyTickTimer?.cancel();

    final arenaId = _arenaId;
    if (arenaId != null) {
      final res = await _repository.leaveMultiplayerArena(arenaId);
      if (res is Success<Map<String, dynamic>> &&
          (res.data['refunded'] == true) &&
          _entryDeducted &&
          widget.entryFee > 0) {
        _entryDeducted = false;
        widget.onCoinUpdate?.call(widget.entryFee);
      }
    }

    if (!mounted) return;
    if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Left lobby — ${widget.entryFee} coins refunded!'),
          backgroundColor: AppColors.brandGreen,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _startQuestionTimer() {
    _turnTimer?.cancel();
    _turnSeconds = 15;
    _isAnswerLocked = false;
    _selectedOption = null;

    _turnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_turnSeconds > 1) {
        setState(() => _turnSeconds--);
      } else {
        _turnTimer?.cancel();
        _handleTimeExpired();
      }
    });
  }

  void _handleTimeExpired() {
    if (!_isAnswerLocked) {
      _submitAnswer(timedOut: true);
    }
  }

  void _onOptionTap(int index) {
    if (_isAnswerLocked) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedOption = index);
    _submitAnswer();
  }

  void _submitAnswer({bool timedOut = false}) {
    if (_isAnswerLocked) return;
    _turnTimer?.cancel();
    setState(() => _isAnswerLocked = true);

    final q = _questions[_currentQuestionIndex];
    final isCorrect = !timedOut && _selectedOption == q.correctAnswer;

    if (isCorrect) {
      HapticFeedback.mediumImpact();
      _correctCount++;
      _score += 15 + _turnSeconds;
    } else {
      HapticFeedback.vibrate();
    }

    final arenaId = _arenaId;
    final isLast = _currentQuestionIndex >= _questions.length - 1;
    if (arenaId != null) {
      _repository.syncMultiplayerScore(
        arenaId: arenaId,
        score: _score,
        correctCount: _correctCount,
        answeredCount: _currentQuestionIndex + 1,
        finished: isLast,
      );
    }

    _advanceQuestionTimer?.cancel();
    _advanceQuestionTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (!isLast) {
        setState(() => _currentQuestionIndex++);
        _startQuestionTimer();
      } else {
        _finishAndDistribute();
      }
    });
  }

  Future<void> _finishAndDistribute() async {
    _turnTimer?.cancel();
    _liveLeaderboardTimer?.cancel();

    final arenaId = _arenaId;
    if (arenaId != null) {
      final res = await _repository.finalizeMultiplayerArena(arenaId);
      if (mounted && res is Success<Map<String, dynamic>>) {
        final rawParts = (res.data['participants'] as List?) ?? const [];
        _participants = rawParts
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _prizePool = (res.data['prize_pool'] as num?)?.toInt() ?? _prizePool;

        for (var i = 0; i < _participants.length; i++) {
          if (_participants[i]['user_id'] == widget.profile.id) {
            _myFinalRank = i + 1;
            _myPrizeWon = (_participants[i]['prize_won'] as num?)?.toInt() ?? 0;
            break;
          }
        }
        if (_myPrizeWon > 0) {
          HapticFeedback.heavyImpact();
          widget.onCoinUpdate?.call(_myPrizeWon);
        }
      }
    }

    if (!mounted) return;
    setState(() => _phase = _ArenaPhase.completed);
  }

  int _myLiveRank() {
    for (var i = 0; i < _participants.length; i++) {
      if (_participants[i]['user_id'] == widget.profile.id) {
        return i + 1;
      }
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase == _ArenaPhase.cancelled ||
          _phase == _ArenaPhase.completed ||
          _errorMessage != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _ArenaPhase.waiting) {
          _leaveAndRefund();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return _buildMessageState(
        icon: Icons.error_outline_rounded,
        iconColor: const Color(0xFFEF4444),
        title: 'Could Not Join Arena',
        message: _errorMessage!,
        actionLabel: 'Back to Hub',
        onAction: () => Navigator.of(context).pop(),
      );
    }

    switch (_phase) {
      case _ArenaPhase.joining:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFFF59E0B)),
              SizedBox(height: 16),
              Text(
                'Joining Multiplayer Lobby...',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        );

      case _ArenaPhase.waiting:
        return _buildWaitingLobby();

      case _ArenaPhase.cancelled:
        return _buildMessageState(
          icon: Icons.replay_circle_filled_rounded,
          iconColor: const Color(0xFF10B981),
          title: 'Lobby Cancelled',
          message:
              'Fewer than ${widget.minPlayers} players joined before the timer ended.\n\n${widget.entryFee} coins have been instantly refunded to your wallet!',
          actionLabel: 'Back to Battle Hub',
          onAction: () => Navigator.of(context).pop(),
        );

      case _ArenaPhase.playing:
        return _buildPlayingView();

      case _ArenaPhase.completed:
        return _buildCompletedView();
    }
  }

  Widget _buildMessageState({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: AppRadii.borderXl,
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: iconColor),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              AppButton(
                label: actionLabel,
                variant: AppButtonVariant.primary,
                fullWidth: true,
                borderRadius: AppRadii.borderMd,
                onPressed: onAction,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWaitingLobby() {
    final readyToStart = _playerCount >= widget.minPlayers;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: _isLeaving ? null : () => _leaveAndRefund(),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.arenaTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'Real-Time Waiting Lobby',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 4),
                    Text(
                      '${_secondsRemaining}s',
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _buildDarkStatCard(
                'Players Joined',
                '$_playerCount / ${widget.totalPlayers}',
                readyToStart ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 10),
              _buildDarkStatCard(
                'Live Prize Pool',
                '$_prizePool Coins',
                const Color(0xFF38BDF8),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: (readyToStart
                      ? const Color(0xFF10B981)
                      : const Color(0xFFF59E0B))
                  .withValues(alpha: 0.14),
              borderRadius: AppRadii.borderMd,
              border: Border.all(
                color: (readyToStart
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B))
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              readyToStart
                  ? 'Minimum ${widget.minPlayers} players joined! Match starts when timer ends.'
                  : 'Waiting for ${widget.minPlayers - _playerCount} more player(s)... Auto-refund if minimum not reached.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: readyToStart
                    ? const Color(0xFF34D399)
                    : const Color(0xFFFBBF24),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _participants.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final p = _participants[idx];
              final isMe = p['user_id'] == widget.profile.id;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppColors.brandPrimary.withValues(alpha: 0.22)
                      : const Color(0xFF1E293B),
                  borderRadius: AppRadii.borderMd,
                  border: Border.all(
                    color: isMe ? AppColors.brandPrimary : Colors.white12,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.white12,
                      child: Text(
                        '${idx + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${p['player_name'] ?? 'Player'}${isMe ? ' (You)' : ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Text(
                      'Ready',
                      style: TextStyle(
                        color: Color(0xFF34D399),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: _isLeaving
                ? 'Refunding...'
                : 'Leave Lobby (Instant ${widget.entryFee} Coins Refund)',
            variant: AppButtonVariant.outlined,
            fullWidth: true,
            isLoading: _isLeaving,
            borderColor: Colors.white24,
            foregroundColor: Colors.white,
            borderRadius: AppRadii.borderMd,
            onPressed: _isLeaving ? null : () => _leaveAndRefund(),
          ),
        ),
      ],
    );
  }

  Widget _buildDarkStatCard(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: AppRadii.borderMd,
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11.5),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayingView() {
    final q = _questions[_currentQuestionIndex];
    final currentText = q.getDisplayText(_isHindi);
    final currentOptions = q.getDisplayOptions(_isHindi);
    final myRank = _myLiveRank();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            border: Border(bottom: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'RANK #$myRank / $_playerCount',
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Pool: $_prizePool',
                  style: const TextStyle(
                    color: Color(0xFF34D399),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _isHindi = !_isHindi),
                icon:
                    const Icon(Icons.translate_rounded, size: 16, color: Colors.white70),
                label: Text(
                  _isHindi ? 'EN' : 'HI',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 4),
                    Text(
                      '${_turnSeconds}s',
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_participants.isNotEmpty)
          Container(
            height: 44,
            color: const Color(0xFF0F172A),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _participants.take(6).length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, idx) {
                final p = _participants[idx];
                return Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '#${idx + 1} ${p['player_name']} (${p['score']})',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Question ${_currentQuestionIndex + 1} of ${_questions.length} • Score: $_score',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    currentText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ...List.generate(currentOptions.length, (idx) {
                  final isSelected = _selectedOption == idx;
                  final isCorrect = idx == q.correctAnswer;

                  Color bg = const Color(0xFF1E293B);
                  Color border = Colors.white12;

                  if (_isAnswerLocked) {
                    if (isCorrect) {
                      bg = const Color(0xFF10B981).withValues(alpha: 0.25);
                      border = const Color(0xFF10B981);
                    } else if (isSelected) {
                      bg = const Color(0xFFEF4444).withValues(alpha: 0.25);
                      border = const Color(0xFFEF4444);
                    }
                  } else if (isSelected) {
                    border = const Color(0xFFF59E0B);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _onOptionTap(idx),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Colors.white12,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                String.fromCharCode(65 + idx),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                currentOptions[idx],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Icon(
            _myPrizeWon > 0
                ? Icons.emoji_events_rounded
                : Icons.military_tech_rounded,
            color: _myPrizeWon > 0
                ? const Color(0xFFF59E0B)
                : const Color(0xFF94A3B8),
            size: 56,
          ),
          const SizedBox(height: 10),
          Text(
            _myPrizeWon > 0 ? 'Podium Finish!' : 'Match Completed',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Rank #$_myFinalRank / $_playerCount • Score $_score • Prize Pool $_prizePool Coins',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          if (_myPrizeWon > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF10B981)),
              ),
              child: Text(
                '+$_myPrizeWon Coins Won!',
                style: const TextStyle(
                  color: Color(0xFF34D399),
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: _participants.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final p = _participants[idx];
                final isMe = p['user_id'] == widget.profile.id;
                final prize = (p['prize_won'] as num?)?.toInt() ?? 0;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe
                        ? AppColors.brandPrimary.withValues(alpha: 0.22)
                        : const Color(0xFF1E293B),
                    borderRadius: AppRadii.borderMd,
                    border: Border.all(
                      color: isMe ? AppColors.brandPrimary : Colors.white12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '#${idx + 1}',
                        style: const TextStyle(
                          color: Color(0xFFF59E0B),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${p['player_name'] ?? 'Player'}${isMe ? ' (You)' : ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${p['score']} pts',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                      if (prize > 0) ...[
                        const SizedBox(width: 10),
                        Text(
                          '+$prize',
                          style: const TextStyle(
                            color: Color(0xFF34D399),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Back to Battle Hub',
            variant: AppButtonVariant.primary,
            fullWidth: true,
            borderRadius: AppRadii.borderMd,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
