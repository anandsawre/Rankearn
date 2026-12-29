import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Pure-Flutter glossy vector "Your Rank" card inspired by the 1320×440
/// pearlescent lavender, purple-gold ribbon, crowned laurel avatar & 3 pastel
/// KPI tile design — dynamically bound to live [userEntry] data and responsive
/// across mobile and wider viewports.
class PersonalRankSummary extends StatelessWidget {
  final LeaderboardUserEntry userEntry;
  final String? profilePhotoUrl;
  final String? examLabel;
  final VoidCallback? onTap;

  const PersonalRankSummary({
    super.key,
    required this.userEntry,
    this.profilePhotoUrl,
    this.examLabel,
    this.onTap,
  });

  String _formatCoins(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 560;
            if (isWide) {
              return _buildWideCard();
            }
            return _buildCompactCard();
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // WIDE LAYOUT (>= 560px) — Full Horizontal 3:1 Card
  // ===========================================================================
  Widget _buildWideCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B7C56D9),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: const _RankCardSurfacePainter(radius: 24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                child: Row(
                  children: [
                    // Left: Crowned Laurel Avatar + #Rank Ribbon (only avatar scaled/nudged right)
                    Transform.translate(
                      offset: const Offset(4, 0),
                      child: Transform.scale(
                        scale: 1.10,
                        child: _buildCrownedAvatar(
                          rank: userEntry.rank,
                          scale: 0.92,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Subtle vertical lavender divider
                    Container(
                      width: 1.8,
                      height: 78,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8C8F8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Center-Left: "Your Rank" + skewed magenta #N + Name + Verified + State
                    Expanded(
                      flex: 5,
                      child: _buildIdentityBlock(compact: false),
                    ),
                    const SizedBox(width: 10),

                    // Right: 3 Pastel Stat Tiles
                    Expanded(
                      flex: 6,
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatTile(
                              value: '${userEntry.testsCompleted}',
                              label: 'Tests',
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFEDF7FF), Color(0xFFCFE8FF)],
                              ),
                              valueColor: const Color(0xFF0D2B66),
                              labelColor: const Color(0xFF1E3A8A),
                              icon: Icons.assignment_turned_in_rounded,
                              iconGradient: AppGlossyGradients.blue,
                              iconColor: const Color(0xFF0677E8),
                              compact: false,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildStatTile(
                              value: '${userEntry.winRate}%',
                              label: 'Win Rate',
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFF6EEFF), Color(0xFFE1D1FF)],
                              ),
                              valueColor: const Color(0xFF2E0A80),
                              labelColor: const Color(0xFF4C1D95),
                              icon: Icons.track_changes_rounded,
                              iconGradient: AppGlossyGradients.purple,
                              iconColor: const Color(0xFF7D22E8),
                              compact: false,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildStatTile(
                              value: _formatCoins(userEntry.coinsEarned),
                              label: 'Coins',
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFFF9DB), Color(0xFFFFE599)],
                              ),
                              valueColor: const Color(0xFF3A1900),
                              labelColor: const Color(0xFF5C2800),
                              icon: Icons.monetization_on_rounded,
                              iconGradient: AppGlossyGradients.amber,
                              iconColor: const Color(0xFFD97706),
                              compact: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Far Right: Glossy 3D Raspberry-Pink Rank Tile
                    _buildRaspberryRankTile(compact: false),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  // ===========================================================================
  // COMPACT MOBILE LAYOUT (< 560px) — Zero Cramped Text
  // ===========================================================================
  Widget _buildCompactCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B7C56D9),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: const _RankCardSurfacePainter(radius: 24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Row: Avatar + Identity + Magenta Arrow
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Transform.translate(
                          offset: const Offset(5, 0),
                          child: Transform.scale(
                            scale: 1.12,
                            child: _buildCrownedAvatar(
                              rank: userEntry.rank,
                              scale: 0.78,
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(child: _buildIdentityBlock(compact: true)),
                        const SizedBox(width: 10),
                        _buildRaspberryRankTile(compact: true),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Bottom Row: 3 Pastel Stat Tiles
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            value: '${userEntry.testsCompleted}',
                            label: 'Tests',
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFEDF7FF), Color(0xFFCFE8FF)],
                            ),
                            valueColor: const Color(0xFF0D2B66),
                            labelColor: const Color(0xFF1E3A8A),
                            icon: Icons.assignment_turned_in_rounded,
                            iconGradient: AppGlossyGradients.blue,
                            iconColor: const Color(0xFF0677E8),
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatTile(
                            value: '${userEntry.winRate}%',
                            label: 'Win Rate',
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFF6EEFF), Color(0xFFE1D1FF)],
                            ),
                            valueColor: const Color(0xFF2E0A80),
                            labelColor: const Color(0xFF4C1D95),
                            icon: Icons.track_changes_rounded,
                            iconGradient: AppGlossyGradients.purple,
                            iconColor: const Color(0xFF7D22E8),
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatTile(
                            value: _formatCoins(userEntry.coinsEarned),
                            label: 'Coins',
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFF9DB), Color(0xFFFFE599)],
                            ),
                            valueColor: const Color(0xFF3A1900),
                            labelColor: const Color(0xFF5C2800),
                            icon: Icons.monetization_on_rounded,
                            iconGradient: AppGlossyGradients.amber,
                            iconColor: const Color(0xFFD97706),
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildCrownedAvatar({required int rank, required double scale}) {
    final w = 104.0 * scale;
    final h = 114.0 * scale;
    final ps = w / 220.0;
    final photoUrl = profilePhotoUrl?.trim();
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
    const innerDiameter = 62.0 * 2;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.topLeft,
        clipBehavior: Clip.none,
        children: [
          // 1. Laurels + white outer rim (+ static gold bezel only for non-PRO)
          CustomPaint(
            size: Size(w, h),
            painter: _CrownedLaurelAvatarPainter(
              rankText: '#$rank',
              drawSmiley: !hasPhoto,
              drawOverlays: false,
              drawGoldBezel: !userEntry.isPro,
            ),
          ),

          // 2. Real uploaded profile picture clipped inside the exact bezel
          //    (replaces static gold bezel with rotating golden ProAvatarRing for PRO)
          if (hasPhoto && userEntry.isPro)
            Positioned(
              left: (110.0 - 70.0) * ps,
              top: (126.0 - 70.0) * ps,
              width: 140.0 * ps,
              height: 140.0 * ps,
              child: ProAvatarRing(
                isPro: true,
                ringWidth: 7.0 * ps,
                innerGap: 0.6 * ps,
                showGlow: false,
                child: ClipOval(
                  child: Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => CustomPaint(
                      painter: _SmileyFallbackPainter(),
                    ),
                  ),
                ),
              ),
            )
          else if (hasPhoto)
            Positioned(
              left: (110.0 - 62.0) * ps,
              top: (126.0 - 62.0) * ps,
              width: innerDiameter * ps,
              height: innerDiameter * ps,
              child: ClipOval(
                child: Image.network(
                  photoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => CustomPaint(
                    painter: _SmileyFallbackPainter(),
                  ),
                ),
              ),
            ),

          // 3. Crown & folded purple #N ribbon cleanly on top
          IgnorePointer(
            child: CustomPaint(
              size: Size(w, h),
              painter: _CrownedLaurelAvatarPainter(
                rankText: '#$rank',
                drawBase: false,
                drawSmiley: false,
                drawOverlays: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRaspberryRankTile({required bool compact}) {
    final width = compact ? 60.0 : 68.0;
    final height = compact ? 70.0 : 78.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF5D9E),
            Color(0xFFE8148C),
            Color(0xFFA6025C),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFFF9AD0),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x42A6025C),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13.5),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: compact ? 28 : 32,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.36),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  color: const Color(0xFFFFE57F),
                  size: compact ? 18 : 21,
                  shadows: const [
                    Shadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '#${userEntry.rank}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 16 : 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        height: 1.05,
                      ),
                    ),
                  ),
                ),
                Text(
                  'Rank',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: compact ? 9.5 : 10,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityBlock({required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + Blue Verified Seal
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                userEntry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 19 : 22,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF101242),
                  letterSpacing: -0.5,
                  height: 1.08,
                ),
              ),
            ),
            if (userEntry.isVerified) ...[
              const SizedBox(width: 5),
              Container(
                width: compact ? 17 : 19,
                height: compact ? 17 : 19,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D82F5),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.6),
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: compact ? 11 : 12.5,
                ),
              ),
            ],
            if (userEntry.isPro) ...[
              const SizedBox(width: 6),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 6 : 7,
                  vertical: compact ? 2 : 2.5,
                ),
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.amber,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 0.9,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40F59E0B),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      size: compact ? 10.5 : 11.5,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'PRO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 9 : 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        // Real Tier Badge + Level + Optional State + Exam Goal (aligned 2-column grid)
        SizedBox(height: compact ? 12 : 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final gapY = compact ? 5.0 : 6.0;
            final hasLevel = userEntry.level > 0;
            final hasState = userEntry.state.isNotEmpty;
            final cleanExam = examLabel?.trim() ?? '';
            final hasExam = cleanExam.isNotEmpty;

            Widget podItem({
              required IconData icon,
              required Gradient gradient,
              required Color color,
              required String label,
              required Color textColor,
              FontWeight fontWeight = FontWeight.w700,
              double? iconSize,
            }) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(1.4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.24),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: GlossyIconPod(
                      icon: icon,
                      gradient: gradient,
                      color: color,
                      size: compact ? 19 : 21,
                      iconSize: iconSize ?? (compact ? 11 : 12),
                      circle: true,
                      showShadow: false,
                    ),
                  ),
                  const SizedBox(width: 5.5),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 11.5 : 12.5,
                        fontWeight: fontWeight,
                        color: textColor,
                        height: 1.05,
                      ),
                    ),
                  ),
                ],
              );
            }

            final tierItem = podItem(
              icon: userEntry.badgeIcon,
              gradient: AppGlossyGradients.glossyFromColor(
                userEntry.badgeColor,
              ),
              color: userEntry.badgeColor,
              label: userEntry.badgeLabel,
              textColor: userEntry.badgeColor,
              fontWeight: FontWeight.w800,
            );
            final levelItem = hasLevel
                ? podItem(
                    icon: Icons.bolt_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: const Color(0xFF4F46E5),
                    label: 'Lv. ${userEntry.level}',
                    textColor: const Color(0xFF3730A3),
                    fontWeight: FontWeight.w800,
                    iconSize: compact ? 11.5 : 12.5,
                  )
                : null;
            final stateItem = hasState
                ? podItem(
                    icon: Icons.location_on_rounded,
                    gradient: AppGlossyGradients.blue,
                    color: const Color(0xFF2563EB),
                    label: userEntry.state,
                    textColor: AppGlossyColors.navyHeading.withValues(
                      alpha: 0.85,
                    ),
                  )
                : null;
            final examItem = hasExam
                ? podItem(
                    icon: Icons.school_rounded,
                    gradient: AppGlossyGradients.emerald,
                    color: const Color(0xFF059669),
                    label: cleanExam,
                    textColor: AppGlossyColors.navyHeading.withValues(
                      alpha: 0.85,
                    ),
                  )
                : null;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.48,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      tierItem,
                      if (examItem != null) ...[
                        SizedBox(height: gapY),
                        examItem,
                      ],
                    ],
                  ),
                ),
                if (levelItem != null || stateItem != null) ...[
                  SizedBox(width: compact ? 10 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ?levelItem,
                        if (levelItem != null && stateItem != null)
                          SizedBox(height: gapY),
                        ?stateItem,
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required String value,
    required String label,
    required Gradient gradient,
    required Color valueColor,
    required Color labelColor,
    required IconData icon,
    required Gradient iconGradient,
    required Color iconColor,
    required bool compact,
  }) {
    final podSize = compact ? 30.0 : 32.0;

    return Padding(
      padding: EdgeInsets.only(top: podSize * 0.42),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              6,
              podSize * 0.62,
              6,
              compact ? 9 : 11,
            ),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(compact ? 16 : 18),
              border: Border.all(color: Colors.white, width: 2.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E4C2CA8),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: compact ? 17 : 19,
                      fontWeight: FontWeight.w900,
                      color: valueColor,
                      letterSpacing: -0.4,
                      height: 1.05,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 10.5 : 11.5,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
              ],
            ),
          ),

          // Glossy icon pod overlapping top edge
          Positioned(
            top: -podSize * 0.42,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x282B125C),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: GlossyIconPod(
                icon: icon,
                gradient: iconGradient,
                color: iconColor,
                size: podSize - 4,
                iconSize: compact ? 14 : 15.5,
                circle: true,
                showShadow: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTERS
// =============================================================================

class _SmileyFallbackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.24, -0.40),
          radius: 0.85,
          colors: [Color(0xFF0EC46E), Color(0xFF009E52), Color(0xFF007A3D)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    final s = r / 59.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(s);
    canvas.drawCircle(
      Offset.zero,
      37,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 7.6,
    );
    final eyePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 5.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(-21, -8)
        ..quadraticBezierTo(-14.5, -17, -8, -8),
      eyePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(8, -8)
        ..quadraticBezierTo(14.5, -17, 21, -8),
      eyePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-22, 5)
        ..quadraticBezierTo(0, 29, 22, 5)
        ..close(),
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SmileyFallbackPainter oldDelegate) => false;
}

