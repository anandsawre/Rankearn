import 'package:flutter/material.dart';

/// Opt-in glossy porcelain visual tokens & reusable helpers matching the
/// Rankearn Results Dashboard visual language.
///
/// Additive by design: existing [AppColors], [AppCard], and [admin_app] styles
/// remain unchanged until opted in.
class AppGlossyColors {
  AppGlossyColors._();

  static const Color navyHeading = Color(0xFF0A1F44);
  static const Color navyBody = Color(0xFF334B78);
  static const Color divider = Color(0xFFE4E9F5);
  static const Color surfaceHighlight = Colors.white;
}

class AppGlossyGradients {
  AppGlossyGradients._();

  /// Signature Royal Blue → Violet → Magenta CTA & active-state gradient.
  static const LinearGradient primaryCta = LinearGradient(
    begin: Alignment(-1.0, -0.4),
    end: Alignment(1.0, 0.4),
    colors: [
      Color(0xFF006CF2),
      Color(0xFF2B4AE8),
      Color(0xFF8621EB),
      Color(0xFFC70DB8),
    ],
    stops: [0.0, 0.36, 0.68, 1.0],
  );

  static const LinearGradient emerald = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF6CE824), Color(0xFF32BF11), Color(0xFF19960B)],
  );

  static const LinearGradient blue = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
  );

  static const LinearGradient purple = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFB44CFF), Color(0xFF7D22E8), Color(0xFF5C0EC2)],
  );

  static const LinearGradient amber = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFD524), Color(0xFFF57C08)],
  );

  static const LinearGradient crimson = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF5D6C), Color(0xFFE11D48)],
  );

  static const LinearGradient porcelainSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
    stops: [0.0, 0.6, 1.0],
  );

  static const LinearGradient warmAmberSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFBEB), Color(0xFFFFF3C7), Color(0xFFFFEAB5)],
  );

  static LinearGradient tintedPorcelain(Color accent, {int topAlpha = 26}) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(accent.withAlpha(topAlpha), Colors.white),
        Color.alphaBlend(accent.withAlpha((topAlpha * 0.35).round()), Colors.white),
        const Color(0xFFF5F8FF),
      ],
      stops: const [0.0, 0.55, 1.0],
    );
  }

  /// Derives a rich vertical glossy gradient from a single accent color.
  static LinearGradient glossyFromColor(Color base) {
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
}

class AppGlossyShadows {
  AppGlossyShadows._();

  static const List<BoxShadow> porcelainCard = [
    BoxShadow(
      color: Color(0x212C3E78),
      blurRadius: 18,
      offset: Offset(0, 7),
    ),
    BoxShadow(
      color: Color(0x0D182258),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> accentedCard(Color accent) => [
        BoxShadow(
          color: accent.withValues(alpha: 0.14),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
        const BoxShadow(
          color: Color(0x0F182258),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ];

  static List<BoxShadow> glow(Color color, {double blur = 10, double dy = 4}) =>
      [
        BoxShadow(
          color: color.withValues(alpha: 0.34),
          blurRadius: blur,
          offset: Offset(0, dy),
        ),
      ];
}

class AppGlossyDecorations {
  AppGlossyDecorations._();

  static BoxDecoration porcelainCard({
    double radius = 22,
    Color? accent,
    double borderWidth = 2.0,
    int topAlpha = 22,
  }) {
    return BoxDecoration(
      gradient: accent != null
          ? AppGlossyGradients.tintedPorcelain(accent, topAlpha: topAlpha)
          : AppGlossyGradients.porcelainSurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white,
        width: borderWidth,
      ),
      boxShadow: accent != null
          ? AppGlossyShadows.accentedCard(accent)
          : AppGlossyShadows.porcelainCard,
    );
  }

  static BoxDecoration warmAmberCard({double radius = 22}) {
    return BoxDecoration(
      gradient: AppGlossyGradients.warmAmberSurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white, width: 2.0),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24D97706),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
        BoxShadow(
          color: Color(0x10B45309),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  /// Glossy pill/button decoration with bevel border and luminous shadow.
  static BoxDecoration glossyButton({
    Color? color,
    Gradient? gradient,
    double radius = 24,
    double blur = 12,
    double dy = 4,
    double borderOpacity = 0.55,
  }) {
    final base = color ?? const Color(0xFF4D26C4);
    final effectiveGradient = gradient ?? AppGlossyGradients.glossyFromColor(base);
    return BoxDecoration(
      gradient: effectiveGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: borderOpacity),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: base.withValues(alpha: 0.36),
          blurRadius: blur,
          offset: Offset(0, dy),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }
}

/// Top softbox glass specular sheen overlay for glossy buttons and pills.
/// Place inside a `Stack` clipped to the button's border radius.
class GlossySheenOverlay extends StatelessWidget {
  final double heightFraction;
  final double opacity;

  const GlossySheenOverlay({
    super.key,
    this.heightFraction = 0.48,
    this.opacity = 0.36,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: FractionallySizedBox(
          widthFactor: 1.0,
          heightFactor: heightFraction,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: opacity),
                  Colors.white.withValues(alpha: opacity * 0.18),
                  Colors.white.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile 3D gradient icon pod used in headers, KPI cards, and rows.
class GlossyIconPod extends StatelessWidget {
  final IconData icon;
  final Gradient? gradient;
  final Color? color;
  final double size;
  final double iconSize;
  final bool circle;
  final double radius;

  const GlossyIconPod({
    super.key,
    required this.icon,
    this.gradient,
    this.color,
    this.size = 34,
    this.iconSize = 18,
    this.circle = false,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? const Color(0xFF0677E8);
    final effectiveGradient =
        gradient ?? AppGlossyGradients.glossyFromColor(effectiveColor);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.0,
        ),
        boxShadow: AppGlossyShadows.glow(effectiveColor, blur: 8, dy: 3),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white, size: iconSize),
    );
  }
}

/// Reusable glossy section header matching the Results Dashboard aesthetic.
class GlossySectionHeader extends StatelessWidget {
  final IconData icon;
  final Gradient? gradient;
  final Color accentColor;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GlossySectionHeader({
    super.key,
    required this.icon,
    this.gradient,
    required this.accentColor,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              GlossyIconPod(
                icon: icon,
                gradient: gradient,
                color: accentColor,
                size: 30,
                iconSize: 16,
                radius: 9,
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppGlossyColors.navyHeading,
                    letterSpacing: -0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.28),
                    width: 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.14),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        actionLabel!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
