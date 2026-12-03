import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Interactive, Real-Time Live Poll Card for Candidates on the User App Dashboard
class LivePollCard extends StatefulWidget {
  final UserProfile profile;

  const LivePollCard({
    super.key,
    required this.profile,
  });

  @override
  State<LivePollCard> createState() => _LivePollCardState();
}

class _LivePollCardState extends State<LivePollCard> with SingleTickerProviderStateMixin {
  PollModel? _activePoll;
  int? _votedOption;
  bool _isVoting = false;
  int _remainingSeconds = 0;

  StreamSubscription<PollModel?>? _pollSub;
  Timer? _countdownTimer;

  late AnimationController _waveController;

  static const List<Color> _optionColors = [
    AppColors.brandBlue,
    AppColors.brandGreen,
    AppColors.brandPurple,
    AppColors.coinGold,
    AppColors.brandPink,
    AppColors.brandOrange,
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST')) {
      _waveController.repeat();
    }

    _subscribeToLivePoll();
  }

  void _subscribeToLivePoll() {
    // 1. Initial fetch
    PollsRepository().getActiveLivePoll().then((poll) {
      if (mounted) {
        _handlePollUpdate(poll);
      }
    });

    // 2. Real-time stream from Supabase
    _pollSub = PollsRepository().streamActivePoll().listen((poll) {
      if (mounted) {
        _handlePollUpdate(poll);
      }
    });
  }

  void _handlePollUpdate(PollModel? poll) {
    if (poll == null || !poll.isActive || poll.isExpired) {
      setState(() {
        _activePoll = null;
        _remainingSeconds = 0;
      });
      _countdownTimer?.cancel();
      return;
    }

    // Target segment filtering
    if (poll.targetSegment != 'all') {
      final isPro = widget.profile.subscriptionStatus == 'premium';
      if (poll.targetSegment == 'pro' && !isPro) {
        setState(() => _activePoll = null);
        return;
      }
      if (poll.targetSegment == 'free' && isPro) {
        setState(() => _activePoll = null);
        return;
      }
    }

    final isNewPoll = _activePoll?.id != poll.id;
    setState(() {
      _activePoll = poll;
      _remainingSeconds = poll.remainingSeconds;
    });

    if (isNewPoll) {
      _votedOption = null;
      _checkUserVoted(poll.id);
      _startTimer();
    }
  }

  Future<void> _checkUserVoted(String pollId) async {
    final voted = await PollsRepository().getUserVotedOption(pollId, widget.profile.id);
    if (mounted) {
      setState(() {
        _votedOption = voted;
      });
    }
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    if (_remainingSeconds <= 0) return;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pollSub?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _castVote(int optionIndex) async {
    final poll = _activePoll;
    if (poll == null || _votedOption != null || _isVoting) return;

    HapticFeedback.lightImpact();
    setState(() {
      _isVoting = true;
      _votedOption = optionIndex; // Optimistic update
    });

    final success = await PollsRepository().castVote(
      pollId: poll.id,
      userId: widget.profile.id,
      optionIndex: optionIndex,
    );

    if (mounted) {
      setState(() {
        _isVoting = false;
        if (!success) {
          // If failed, rollback
          _votedOption = null;
        }
      });

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not cast vote. Please try again.')),
        );
      }
    }
  }

  String _formatTimer(int seconds) {
    if (seconds <= 0) return '00:00';
    if (seconds >= 86400) {
      final d = seconds ~/ 86400;
      final h = (seconds % 86400) ~/ 3600;
      return '${d}d ${h}h';
    }
    if (seconds >= 3600) {
      final h = seconds ~/ 3600;
      final m = (seconds % 3600) ~/ 60;
      final s = seconds % 60;
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final poll = _activePoll;
    if (poll == null) {
      return const SizedBox.shrink();
    }

    final hasVoted = _votedOption != null;
    final totalVotes = poll.totalVotes;
    final isTimeUp = _remainingSeconds <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Icon(
                  Icons.poll_rounded,
                  color: Color(0xFFEF4444),
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Opinion Poll',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadii.borderLg,
            border: Border.all(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.24),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppRadii.borderLg,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: WaveBackground(
                    primaryColor: Color(0xFF7C3AED),
                    secondaryColor: Color(0xFFA855F7),
                    accentColor: Color(0xFFD8B4FE),
                    intensity: 1.1,
                  ),
                ),
                // 1. Soft Halo Glow in Top Right
                Positioned(
                  top: -25,
                  right: -25,
                  child: IgnorePointer(
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF7C3AED).withAlpha(20),
                      ),
                    ),
                  ),
                ),
                // 2. Concentric Arc Ring in Top Right
                Positioned(
                  top: -35,
                  right: -35,
                  child: IgnorePointer(
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF7C3AED).withAlpha(18),
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                // 3. Dot-Matrix Tech Grid in Top Right
                Positioned(
                  right: 28,
                  top: 10,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(40, 24),
                      painter: _PollMiniDotPainter(
                        color: const Color(0xFF7C3AED).withAlpha(35),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
                // Question Text
                Text(
                  poll.question,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),

                const SizedBox(height: 14),

                // Options List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: poll.options.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final opt = poll.options[index];
                    final pct = poll.getPercentage(opt).round();
                    final isSelected = _votedOption == index;
                    final accentColor = _optionColors[index % _optionColors.length];

                    if (hasVoted) {
                      // VOTED STATE: Progress bar with percentage and checkmark
                      return Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: AppRadii.borderMd,
                          border: Border.all(
                            color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            // Animated percentage progress fill
                            Positioned.fill(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: pct > 0 ? (pct / 100.0).clamp(0.0, 1.0) : 0.0,
                                  heightFactor: 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF7C3AED).withAlpha(35)
                                          : accentColor.withAlpha(25),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Content Row (Vertically centered)
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Letter Badge
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: isSelected ? const Color(0xFF7C3AED) : accentColor.withAlpha(40),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        opt.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected ? Colors.white : accentColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Text
                                    Expanded(
                                      child: Text(
                                        opt.text,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),

                                    // Percentage
                                    Text(
                                      '$pct%',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected ? const Color(0xFF7C3AED) : AppColors.textPrimary,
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

                    // NOT VOTED STATE: Interactive vote button
                    return InkWell(
                      onTap: (_isVoting || isTimeUp) ? null : () => _castVote(index),
                      borderRadius: AppRadii.borderMd,
                      child: Container(
                        height: 48,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadii.borderMd,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Letter Badge
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: accentColor.withAlpha(25),
                                shape: BoxShape.circle,
                                border: Border.all(color: accentColor.withAlpha(60)),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                opt.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Option text
                            Expanded(
                              child: Text(
                                opt.text,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            // Tap to vote icon
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: AppColors.textSecondary.withAlpha(120),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Footer Row: Total votes count + LIVE Badge + Time Left
                Row(
                  children: [
                    const Icon(Icons.people_alt_rounded, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$totalVotes ${totalVotes == 1 ? 'vote' : 'votes'} recorded',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Countdown Timer Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.timer_outlined, size: 12.5, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            _formatTimer(_remainingSeconds),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // LIVE POLL Badge (Rightmost)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isTimeUp ? const Color(0xFFF1F5F9) : const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isTimeUp ? const Color(0xFFCBD5E1) : const Color(0xFFDC2626),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isTimeUp)
                            AnimatedBuilder(
                              animation: _waveController,
                              builder: (context, child) {
                                return SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CustomPaint(
                                        size: const Size(12, 12),
                                        painter: _DotWavePainter(
                                          progress: _waveController.value,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            )
                          else
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          const SizedBox(width: 5),
                          Text(
                            isTimeUp ? 'POLL ENDED' : 'LIVE POLL',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isTimeUp ? const Color(0xFF64748B) : Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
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
      ],
    );
  }
}

/// Custom painter for the continuous expanding wave/radar ripple animation
class _DotWavePainter extends CustomPainter {
  final double progress;
  final Color color;

  _DotWavePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Wave 1
    final radius1 = 2.8 + (maxRadius - 2.8) * progress;
    final alpha1 = ((1.0 - progress) * 0.75 * 255).round().clamp(0, 255);
    final paint1 = Paint()
      ..color = color.withAlpha(alpha1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, radius1, paint1);

    // Wave 2 (Phase-shifted for continuous fluid ripples)
    final progress2 = (progress + 0.5) % 1.0;
    final radius2 = 2.8 + (maxRadius - 2.8) * progress2;
    final alpha2 = ((1.0 - progress2) * 0.45 * 255).round().clamp(0, 255);
    final paint2 = Paint()
      ..color = color.withAlpha(alpha2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, radius2, paint2);
  }

  @override
  bool shouldRepaint(covariant _DotWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PollMiniDotPainter extends CustomPainter {
  final Color color;

  const _PollMiniDotPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 8.0;
    const dotRadius = 1.0;
    const cols = 5;
    const rows = 3;
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawCircle(
          Offset(c * spacing, r * spacing),
          dotRadius,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PollMiniDotPainter oldDelegate) =>
      oldDelegate.color != color;
}