class _RankCardSurfacePainter extends CustomPainter {
  final double radius;

  const _RankCardSurfacePainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Pearlescent lavender-white base gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF7F2FF),
            Color(0xFFFFFFFF),
            Color(0xFFF6EFFF),
            Color(0xFFEEE2FF),
          ],
          stops: [0.0, 0.32, 0.68, 1.0],
        ).createShader(rect),
    );

    // 2. Right spotlight glow
    final spot = Rect.fromCenter(
      center: Offset(w * 0.92, h * 0.50),
      width: w * 0.56,
      height: h * 1.4,
    );
    canvas.drawOval(
      spot,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xF5FFFFFF), Color(0x73F8F2FF), Color(0x00FFFFFF)],
        ).createShader(spot),
    );

    // 3. Subtle diagonal white glass sheen
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.48, 0)
        ..cubicTo(w * 0.36, h * 0.36, w * 0.22, h * 0.62, 0, h * 0.80)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );

    // 4. Top-left purple & gold corner ribbon
    final goldCornerL = Path()
      ..moveTo(0, h * 0.50)
      ..cubicTo(w * 0.04, h * 0.46, w * 0.10, h * 0.36, w * 0.14, h * 0.22)
      ..cubicTo(w * 0.18, h * 0.10, w * 0.24, 0, w * 0.33, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      goldCornerL,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFAA00), Color(0xFFFFE135), Color(0xFFFF9900)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.34, h * 0.52)),
    );

    final purpleCornerL = Path()
      ..moveTo(0, h * 0.44)
      ..cubicTo(w * 0.04, h * 0.40, w * 0.09, h * 0.30, w * 0.13, h * 0.18)
      ..cubicTo(w * 0.17, h * 0.08, w * 0.23, 0, w * 0.30, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      purpleCornerL,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C1CF0), Color(0xFFA838FF), Color(0xFFC86EFF)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.30, h * 0.46)),
    );

    // 5. Bottom-right S-curve gold & purple corner ribbon
    final goldCornerR = Path()
      ..moveTo(w * 0.64, h)
      ..cubicTo(w * 0.74, h * 0.88, w * 0.84, h * 0.92, w * 0.92, h * 0.82)
      ..cubicTo(w * 0.96, h * 0.76, w * 0.98, h * 0.66, w, h * 0.58)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      goldCornerR,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFAA00), Color(0xFFFFE135), Color(0xFFFF9900)],
        ).createShader(Rect.fromLTWH(w * 0.64, h * 0.58, w * 0.36, h * 0.42)),
    );

    final purpleCornerR = Path()
      ..moveTo(w * 0.68, h)
      ..cubicTo(w * 0.76, h * 0.90, w * 0.85, h * 0.94, w * 0.93, h * 0.84)
      ..cubicTo(w * 0.97, h * 0.79, w * 0.99, h * 0.70, w, h * 0.63)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      purpleCornerR,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF8D24F5), Color(0xFF6B10DC), Color(0xFFA832F5)],
        ).createShader(Rect.fromLTWH(w * 0.68, h * 0.63, w * 0.32, h * 0.37)),
    );

    // 5b. Subtle glossy ambient bg design: arcs, faded dot matrix & sparkles
    final arcCenter = Offset(w * 0.92, h * 0.08);
    for (final spec in [
      (r: (w * 0.14).clamp(48.0, 92.0), a: 0.10),
      (r: (w * 0.23).clamp(80.0, 148.0), a: 0.065),
      (r: (w * 0.32).clamp(112.0, 206.0), a: 0.038),
    ]) {
      canvas.drawCircle(
        arcCenter,
        spec.r,
        Paint()
          ..color = const Color(0xFF7C3AED).withValues(alpha: spec.a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    // Soft silk aurora sweep across upper-right background
    final silkPath = Path()
      ..moveTo(w * 0.38, 0)
      ..cubicTo(w * 0.56, h * 0.24, w * 0.74, h * 0.12, w, h * 0.34)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(
      silkPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFFA855F7).withValues(alpha: 0.09),
            const Color(0xFFE879F9).withValues(alpha: 0.045),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(w * 0.38, 0, w * 0.62, h * 0.36)),
    );

    // Subtle faded 5x3 dot matrix in top-right margin
    const dCols = 5;
    const dRows = 3;
    const dSpacing = 9.0;
    final dStartX = w - 22 - (dCols - 1) * dSpacing;
    const dStartY = 16.0;
    for (var r = 0; r < dRows; r++) {
      for (var c = 0; c < dCols; c++) {
        final fx = (c + 1) / dCols;
        final fy = 1.0 - (r / (dRows + 0.5));
        final alpha = (0.18 * fx * fy).clamp(0.03, 0.18);
        canvas.drawCircle(
          Offset(dStartX + c * dSpacing, dStartY + r * dSpacing),
          1.35,
          Paint()..color = const Color(0xFF7C3AED).withValues(alpha: alpha),
        );
      }
    }

    // Crisp micro-diamond sparkles in open negative space
    void drawSparkle(Offset c, double s, Color color) {
      final p = Path()
        ..moveTo(c.dx, c.dy - s)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + s, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + s)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - s, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - s)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
    }

    drawSparkle(Offset(w * 0.62, h * 0.18), 4.2, const Color(0xFF9333EA).withValues(alpha: 0.18));
    drawSparkle(Offset(w * 0.72, h * 0.36), 2.8, const Color(0xFFE8148C).withValues(alpha: 0.18));
    drawSparkle(Offset(w * 0.34, h * 0.16), 3.0, const Color(0xFFF59E0B).withValues(alpha: 0.22));
    drawSparkle(Offset(w * 0.54, h * 0.44), 2.6, Colors.white.withValues(alpha: 0.78));

    // 6. Crisp white glass border rim matching all other glossy cards
    final outerFrame = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      outerFrame,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
    canvas.drawRRect(
      outerFrame.deflate(2.2),
      Paint()
        ..color = const Color(0xFFEFE8FF).withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _RankCardSurfacePainter oldDelegate) =>
      oldDelegate.radius != radius;
}

