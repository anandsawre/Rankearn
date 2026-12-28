import 'package:flutter/material.dart';
import 'battle_hub_panels.dart';

/// Single Weekly Goal Card matching the Battle Daily Mission glossy card design.
class WeeklyTaskCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String progressString;
  final double progressRatio;
  final int coinsReward;
  final VoidCallback? onTap;

  const WeeklyTaskCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.progressString,
    required this.progressRatio,
    required this.coinsReward,
    this.onTap,
  });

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

  @override
  Widget build(BuildContext context) {
    final clamped = progressRatio.clamp(0.0, 1.0);
    final isComplete = clamped >= 1.0;
    final t = _deriveTheme(iconColor);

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
          onTap: onTap,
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

                      // Middle Column: Title + Progress Fraction + Glossy Bar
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
                            const SizedBox(height: 3),
                            Text(
                              progressString,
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
                                child: clamped > 0
                                    ? FractionallySizedBox(
                                        widthFactor: clamped,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: isComplete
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
                      Container(
                        width: 64,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: isComplete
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
                                ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isComplete ? Colors.white : t.tileStroke,
                            width: 1.4,
                          ),
                          boxShadow: const [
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
                                        Colors.white.withValues(alpha: 0.34),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const DualTiltedCoinsIcon(),
                                  const SizedBox(height: 3),
                                  Text(
                                    '+$coinsReward',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.3,
                                      height: 1.05,
                                    ),
                                  ),
                                  Text(
                                    'Coins',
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
