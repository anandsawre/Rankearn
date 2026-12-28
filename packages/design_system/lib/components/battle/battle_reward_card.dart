import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Glossy Porcelain Announcement Card matching the VS Card aesthetic
class BattleResultAnnouncementCard extends StatelessWidget {
  final String text;

  const BattleResultAnnouncementCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: const Color(0xFF10B981),
        borderWidth: 1.8,
        topAlpha: 26,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.42,
                opacity: 0.36,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppGlossyColors.navyHeading,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Final Player Comparison Card redesigned to match the BattleVersusCard
/// glossy porcelain shell, silk corner waves, 3D metallic gold avatar bezels,
/// folded swallowtail name ribbons, porcelain star score pills, and heraldic VS shield.
class BattleResultComparisonCard extends StatelessWidget {
  final String winnerName;
  final int winnerScore;
  final String? winnerAvatar;
  final String loserName;
  final int loserScore;
  final String? loserAvatar;
  final bool isWinnerCurrentUser;
  final double maxWidth;

  const BattleResultComparisonCard({
    super.key,
    required this.winnerName,
    required this.winnerScore,
    this.winnerAvatar,
    required this.loserName,
    required this.loserScore,
    this.loserAvatar,
    this.isWinnerCurrentUser = true,
    this.maxWidth = 740,
  });

  @override
  Widget build(BuildContext context) {
    const virtualW = 1156.0;
    const virtualH = 446.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: AspectRatio(
          aspectRatio: virtualW / virtualH,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: virtualW,
              height: virtualH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Porcelain Shell, Double Glass Rim & Mirrored Silk Waves
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: _ResultVsShellPainter(
                        leftTintStart: Color(0xFFA8D8FF),
                        leftTintMid: Color(0xFFCDE9FF),
                        rightTintMid: Color(0xFFFFDBF4),
                        rightTintEnd: Color(0xFFFFC2ED),
                        leftWaveLight: Color(0xFF1DB8FF),
                        leftWaveMid: Color(0xFF0074F0),
                        leftWaveDark: Color(0xFF003B9E),
                        rightWaveLight: Color(0xFFFF59B0),
                        rightWaveMid: Color(0xFFDC0D70),
                        rightWaveDark: Color(0xFF8C0246),
                        rimLeft: Color(0xFF4CA8FF),
                        rimRight: Color(0xFFFF57B0),
                      ),
                    ),
                  ),

                  // 2. Left Player (Winner — Electric Blue + Green Star Orb)
                  _buildPlayerSlot(
                    cx: 248,
                    name: winnerName,
                    score: winnerScore,
                    avatarUrl: winnerAvatar,
                    isBlue: true,
                  ),

                  // 3. Right Player (Opponent — Hot Magenta-Pink + Pink Star Orb)
                  _buildPlayerSlot(
                    cx: 908,
                    name: loserName,
                    score: loserScore,
                    avatarUrl: loserAvatar,
                    isBlue: false,
                  ),

                  // 4. Center Heraldic Crimson-Gold VS Shield
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: _ResultVsShieldPainter(),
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

