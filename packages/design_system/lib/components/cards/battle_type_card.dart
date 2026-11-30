import 'package:flutter/material.dart';

enum BattleType { quick, ranked, friends }

/// Redesigned informative BattleTypeCard with clear mode description,
/// Entry Fee, Win Prize, and Format details so users know what to expect.
class BattleTypeCard extends StatelessWidget {
  final BattleType type;
  final String title;
  final String subtitle;
  final String modeTag;
  final String entryLabel;
  final String rewardLabel;
  final String formatLabel;
  final String ctaLabel;
  final String? secondaryCtaLabel;
  final Color? secondaryCtaColor;
  final Widget iconWidget;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onAction;
  final VoidCallback? onSecondaryAction;

  const BattleTypeCard({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    this.modeTag = '1V1 BATTLE',
    this.entryLabel = '50 Coins',
    required this.rewardLabel,
    this.formatLabel = '5 Qs • 15s/Q',
    required this.ctaLabel,
    this.secondaryCtaLabel,
    this.secondaryCtaColor,
    required this.iconWidget,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.onAction,
    this.onSecondaryAction,
  });

  /// Factory for "Quick Battle" preset
  factory BattleTypeCard.quick({required VoidCallback onPlay}) {
    return BattleTypeCard(
      type: BattleType.quick,
      title: 'Quick Battle',
      modeTag: 'INSTANT 1V1',
      subtitle:
          'Match instantly with a live opponent. Answer faster & accurately to win!',
      entryLabel: '50 Coins',
      rewardLabel: '100 Coins',
      formatLabel: '5 Qs • 15s/Q',
      ctaLabel: 'Play Quick Battle',
      accentColor: const Color(0xFF059669),
      backgroundColor: Colors.white,
      borderColor: const Color(0xFFA7F3D0),
      onAction: onPlay,
      iconWidget: _buildBadgeIcon(
        bgColors: const [Color(0xFF10B981), Color(0xFF059669)],
        shadowColor: const Color(0xFF10B981),
        icon: Icons.rocket_launch_rounded,
      ),
    );
  }

  /// Factory for "Ranked Battle" preset
  factory BattleTypeCard.ranked({required VoidCallback onPlay}) {
    return BattleTypeCard(
      type: BattleType.ranked,
      title: 'Ranked Battle',
      modeTag: 'COMPETITIVE',
      subtitle:
          'Face skilled opponents in high-stakes rounds to climb the leaderboard.',
      entryLabel: '100 Coins',
      rewardLabel: '200 Coins',
      formatLabel: '5 Qs • 15s/Q',
      ctaLabel: 'Play Ranked Battle',
      accentColor: const Color(0xFF7C3AED),
      backgroundColor: Colors.white,
      borderColor: const Color(0xFFDDD6FE),
      onAction: onPlay,
      iconWidget: _buildBadgeIcon(
        bgColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
        shadowColor: const Color(0xFF7C3AED),
        icon: Icons.workspace_premium_rounded,
      ),
    );
  }

  /// Factory for "Friends Battle" preset
  factory BattleTypeCard.friends({
    required VoidCallback onCreateRoom,
    VoidCallback? onJoinRoom,
  }) {
    return BattleTypeCard(
      type: BattleType.friends,
      title: 'Friends Battle',
      modeTag: 'PRIVATE ROOM',
      subtitle:
          'Create a private room code & invite friends, or join using their code.',
      entryLabel: '20–500 Coins',
      rewardLabel: '2x Entry',
      formatLabel: 'Custom 1v1',
      ctaLabel: onJoinRoom != null ? 'Create Room' : 'Create / Join Room',
      secondaryCtaLabel: onJoinRoom != null ? 'Join Room' : null,
      secondaryCtaColor: const Color(0xFF059669),
      accentColor: const Color(0xFFEA580C),
      backgroundColor: Colors.white,
      borderColor: const Color(0xFFFED7AA),
      onAction: onCreateRoom,
      onSecondaryAction: onJoinRoom,
      iconWidget: _buildBadgeIcon(
        bgColors: const [Color(0xFFF97316), Color(0xFFEA580C)],
        shadowColor: const Color(0xFFF97316),
        icon: Icons.group_add_rounded,
      ),
    );
  }

  static Widget _buildBadgeIcon({
    required List<Color> bgColors,
    required Color shadowColor,
    required IconData icon,
  }) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, size: 26, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _BattleTypeCardBgPainter(accentColor: accentColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          // 1. Header: Icon + Title & Mode Tag + Description
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              iconWidget,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            modeTag,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Detailed Specs Strip (Entry | Win Prize | Format)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.monetization_on_outlined,
                    iconColor: const Color(0xFF2563EB),
                    label: 'Entry Fee',
                    value: entryLabel,
                  ),
                ),
                Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFFD97706),
                    label: 'Win Prize',
                    value: rewardLabel,
                  ),
                ),
                Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.timer_outlined,
                    iconColor: accentColor,
                    label: 'Format',
                    value: formatLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3. CTA Button(s)
          if (secondaryCtaLabel != null && onSecondaryAction != null)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        ctaLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onSecondaryAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            secondaryCtaColor ?? const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        secondaryCtaLabel!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                  ctaLabel,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

  Widget _buildSpecItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: iconColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}

/// Abstract wave + concentric rings + subtle halftone dots background painter
class _BattleTypeCardBgPainter extends CustomPainter {
  final Color accentColor;

  const _BattleTypeCardBgPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Clean subtle corner gradient
    final basePaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [
          Colors.white,
          accentColor.withValues(alpha: 0.04),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), basePaint);

    // 2. Abstract concentric circle & ring in top-right
    final topRightCenter = Offset(w * 0.92, h * 0.14);
    canvas.drawCircle(
      topRightCenter,
      46,
      Paint()
        ..isAntiAlias = true
        ..color = accentColor.withValues(alpha: 0.06),
    );
    canvas.drawCircle(
      topRightCenter,
      62,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = accentColor.withValues(alpha: 0.10),
    );

    // 3. Subtle halftone dots in top-right
    final dotPaint = Paint()..isAntiAlias = true;
    const step = 8.0;
    const maxDist = 52.0;
    final cols = (maxDist / step).ceil();
    for (int i = 0; i <= cols; i++) {
      for (int j = 0; j <= cols; j++) {
        final dx = w - (i * step + 8);
        final dy = j * step + 8;
        final dist = (Offset(dx, dy) - Offset(w, 0)).distance;
        if (dist > maxDist) continue;
        final t = 1.0 - (dist / maxDist);
        dotPaint.color = accentColor.withValues(alpha: t * t * 0.14);
        canvas.drawCircle(Offset(dx, dy), 0.7 + t * 0.9, dotPaint);
      }
    }

    // 4. Layered smooth abstract bottom waves
    final backWave = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.25, h * 0.56, w * 0.60, h * 0.88, w, h * 0.60)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()
        ..isAntiAlias = true
        ..color = accentColor.withValues(alpha: 0.055),
    );

    final frontWave = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(w * 0.30, h * 0.72, w * 0.68, h * 0.96, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()
        ..isAntiAlias = true
        ..color = accentColor.withValues(alpha: 0.085),
    );

    // 5. Soft hairline highlight along front wave crest
    final crest = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(w * 0.30, h * 0.72, w * 0.68, h * 0.96, w, h * 0.74);
    canvas.drawPath(
      crest,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.white.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant _BattleTypeCardBgPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}
