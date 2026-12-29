import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../buttons/app_view_all_button.dart';

/// Data model passed into [BattleTopPlayersPanel] for each ranked player card.
class BattleTopPlayerItem {
  final int rank;
  final String name;
  final int coins;
  final String? avatarUrl;
  final VoidCallback? onTap;

  const BattleTopPlayerItem({
    required this.rank,
    required this.name,
    required this.coins,
    this.avatarUrl,
    this.onTap,
  });
}

/// Data model passed into [BattleDailyMissionsPanel] for each mission card.
class BattleDailyMissionItem {
  final String title;
  final int currentProgress;
  final int targetProgress;
  final int rewardCoins;
  final IconData icon;
  final bool isClaimed;
  final VoidCallback? onClaim;

  const BattleDailyMissionItem({
    required this.title,
    required this.currentProgress,
    required this.targetProgress,
    required this.rewardCoins,
    required this.icon,
    this.isClaimed = false,
    this.onClaim,
  });
}

/// Pure-Flutter glossy esports Top Players panel matching the frosted
/// pearlescent 4-card crown & swallowtail ribbon redesign.
class BattleTopPlayersPanel extends StatelessWidget {
  final List<BattleTopPlayerItem> players;
  final VoidCallback? onViewAll;

  const BattleTopPlayersPanel({
    super.key,
    required this.players,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final visible = players.take(4).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B7C56D9),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Soft frosted pearlescent glass shell + diagonal silk wave + confetti
            const Positioned.fill(
              child: CustomPaint(painter: _TopPlayersShellPainter()),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header: Standard 30x30 Glossy Icon Pod + Top Players + View All pill
                  Row(
                    children: [
                      const GlossyIconPod(
                        icon: Icons.emoji_events_rounded,
                        gradient: AppGlossyGradients.amber,
                        color: Color(0xFFF59E0B),
                        size: 30,
                        iconSize: 17,
                        radius: 9,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Top Players',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0E1330),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      if (onViewAll != null) ...[
                        const SizedBox(width: 8),
                        AppViewAllButton(onTap: onViewAll!),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Responsive 1x4 row (wide) or 2x2 grid (mobile)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 560;
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int i = 0; i < visible.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(
                                child: _TopPlayerCrownCard(player: visible[i]),
                              ),
                            ],
                          ],
                        );
                      }

                      return Column(
                        children: [
                          for (int i = 0; i < visible.length; i += 2) ...[
                            if (i > 0) const SizedBox(height: 32),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child:
                                      _TopPlayerCrownCard(player: visible[i]),
                                ),
                                const SizedBox(width: 12),
                                if (i + 1 < visible.length)
                                  Expanded(
                                    child: _TopPlayerCrownCard(
                                      player: visible[i + 1],
                                    ),
                                  )
                                else
                                  const Spacer(),
                              ],
                            ),
                          ],
                        ],
                      );
                    },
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

class _TopPlayerCrownCard extends StatefulWidget {
  final BattleTopPlayerItem player;

  const _TopPlayerCrownCard({required this.player});

  @override
  State<_TopPlayerCrownCard> createState() => _TopPlayerCrownCardState();
}

class _TopPlayerCrownCardState extends State<_TopPlayerCrownCard> {
  bool _hovered = false;

