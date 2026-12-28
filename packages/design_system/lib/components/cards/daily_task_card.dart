import 'package:flutter/material.dart';
import 'battle_hub_panels.dart';

enum DailyTaskActionType { goNow, progressPill, claim, completed }

/// Single Daily Task Card for the Rewards Tab matching the glossy Battle
/// Mission & [WeeklyTaskCard] visual language.
class DailyTaskCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String description;
  final int coinsReward;
  final DailyTaskActionType actionType;
  final String progressText;
  final VoidCallback? onAction;

  const DailyTaskCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.coinsReward,
    this.actionType = DailyTaskActionType.goNow,
    this.progressText = '0/1',
    this.onAction,
  });

  Color get _effectiveAccent =>
      iconColor.computeLuminance() > 0.85 ? iconBgColor : iconColor;

  ({
    Color bgStart,
    Color bgMid,
    Color bgEnd,
    Color sqTop,
    Color sqMid,
    Color sqBot,
    Color track,
    Color fillStart,
    Color fillEnd,
    Color tileStroke,
  }) _deriveTheme(Color base) {
    final hsl = HSLColor.fromColor(base);
    final sqTop = hsl
        .withLightness((hsl.lightness + 0.14).clamp(0.0, 0.85))
        .withSaturation((hsl.saturation + 0.06).clamp(0.0, 1.0))
        .toColor();
    final sqBot = hsl
        .withLightness((hsl.lightness - 0.16).clamp(0.08, 1.0))
        .toColor();
    final fillStart = hsl
        .withLightness((hsl.lightness + 0.08).clamp(0.0, 0.85))
        .toColor();
    final fillEnd = hsl
        .withLightness((hsl.lightness - 0.08).clamp(0.10, 1.0))
        .toColor();
    final tileStroke = Color.alphaBlend(
      Colors.white.withValues(alpha: 0.45),
      base,
    );

    return (
      bgStart: Color.alphaBlend(base.withAlpha(10), Colors.white),
      bgMid: Color.alphaBlend(base.withAlpha(24), Colors.white),
      bgEnd: Color.alphaBlend(base.withAlpha(42), Colors.white),
      sqTop: sqTop,
      sqMid: base,
      sqBot: sqBot,
      track: Color.alphaBlend(base.withAlpha(36), const Color(0xFFE6EDF7)),
      fillStart: fillStart,
      fillEnd: fillEnd,
      tileStroke: tileStroke,
    );
  }

  double _parseProgressRatio() {
    if (actionType == DailyTaskActionType.completed ||
        actionType == DailyTaskActionType.claim) {
      return 1.0;
    }
    final parts = progressText.split('/');
    if (parts.length == 2) {
      final current = double.tryParse(parts[0].trim()) ?? 0;
      final total = double.tryParse(parts[1].trim()) ?? 1;
      if (total > 0) return (current / total).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final t = _deriveTheme(_effectiveAccent);
    final ratio = _parseProgressRatio();
    final isClaimable = actionType == DailyTaskActionType.claim;
    final isCompleted = actionType == DailyTaskActionType.completed;
    final canTap = !isCompleted && onAction != null;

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
            color: Color(0x20311A6E),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: canTap ? onAction : null,
          borderRadius: BorderRadius.circular(18),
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
                  child: IgnorePointer(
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
                              Icon(icon, color: Colors.white, size: 24),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Middle Column: Title + Description + Progress Bar / Action Hint
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0E173A),
                                letterSpacing: -0.25,
                              ),
                            ),
                            const SizedBox(height: 2.5),
                            Text(
                              description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 7),
                            if (actionType == DailyTaskActionType.goNow)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Go Now',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: t.sqBot,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                    color: t.sqBot,
                                  ),
                                ],
                              )
                            else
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
                                                colors: isClaimable || isCompleted
                                                    ? const [
                                                        Color(0xFF6CE824),
                                                        Color(0xFF19960B),
                                                      ]
                                                    : [t.fillStart, t.fillEnd],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                            child: Align(
                                              alignment: Alignment.topCenter,
                                              child: Container(
                                                height: 2.5,
                                                margin:
                                                    const EdgeInsets.fromLTRB(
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
                      Container(
                        width: 64,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: isCompleted
                              ? const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFF4FFF8),
                                    Color(0xFFDCFCE7),
                                    Color(0xFFBBF7D0),
                                  ],
                                )
                              : (isClaimable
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
                            color: isCompleted
                                ? const Color(0xFF16A34A).withValues(alpha: 0.42)
                                : (isClaimable ? Colors.white : t.tileStroke),
                            width: 1.4,
                          ),
                          boxShadow: isCompleted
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
                                          alpha: isCompleted ? 0.65 : 0.34,
                                        ),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (isCompleted)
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
                                      '+$coinsReward',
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
                                    const DualTiltedCoinsIcon(),
                                    const SizedBox(height: 3),
                                    Text(
                                      isClaimable ? 'Claim' : '+$coinsReward',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.3,
                                        height: 1.05,
                                      ),
                                    ),
                                    Text(
                                      isClaimable
                                          ? '+$coinsReward'
                                          : (actionType ==
                                                    DailyTaskActionType
                                                        .progressPill
                                                ? progressText
                                                : 'Coins'),
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.94),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        height: 1.15,
                                      ),
                                    ),
                                  ],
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
          ),
        ),
      ),
    );
  }
}
