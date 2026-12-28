import 'package:flutter/material.dart';

/// Shared glossy "View All" action pill used across Rankearn tabs & cards.
///
/// - Default (`filled: false`): Glossy white porcelain pill with tinted border
///   and soft drop shadow for light surfaces.
/// - `filled: true`: Glossy saturated gradient pill with white label & arrow
///   for dark hero panels.
class AppViewAllButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool filled;

  const AppViewAllButton({
    super.key,
    this.label = 'View All',
    required this.onTap,
    this.color = const Color(0xFF2587F8),
    this.filled = false,
  });

  static LinearGradient _glossyFromColor(Color base) {
    final hsl = HSLColor.fromColor(base);
    final lighter = hsl
        .withLightness((hsl.lightness + 0.10).clamp(0.0, 0.90))
        .withSaturation((hsl.saturation + 0.06).clamp(0.0, 1.0))
        .toColor();
    final darker = hsl
        .withLightness((hsl.lightness - 0.10).clamp(0.08, 1.0))
        .toColor();
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [lighter, base, darker],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fgColor = filled ? Colors.white : color;
    final borderColor = filled
        ? Colors.white.withValues(alpha: 0.90)
        : color.withValues(alpha: 0.28);

    return Container(
      decoration: BoxDecoration(
        gradient: filled
            ? _glossyFromColor(color)
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Color.alphaBlend(color.withAlpha(18), Colors.white),
                ],
              ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor,
          width: filled ? 1.4 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: filled
                ? color.withValues(alpha: 0.28)
                : color.withValues(alpha: 0.12),
            blurRadius: filled ? 10 : 8,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (filled)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 14,
                    child: IgnorePointer(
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
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: fgColor,
                          letterSpacing: 0.05,
                        ),
                      ),
                      const SizedBox(width: 3.5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13.5,
                        color: fgColor,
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