  _PlayerCardTheme _themeForRank(int rank) {
    switch (rank) {
      case 1:
        return const _PlayerCardTheme(
          outerTop: Color(0xFFFFDC38),
          outerMid: Color(0xFFFFB800),
          outerBot: Color(0xFFE68A00),
          innerTop: Color(0xFFFFDE42),
          innerMid: Color(0xFFFFF4AD),
          innerBot: Color(0xFFFFE66B),
          avTop: Color(0xFFFFFCE0),
          avBot: Color(0xFFFFDF7A),
          avBorder: Color(0xFFE68A00),
          avText: Color(0xFF78350F),
          crownTop: Color(0xFFFFF89E),
          crownBot: Color(0xFFBF6000),
          crownStroke: Color(0xFFB85C00),
          crownGem: Color(0xFFFF3355),
          ribbonTop: Color(0xFFFFB703),
          ribbonBot: Color(0xFFD97706),
          ribbonStroke: Color(0xFFB45309),
          tailTop: Color(0xFFFF4D1A),
          tailBot: Color(0xFFB81B00),
          rankText: Colors.white,
          hasLaurels: true,
        );
      case 2:
        return const _PlayerCardTheme(
          outerTop: Color(0xFF87C0FF),
          outerMid: Color(0xFF5C9EFF),
          outerBot: Color(0xFF3A72E8),
          innerTop: Color(0xFF96CCFF),
          innerMid: Color(0xFFE6F2FF),
          innerBot: Color(0xFFCCE2FF),
          avTop: Color(0xFFF2F8FF),
          avBot: Color(0xFFB9DBFF),
          avBorder: Color(0xFF3A72E8),
          avText: Color(0xFF1E3A8A),
          crownTop: Color(0xFFFFFFFF),
          crownBot: Color(0xFF6075A3),
          crownStroke: Color(0xFF52658C),
          crownGem: Color(0xFF60A5FA),
          ribbonTop: Color(0xFF3B82F6),
          ribbonBot: Color(0xFF1D4ED8),
          ribbonStroke: Color(0xFF1E40AF),
          tailTop: Color(0xFF2563EB),
          tailBot: Color(0xFF172554),
          rankText: Colors.white,
          hasLaurels: false,
        );
      case 3:
        return const _PlayerCardTheme(
          outerTop: Color(0xFFF2A07E),
          outerMid: Color(0xFFDC754E),
          outerBot: Color(0xFFB5512C),
          innerTop: Color(0xFFF4B398),
          innerMid: Color(0xFFFFF0E8),
          innerBot: Color(0xFFFBD2C0),
          avTop: Color(0xFFFFF6F0),
          avBot: Color(0xFFF6C8AE),
          avBorder: Color(0xFFB5512C),
          avText: Color(0xFF7C2D12),
          crownTop: Color(0xFFFFE0BE),
          crownBot: Color(0xFF87340E),
          crownStroke: Color(0xFF80340E),
          crownGem: Color(0xFFFDE047),
          ribbonTop: Color(0xFFEA7A44),
          ribbonBot: Color(0xFF9A3412),
          ribbonStroke: Color(0xFF7C2D12),
          tailTop: Color(0xFFD46032),
          tailBot: Color(0xFF7A260A),
          rankText: Colors.white,
          hasLaurels: false,
        );
      default:
        return const _PlayerCardTheme(
          outerTop: Color(0xFFCA92FF),
          outerMid: Color(0xFF9E52F5),
          outerBot: Color(0xFF7425D4),
          innerTop: Color(0xFFD6ADFF),
          innerMid: Color(0xFFF8F2FF),
          innerBot: Color(0xFFE9D4FF),
          avTop: Color(0xFFFAF5FF),
          avBot: Color(0xFFDCC4FF),
          avBorder: Color(0xFF7C3AED),
          avText: Color(0xFF4C1D95),
          crownTop: Color(0xFFF6D6FF),
          crownBot: Color(0xFF530CA3),
          crownStroke: Color(0xFF520EA6),
          crownGem: Color(0xFFF472B6),
          ribbonTop: Color(0xFFA855F7),
          ribbonBot: Color(0xFF6B21A8),
          ribbonStroke: Color(0xFF581C87),
          tailTop: Color(0xFF9333EA),
          tailBot: Color(0xFF450A75),
          rankText: Colors.white,
          hasLaurels: false,
        );
    }
  }

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatCoins(int val) {
    return val.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final t = _themeForRank(player.rank);
    final cleanUrl = player.avatarUrl?.trim();
    final hasPhoto = cleanUrl != null && cleanUrl.isNotEmpty;
    final isInteractive = player.onTap != null;

    final Widget initialsFallback = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.35),
              radius: 0.9,
              colors: [t.avTop, t.avBot],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            _initials(player.name),
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: t.avText,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const Positioned.fill(
          child: GlossySheenOverlay(
            heightFraction: 0.48,
            opacity: 0.48,
          ),
        ),
      ],
    );

    return MouseRegion(
      cursor: isInteractive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: isInteractive ? (_) => setState(() => _hovered = true) : null,
      onExit: isInteractive ? (_) => setState(() => _hovered = false) : null,
      child: AnimatedScale(
        scale: _hovered ? 1.028 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Outer Double-Rimmed Glossy Card Shell (equal full width across all 4 cards!)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [t.outerTop, t.outerMid, t.outerBot],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: t.outerBot.withValues(
                      alpha: _hovered ? 0.42 : (t.hasLaurels ? 0.34 : 0.24),
                    ),
                    blurRadius: _hovered ? 18 : 14,
                    offset: const Offset(0, 6),
                  ),
                  const BoxShadow(
                    color: Color(0x141E1B4B),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(4.5),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(15.5),
                child: InkWell(
                  onTap: player.onTap,
                  borderRadius: BorderRadius.circular(15.5),
                  hoverColor: Colors.white.withValues(alpha: 0.12),
                  splashColor: Colors.white.withValues(alpha: 0.24),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [t.innerTop, t.innerMid, t.innerBot],
                      ),
                      borderRadius: BorderRadius.circular(15.5),
                      border: Border.all(color: Colors.white, width: 1.6),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Softbox curved glossy top highlight
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 54,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.72),
                                      Colors.white.withValues(alpha: 0.16),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                    stops: const [0.0, 0.55, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Subtle radial spotlight behind avatar (stronger golden halo on #1)
                          Positioned(
                            top: 4,
                            child: IgnorePointer(
                              child: Container(
                                width: t.hasLaurels ? 132 : 108,
                                height: t.hasLaurels ? 108 : 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white.withValues(
                                        alpha: t.hasLaurels ? 0.65 : 0.42,
                                      ),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Subtle corner 4-point sparkles inside card
                          Positioned(
                            top: 14,
                            right: 14,
                            child: IgnorePointer(
                              child: CustomPaint(
                                size: Size.square(t.hasLaurels ? 13 : 10),
                                painter: _CardSparklePainter(
                                  color: Colors.white.withValues(
                                    alpha: t.hasLaurels ? 0.92 : 0.72,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 30,
                            left: 14,
                            child: IgnorePointer(
                              child: CustomPaint(
                                size: Size.square(t.hasLaurels ? 9 : 7),
                                painter: _CardSparklePainter(
                                  color: Colors.white.withValues(
                                    alpha: t.hasLaurels ? 0.80 : 0.58,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 22, 8, 26),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Double-rimmed Glossy Avatar matched to Card Color
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          t.outerTop,
                                          t.avBorder,
                                          t.outerBot,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: t.avBorder.withValues(
                                            alpha: t.hasLaurels ? 0.45 : 0.34,
                                          ),
                                          blurRadius: t.hasLaurels ? 14 : 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(2.8),
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      padding: const EdgeInsets.all(2.0),
                                      child: ClipOval(
                                        child: hasPhoto
                                            ? Image.network(
                                                cleanUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) =>
                                                    initialsFallback,
                                              )
                                            : initialsFallback,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Player Name
                                  Text(
                                    player.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0E1330),
                                      letterSpacing: -0.25,
                                    ),
                                  ),
                                  const SizedBox(height: 7),

                                  // Frosted Porcelain Coin Score Pill
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        4,
                                        3,
                                        10,
                                        3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFFFFFFF),
                                            Color(0xFFF6F8FF),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.4,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: t.outerBot.withValues(
                                              alpha: 0.18,
                                            ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(
                                            width: 19,
                                            height: 19,
                                            child: CustomPaint(
                                              painter:
                                                  _SingleGoldCoinPainter(),
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            _formatCoins(player.coins),
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F173D),
                                              letterSpacing: -0.2,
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Perched 3D Crown right above card top edge
            Positioned(
              top: -19,
              child: IgnorePointer(
                child: SizedBox(
                  width: 58,
                  height: 33,
                  child: CustomPaint(
                    painter: _ThemedCrownPainter(
                      topColor: t.crownTop,
                      botColor: t.crownBot,
                      strokeColor: t.crownStroke,
                      gemColor: t.crownGem,
                    ),
                  ),
                ),
              ),
            ),

            // Overlapping Swallowtail Rank Ribbon Banner (#1, #2, #3, #4)
            Positioned(
              bottom: 0,
              child: IgnorePointer(
                child: SizedBox(
                  width: 92,
                  height: 42,
                  child: CustomPaint(
                    painter: _RankRibbonPainter(
                      rank: player.rank,
                      ribbonTop: t.ribbonTop,
                      ribbonBot: t.ribbonBot,
                      ribbonStroke: t.ribbonStroke,
                      tailTop: t.tailTop,
                      tailBot: t.tailBot,
                      textColor: t.rankText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSparklePainter extends CustomPainter {
  final Color color;

  const _CardSparklePainter({required this.color});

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

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CardSparklePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Pure-Flutter glossy esports Daily Battle Mission panel matching the deep
/// royal purple curved header, 3D target+dart emblem, pastel 2x2 mission cards,
/// glossy squircle icons, and tall right-side 3D dual-coin reward tiles.
class BattleDailyMissionsPanel extends StatelessWidget {
  final List<BattleDailyMissionItem> missions;
  final VoidCallback? onViewAll;

  const BattleDailyMissionsPanel({
    super.key,
    required this.missions,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final visible = missions.take(4).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x387038D9),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Deep royal purple curved header + pastel lavender bed + bottom silk waves
            const Positioned.fill(
              child: CustomPaint(painter: _MissionPanelShellPainter()),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header: 3D Target+Dart + Daily Battle Mission + View All pill
                  Row(
                    children: [
                      const SizedBox(
                        width: 48,
                        height: 48,
                        child: CustomPaint(
                          painter: _TargetDartHeaderPainter(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Daily Battle ',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.4,
                              shadows: [
                                Shadow(
                                  color: Color(0x551C054A),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            children: [
                              TextSpan(
                                text: 'Mission',
                                style: TextStyle(color: Color(0xFFFFE226)),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2x2 grid (tablet/desktop >= 520px) or 1-column stack (mobile)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 520;
                      if (isWide) {
                        return Column(
                          children: [
                            for (int i = 0; i < visible.length; i += 2) ...[
                              if (i > 0) const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _GlossyMissionCard(
                                      item: visible[i],
                                      paletteIndex: i,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if (i + 1 < visible.length)
                                    Expanded(
                                      child: _GlossyMissionCard(
                                        item: visible[i + 1],
                                        paletteIndex: i + 1,
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                ],
                              ),
                            ],
                          ],
                        );
                      }

                      return Column(
                        children: [
                          for (int i = 0; i < visible.length; i++) ...[
                            if (i > 0) const SizedBox(height: 10),
                            _GlossyMissionCard(
                              item: visible[i],
                              paletteIndex: i,
                            ),
                          ],
                        ],
                      );
                    },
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

class _GlossyMissionCard extends StatelessWidget {
  final BattleDailyMissionItem item;
  final int paletteIndex;

  const _GlossyMissionCard({
    required this.item,
    required this.paletteIndex,
  });

  _MissionTheme _themeForIndex(int idx) {
    const themes = [
      _MissionTheme(
        bgStart: Color(0xFFF5FAFF),
        bgMid: Color(0xFFE4F2FF),
        bgEnd: Color(0xFFCEE6FF),
        sqTop: Color(0xFF38A6FF),
        sqMid: Color(0xFF0A65EE),
        sqBot: Color(0xFF0036B0),
        track: Color(0xFFCFE0F5),
        fillStart: Color(0xFF229DFF),
        fillEnd: Color(0xFF0052E0),
        tileStroke: Color(0xFF80CCFF),
      ),
      _MissionTheme(
        bgStart: Color(0xFFFFF8F5),
        bgMid: Color(0xFFFFEDF4),
        bgEnd: Color(0xFFFFE0D6),
        sqTop: Color(0xFFFFDC38),
        sqMid: Color(0xFFFF8A08),
        sqBot: Color(0xFFC93E00),
        track: Color(0xFFEBD9D6),
        fillStart: Color(0xFFFFB814),
        fillEnd: Color(0xFFE64B00),
        tileStroke: Color(0xFFFFE580),
      ),
      _MissionTheme(
        bgStart: Color(0xFFF2FFF5),
        bgMid: Color(0xFFDAFAE1),
        bgEnd: Color(0xFFBFF2CA),
        sqTop: Color(0xFF6EF24E),
        sqMid: Color(0xFF19AE26),
        sqBot: Color(0xFF056C13),
        track: Color(0xFFCCE6D2),
        fillStart: Color(0xFF40E042),
        fillEnd: Color(0xFF0B8A22),
        tileStroke: Color(0xFFA4FF94),
      ),
      _MissionTheme(
        bgStart: Color(0xFFFCF5FF),
        bgMid: Color(0xFFF1E0FF),
        bgEnd: Color(0xFFE5CCFF),
        sqTop: Color(0xFFCE6AFF),
        sqMid: Color(0xFF8B1EF0),
        sqBot: Color(0xFF4E06AB),
        track: Color(0xFFDDCAEC),
        fillStart: Color(0xFFC354FF),
        fillEnd: Color(0xFF6E0CD4),
        tileStroke: Color(0xFFE8A8FF),
      ),
    ];
    return themes[idx % themes.length];
  }

  @override
  Widget build(BuildContext context) {
    final t = _themeForIndex(paletteIndex);
    final clamped = item.currentProgress.clamp(0, item.targetProgress);
    final ratio = item.targetProgress > 0
        ? (clamped / item.targetProgress).clamp(0.0, 1.0)
        : 0.0;
    final canClaim =
        item.currentProgress >= item.targetProgress && !item.isClaimed;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.bgStart, t.bgMid, t.bgEnd],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24311A6E),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            // Soft top glass sheen
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 36,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.62),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 11, 10, 11),
              child: Row(
                children: [
                  // Left 3D Glossy Squircle Icon Box
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [t.sqTop, t.sqMid, t.sqBot],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.58),
                        width: 1.4,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x301E293B),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.5),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 22,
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
                          Icon(item.icon, color: Colors.white, size: 25),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Middle Column: Title + Progress Fraction + Glossy Bar
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0E173A),
                            letterSpacing: -0.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$clamped/${item.targetProgress}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF162044),
                          ),
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            height: 9.5,
                            decoration: BoxDecoration(
                              color: t.track,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.72),
                                width: 0.8,
                              ),
                            ),
                            alignment: Alignment.centerLeft,
                            child: ratio > 0
                                ? FractionallySizedBox(
                                    widthFactor: ratio,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: canClaim
                                              ? const [
                                                  Color(0xFF6CE824),
                                                  Color(0xFF19960B),
                                                ]
                                              : [t.fillStart, t.fillEnd],
                                        ),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Align(
                                        alignment: Alignment.topCenter,
                                        child: Container(
                                          height: 2.5,
                                          margin: const EdgeInsets.fromLTRB(
                                            3,
                                            1.5,
                                            3,
                                            0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.48),
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Right Column: Tall Glossy 3D Vertical Coin Reward Tile
                  GestureDetector(
                    onTap: canClaim ? item.onClaim : null,
                    child: Container(
                      width: 64,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: item.isClaimed
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFF4FFF8),
                                  Color(0xFFDCFCE7),
                                  Color(0xFFBBF7D0),
                                ],
                              )
                            : (canClaim
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF6CE824),
                                      Color(0xFF19960B),
                                    ],
                                  )
                                : LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [t.sqTop, t.sqMid, t.sqBot],
                                  )),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: item.isClaimed
                              ? const Color(0xFF16A34A).withValues(alpha: 0.42)
                              : (canClaim ? Colors.white : t.tileStroke),
                          width: 1.4,
                        ),
                        boxShadow: item.isClaimed
                            ? const [
                                BoxShadow(
                                  color: Color(0x1E16A34A),
                                  blurRadius: 7,
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : const [
                                BoxShadow(
                                  color: Color(0x361E1B4B),
                                  blurRadius: 8,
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
                              height: 30,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(
                                        alpha: item.isClaimed ? 0.65 : 0.34,
                                      ),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (item.isClaimed)
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF4ADE80),
                                          Color(0xFF16A34A),
                                          Color(0xFF15803D),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x3816A34A),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Claimed',
                                    style: TextStyle(
                                      color: Color(0xFF047857),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.1,
                                      height: 1.05,
                                    ),
                                  ),
                                  Text(
                                    '+${item.rewardCoins}',
                                    style: const TextStyle(
                                      color: Color(0xFF15803D),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 34,
                                    height: 24,
                                    child: CustomPaint(
                                      painter: _DualTiltedCoinsPainter(),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    canClaim
                                        ? 'Claim'
                                        : '+${item.rewardCoins}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.3,
                                      height: 1.05,
                                    ),
                                  ),
                                  Text(
                                    canClaim ? '+${item.rewardCoins}' : 'Coins',
                                    style: TextStyle(
                                      color: Colors.white
                                          .withValues(alpha: 0.94),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                          ],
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
    );
  }
}

// =============================================================================
// Theme Helper Structs
// =============================================================================
class _PlayerCardTheme {
  final Color outerTop, outerMid, outerBot;
  final Color innerTop, innerMid, innerBot;
  final Color avTop, avBot, avBorder, avText;
  final Color crownTop, crownBot, crownStroke, crownGem;
  final Color ribbonTop, ribbonBot, ribbonStroke;
  final Color tailTop, tailBot, rankText;
  final bool hasLaurels;

  const _PlayerCardTheme({
    required this.outerTop,
    required this.outerMid,
    required this.outerBot,
    required this.innerTop,
    required this.innerMid,
    required this.innerBot,
    required this.avTop,
    required this.avBot,
    required this.avBorder,
    required this.avText,
    required this.crownTop,
    required this.crownBot,
    required this.crownStroke,
    required this.crownGem,
    required this.ribbonTop,
    required this.ribbonBot,
    required this.ribbonStroke,
    required this.tailTop,
    required this.tailBot,
    required this.rankText,
    required this.hasLaurels,
  });
}

class _MissionTheme {
  final Color bgStart, bgMid, bgEnd;
  final Color sqTop, sqMid, sqBot;
  final Color track, fillStart, fillEnd, tileStroke;

  const _MissionTheme({
    required this.bgStart,
    required this.bgMid,
    required this.bgEnd,
    required this.sqTop,
    required this.sqMid,
    required this.sqBot,
    required this.track,
    required this.fillStart,
    required this.fillEnd,
    required this.tileStroke,
  });
}

// =============================================================================
// Pure Vector Painters
// =============================================================================
class _TopPlayersShellPainter extends CustomPainter {
  const _TopPlayersShellPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(28));

    // Frosted pearlescent background
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF9F5FF),
            Color(0xFFFFFFFF),
            Color(0xFFFDF0FA),
            Color(0xFFF0ECFF),
          ],
          stops: [0.0, 0.42, 0.76, 1.0],
        ).createShader(rect),
    );

    // Top-right blush pink radial glow
    canvas.drawCircle(
      Offset(w * 0.84, h * 0.18),
      w * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFD9F5).withValues(alpha: 0.58),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(w * 0.84, h * 0.18), radius: w * 0.45),
        ),
    );

    // Bottom-left soft lavender glow
    canvas.drawCircle(
      Offset(w * 0.14, h * 0.88),
      w * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF3E8FF).withValues(alpha: 0.65),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(w * 0.14, h * 0.88), radius: w * 0.48),
        ),
    );

    // Silky diagonal light waves
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.76, 0)
        ..cubicTo(w * 0.6, h * 0.36, w * 0.38, h * 0.56, 0, h * 0.72)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.52),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h)
        ..cubicTo(w * 0.66, h * 0.74, w * 0.82, h * 0.58, w, h * 0.52)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFFF2EBFF).withValues(alpha: 0.52),
    );

    // Subtle festive confetti dots
    canvas.drawCircle(
      Offset(w * 0.46, 54),
      2.6,
      Paint()..color = const Color(0xFFF43F5E).withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(w * 0.60, 44),
      2.4,
      Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      Offset(w * 0.70, 56),
      2.2,
      Paint()..color = const Color(0xFF22C55E).withValues(alpha: 0.7),
    );
    canvas.drawCircle(
      Offset(w * 0.32, 60),
      2.2,
      Paint()..color = const Color(0xFFEC4899).withValues(alpha: 0.6),
    );

    // Crisp white glass border rim
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
    canvas.drawRRect(
      rrect.deflate(2.2),
      Paint()
        ..color = const Color(0xFFEFE8FF).withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _TopPlayersShellPainter oldDelegate) => false;
}

class _MissionPanelShellPainter extends CustomPainter {
  const _MissionPanelShellPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(28));

    // Soft pastel lavender bed
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(0.1, -1.0),
          end: Alignment(0.9, 1.0),
          colors: [
            Color(0xFFEBE0FF),
            Color(0xFFF7F2FF),
            Color(0xFFFFFFFF),
            Color(0xFFECE0FF),
          ],
          stops: [0.0, 0.35, 0.72, 1.0],
        ).createShader(rect),
    );

    // Deep royal purple sweeping curved header
    final headerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, 66)
      ..cubicTo(w * 0.85, 64, w * 0.72, 58, w * 0.60, 74)
      ..cubicTo(w * 0.44, 94, w * 0.18, 90, 0, 88)
      ..close();
    canvas.drawPath(
      headerPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF5A08CC),
            Color(0xFF32017D),
            Color(0xFF6E0EE0),
            Color(0xFF9C24F5),
          ],
          stops: [0.0, 0.38, 0.74, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, 96)),
    );

    // Orchid curved glow behind View All
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50, 86)
        ..cubicTo(w * 0.66, 38, w * 0.82, 10, w, 0)
        ..lineTo(w, 66)
        ..cubicTo(w * 0.82, 62, w * 0.66, 70, w * 0.50, 86)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFC084FC).withValues(alpha: 0.45),
            const Color(0xFF8B2CF5).withValues(alpha: 0.52),
          ],
        ).createShader(Rect.fromLTWH(w * 0.5, 0, w * 0.5, 86)),
    );

    // Neon pink-white rim line tracing bottom of curved header
    canvas.drawPath(
      Path()
        ..moveTo(0, 85)
        ..cubicTo(w * 0.18, 88, w * 0.44, 92, w * 0.60, 72)
        ..cubicTo(w * 0.72, 58, w * 0.86, 64, w, 66),
      Paint()
        ..color = const Color(0xFFF0ABFC).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Bottom sweeping golden yellow & hot magenta-purple silk waves
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 22)
        ..cubicTo(w * 0.15, h - 6, w * 0.30, h, w * 0.48, h)
        ..lineTo(0, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFFFE14D), Color(0xFFFACC15)],
        ).createShader(Rect.fromLTWH(0, h - 22, w * 0.48, 22)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h)
        ..cubicTo(w * 0.72, h - 2, w * 0.86, h - 8, w, h - 22)
        ..lineTo(w, h)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFACC15), Color(0xFFFFE14D), Color(0xFFF97316)],
        ).createShader(Rect.fromLTWH(w * 0.52, h - 22, w * 0.48, 22)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 13)
        ..cubicTo(w * 0.18, h - 1, w * 0.34, h - 3, w * 0.50, h)
        ..lineTo(0, h)
        ..close(),
      Paint()
        ..color = const Color(0xFF9333EA).withValues(alpha: 0.78),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50, h)
        ..cubicTo(w * 0.68, h - 3, w * 0.84, h - 1, w, h - 13)
        ..lineTo(w, h)
        ..close(),
      Paint()
        ..color = const Color(0xFFEC4899).withValues(alpha: 0.74),
    );

    // Outer neon orchid / white double glass rim
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE9C8FF),
            Colors.white,
            Color(0xFFE0BAFF),
            Colors.white,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
    canvas.drawRRect(
      rrect.deflate(2.2),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _MissionPanelShellPainter oldDelegate) => false;
}