  Widget _buildPlayerSlot({
    required double cx,
    required String name,
    required int score,
    required String? avatarUrl,
    required bool isBlue,
  }) {
    const cy = 160.0;
    const avatarRadius = 96.0;
    final hasAvatar = avatarUrl != null && avatarUrl.trim().isNotEmpty;
    final initials = name.trim().isNotEmpty
        ? name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join()
        : (isBlue ? 'P1' : 'P2');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Bezel, Folded Ribbon & Star Score Pill
        Positioned.fill(
          child: CustomPaint(
            painter: _ResultPlayerFramePainter(
              cx: cx,
              cy: cy,
              isBlue: isBlue,
              name: name,
              scoreText: '$score pts',
            ),
          ),
        ),

        // Real circular avatar photo (or glossy gradient initials fallback)
        Positioned(
          left: cx - avatarRadius,
          top: cy - avatarRadius,
          width: avatarRadius * 2,
          height: avatarRadius * 2,
          child: ClipOval(
            child: hasAvatar
                ? Image.network(
                    avatarUrl.trim(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        _buildAvatarFallback(initials, isBlue),
                  )
                : _buildAvatarFallback(initials, isBlue),
          ),
        ),

        // Crisp inner white ring separating photo from metallic gold bezel
        Positioned(
          left: cx - avatarRadius,
          top: cy - avatarRadius,
          width: avatarRadius * 2,
          height: avatarRadius * 2,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3.0),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarFallback(String initials, bool isBlue) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isBlue
              ? const [Color(0xFF38BDF8), Color(0xFF1D4ED8)]
              : const [Color(0xFFF472B6), Color(0xFFBE185D)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 64,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

/// Reward Summary Card redesigned to match the BattleVersusCard glossy
/// porcelain shell, double glass rim, mirrored silk corner waves, 3D metallic
/// gold coin medallion, and porcelain status pill.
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
    final accentColor = isVictory
        ? const Color(0xFF059669)
        : (isDraw ? const Color(0xFF0677E8) : const Color(0xFFE11D48));
    final badgeText = isVictory
        ? 'You won'
        : (isDraw ? 'Match Tied (Refunded)' : 'Better Luck Next Time');
    final coinsText = isVictory
        ? '+$coinsWon Coins'
        : (isDraw ? '$coinsWon Coins' : '0 Coins');
    final tipText = isVictory
        ? 'Great job! Keep playing to climb the ranks.'
        : 'Review answers and challenge another player.';

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 400.0;
        final h = constraints.hasBoundedHeight ? constraints.maxHeight : 0.0;
        final canExpand = h == 0 || h >= 165.0;
        final t = canExpand ? ((w - 360.0) / 240.0).clamp(0.0, 1.0) : 0.0;

        final medallionSize = 68.0 + (44.0 * t); // 68 mobile → 112 desktop
        final hPad = 18.0 + (18.0 * t);
        final vPadTop = 18.0 + (6.0 * t);
        final vPadBottom = 22.0 + (8.0 * t);
        final gap = 14.0 + (16.0 * t);
        final badgeFontSize = 13.5 + (2.5 * t); // 13.5 → 16.0
        final coinsFontSize = 27.0 + (12.0 * t); // 27.0 → 39.0
        final tipFontSize = 10.5 + (2.0 * t); // 10.5 → 12.5
        final tipIconSize = 18.0 + (4.0 * t); // 18.0 → 22.0
        final tipPadH = 12.0 + (4.0 * t);
        final tipPadV = 4.0 + (2.0 * t);

        final cardRadius = (h > 0 ? h * (64.0 / 418.0) : 24.0).clamp(24.0, 38.0);

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(cardRadius),
            boxShadow: const [
              BoxShadow(
                color: Color(0x284E63A3),
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(cardRadius),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Matching VS-style porcelain shell, silk waves & double glass rim
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RewardVsShellPainter(
                      isVictory: isVictory,
                      radius: cardRadius,
                    ),
                  ),
                ),

                // Content — unified centered centerpiece on desktop, compact row on mobile
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, vPadTop, hPad, vPadBottom),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 3D Metallic Gold Coin Medallion (scales boldly on desktop)
                      _RewardGoldMedallion(
                        isVictory: isVictory,
                        size: medallionSize,
                      ),
                      SizedBox(width: gap),

                      // Reward Heading, Coin Amount & Porcelain Tip Pill
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              badgeText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: badgeFontSize,
                                fontWeight: FontWeight.w800,
                                color: AppGlossyColors.navyBody,
                                letterSpacing: -0.1,
                              ),
                            ),
                            SizedBox(height: 2.0 + (2.0 * t)),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                coinsText,
                                style: TextStyle(
                                  fontSize: coinsFontSize,
                                  fontWeight: FontWeight.w900,
                                  color: accentColor,
                                  letterSpacing: -0.6,
                                  height: 1.08,
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1.5),
                                    ),
                                    Shadow(
                                      color: accentColor.withValues(alpha: 0.16),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 7.0 + (5.0 * t)),

