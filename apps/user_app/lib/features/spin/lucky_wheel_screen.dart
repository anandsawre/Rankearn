import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'models/spin_reward_model.dart';
import 'services/spin_service.dart';
import 'components/spin_stats_row.dart';
import 'components/spin_wheel.dart';
import 'components/spin_action_button.dart';
import 'components/spin_result_dialog.dart';
import 'components/spin_wheel_vector_art.dart';
import 'components/spin_you_can_win_card.dart';

/// Top-level Screen alias for Spin & Win
typedef SpinAndWinScreen = LuckyWheelScreen;

/// Production-ready Spin & Win screen faithfully matching the 1600×700
/// pastel-lavender pure-vector Rankearn design across desktop & mobile,
/// connected to real Supabase/RPC spin state and reward balances.
class LuckyWheelScreen extends StatefulWidget {
  final int currentCoins;
  final String? userId;
  final VoidCallback onBack;
  final void Function(int coinsWon)? onRewardClaimed;
  final VoidCallback? onOpenWallet;
  final List<SpinRewardItem>? initialRewards;

  const LuckyWheelScreen({
    super.key,
    required this.currentCoins,
    this.userId,
    required this.onBack,
    this.onRewardClaimed,
    this.onOpenWallet,
    this.initialRewards,
  });

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  Animation<double>? _spinAnimation;