class _CrownedLaurelAvatarPainter extends CustomPainter {
  final String rankText;
  final bool drawBase;
  final bool drawSmiley;
  final bool drawOverlays;
  final bool drawGoldBezel;

  const _CrownedLaurelAvatarPainter({
    required this.rankText,
    this.drawBase = true,
    this.drawSmiley = true,
    this.drawOverlays = true,
    this.drawGoldBezel = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 220;
    canvas.save();
    canvas.scale(s);

    const cx = 110.0;
    const cy = 126.0;

    if (drawBase) {
      // 1. Symmetric circular golden laurels curving smoothly along tangent
      _drawLaurelSide(canvas, cx, cy, mirror: false);
      _drawLaurelSide(canvas, cx, cy, mirror: true);

      // 2. White & gold circular bezel
      canvas.drawCircle(
        const Offset(cx, cy + 4),
        74,
        Paint()
          ..color = const Color(0xFF2B125C).withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawCircle(const Offset(cx, cy), 74, Paint()..color = Colors.white);
      if (drawGoldBezel) {
        canvas.drawCircle(
          const Offset(cx, cy),
          70,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF6A8),
                Color(0xFFFFCC1A),
                Color(0xFFFFE878),
                Color(0xFFC97000),
              ],
            ).createShader(
              Rect.fromCircle(center: const Offset(cx, cy), radius: 70),
            ),
        );
      }
      canvas.drawCircle(const Offset(cx, cy), 63, Paint()..color = Colors.white);
    }