class _TargetDartHeaderPainter extends CustomPainter {
  const _TargetDartHeaderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2 - 2;
    final cy = size.height / 2 + 2;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(0.5);

    // Outer thickness
    canvas.drawCircle(
      const Offset(4, 3),
      38,
      Paint()..color = const Color(0xFF7A0009),
    );
    // Concentric red/white bullseye rings
    canvas.drawCircle(
      Offset.zero,
      38,
      Paint()..color = const Color(0xFFEA0712),
    );
    canvas.drawCircle(Offset.zero, 29, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset.zero,
      20.5,
      Paint()..color = const Color(0xFFEA0712),
    );
    canvas.drawCircle(Offset.zero, 12.2, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset.zero,
      6.2,
      Paint()..color = const Color(0xFFE80812),
    );

    // Dart shaft & feathers
    canvas.drawLine(
      const Offset(0, 0),
      const Offset(34, -34),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(1, -1),
      const Offset(33, -33),
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(18, -18)
        ..lineTo(19, -38)
        ..lineTo(29, -46)
        ..lineTo(28, -28)
        ..close(),
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawPath(
      Path()
        ..moveTo(18, -18)
        ..lineTo(38, -19)
        ..lineTo(46, -29)
        ..lineTo(28, -28)
        ..close(),
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TargetDartHeaderPainter oldDelegate) => false;
}

class _ThemedCrownPainter extends CustomPainter {
  final Color topColor, botColor, strokeColor, gemColor;