  List<SpinRewardItem> _rewards = [];
  bool _isLoading = true;
  bool _isSpinning = false;
  double _currentAngle = 0.0;
  late SpinStateModel _spinState;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _spinState = SpinService.getSpinState();
    if (widget.initialRewards != null && widget.initialRewards!.isNotEmpty) {
      _rewards = widget.initialRewards!;
      _isLoading = false;
    } else {
      _initDynamicWheel();
    }

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );

    _cooldownTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {
          _spinState = SpinService.getSpinState();
        });
      }
    });
  }

  Future<void> _initDynamicWheel() async {
    setState(() => _isLoading = true);
    final active = await SpinService.loadActiveRewards();
    final authUserId = widget.userId ?? 'current_user';
    final state = await SpinService.fetchSpinState(userId: authUserId);
    if (mounted) {
      setState(() {
        _rewards = active;
        _spinState = state;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // AUTHORITATIVE SEAMLESS VELOCITY-MATCHED SPIN CONTROLLER
  // ---------------------------------------------------------------------------
  Future<void> _handleSpin() async {
    if (_isSpinning || !_spinState.hasSpinsLeft) return;

    const int preSpinMs = 380;
    const double decelPower = 3.0;

    setState(() {
      _isSpinning = true;
      _spinAnimation = null;
    });

    _spinController.duration = const Duration(milliseconds: preSpinMs);
    _spinController.repeat();

    final requestId = 'SPIN_${DateTime.now().millisecondsSinceEpoch}';
    final res = await SpinService.requestSpin(
      userId: widget.userId ?? 'user_current',
      transactionRequestId: requestId,
    );

    if (!mounted) return;

    if (res.isFailure) {
      _spinController.stop();
      setState(() {
        _isSpinning = false;
        _spinAnimation = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.errorOrNull ?? 'Could not complete spin request.'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
      return;
    }

    final outcome = res.dataOrNull!;
    final targetIndex = outcome.targetIndex;
    final reward = outcome.reward;

    final currentVisualAngle =
        _currentAngle + (_spinController.value * 2 * math.pi);
    _spinController.stop();

    final totalSectors = _rewards.isNotEmpty ? _rewards.length : 8;
    final sectorAngle = (2 * math.pi) / totalSectors;
    final currentNorm = currentVisualAngle % (2 * math.pi);
    final targetNorm =
        (2 * math.pi - (targetIndex * sectorAngle) % (2 * math.pi)) %
            (2 * math.pi);

    double delta = targetNorm - currentNorm;
    if (delta < 0) {
      delta += 2 * math.pi;
    }

    final totalDelta = (3 * 2 * math.pi) + delta;
    final targetAngle = currentVisualAngle + totalDelta;

    final omega0 = (2 * math.pi) / (preSpinMs / 1000.0);
    final matchedDurationMs =
        ((decelPower * totalDelta) / omega0 * 1000).round().clamp(3000, 4200);

    final newAnimation = Tween<double>(
      begin: currentVisualAngle,
      end: targetAngle,
    ).animate(
      CurvedAnimation(
        parent: _spinController,
        curve: const _PowerEaseOutCurve(decelPower),
      ),
    );

    _spinController.duration = Duration(milliseconds: matchedDurationMs);
    _spinController.reset();

    setState(() {
      _currentAngle = currentVisualAngle;
      _spinAnimation = newAnimation;
    });

    await _spinController.forward();

    if (!mounted) return;

    final landedAngle = targetAngle % (2 * math.pi);
    setState(() {
      _currentAngle = landedAngle;
      _spinAnimation = null;
    });

    final authUserId = widget.userId ?? 'current_user';
    final refreshedState = await SpinService.fetchSpinState(userId: authUserId);

    if (!mounted) return;

    setState(() {
      _isSpinning = false;
      _spinState = refreshedState;
    });

    await SpinResultDialog.show(
      context: context,
      reward: reward,
      onClaim: () {
        if (reward.coins > 0) {
          widget.onRewardClaimed?.call(reward.coins);
        }
      },
    );
  }

  void _showPrizeToast(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Prize Pool: $label'),
          backgroundColor: const Color(0xFF430A9E),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFE6FF),
      body: LayoutBuilder(
        builder: (context, bodyConstraints) {
          if (bodyConstraints.maxWidth < 120 ||
              bodyConstraints.maxHeight < 80) {
            return const SizedBox.shrink();
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(
                child: CustomPaint(painter: SpinBackdropPainter()),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (_isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF7C1CF0),
                        ),
                      );
                    }

                    if (_rewards.isEmpty) {
                      return _buildEmptyState();
                    }

                    final isWide = constraints.maxWidth >= 1060;
                    if (isWide) {
                      return _buildDesktopStage(constraints);
                    }
                    return _buildMobileStage(constraints);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopStage(BoxConstraints constraints) {
    final wheelSize = ((constraints.maxWidth - 680) * 0.92).clamp(320.0, 420.0);
    final promoWidth = (constraints.maxWidth * 0.28).clamp(300.0, 430.0);
    final cardWidth = (constraints.maxWidth * 0.24).clamp(260.0, 340.0);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top centered info chips
              SpinStatsRow(
                spinsUsedToday: _spinState.spinsUsedToday,
                maxSpinsPerDay: _spinState.maxSpinsPerDay,
                formattedCooldown: _spinState.formattedCooldown,
              ),
              const SizedBox(height: 10),

              // Main 3-column stage (Gift Promo | Purple Pedestal Wheel | You Can Win Card)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: promoWidth,
                    child: SpinLeftPromoArtwork(width: promoWidth),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SpinWheel(
                        rewards: _rewards,
                        controller: _spinController,
                        animation: _isSpinning ? _spinAnimation : null,
                        currentAngle: _currentAngle,
                        isSpinning: _isSpinning,
                        spinsRemaining: _spinState.spinsRemaining,
                        onSpin: _handleSpin,
                        size: wheelSize,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: SpinYouCanWinCard(
                      rewards: _rewards,
                      onPillTap: _showPrizeToast,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Bottom centered wide glossy purple CTA bar
              SpinActionButton(
                isSpinning: _isSpinning,
                spinsRemaining: _spinState.spinsRemaining,
                onSpin: _handleSpin,
                cooldownText: _spinState.formattedCooldown,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileStage(BoxConstraints constraints) {
    final wheelSize = (constraints.maxWidth * 0.86).clamp(290.0, 380.0);
    final promoWidth = (constraints.maxWidth * 0.90).clamp(260.0, 360.0);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Info chips row
              SpinStatsRow(
                spinsUsedToday: _spinState.spinsUsedToday,
                maxSpinsPerDay: _spinState.maxSpinsPerDay,
                formattedCooldown: _spinState.formattedCooldown,
              ),
              const SizedBox(height: 8),

              // 2. Compact Open Gift Box + "Spin & Win" Ribbon + Laurels
              SpinLeftPromoArtwork(width: promoWidth),
              const SizedBox(height: 2),

              // 3. Interactive Purple & Gold Wheel on Pedestal
              SpinWheel(
                rewards: _rewards,
                controller: _spinController,
                animation: _isSpinning ? _spinAnimation : null,
                currentAngle: _currentAngle,
                isSpinning: _isSpinning,
                spinsRemaining: _spinState.spinsRemaining,
                onSpin: _handleSpin,
                size: wheelSize,
              ),
              const SizedBox(height: 14),

              // 4. Wide Glossy Purple "Spin Now | Free Spin" CTA Bar
              SpinActionButton(
                isSpinning: _isSpinning,
                spinsRemaining: _spinState.spinsRemaining,
                onSpin: _handleSpin,
                cooldownText: _spinState.formattedCooldown,
              ),
              const SizedBox(height: 22),

              // 5. "You Can Win" Trophy + 4 Pastel Reward Pills Card
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: SpinYouCanWinCard(
                  rewards: _rewards,
                  onPillTap: _showPrizeToast,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 24,
              accent: const Color(0xFF7C1CF0),
              borderWidth: 2.0,
              topAlpha: 28,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.40,
                      opacity: 0.30,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 30,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const GlossyIconPod(
                          icon: Icons.casino_outlined,
                          gradient: AppGlossyGradients.purple,
                          color: Color(0xFF7C1CF0),
                          size: 68,
                          iconSize: 34,
                          circle: true,
                          showShadow: true,
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'No Active Lucky Wheel Campaign',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF140B42),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'The Lucky Wheel is currently resting or being configured. Please check back soon!',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: _initDynamicWheel,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              decoration: AppGlossyDecorations.glossyButton(
                                color: const Color(0xFF7C1CF0),
                                gradient: AppGlossyGradients.purple,
                                radius: 18,
                                blur: 12,
                                dy: 4,
                              ),
                              child: const ClipRRect(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(17),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: GlossySheenOverlay(
                                        heightFraction: 0.48,
                                        opacity: 0.28,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 13,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.refresh_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Refresh Wheel',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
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
}

/// Smooth physical bearing deceleration curve: `1 - (1 - t)^power`.
class _PowerEaseOutCurve extends Curve {
  final double power;

  const _PowerEaseOutCurve(this.power);

  @override
  double transformInternal(double t) {
    return 1.0 - math.pow(1.0 - t, power).toDouble();
  }
}