                            // Porcelain Tip Pill (same double-rim glass look as VS score pill)
                            Container(
                              padding: EdgeInsets.fromLTRB(
                                6.0 + (2.0 * t),
                                tipPadV,
                                tipPadH,
                                tipPadV,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFF6F8FF),
                                    Color(0xFFEEE8FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.6,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1E243269),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GlossyIconPod(
                                    icon: isVictory
                                        ? Icons.star_rounded
                                        : Icons.lightbulb_rounded,
                                    gradient: isVictory
                                        ? AppGlossyGradients.emerald
                                        : AppGlossyGradients.amber,
                                    color: isVictory
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFFF59E0B),
                                    size: tipIconSize,
                                    iconSize: tipIconSize * 0.62,
                                    circle: true,
                                    showShadow: false,
                                  ),
                                  SizedBox(width: 6.0 + (2.0 * t)),
                                  Flexible(
                                    child: Text(
                                      tipText,
                                      style: TextStyle(
                                        fontSize: tipFontSize,
                                        fontWeight: FontWeight.w800,
                                        color: AppGlossyColors.navyHeading,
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
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 3D Metallic Gold Coin Medallion matching BattleVersusCard bezel styling
class _RewardGoldMedallion extends StatelessWidget {
  final bool isVictory;
  final double size;

  const _RewardGoldMedallion({
    required this.isVictory,
    this.size = 68,
  });

  @override
  Widget build(BuildContext context) {
    final outerBezelPad = (size * 0.062).clamp(3.5, 6.5);
    final innerRingPad = (size * 0.045).clamp(2.5, 4.5);
    final innerCoinSize = size - (outerBezelPad * 2) - (innerRingPad * 2);
    final iconSize = innerCoinSize * 0.58;
    final haloSize = size * 1.32;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft ambient golden halo behind the coin
          OverflowBox(
            maxWidth: haloSize,
            maxHeight: haloSize,
            child: IgnorePointer(
              child: Container(
                width: haloSize,
                height: haloSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFD54F).withValues(alpha: 0.36),
                      const Color(0xFFFFB300).withValues(alpha: 0.10),
                      const Color(0xFFFFB300).withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Main 3D metallic gold coin bezel
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment(-0.85, -1.0),
                end: Alignment(0.85, 1.0),
                colors: [
                  Color(0xFFFFF8B5),
                  Color(0xFFFFCE26),
                  Color(0xFFFFEA7A),
                  Color(0xFFDF8B00),
                  Color(0xFFA25200),
                ],
                stops: [0.0, 0.25, 0.5, 0.78, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD97706).withValues(alpha: 0.28),
                  blurRadius: size * 0.20,
                  offset: Offset(0, size * 0.09),
                ),
                const BoxShadow(
                  color: Color(0x28223269),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            padding: EdgeInsets.all(outerBezelPad),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFFFF7B8),
                  width: 1.2,
                ),
              ),
              padding: EdgeInsets.all(innerRingPad),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFDE4D),
                      Color(0xFFFFAB00),
                      Color(0xFFE07300),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.2,
                  ),
                ),
                child: ClipOval(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glossy top-half dome sheen
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.48,
                          opacity: 0.52,
                        ),
                      ),
                      // Inner stamped coin rim
                      Container(
                        margin: EdgeInsets.all(innerCoinSize * 0.10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.42),
                            width: 1.2,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.monetization_on_rounded,
                        color: Colors.white,
                        size: iconSize,
                        shadows: const [
                          Shadow(
                            color: Color(0x5592400E),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Delicate top-right sparkle glint
          Positioned(
            top: -size * 0.04,
            right: size * 0.04,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(size * 0.18),
                painter: const _CoinSparklePainter(),
              ),
            ),
          ),
          // Subtle bottom-left micro glint
          Positioned(
            bottom: size * 0.08,
            left: -size * 0.05,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(size * 0.12),
                painter: const _CoinSparklePainter(alpha: 0.72),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinSparklePainter extends CustomPainter {
  final double alpha;

  const _CoinSparklePainter({this.alpha = 0.95});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final inner = r * 0.24;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx + inner, cy - inner, cx + r, cy)
      ..quadraticBezierTo(cx + inner, cy + inner, cx, cy + r)
      ..quadraticBezierTo(cx - inner, cy + inner, cx - r, cy)
      ..quadraticBezierTo(cx - inner, cy - inner, cx, cy - r)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: alpha * 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _CoinSparklePainter oldDelegate) =>
      oldDelegate.alpha != alpha;
}

// =============================================================================
// Shared VS-Style Porcelain Shell + Bottom Silk Corner Waves + Double Rim
// =============================================================================
class _ResultVsShellPainter extends CustomPainter {
  final Color leftTintStart;
  final Color leftTintMid;
  final Color rightTintMid;
  final Color rightTintEnd;
  final Color leftWaveLight;
  final Color leftWaveMid;
  final Color leftWaveDark;
  final Color rightWaveLight;
  final Color rightWaveMid;
  final Color rightWaveDark;
  final Color rimLeft;
  final Color rimRight;

