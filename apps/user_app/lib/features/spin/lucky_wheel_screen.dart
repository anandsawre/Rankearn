import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'models/spin_reward_model.dart';
import 'services/spin_service.dart';
import 'components/spin_header.dart';
import 'components/spin_hero_banner.dart';
import 'components/spin_stats_row.dart';
import 'components/spin_wheel.dart';
import 'components/spin_action_button.dart';
import 'components/spin_result_dialog.dart';

/// Top-level Screen alias for Spin & Win
typedef SpinAndWinScreen = LuckyWheelScreen;

/// Production-ready Spin & Win screen strictly matching the Rankearn reference design.
/// - Top green header with gift icon, "Spin & Win" title and wallet balance chip
/// - Mint pastel hero banner with 3D cheering mascot
/// - Compact stat cards: "Today's Spins (1 / 3)" and "Next Spin In (14h 25m)"
/// - 8-segment emerald & cream circular wheel with glowing rim lights & pointer
/// - Full-width "Spin Now" action button with free spins badge
/// - 8 Possible Rewards showcase cards
/// - Celebratory claim result dialog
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

    // Refresh cooldown countdown every minute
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

    const int preSpinMs = 380; // ~2.63 rev/s smooth cruising speed
    const double decelPower = 3.0; // smooth casino-wheel bearing deceleration

    setState(() {
      _isSpinning = true;
      _spinAnimation = null;
    });

    // 1. Instant smooth continuous rotation on button tap (zero latency)
    _spinController.duration = const Duration(milliseconds: preSpinMs);
    _spinController.repeat();

    // 2. Authoritative request (RPC execution)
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

    // 3. Capture current visual angle without snapping
    final currentVisualAngle =
        _currentAngle + (_spinController.value * 2 * math.pi);
    _spinController.stop();

    // 4. Compute target angle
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

    // 3 full dramatic turns + exact target alignment
    final totalDelta = (3 * 2 * math.pi) + delta;
    final targetAngle = currentVisualAngle + totalDelta;

    // Match initial angular velocity of Stage 2 to Stage 1 for zero jerk
    final omega0 = (2 * math.pi) / (preSpinMs / 1000.0);
    final matchedDurationMs =
        ((decelPower * totalDelta) / omega0 * 1000).round().clamp(3000, 4200);

    // 5. Push the new animation to SpinWheel via setState so it never stays null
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

    // Commit resting angle immediately so wheel never snaps back during fetch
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

    // 6. Show Celebration Result Dialog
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

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF), // Light blue-white canvas
      body: LayoutBuilder(
        builder: (context, bodyConstraints) {
          if (bodyConstraints.maxWidth < 120 ||
              bodyConstraints.maxHeight < 80) {
            return const SizedBox.shrink();
          }

          return Column(
            children: [
              // 1. Green Top Header (Back, Spin & Win, Coin Balance)
              SpinHeader(
                coinBalance: widget.currentCoins,
                onBack: widget.onBack,
                onOpenWallet: widget.onOpenWallet,
              ),

              // 2. Main Scrollable Content Area with Fluid Wave Background
              Expanded(
                child: WaveBackground(
              primaryColor: const Color(0xFF00B96B),
              secondaryColor: const Color(0xFF38BDF8),
              accentColor: const Color(0xFFFFD32A),
              intensity: 0.85,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (_isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: Color(0xFF00B96B)),
                      ),
                    );
                  }

                  if (_rewards.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 40,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            decoration: AppGlossyDecorations.porcelainCard(
                              radius: 24,
                              accent: const Color(0xFF00B96B),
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
                                          gradient: AppGlossyGradients.emerald,
                                          color: Color(0xFF00A86B),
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
                                            color: AppGlossyColors.navyHeading,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'The Lucky Wheel is currently resting or being configured. Please check back soon!',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppGlossyColors.navyBody,
                                            height: 1.45,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 22),
                                        Material(
                                          color: Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          child: InkWell(
                                            onTap: _initDynamicWheel,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            child: Container(
                                              decoration: AppGlossyDecorations
                                                  .glossyButton(
                                                color: const Color(0xFF009955),
                                                gradient:
                                                    AppGlossyGradients.emerald,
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
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 13,
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .refresh_rounded,
                                                            size: 18,
                                                            color: Colors.white,
                                                          ),
                                                          SizedBox(width: 8),
                                                          Text(
                                                            'Refresh Wheel',
                                                            style: TextStyle(
                                                              fontSize: 14.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                              color:
                                                                  Colors.white,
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

                  final isDesktop = constraints.maxWidth >= 900;
                  final maxContentWidth = isDesktop ? 680.0 : double.infinity;

                  // Responsive wheel sizing
                  final wheelSize = (constraints.maxWidth * 0.85).clamp(
                    290.0,
                    360.0,
                  );

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: AppSpacing.pagePadding(context),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentWidth),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // 2.1 Hero Banner (Mint gradient + Mascot)
                            const SpinHeroBanner(),
                            const SizedBox(height: 16),

                            // 2.2 Spin Statistics Row (Today's Spins + Next Spin In)
                            SpinStatsRow(
                              spinsUsedToday: _spinState.spinsUsedToday,
                              maxSpinsPerDay: _spinState.maxSpinsPerDay,
                              formattedCooldown: _spinState.formattedCooldown,
                            ),
                            const SizedBox(height: 20),

                            // 2.3 Main Interactive Spin Wheel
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
                            const SizedBox(height: 22),

                            // 2.4 Spin Now Action Button
                            SpinActionButton(
                              isSpinning: _isSpinning,
                              spinsRemaining: _spinState.spinsRemaining,
                              onSpin: _handleSpin,
                              cooldownText: _spinState.formattedCooldown,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      );
        },
      ),
    );
  }
}

/// Smooth physical bearing deceleration curve: `1 - (1 - t)^power`.
/// Initial slope equals `power`, enabling exact velocity matching from pre-spin.
class _PowerEaseOutCurve extends Curve {
  final double power;

  const _PowerEaseOutCurve(this.power);

  @override
  double transformInternal(double t) {
    return 1.0 - math.pow(1.0 - t, power).toDouble();
  }
}