  const _ThemedCrownPainter({
    required this.topColor,
    required this.botColor,
    required this.strokeColor,
    required this.gemColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 4;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(0.56);

    final body = Path()
      ..moveTo(-28, 15)
      ..lineTo(-37, -14)
      ..lineTo(-13, 2)
      ..lineTo(0, -24)
      ..lineTo(13, 2)
      ..lineTo(37, -14)
      ..lineTo(28, 15)
      ..quadraticBezierTo(0, 21, -28, 15)
      ..close();

    canvas.drawPath(
      body.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x362C144A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, botColor],
        ).createShader(const Rect.fromLTWH(-37, -24, 74, 42)),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    // Specular left facet
    canvas.drawPath(
      Path()
        ..moveTo(-28, 15)
        ..lineTo(-37, -14)
        ..lineTo(-13, 2)
        ..lineTo(0, -24)
        ..lineTo(0, 17)
        ..quadraticBezierTo(-14, 17, -28, 15)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    // Tip pearls
    for (final p in const [(-37.0, -15.0, 4.5), (0.0, -25.0, 5.4), (37.0, -15.0, 4.5)]) {
      canvas.drawCircle(
        Offset(p.$1, p.$2),
        p.$3,
        Paint()..color = topColor,
      );
      canvas.drawCircle(
        Offset(p.$1, p.$2),
        p.$3,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    // Center diamond gem
    canvas.drawPath(
      Path()
        ..moveTo(0, -6)
        ..lineTo(4.6, 0)
        ..lineTo(0, 6)
        ..lineTo(-4.6, 0)
        ..close(),
      Paint()..color = gemColor,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThemedCrownPainter oldDelegate) =>
      oldDelegate.topColor != topColor || oldDelegate.botColor != botColor;
}

class _RankRibbonPainter extends CustomPainter {
  final int rank;
  final Color ribbonTop, ribbonBot, ribbonStroke;
  final Color tailTop, tailBot, textColor;

  const _RankRibbonPainter({
    required this.rank,
    required this.ribbonTop,
    required this.ribbonBot,
    required this.ribbonStroke,
    required this.tailTop,
    required this.tailBot,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 14.0;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(0.62);

    final tailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tailTop, tailBot],
      ).createShader(const Rect.fromLTWH(-60, 8, 120, 40));

    // Swallowtail ribbons fanning downward
    canvas.drawPath(
      Path()
        ..moveTo(-26, 8)
        ..lineTo(-58, 42)
        ..lineTo(-32, 37)
        ..lineTo(-20, 46)
        ..lineTo(-4, 12)
        ..close(),
      tailPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(26, 8)
        ..lineTo(58, 42)
        ..lineTo(32, 37)
        ..lineTo(20, 46)
        ..lineTo(4, 12)
        ..close(),
      tailPaint,
    );

    // Front arched ribbon pill
    final banner = Path()
      ..moveTo(-56, -15)
      ..quadraticBezierTo(0, -23, 56, -15)
      ..cubicTo(63, -5, 63, 10, 56, 20)
      ..quadraticBezierTo(0, 12, -56, 20)
      ..cubicTo(-63, 10, -63, -5, -56, -15)
      ..close();

    canvas.drawPath(
      banner.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x381E1B4B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      banner,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ribbonTop, ribbonBot],
        ).createShader(const Rect.fromLTWH(-63, -23, 126, 44)),
    );
    canvas.drawPath(
      banner,
      Paint()
        ..color = ribbonStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Specular crest highlight
    canvas.drawPath(
      Path()
        ..moveTo(-48, -11)
        ..quadraticBezierTo(0, -18, 48, -11),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Rank text (#1, #2, #3, #4)
    final tp = TextPainter(
      text: TextSpan(
        text: '#$rank',
        style: TextStyle(
          color: textColor,
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
          shadows: const [
            Shadow(
              color: Color(0x66000000),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 + 1));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RankRibbonPainter oldDelegate) =>
      oldDelegate.rank != rank ||
      oldDelegate.ribbonTop != ribbonTop ||
      oldDelegate.textColor != textColor;
}

class _SingleGoldCoinPainter extends CustomPainter {
  const _SingleGoldCoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - 0.5;
    final c = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      c.translate(0, r * 0.14),
      r,
      Paint()..color = const Color(0xFFA85200),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF89E), Color(0xFFF5A500), Color(0xFFBF6000)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r * 0.76,
      Paint()
        ..color = const Color(0xFFFFCA14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      c,
      r * 0.76,
      Paint()
        ..color = const Color(0xFFCC6C00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: const Color(0xFF9E4400),
          fontSize: r * 1.15,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2 + 0.3));
  }

  @override
  bool shouldRepaint(covariant _SingleGoldCoinPainter oldDelegate) => false;
}

/// Reusable 3D dual tilted gold coins icon shared across mission & reward tiles.
class DualTiltedCoinsIcon extends StatelessWidget {
  final double width;
  final double height;

  const DualTiltedCoinsIcon({
    super.key,
    this.width = 34,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: const CustomPaint(painter: _DualTiltedCoinsPainter()),
    );
  }
}

class _DualTiltedCoinsPainter extends CustomPainter {
  const _DualTiltedCoinsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    // Rear-right tilted gold coin
    canvas.save();
    canvas.translate(6, -3);
    canvas.rotate(22 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-1, 1.5), width: 17, height: 16),
      Paint()..color = const Color(0xFFA64C00),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 17, height: 16),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF89E), Color(0xFFF5A500), Color(0xFFBF6000)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: 17, height: 16)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 12, height: 11),
      Paint()..color = const Color(0xFFFFCB14),
    );
    canvas.restore();

    // Front-left tilted gold coin
    canvas.save();
    canvas.translate(-5, 4);
    canvas.rotate(-12 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3), width: 18, height: 11.5),
      Paint()..color = const Color(0xFF9E4A00),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 11.5),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF89E), Color(0xFFF5A500), Color(0xFFBF6000)],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: 18, height: 11.5)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 13.5, height: 8.5),
      Paint()..color = const Color(0xFFFFCB14),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DualTiltedCoinsPainter oldDelegate) => false;
}
