import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';
import 'finding_opponent_screen.dart';

/// Screen Three: Victory / Battle Result Screen
/// Direct pixel-accurate match with Reference Image 3.
/// Features celebratory trophy & confetti, win-streak multiplier banner,
/// player comparison card, coin reward breakdown, WhatsApp challenge share,
/// Return to Hub, and Play Again rematch flow.
class BattleResultScreen extends StatelessWidget {
  final BattleResult result;
  final int userCoins;
  final UserProfile profile;
  final int entryFee;
  final void Function(int coinsDelta)? onCoinUpdate;

  const BattleResultScreen({
    super.key,
    required this.result,
    required this.userCoins,
    required this.profile,
    this.entryFee = 100,
    this.onCoinUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _returnToHub(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F7FF),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = !AppBreakpoints.isMobile(constraints.maxWidth);
              final horizontalPad =
                  AppSpacing.horizontalPagePadding(context) * 2;
              const sideBySideGap = 16.0;
              final availableWidth =
                  (constraints.maxWidth - horizontalPad).clamp(0.0, double.infinity);
              final effectiveWidth = isWide
                  ? math.min(availableWidth, 1020.0)
                  : availableWidth;
              final sideCardWidth = (effectiveWidth - sideBySideGap) / 2;
              final vsNaturalHeight = sideCardWidth / (1156.0 / 446.0);
              final vsVisibleHeight =
                  vsNaturalHeight * ((446.0 - 28.0) / 446.0);
              final rewardCardHeight = math.max(132.0, vsVisibleHeight);

              final comparisonCard = BattleResultComparisonCard(
                maxWidth: isWide ? double.infinity : 740,
                winnerName: result.isVictory
                    ? result.playerName
                    : result.opponentName,
                winnerScore: result.isVictory
                    ? result.playerScore
                    : result.opponentScore,
                winnerAvatar: result.isVictory
                    ? result.playerAvatarUrl
                    : result.opponentAvatarUrl,
                loserName: result.isVictory
                    ? result.opponentName
                    : result.playerName,
                loserScore: result.isVictory
                    ? result.opponentScore
                    : result.playerScore,
                loserAvatar: result.isVictory
                    ? result.opponentAvatarUrl
                    : result.playerAvatarUrl,
                isWinnerCurrentUser: result.isVictory,
              );

              final rewardCard = BattleRewardSummaryCard(
                coinsWon: result.coinsWon,
                isVictory: result.isVictory,
                isDraw: result.isDraw,
              );

              final content = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Victory Banner with Celebratory Trophy, Ribbon & Confetti
                  VictoryBanner(
                    isVictory: result.isVictory,
                    isDraw: result.isDraw,
                  ),
                  SizedBox(height: isWide ? 8 : 12),

                  // 2. Win Streak Banner (Active on Victory)
                  if (result.isVictory) ...[
                    _buildStreakBanner(),
                    SizedBox(height: isWide ? 8 : 12),
                  ],

                  // 3. Result Announcement Card
                  BattleResultAnnouncementCard(
                    text: result.message,
                  ),
                  SizedBox(height: isWide ? 12 : 16),

                  // 4 & 5. Player Comparison + Reward Summary
                  // Side-by-side on Tablet & Desktop; stacked on Mobile.
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: comparisonCard),
                        const SizedBox(width: sideBySideGap),
                        Expanded(
                          child: SizedBox(
                            height: rewardCardHeight,
                            child: rewardCard,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    comparisonCard,
                    const SizedBox(height: 16),
                    rewardCard,
                  ],
                  SizedBox(height: isWide ? 14 : 20),

                  // 6. Action Buttons: Return to Hub & Play Again
                  Row(
                    children: [
                      Expanded(
                        child: BattlePrimaryButton(
                          label: 'Return to Hub',
                          icon: Icons.home_rounded,
                          onPressed: () => _returnToHub(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Play Again',
                          onPressed: () => _playAgain(context),
                          variant: AppButtonVariant.primary,
                          size: AppButtonSize.large,
                          glossy: true,
                          gradient: AppGlossyGradients.amber,
                          backgroundColor: const Color(0xFFF57C08),
                          foregroundColor: Colors.white,
                          fullWidth: true,
                          height: 48.0,
                          borderRadius: AppRadii.borderMd,
                          leadingIcon: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 7. 1-Click WhatsApp Challenge Button (Viral Growth)
                  _buildWhatsAppChallengeButton(context),
                  if (!isWide) const SizedBox(height: 16),
                ],
              );

              if (isWide) {
                return Padding(
                  padding: AppSpacing.pagePadding(context, top: 10, bottom: 12),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: effectiveWidth,
                        child: content,
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: AppSpacing.pagePadding(context, top: 12, bottom: 16),
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStreakBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.amber,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: AppGlossyShadows.glow(
          const Color(0xFFEA580C),
          blur: 14,
          dy: 5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.45,
                opacity: 0.36,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFFFEDD5)],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFEA580C),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '3x WIN STREAK ACTIVE!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          '+25 Bonus Coins Multiplier Unlocked',
                          style: TextStyle(
                            color: Color(0xFFFFFBEB),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.0,
                      ),
                    ),
                    child: const Text(
                      '3 WINS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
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

  Widget _buildWhatsAppChallengeButton(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: () {
          final shareText =
              'I just won a Quiz Battle on Rankearn with ${result.playerScore} points! 🏆\n'
              'Think you can beat me? Challenge me now on Rankearn: https://rankearn.in/battle\n'
              'Let\'s see who knows more! ⚔️';
          Clipboard.setData(ClipboardData(text: shareText));
          AppToast.success(
            context,
            'Challenge text copied! Paste & share on WhatsApp/Telegram!',
            duration: const Duration(seconds: 2),
          );
        },
        borderRadius: radius,
        child: Container(
          width: double.infinity,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
            ),
            borderRadius: radius,
            border: Border.all(
              color: const Color(0xFF16A34A).withValues(alpha: 0.38),
              width: 1.4,
            ),
            boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF16A34A)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.42,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      GlossyIconPod(
                        icon: Icons.share_rounded,
                        gradient: AppGlossyGradients.emerald,
                        color: Color(0xFF16A34A),
                        size: 24,
                        iconSize: 14,
                        circle: true,
                        showShadow: false,
                      ),
                      SizedBox(width: 9),
                      Flexible(
                        child: Text(
                          'Challenge Friends on WhatsApp',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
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

  void _returnToHub(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _playAgain(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FindingOpponentScreen(
          userCoins: userCoins,
          profile: profile,
          battleType: '1v1 Battle',
          entryFee: entryFee,
          onCoinUpdate: onCoinUpdate,
        ),
      ),
    );
  }
}