  const _ResultVsShellPainter({
    required this.leftTintStart,
    required this.leftTintMid,
    required this.rightTintMid,
    required this.rightTintEnd,
    required this.leftWaveLight,
    required this.leftWaveMid,
    required this.leftWaveDark,
    required this.rightWaveLight,
    required this.rightWaveMid,
    required this.rightWaveDark,
    required this.rimLeft,
    required this.rimRight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cardRect = Rect.fromLTWH(20, 14, size.width - 40, size.height - 28);
    final cardRRect = RRect.fromRectAndRadius(
      cardRect,
      const Radius.circular(64),
    );

    // Outer soft drop shadow
    canvas.drawRRect(
      cardRRect.shift(const Offset(0, 9)),
      Paint()
        ..color = const Color(0x2B4E63A3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
    );

    canvas.save();
    canvas.clipRRect(cardRRect);

    // Main horizontal Sky-Blue → White → Blush-Pink porcelain gradient
    canvas.drawRect(
      cardRect,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1.0, -0.35),
          end: const Alignment(1.0, 0.25),
          colors: [
            leftTintStart,
            leftTintMid,
            const Color(0xFFEDF4FF),
            const Color(0xFFF8F0FF),
            rightTintMid,
            rightTintEnd,
          ],
          stops: const [0.0, 0.22, 0.46, 0.56, 0.78, 1.0],
        ).createShader(cardRect),
    );

    // Top-center radiant white glow
    final topGlowRect = Rect.fromCenter(
      center: Offset(size.width / 2, 74),
      width: size.width * 0.76,
      height: size.height * 0.78,
    );
    canvas.drawOval(
      topGlowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.90),
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(topGlowRect),
    );

    // Top white glass highlight streak
    canvas.drawLine(
      Offset(cardRect.left + 72, cardRect.top + 8),
      Offset(cardRect.right - 72, cardRect.top + 8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.86)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    final bottom = cardRect.bottom;
    final left = cardRect.left;
    final right = cardRect.right;

    // ---- Bottom-Left Gold & Electric Blue Silk Waves ----
    final leftGold = Path()
      ..moveTo(left, bottom - 132)
      ..cubicTo(left + 130, bottom - 76, left + 300, bottom - 34, size.width * 0.47, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
      leftGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(Rect.fromLTWH(left, bottom - 132, size.width * 0.48, 132)),
    );

    final leftWaveA = Path()
      ..moveTo(left, bottom - 98)
      ..cubicTo(left + 116, bottom - 52, left + 276, bottom - 20, size.width * 0.42, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
      leftWaveA,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [leftWaveLight, leftWaveMid, leftWaveDark],
        ).createShader(Rect.fromLTWH(left, bottom - 98, size.width * 0.43, 98)),
    );

    final leftWaveB = Path()
      ..moveTo(left, bottom - 54)
      ..cubicTo(left + 98, bottom - 26, left + 220, bottom - 6, size.width * 0.34, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
      leftWaveB,
      Paint()
        ..shader = LinearGradient(
          colors: [leftWaveMid, leftWaveDark],
        ).createShader(Rect.fromLTWH(left, bottom - 54, size.width * 0.35, 54)),
    );

    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - 98)
        ..cubicTo(left + 116, bottom - 52, left + 276, bottom - 20, size.width * 0.42, bottom),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // ---- Bottom-Right Gold & Hot Magenta Silk Waves ----
    final rightGold = Path()
      ..moveTo(right, bottom - 132)
      ..cubicTo(right - 130, bottom - 76, right - 300, bottom - 34, size.width * 0.53, bottom)
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(
      rightGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(Rect.fromLTWH(size.width * 0.52, bottom - 132, size.width * 0.48, 132)),
    );

