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
        GlossySectionHeader(
          icon: Icons.poll_rounded,
          gradient: AppGlossyGradients.crimson,
          accentColor: const Color(0xFFE11D48),
          title: 'Opinion Poll',
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFF8F1FF),
                Color(0xFFEEE2FF),
              ],
              stops: [0.0, 0.54, 1.0],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white,
              width: 2.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x247C3AED),
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
              BoxShadow(
                color: Color(0x120F172A),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: WaveBackground(
                    primaryColor: Color(0xFF7C3AED),
                    secondaryColor: Color(0xFFC026D3),
                    accentColor: Color(0xFFF0ABFC),
                    intensity: 1.25,
                  ),
                ),
                // Soft upper candy-glass dome sheen
                const Positioned.fill(
                  child: IgnorePointer(
                    child: GlossySheenOverlay(
                      heightFraction: 0.44,
                      opacity: 0.44,
                    ),
                  ),
                ),
                // 1. Soft Orchid Halo Glow in Top Right
                Positioned(
                  top: -36,
                  right: -28,
                  child: IgnorePointer(
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFA855F7).withValues(alpha: 0.24),
                            const Color(0xFFA855F7).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // 1b. Subtle Crimson-Rose Halo behind Bottom-Right LIVE POLL badge
                Positioned(
                  right: -18,
                  bottom: -24,
                  child: IgnorePointer(
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFE11D48).withValues(alpha: 0.16),
                            const Color(0xFFE11D48).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // 2. Concentric Glossy Arc Ring in Top Right
                Positioned(
                  top: -38,
                  right: -38,
                  child: IgnorePointer(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.65),
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
                // 3. Dot-Matrix Tech Grid in Top Right
                Positioned(
                  right: 26,
                  top: 12,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(44, 26),
                      painter: _PollMiniDotPainter(
                        color: const Color(0xFF7C3AED).withAlpha(48),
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
                      // VOTED STATE: Glossy porcelain card + rounded glossy progress fill
                      final rowColor =
                          isSelected ? const Color(0xFF7C3AED) : accentColor;
                      final rowGradient =
                          AppGlossyGradients.glossyFromColor(rowColor);
                      final barRatio =
                          pct > 0 ? (pct / 100.0).clamp(0.06, 1.0) : 0.0;

                      return Container(
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFFFF), Color(0xFFF6F8FE)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF7C3AED).withValues(alpha: 0.78)
                                : Colors.white,
                            width: isSelected ? 1.6 : 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? const Color(0x287C3AED)
                                  : const Color(0x121E293B),
                              blurRadius: isSelected ? 10 : 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.6),
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              // Rounded glossy progress fill
                              if (barRatio > 0)
                                Positioned.fill(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: barRatio,
                                      heightFactor: 1.0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              rowColor.withValues(
                                                alpha: isSelected ? 0.24 : 0.16,
                                              ),
                                              rowColor.withValues(
                                                alpha: isSelected ? 0.14 : 0.09,
                                              ),
                                            ],
                                          ),
                                          border: Border(
                                            right: BorderSide(
                                              color: rowColor.withValues(
                                                alpha: isSelected ? 0.30 : 0.18,
                                              ),
                                              width: 1.2,
                                            ),
                                          ),
                                        ),
                                        child: Align(
                                          alignment: Alignment.topCenter,
                                          child: Container(
                                            height: 16,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                top: Radius.circular(12),
                                              ),
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.white.withValues(
                                                    alpha: 0.42,
                                                  ),
                                                  Colors.white.withValues(
                                                    alpha: 0.0,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Content Row
                              Positioned.fill(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      // 3D Glossy Letter Pod
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          gradient: rowGradient,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.85,
                                            ),
                                            width: 1.3,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: rowColor.withValues(
                                                alpha: 0.32,
                                              ),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2.5),
                                            ),
                                          ],
                                        ),
                                        child: ClipOval(
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              const Positioned.fill(
                                                child: GlossySheenOverlay(
                                                  heightFraction: 0.48,
                                                  opacity: 0.40,
                                                ),
                                              ),
                                              Text(
                                                opt.label,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 11),

                                      // Option Text
                                      Expanded(
                                        child: Text(
                                          opt.text,
                                          style: TextStyle(
                                            fontSize: 13.8,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w700,
                                            color: AppGlossyColors.navyHeading,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // Glossy Percentage Pill
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: isSelected
                                              ? AppGlossyGradients.purple
                                              : LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Colors.white,
                                                    rowColor.withValues(
                                                      alpha: 0.12,
                                                    ),
                                                  ],
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isSelected
                                                ? Colors.white.withValues(
                                                    alpha: 0.55,
                                                  )
                                                : Colors.white,
                                            width: 1.1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: isSelected
                                                  ? const Color(0x337C3AED)
                                                  : const Color(0x0D0F172A),
                                              blurRadius: 5,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          '$pct%',
                                          style: TextStyle(
                                            fontSize: 12.2,
                                            fontWeight: FontWeight.w900,
                                            color: isSelected
                                                ? Colors.white
                                                : AppGlossyColors.navyHeading,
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
                      );
                    }

                    // NOT VOTED STATE: Glossy porcelain interactive vote card
                    return Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFFFF), Color(0xFFF3F6FF)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x141E293B),
                            blurRadius: 7,
                            offset: Offset(0, 2.5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: (_isVoting || isTimeUp)
                              ? null
                              : () => _castVote(index),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // 3D Glossy Letter Pod
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    gradient: AppGlossyGradients
                                        .glossyFromColor(accentColor),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      width: 1.3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            accentColor.withValues(alpha: 0.28),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Positioned.fill(
                                          child: GlossySheenOverlay(
                                            heightFraction: 0.48,
                                            opacity: 0.40,
                                          ),
                                        ),
                                        Text(
                                          opt.label,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),

                                // Option text
                                Expanded(
                                  child: Text(
                                    opt.text,
                                    style: const TextStyle(
                                      fontSize: 13.8,
                                      fontWeight: FontWeight.w700,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                // Tap to vote chevron
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 13,
                                  color: accentColor.withValues(alpha: 0.72),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Footer Row: Total votes count + LIVE Badge + Time Left
                Row(
                  children: [
                    const Icon(
                      Icons.people_alt_rounded,
                      size: 14.5,
                      color: AppGlossyColors.navyBody,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$totalVotes ${totalVotes == 1 ? 'vote' : 'votes'} recorded',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppGlossyColors.navyBody,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Glossy Porcelain Countdown Timer Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x141E293B),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 12.5,
                            color: Color(0xFF7C3AED),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTimer(_remainingSeconds),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // LIVE POLL Badge (Rightmost)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                      decoration: BoxDecoration(
                        gradient: isTimeUp ? null : AppGlossyGradients.crimson,
                        color: isTimeUp ? const Color(0xFFF1F5F9) : null,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isTimeUp
                              ? const Color(0xFFCBD5E1)
                              : Colors.white.withValues(alpha: 0.45),
                        ),
                        boxShadow: isTimeUp
                            ? null
                            : AppGlossyShadows.glow(
                                const Color(0xFFE11D48),
                                blur: 6,
                                dy: 2,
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
