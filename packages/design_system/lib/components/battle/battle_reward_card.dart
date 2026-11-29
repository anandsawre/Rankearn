import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/radii.dart';
import '../../tokens/shadows.dart';
import 'battle_wave_card.dart';

/// Announcement Card: "You defeated Amit Verma (Rank #4) in 1v1 Battle! 🏆"
class BattleResultAnnouncementCard extends StatelessWidget {
  final String text;

  const BattleResultAnnouncementCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF6),
        borderRadius: AppRadii.borderLg,
        border: Border.all(color: const Color(0xFFD1FAE5), width: 1.2),
        boxShadow: AppShadows.subtle,
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.battleNavy,
          height: 1.35,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}

/// Final Player Comparison Card on Victory Screen
class BattleResultComparisonCard extends StatelessWidget {
  final String winnerName;
  final int winnerScore;
  final String? winnerAvatar;
  final String loserName;
  final int loserScore;
  final String? loserAvatar;
  final bool isWinnerCurrentUser;

  const BattleResultComparisonCard({
    super.key,
    required this.winnerName,
    required this.winnerScore,
    this.winnerAvatar,
    required this.loserName,
    required this.loserScore,
    this.loserAvatar,
    this.isWinnerCurrentUser = true,
  });

  @override
  Widget build(BuildContext context) {
    return BattleWaveCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        children: [
          // Left Player (Winner)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF34D399).withAlpha(50),
                        border: Border.all(
                          color: const Color(0xFFFFC107),
                          width: 2.5,
                        ),
                      ),
                      child: (winnerAvatar != null && winnerAvatar!.trim().isNotEmpty)
                          ? ClipOval(
                              child: Image.network(
                                winnerAvatar!.trim(),
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Icon(
                                    Icons.face_rounded,
                                    size: 38,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.face_rounded,
                                size: 38,
                                color: Color(0xFF059669),
                              ),
                            ),
                    ),
                    Positioned(
                      top: -10,
                      left: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFC107),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('👑', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  winnerName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.battleNavy,
                    fontFamily: 'Inter',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: AppRadii.borderPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFF059669),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$winnerScore pts',
                          style: const TextStyle(
                            color: Color(0xFF065F46),
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Center 3D VS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadii.borderPill,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6F00).withAlpha(80),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                '⚡ VS ⚡',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 0.5,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),

          // Right Player (Loser / Opponent)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF87171).withAlpha(50),
                    border: Border.all(
                      color: const Color(0xFFF87171),
                      width: 2.0,
                    ),
                  ),
                  child: (loserAvatar != null && loserAvatar!.trim().isNotEmpty)
                      ? ClipOval(
                          child: Image.network(
                            loserAvatar!.trim(),
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(
                                Icons.face_5_rounded,
                                size: 38,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.face_5_rounded,
                            size: 38,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  loserName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.battleNavy,
                    fontFamily: 'Inter',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4E6),
                      borderRadius: AppRadii.borderPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFE11D48),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$loserScore pts',
                          style: const TextStyle(
                            color: Color(0xFF9F1239),
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reward Summary Card: Minted Gold Coin + "+100 Coins" with Royal Violet & Sunset Amber Waves
class BattleRewardSummaryCard extends StatelessWidget {
  final int coinsWon;
  final bool isVictory;
  final bool isDraw;

  const BattleRewardSummaryCard({
    super.key,
    required this.coinsWon,
    this.isVictory = true,
    this.isDraw = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.borderLg,
        border: Border.all(
          color: const Color(0xFFE2E8F0).withAlpha(180),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
          BoxShadow(
            color: Color(0x087C3AED),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadii.borderLg,
        child: Stack(
          children: [
            // Royal Violet & Sunset Amber Wave Background
            Positioned.fill(
              child: CustomPaint(
                painter: _RewardCardWavePainter(isVictory: isVictory),
              ),
            ),

            // Foreground Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  // 3D Minted Gold Coin Badge with Temple Emblem
                  _RewardCoinBadge(isVictory: isVictory),
                  const SizedBox(width: 14),

                  // Win Text & Encouragement (centered)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isVictory
                              ? 'You won'
                              : (isDraw
                                  ? 'Match Tied (Refunded)'
                                  : 'Better Luck Next Time'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.battleSecondaryText,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            isVictory
                                ? '+$coinsWon Coins'
                                : (isDraw ? '$coinsWon Coins' : '0 Coins'),
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: isVictory
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFDC2626),
                              letterSpacing: -0.3,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isVictory
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFFF7ED),
                            borderRadius: AppRadii.borderPill,
                            border: Border.all(
                              color: isVictory
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFFFED7AA),
                              width: 0.9,
                            ),
                          ),
                          child: Text(
                            isVictory
                                ? 'Great job! Keep playing to climb the ranks.'
                                : 'Review answers and challenge another player.',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isVictory
                                  ? const Color(0xFF047857)
                                  : const Color(0xFFC2410C),
                              fontFamily: 'Inter',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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
}

/// 3D Minted Gold Medallion Badge with Greek Temple Emblem
class _RewardCoinBadge extends StatelessWidget {
  final bool isVictory;

  const _RewardCoinBadge({required this.isVictory});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7), Color(0xFFFDE68A)],
        ),
        border: Border.all(color: const Color(0xFFFBBF24), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withAlpha(70),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFFFDF00), Color(0xFFF59E0B), Color(0xFFD97706)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(35),
                blurRadius: 3,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Inner coin rim
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFEF08A).withAlpha(180),
                    width: 1.2,
                  ),
                ),
              ),
              // Embossed classical temple emblem matching reference
              Icon(
                Icons.account_balance_rounded,
                size: 22,
                color: const Color(0xFFFFFBEB),
                shadows: [
                  Shadow(
                    color: Colors.black.withAlpha(60),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Violet/Purple & Gold sweeping corner-ribbon wave painter for Reward Card
class _RewardCardWavePainter extends CustomPainter {
  final bool isVictory;

  const _RewardCardWavePainter({required this.isVictory});

  @override
  void paint(Canvas canvas, Size size) {
    paintCornerRibbonWaveCard(
      canvas,
      size,
      primaryDark: const Color(0xFF5B21B6),
      primaryMain: const Color(0xFF7C3AED),
      primaryLight: const Color(0xFFA78BFA),
      primaryTint: const Color(0xFFEDE9FE),
      goldStart: const Color(0xFFF59E0B),
      goldEnd: const Color(0xFFFACC15),
      dotColor: const Color(0xFF8B5CF6),
    );
  }

  @override
  bool shouldRepaint(covariant _RewardCardWavePainter oldDelegate) =>
      oldDelegate.isVictory != isVictory;
}
