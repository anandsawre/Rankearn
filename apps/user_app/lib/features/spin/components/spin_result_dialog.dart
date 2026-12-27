import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/spin_reward_model.dart';

/// Pure Vector CustomPainter for Spin Result Dialog background decoration
/// (Ambient watermark rings on top-left + flowing waves on top-right + floating particle accents)
class _SpinDialogBackgroundPainter extends CustomPainter {
  final Color themeColor;

  const _SpinDialogBackgroundPainter({required this.themeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint1 = Paint()
      ..color = themeColor.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(0, 0), 85, ringPaint1);

    final ringStrokePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(const Offset(0, 0), 110, ringStrokePaint);

    final wavePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;

    final wavePath = Path()
      ..moveTo(size.width * 0.40, 0)
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.12,
        size.width * 0.76,
        size.height * 0.20,
        size.width,
        size.height * 0.13,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(wavePath, wavePaint);

    final waveInnerPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    final waveInnerPath = Path()
      ..moveTo(size.width * 0.60, 0)
      ..cubicTo(
        size.width * 0.76,
        size.height * 0.15,
        size.width * 0.86,
        size.height * 0.24,
        size.width,
        size.height * 0.20,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(waveInnerPath, waveInnerPaint);

    final dotPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.88, 38), 3.0, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.24, 48), 2.5, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.10, 115), 2.0, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.92, 110), 2.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SpinDialogBackgroundPainter oldDelegate) =>
      oldDelegate.themeColor != themeColor;
}

/// Glossy porcelain celebratory reward modal dialog for Spin & Win.
class SpinResultDialog extends StatelessWidget {
  final SpinRewardItem reward;
  final VoidCallback onClaim;

  const SpinResultDialog({
    super.key,
    required this.reward,
    required this.onClaim,
  });

  static Future<void> show({
    required BuildContext context,
    required SpinRewardItem reward,
    required VoidCallback onClaim,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => SpinResultDialog(reward: reward, onClaim: onClaim),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCoins = reward.type == SpinRewardType.coins || reward.coins > 0;
    const themeColor = Color(0xFF7D22E8);

    return CelebrationConfettiMotion(
      particleCount: 50,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 22,
              accent: themeColor,
              borderWidth: 2.2,
              topAlpha: 34,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.34,
                      opacity: 0.32,
                    ),
                  ),
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: _SpinDialogBackgroundPainter(
                        themeColor: themeColor,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TrophyBounceMotion(
                          size: 88,
                          isCoin: isCoins,
                          icon: isCoins ? null : Icons.card_giftcard_rounded,
                          primaryColor: const Color(0xFF9E3DF5),
                          secondaryColor: const Color(0xFF5D11C4),
                          badgeText: null,
                        ),
                        const SizedBox(height: 12),

                        // Glossy Status Badge
                        Container(
                          decoration: BoxDecoration(
                            gradient: AppGlossyGradients.purple,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.78),
                              width: 1.0,
                            ),
                            boxShadow: AppGlossyShadows.glow(
                              const Color(0xFF7D22E8),
                              blur: 8,
                              dy: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: const Stack(
                              children: [
                                Positioned.fill(
                                  child: GlossySheenOverlay(
                                    heightFraction: 0.52,
                                    opacity: 0.34,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 4.5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.stars_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'LUCKY REWARD UNLOCKED',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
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
                        const SizedBox(height: 10),

                        // Congratulations Headline
                        const Text(
                          'Congratulations!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Glossy Reward Card
                        Container(
                          width: double.infinity,
                          decoration: AppGlossyDecorations.porcelainCard(
                            radius: 18,
                            accent: themeColor,
                            borderWidth: 1.8,
                            topAlpha: 22,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                const Positioned.fill(
                                  child: GlossySheenOverlay(
                                    heightFraction: 0.48,
                                    opacity: 0.30,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  child: isCoins
                                      ? FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const GlossyIconPod(
                                                icon: Icons
                                                    .monetization_on_rounded,
                                                gradient:
                                                    AppGlossyGradients.amber,
                                                color: Color(0xFFD97706),
                                                size: 32,
                                                iconSize: 20,
                                                circle: true,
                                                showShadow: true,
                                              ),
                                              const SizedBox(width: 9),
                                              Text(
                                                '${reward.coins} Coins',
                                                style: const TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF92400E),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: AppGlossyGradients
                                                      .emerald,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.7),
                                                    width: 1.0,
                                                  ),
                                                ),
                                                child: const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .check_circle_rounded,
                                                      size: 12,
                                                      color: Colors.white,
                                                    ),
                                                    SizedBox(width: 3.5),
                                                    Text(
                                                      'CREDITED',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: Colors.white,
                                                        letterSpacing: 0.3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              GlossyIconPod(
                                                icon: switch (reward.type) {
                                                  SpinRewardType.rankBooster =>
                                                    Icons.rocket_launch_rounded,
                                                  SpinRewardType.extraAttempt =>
                                                    Icons.replay_rounded,
                                                  SpinRewardType.surpriseGift =>
                                                    Icons.card_giftcard_rounded,
                                                  SpinRewardType.coins => Icons
                                                      .monetization_on_rounded,
                                                },
                                                gradient:
                                                    AppGlossyGradients.purple,
                                                color: themeColor,
                                                size: 32,
                                                iconSize: 18,
                                                circle: true,
                                                showShadow: true,
                                              ),
                                              const SizedBox(width: 9),
                                              Text(
                                                '${reward.title} ${reward.subtitle}'
                                                    .trim(),
                                                style: const TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF5D11C4),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: AppGlossyGradients
                                                      .emerald,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.7),
                                                    width: 1.0,
                                                  ),
                                                ),
                                                child: const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .check_circle_rounded,
                                                      size: 12,
                                                      color: Colors.white,
                                                    ),
                                                    SizedBox(width: 3.5),
                                                    Text(
                                                      'ACTIVE',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: Colors.white,
                                                        letterSpacing: 0.3,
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
                        const SizedBox(height: 12),

                        Text(
                          isCoins
                              ? '${reward.coins} Bonus Coins have been added to your balance.\nUse them to enter live tournaments & practice tests!'
                              : reward.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Glossy Purple Pill CTA Button
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(28),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: () {
                              Navigator.pop(context);
                              onClaim();
                            },
                            child: Container(
                              width: double.infinity,
                              height: 54,
                              decoration: AppGlossyDecorations.glossyButton(
                                color: const Color(0xFF7D22E8),
                                gradient: AppGlossyGradients.purple,
                                radius: 28,
                                blur: 14,
                                dy: 5,
                                borderOpacity: 0.78,
                              ),
                              child: const ClipRRect(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(27),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: GlossySheenOverlay(
                                        heightFraction: 0.48,
                                        opacity: 0.34,
                                      ),
                                    ),
                                    Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Claim & Continue',
                                            style: TextStyle(
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.2,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 19,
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