    if (drawSmiley) {
      canvas.drawCircle(
        const Offset(cx, cy),
        59,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.24, -0.40),
            radius: 0.85,
            colors: [Color(0xFF0EC46E), Color(0xFF009E52), Color(0xFF007A3D)],
          ).createShader(Rect.fromCircle(center: const Offset(cx, cy), radius: 59)),
      );

      // 3. Crisp white happy smiley face
      canvas.drawCircle(
        const Offset(cx, cy),
        37,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white
          ..strokeWidth = 7.6,
      );
      final eyePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 5.4
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(cx - 21, cy - 8)
          ..quadraticBezierTo(cx - 14.5, cy - 17, cx - 8, cy - 8),
        eyePaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(cx + 8, cy - 8)
          ..quadraticBezierTo(cx + 14.5, cy - 17, cx + 21, cy - 8),
        eyePaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(cx - 22, cy + 5)
          ..quadraticBezierTo(cx, cy + 29, cx + 22, cy + 5)
          ..close(),
        Paint()..color = Colors.white,
      );
    }

    if (!drawOverlays) {
      canvas.restore();
      return;
    }

    // 4. Folded purple #N swallowtail ribbon at bottom
    canvas.save();
    canvas.translate(cx, 198);
    canvas.drawPath(
      Path()
        ..moveTo(-66, 6)
        ..lineTo(-30, -4)
        ..lineTo(-30, 34)
        ..lineTo(-72, 42)
        ..lineTo(-56, 20)
        ..close(),
      Paint()..color = const Color(0xFF6B10DC),
    );
    canvas.drawPath(
      Path()
        ..moveTo(66, 6)
        ..lineTo(30, -4)
        ..lineTo(30, 34)
        ..lineTo(72, 42)
        ..lineTo(56, 20)
        ..close(),
      Paint()..color = const Color(0xFF6B10DC),
    );
    final ribbon = Path()
      ..moveTo(-48, -14)
      ..quadraticBezierTo(0, -22, 48, -14)
      ..lineTo(48, 25)
      ..quadraticBezierTo(0, 17, -48, 25)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB44CFF), Color(0xFF851CF0), Color(0xFF5B0EC4)],
        ).createShader(const Rect.fromLTRB(-50, -24, 50, 26)),
    );
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFF0D2FF)
        ..strokeWidth = 1.6,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: rankText,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 + 4));
    canvas.restore();

    canvas.restore();
  }

  void _drawLaurelSide(
    Canvas canvas,
    double cx,
    double cy, {
    required bool mirror,
  }) {
    const r = 88.0;
    const startDeg = 136.0;
    const endDeg = 204.0;

    canvas.save();
    if (mirror) {
      canvas.translate(cx * 2, 0);
      canvas.scale(-1, 1);
    }

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      startDeg * math.pi / 180,
      (endDeg - startDeg) * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFC97400)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    final leaf = Path()
      ..moveTo(0, 0)
      ..cubicTo(-5.2, -7, -4.5, -15, 0, -21)
      ..cubicTo(4.5, -15, 5.2, -7, 0, 0)
      ..close();
    final outerShader = const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [Color(0xFFD97A00), Color(0xFFFFC314), Color(0xFFFFE852)],
    ).createShader(const Rect.fromLTRB(-6, -22, 6, 1));
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFB85C00)
      ..strokeWidth = 0.5;

    const leafCount = 6;
    for (int i = 0; i < leafCount; i++) {
      final t = i / (leafCount - 1);
      final theta = (startDeg + (endDeg - startDeg) * t) * math.pi / 180;
      final pt = Offset(cx + math.cos(theta) * r, cy + math.sin(theta) * r);
      final tangentRot = theta + math.pi;
      final sc = 0.86 + math.sin(t * math.pi) * 0.24;

      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      canvas.rotate(tangentRot - 0.56);
      canvas.scale(sc);
      canvas.drawPath(leaf, Paint()..shader = outerShader);
      canvas.drawPath(leaf, strokePaint);
      canvas.restore();

      if (i < leafCount - 1) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(tangentRot + 0.56);
        canvas.scale(sc * 0.82);
        canvas.drawPath(leaf, Paint()..color = const Color(0xFFFFCF18));
        canvas.restore();
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrownedLaurelAvatarPainter oldDelegate) =>
      oldDelegate.rankText != rankText ||
      oldDelegate.drawBase != drawBase ||
      oldDelegate.drawSmiley != drawSmiley ||
      oldDelegate.drawOverlays != drawOverlays ||
      oldDelegate.drawGoldBezel != drawGoldBezel;
}