    final rightWaveA = Path()
      ..moveTo(right, bottom - 98)
      ..cubicTo(right - 116, bottom - 52, right - 276, bottom - 20, size.width * 0.58, bottom)
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(
      rightWaveA,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [rightWaveLight, rightWaveMid, rightWaveDark],
        ).createShader(Rect.fromLTWH(size.width * 0.57, bottom - 98, size.width * 0.43, 98)),
    );

    final rightWaveB = Path()
      ..moveTo(right, bottom - 54)
      ..cubicTo(right - 98, bottom - 26, right - 220, bottom - 6, size.width * 0.66, bottom)
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(
      rightWaveB,
      Paint()
        ..shader = LinearGradient(
          colors: [rightWaveMid, rightWaveDark],
        ).createShader(Rect.fromLTWH(size.width * 0.65, bottom - 54, size.width * 0.35, 54)),
    );

    canvas.drawPath(
      Path()
        ..moveTo(right, bottom - 98)
        ..cubicTo(right - 116, bottom - 52, right - 276, bottom - 20, size.width * 0.58, bottom),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    canvas.restore();

    // Double Glossy Rounded Rim (Sky-to-Pink Outer + Crisp White Inner Bevel)
    canvas.drawRRect(
      cardRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [rimLeft, const Color(0xFFFFFFFF), rimRight],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(cardRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0,
    );
    canvas.drawRRect(
      cardRRect.deflate(5.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(covariant _ResultVsShellPainter oldDelegate) =>
      oldDelegate.leftTintStart != leftTintStart ||
      oldDelegate.rightTintEnd != rightTintEnd;
}

// =============================================================================
// Responsive Reward Card VS-Style Shell Painter (Lavender/Emerald + Gold Silk Waves)
// =============================================================================
class _RewardVsShellPainter extends CustomPainter {
  final bool isVictory;
  final double radius;

  const _RewardVsShellPainter({
    required this.isVictory,
    this.radius = 24.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final leftTint =
        isVictory ? const Color(0xFFC7F7E1) : const Color(0xFFE6DCFF);
    final rightTint =
        isVictory ? const Color(0xFFFFEDC2) : const Color(0xFFFFE5F2);
    final leftWaveLight =
        isVictory ? const Color(0xFF4ADE80) : const Color(0xFFB388FF);
    final leftWaveMid =
        isVictory ? const Color(0xFF10B981) : const Color(0xFF7C3AED);
    final leftWaveDark =
        isVictory ? const Color(0xFF047857) : const Color(0xFF4C1D95);
    final rightWaveLight =
        isVictory ? const Color(0xFFFCD34D) : const Color(0xFFFF59B0);
    final rightWaveMid =
        isVictory ? const Color(0xFFF59E0B) : const Color(0xFFDC0D70);
    final rightWaveDark =
        isVictory ? const Color(0xFFB45309) : const Color(0xFF8C0246);
    final rimLeft =
        isVictory ? const Color(0xFF10B981) : const Color(0xFF7C3AED);
    final rimRight =
        isVictory ? const Color(0xFFF59E0B) : const Color(0xFFFF57B0);

    // Porcelain base horizontal wash
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1.0, -0.35),
          end: const Alignment(1.0, 0.25),
          colors: [leftTint, const Color(0xFFFCFDFF), rightTint],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(rect),
    );

    // Top-center radiant white glass glow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.16),
        width: w * 0.84,
        height: h * 0.84,
      ),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(rect),
    );

    // Top glass highlight streak
    canvas.drawLine(
      Offset(radius * 1.15, 4.0),
      Offset(w - radius * 1.15, 4.0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.88)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Proportional 3-layer silk corner waves matching _ResultVsShellPainter
    final goldH = h * (132.0 / 418.0);
    final waveAH = h * (98.0 / 418.0);
    final waveBH = h * (54.0 / 418.0);
    final strokeW = (h * (3.0 / 418.0)).clamp(1.3, 2.2);

    // ---- Bottom-Left Gold & Primary Silk Waves ----
    final leftGold = Path()
      ..moveTo(0, h - goldH)
      ..cubicTo(
        w * (130.0 / 1116.0),
        h - goldH * (76.0 / 132.0),
        w * (300.0 / 1116.0),
        h - goldH * (34.0 / 132.0),
        w * 0.47,
        h,
      )
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(Rect.fromLTWH(0, h - goldH, w * 0.48, goldH)),
    );

    final leftWaveA = Path()
      ..moveTo(0, h - waveAH)
      ..cubicTo(
        w * (116.0 / 1116.0),
        h - waveAH * (52.0 / 98.0),
        w * (276.0 / 1116.0),
        h - waveAH * (20.0 / 98.0),
        w * 0.42,
        h,
      )
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftWaveA,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [leftWaveLight, leftWaveMid, leftWaveDark],
        ).createShader(Rect.fromLTWH(0, h - waveAH, w * 0.43, waveAH)),
    );

    final leftWaveB = Path()
      ..moveTo(0, h - waveBH)
      ..cubicTo(
        w * (98.0 / 1116.0),
        h - waveBH * (26.0 / 54.0),
        w * (220.0 / 1116.0),
        h - waveBH * (6.0 / 54.0),
        w * 0.34,
        h,
      )
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftWaveB,
      Paint()
        ..shader = LinearGradient(
          colors: [leftWaveMid, leftWaveDark],
        ).createShader(Rect.fromLTWH(0, h - waveBH, w * 0.35, waveBH)),
    );

    canvas.drawPath(
      Path()
        ..moveTo(0, h - waveAH)
        ..cubicTo(
          w * (116.0 / 1116.0),
          h - waveAH * (52.0 / 98.0),
          w * (276.0 / 1116.0),
          h - waveAH * (20.0 / 98.0),
          w * 0.42,
          h,
        ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // ---- Bottom-Right Gold & Secondary Silk Waves ----
    final rightGold = Path()
      ..moveTo(w, h - goldH)
      ..cubicTo(
        w - w * (130.0 / 1116.0),
        h - goldH * (76.0 / 132.0),
        w - w * (300.0 / 1116.0),
        h - goldH * (34.0 / 132.0),
        w * 0.53,
        h,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightGold,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFE67E00),
            Color(0xFFFFBB08),
            Color(0xFFFFE55C),
            Color(0xFFF7AA00),
          ],
        ).createShader(Rect.fromLTWH(w * 0.52, h - goldH, w * 0.48, goldH)),
    );

    final rightWaveA = Path()
      ..moveTo(w, h - waveAH)
      ..cubicTo(
        w - w * (116.0 / 1116.0),
        h - waveAH * (52.0 / 98.0),
        w - w * (276.0 / 1116.0),
        h - waveAH * (20.0 / 98.0),
        w * 0.58,
        h,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightWaveA,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [rightWaveLight, rightWaveMid, rightWaveDark],
        ).createShader(Rect.fromLTWH(w * 0.57, h - waveAH, w * 0.43, waveAH)),
    );

    final rightWaveB = Path()
      ..moveTo(w, h - waveBH)
      ..cubicTo(
        w - w * (98.0 / 1116.0),
        h - waveBH * (26.0 / 54.0),
        w - w * (220.0 / 1116.0),
        h - waveBH * (6.0 / 54.0),
        w * 0.66,
        h,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightWaveB,
      Paint()
        ..shader = LinearGradient(
          colors: [rightWaveMid, rightWaveDark],
        ).createShader(Rect.fromLTWH(w * 0.65, h - waveBH, w * 0.35, waveBH)),
    );

    canvas.drawPath(
      Path()
        ..moveTo(w, h - waveAH)
        ..cubicTo(
          w - w * (116.0 / 1116.0),
          h - waveAH * (52.0 / 98.0),
          w - w * (276.0 / 1116.0),
          h - waveAH * (20.0 / 98.0),
          w * 0.58,
          h,
        ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // Double glossy rim matching VS card
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          colors: [rimLeft, Colors.white, rimRight],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawRRect(
      rrect.deflate(2.6),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _RewardVsShellPainter oldDelegate) =>
      oldDelegate.isVictory != isVictory || oldDelegate.radius != radius;
}

// =============================================================================
// Result Player Frame Painter: Golden Bezel + Folded Ribbon + Star Score Pill
// =============================================================================
class _ResultPlayerFramePainter extends CustomPainter {
  final double cx;
  final double cy;
  final bool isBlue;
  final String name;
  final String scoreText;

  const _ResultPlayerFramePainter({
    required this.cx,
    required this.cy,
    required this.isBlue,
    required this.name,
    required this.scoreText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Soft shadow + 3D metallic golden circular bezel
    canvas.drawCircle(
      Offset(cx, cy + 8),
      108,
      Paint()
        ..color = const Color(0x38223269)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    final bezelRect = Rect.fromCircle(center: Offset(cx, cy), radius: 108);
    canvas.drawCircle(
      Offset(cx, cy),
      108,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.8, -1.0),
          end: Alignment(0.8, 1.0),
          colors: [
            Color(0xFFFFF7AB),
            Color(0xFFFFCB1A),
            Color(0xFFFFE878),
            Color(0xFFDF8C00),
            Color(0xFFA85600),
          ],
        ).createShader(bezelRect),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      108,
      Paint()
        ..color = const Color(0xFFFFF7B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(Offset(cx, cy), 101, Paint()..color = Colors.white);

    // 2. 3D Folded Swallowtail Name Ribbon Banner
    _drawNameRibbon(canvas, cx, 286, name, isBlue);

    // 3. Porcelain Score Pill with Glowing Green/Pink Star Orb
    _drawScorePill(canvas, cx, 366, scoreText, isBlue);
  }

  void _drawNameRibbon(
    Canvas canvas,
    double rcx,
    double rcy,
    String label,
    bool isBlue,
  ) {
    canvas.save();
    canvas.translate(rcx, rcy);

    final tailGrad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isBlue
          ? const [Color(0xFF0459C4), Color(0xFF00388A)]
          : const [Color(0xFFBA0958), Color(0xFF7C023A)],
    ).createShader(const Rect.fromLTWH(-180, -26, 360, 68));
    final foldDark = isBlue ? const Color(0xFF002D73) : const Color(0xFF690030);
    final rimStroke = isBlue ? const Color(0xFF7DC4FF) : const Color(0xFFFF9AD0);

    final leftTail = Path()
      ..moveTo(-180, -18)
      ..lineTo(-112, -26)
      ..lineTo(-112, 32)
      ..lineTo(-180, 42)
      ..lineTo(-158, 12)
      ..close();
    final rightTail = Path()
      ..moveTo(180, -18)
      ..lineTo(112, -26)
      ..lineTo(112, 32)
      ..lineTo(180, 42)
      ..lineTo(158, 12)
      ..close();

    final frontPath = Path()
      ..moveTo(-144, -30)
      ..quadraticBezierTo(0, -44, 144, -30)
      ..cubicTo(154, -13, 154, 13, 144, 29)
      ..quadraticBezierTo(0, 17, -144, 29)
      ..cubicTo(-154, 13, -154, -13, -144, -30)
      ..close();

    final shadowPaint = Paint()
      ..color = const Color(0x42172452)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    canvas.drawPath(leftTail.shift(const Offset(0, 7)), shadowPaint);
    canvas.drawPath(rightTail.shift(const Offset(0, 7)), shadowPaint);
    canvas.drawPath(frontPath.shift(const Offset(0, 7)), shadowPaint);

    canvas.drawPath(leftTail, Paint()..shader = tailGrad);
    canvas.drawPath(rightTail, Paint()..shader = tailGrad);
    canvas.drawPath(
      Path()
        ..moveTo(-144, 25)
        ..lineTo(-112, 18)
        ..lineTo(-112, 34)
        ..close(),
      Paint()..color = foldDark.withValues(alpha: 0.88),
    );
    canvas.drawPath(
      Path()
        ..moveTo(144, 25)
        ..lineTo(112, 18)
        ..lineTo(112, 34)
        ..close(),
      Paint()..color = foldDark.withValues(alpha: 0.88),
    );

    canvas.drawPath(
      frontPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isBlue
              ? const [Color(0xFF2299FF), Color(0xFF0570E0), Color(0xFF004EB0)]
              : const [Color(0xFFF2358C), Color(0xFFD40E68), Color(0xFF9E024A)],
          stops: const [0.0, 0.44, 1.0],
        ).createShader(const Rect.fromLTWH(-154, -44, 308, 74)),
    );
    canvas.drawPath(
      frontPath,
      Paint()
        ..color = rimStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-134, -25)
        ..quadraticBezierTo(0, -38, 134, -25),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.56)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    final display = label.length > 14 ? '${label.substring(0, 13)}…' : label;
    final fontSize = display.length > 10
        ? 32.0
        : display.length > 7
            ? 38.0
            : 43.0;
    final tp = TextPainter(
      text: TextSpan(
        text: display,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          shadows: const [
            Shadow(
              color: Color(0x5A0B1F54),
              blurRadius: 4,
              offset: Offset(0, 2.5),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 260);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 - 4));

    canvas.restore();
  }

  void _drawScorePill(
    Canvas canvas,
    double pcx,
    double pcy,
    String pts,
    bool isBlue,
  ) {
    const w = 230.0;
    const h = 68.0;
    canvas.save();
    canvas.translate(pcx, pcy);

    final pillRect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final pillRRect = RRect.fromRectAndRadius(
      pillRect,
      const Radius.circular(h / 2),
    );

    canvas.drawRRect(
      pillRRect.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x2E243269)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      pillRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isBlue
              ? const [Color(0xFFFFFFFF), Color(0xFFF3F8FF), Color(0xFFDCEAFF)]
              : const [Color(0xFFFFFFFF), Color(0xFFFFF4FA), Color(0xFFFFDCF0)],
          stops: const [0.0, 0.66, 1.0],
        ).createShader(pillRect),
    );
    canvas.drawRRect(
      pillRRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    canvas.drawLine(
      const Offset(-w / 2 + 38, -h / 2 + 4),
      const Offset(w / 2 - 38, -h / 2 + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    const orbX = -w / 2 + 38;
    final orbRect = Rect.fromCircle(center: const Offset(orbX, 0), radius: 25);
    canvas.drawCircle(
      const Offset(orbX, 0),
      25,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.44),
          radius: 0.92,
          colors: isBlue
              ? const [Color(0xFF5FF542), Color(0xFF0CB828), Color(0xFF047A18)]
              : const [Color(0xFFFF5E94), Color(0xFFE8115C), Color(0xFF9E023C)],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(orbRect),
    );
    canvas.drawCircle(
      const Offset(orbX, 0),
      25,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final star = _starPath(14.5, 6.8).shift(const Offset(orbX, 0.5));
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFF9CC));
    canvas.drawPath(
      star,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: pts,
        style: TextStyle(
          color: const Color(0xFF0E1B44),
          fontSize: pts.length > 7 ? 30 : 36,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(24 - tp.width / 2, -tp.height / 2 + 1));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ResultPlayerFramePainter oldDelegate) =>
      oldDelegate.name != name ||
      oldDelegate.scoreText != scoreText ||
      oldDelegate.isBlue != isBlue;
}

// =============================================================================
// Center Heraldic Crimson-Gold VS Shield (matches BattleVersusCard)
// =============================================================================
class _ResultVsShieldPainter extends CustomPainter {
  const _ResultVsShieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 212.0;

    // Radiant golden-crimson battle aura behind shield
    final auraRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: 224,
      height: 228,
    );
    canvas.drawOval(
      auraRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE047).withValues(alpha: 0.68),
            const Color(0xFFFF5722).withValues(alpha: 0.28),
            const Color(0xFFFF1744).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.46, 1.0],
        ).createShader(auraRect),
    );

    canvas.save();
    canvas.translate(cx, cy);

    final outerShield = Path()
      ..moveTo(0, -104)
      ..cubicTo(24, -84, 58, -73, 86, -69)
      ..lineTo(86, -12)
      ..cubicTo(86, 48, 42, 85, 0, 106)
      ..cubicTo(-42, 85, -86, 48, -86, -12)
      ..lineTo(-86, -69)
      ..cubicTo(-58, -73, -24, -84, 0, -104)
      ..close();

    final innerShield = Path()
      ..moveTo(0, -87)
      ..cubicTo(20, -70, 48, -60, 71, -56)
      ..lineTo(71, -10)
      ..cubicTo(71, 38, 35, 70, 0, 88)
      ..cubicTo(-35, 70, -71, 38, -71, -10)
      ..lineTo(-71, -56)
      ..cubicTo(-48, -60, -20, -70, 0, -87)
      ..close();

    // Soft shadow
    canvas.drawPath(
      outerShield.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x454E1010)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Metallic Gold Frame
    canvas.drawPath(
      outerShield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF8AA),
            Color(0xFFFFCC1F),
            Color(0xFFDF8C00),
            Color(0xFFA04E00),
          ],
        ).createShader(const Rect.fromLTWH(-86, -104, 172, 210)),
    );
    canvas.drawPath(
      outerShield,
      Paint()
        ..color = const Color(0xFF9C4D00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );

    // Deep Crimson Inner Shield
    canvas.drawPath(
      innerShield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF4D4D), Color(0xFFD6131C), Color(0xFF8F060D)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(const Rect.fromLTWH(-71, -87, 142, 175)),
    );

    // Glossy left facet sheen
    canvas.save();
    canvas.clipPath(innerShield);
    canvas.drawPath(
      Path()
        ..moveTo(-74, -90)
        ..lineTo(4, -90)
        ..lineTo(-22, 92)
        ..lineTo(-74, 92)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );
    canvas.restore();

    canvas.drawPath(
      innerShield,
      Paint()
        ..color = const Color(0xFFFFE57F).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Bold Ivory-Gold VS Typography
    final tp = TextPainter(
      text: const TextSpan(
        text: 'VS',
        style: TextStyle(
          color: Color(0xFFFFF8D6),
          fontSize: 68,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
          shadows: [
            Shadow(
              color: Color(0x88540000),
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 - 2));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ResultVsShieldPainter oldDelegate) => false;
}

Path _starPath(double rOut, double rIn) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final a = -math.pi / 2 + (i * math.pi) / 5;
    final r = i.isEven ? rOut : rIn;
    final pt = Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}
