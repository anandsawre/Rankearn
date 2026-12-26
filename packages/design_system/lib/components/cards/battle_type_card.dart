import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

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
        color: const Color(0xFF059669),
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
        color: const Color(0xFF7C3AED),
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
        color: const Color(0xFFF57C08),
        gradient: AppGlossyGradients.amber,
        icon: Icons.group_add_rounded,
      ),
    );
  }

  static Widget _buildBadgeIcon({
    required Color color,
    Gradient? gradient,
    required IconData icon,
  }) {
    return GlossyIconPod(
      icon: icon,
      gradient: gradient,
      color: color,
      size: 50,
      iconSize: 26,
      radius: 14,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accentColor,
        topAlpha: 24,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _BattleTypeCardBgPainter(accentColor: accentColor),
              ),
            ),
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.42),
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
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.92),
                                accentColor.withValues(alpha: 0.14),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.26),
                              width: 1.0,
                            ),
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
                        color: AppGlossyColors.navyBody,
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
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 14,
              accent: accentColor,
              borderWidth: 1.3,
              topAlpha: 14,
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
                Container(width: 1, height: 26, color: AppGlossyColors.divider),
                Expanded(
                  child: _buildSpecItem(
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFFD97706),
                    label: 'Win Prize',
                    value: rewardLabel,
                  ),
                ),
                Container(width: 1, height: 26, color: AppGlossyColors.divider),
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

          // 3. Glossy CTA Button(s)
          if (secondaryCtaLabel != null && onSecondaryAction != null)
            Row(
              children: [
                Expanded(
                  child: _buildGlossyCta(
                    label: ctaLabel,
                    color: type == BattleType.friends
                        ? const Color(0xFFF57C08)
                        : accentColor,
                    gradient: type == BattleType.friends
                        ? AppGlossyGradients.amber
                        : null,
                    onPressed: onAction,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildGlossyCta(
                    label: secondaryCtaLabel!,
                    color: secondaryCtaColor ?? const Color(0xFF059669),
                    onPressed: onSecondaryAction!,
                    fontSize: 13,
                  ),
                ),
              ],
            )
          else
            _buildGlossyCta(
              label: ctaLabel,
              color: type == BattleType.friends
                  ? const Color(0xFFF57C08)
                  : accentColor,
              gradient: type == BattleType.friends
                  ? AppGlossyGradients.amber
                  : null,
              onPressed: onAction,
              fontSize: 13.5,
            ),
        ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlossyCta({
    required String label,
    required Color color,
    Gradient? gradient,
    required VoidCallback onPressed,
    required double fontSize,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 44,
          width: double.infinity,
          decoration: AppGlossyDecorations.glossyButton(
            color: color,
            gradient: gradient,
            radius: 14,
            blur: 10,
            dy: 3,
            borderOpacity: 0.62,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.32,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.1,
                      shadows: const [
                        Shadow(
                          color: Color(0x330F172A),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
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
                  color: AppGlossyColors.navyBody,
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
              color: AppGlossyColors.navyHeading,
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

    // Outer container already paints the tinted porcelain gradient.
    // 1. Abstract concentric circle & ring in top-right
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
