import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

/// Standardized, reusable Compact Action / Promotional Card component across Rankearn.
/// Used for dual-banner rows, feature highlights, and actionable promos (e.g., Test Series,
/// Create a Live Test, Daily Challenge, Fortune Wheel).
class AppPromoCard extends StatelessWidget {
  /// Main title string.
  final String title;

  /// Custom title widget (if provided, overrides [title]).
  final Widget? titleWidget;

  /// Subtitle or short descriptive text.
  final String subtitle;

  /// Primary action button label (e.g., "View Series", "Create Now", "Play Now").
  final String ctaLabel;

  /// Primary action callback.
  final VoidCallback? onCtaPressed;

  /// Optional leading graphic or icon (e.g., circular badge with icon).
  final Widget? leading;

  /// Optional badge rendered next to the title (e.g., LIVE pill, Timer badge).
  final Widget? badge;

  /// Background gradient of the promotional card.
  final Gradient gradient;

  /// Optional border color.
  final Color? borderColor;

  /// Card box shadows.
  final List<BoxShadow>? boxShadow;

  /// CTA button background color. Defaults to Gold (#FFD633).
  final Color ctaColor;

  /// CTA button text and icon color. Defaults to Navy (#101A3A).
  final Color ctaTextColor;

  /// CTA trailing icon. Defaults to null (no arrow icon).
  final IconData? ctaIcon;

  /// Card corner radius. Defaults to 18.
  final double borderRadius;

  /// Internal padding.
  final EdgeInsetsGeometry padding;

  /// Optional background watermark icon.
  final IconData? watermarkIcon;

  /// Whether to render decorative background shapes (halo, rings, dot-grid).
  final bool showBackgroundDecorations;

  /// Optional title text color (defaults to [Colors.white]).
  final Color titleColor;

  /// Optional subtitle text color (defaults to `#E2E8F0`).
  final Color subtitleColor;

  /// Optional CTA button gradient override.
  final Gradient? ctaGradient;

  /// Optional border width override.
  final double borderWidth;

  /// Optional soft glossy porcelain top sheen overlay.
  final bool showGlossySheen;

  const AppPromoCard({
    super.key,
    required this.title,
    this.titleWidget,
    required this.subtitle,
    required this.ctaLabel,
    this.onCtaPressed,
    this.leading,
    this.badge,
    required this.gradient,
    this.borderColor,
    this.boxShadow,
    this.ctaColor = const Color(0xFFFFD633),
    this.ctaTextColor = const Color(0xFF101A3A),
    this.ctaIcon,
    this.borderRadius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    this.watermarkIcon,
    this.showBackgroundDecorations = true,
    this.titleColor = Colors.white,
    this.subtitleColor = const Color(0xFFE2E8F0),
    this.ctaGradient,
    this.borderWidth = 1.1,
    this.showGlossySheen = false,
  });

  /// Factory preset for Live Test Series banner (Glossy Porcelain Purple)
  factory AppPromoCard.liveTestSeries({VoidCallback? onViewSeries}) {
    return AppPromoCard(
      title: 'Live Test Series',
      titleColor: AppGlossyColors.navyHeading,
      subtitleColor: AppGlossyColors.navyBody,
      showBackgroundDecorations: false,
      showGlossySheen: true,
      badge: Container(
        decoration: BoxDecoration(
          gradient: AppGlossyGradients.crimson,
          borderRadius: AppRadii.borderPill,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.65),
            width: 1.0,
          ),
          boxShadow: AppGlossyShadows.glow(
            const Color(0xFFE11D48),
            blur: 6,
            dy: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: AppRadii.borderPill,
          child: const Stack(
            children: [
              Positioned.fill(
                child: GlossySheenOverlay(heightFraction: 0.5, opacity: 0.32),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Colors.white, size: 10),
                    SizedBox(width: 2),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      subtitle: 'Daily live tests with rewards and certificates.',
      ctaLabel: 'View Series',
      ctaColor: const Color(0xFF7D22E8),
      ctaGradient: AppGlossyGradients.purple,
      ctaTextColor: Colors.white,
      onCtaPressed: onViewSeries,
      gradient: AppGlossyGradients.tintedPorcelain(
        const Color(0xFF7D22E8),
        topAlpha: 26,
      ),
      borderColor: Colors.white,
      borderWidth: 2.0,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF7D22E8)),
      leading: const GlossyIconPod(
        icon: Icons.emoji_events_rounded,
        gradient: AppGlossyGradients.purple,
        color: Color(0xFF7D22E8),
        size: 48,
        iconSize: 24,
        radius: 14,
      ),
    );
  }

  /// Factory preset for Create a Live Test banner (Glossy Porcelain Blue)
  factory AppPromoCard.createLiveTest({VoidCallback? onCreateLiveTest}) {
    return AppPromoCard(
      title: 'Create a Live Test',
      titleColor: AppGlossyColors.navyHeading,
      subtitleColor: AppGlossyColors.navyBody,
      showBackgroundDecorations: false,
      showGlossySheen: true,
      subtitle: 'Host tests, invite friends, compete together.',
      ctaLabel: 'Create Now',
      ctaColor: const Color(0xFF0677E8),
      ctaGradient: AppGlossyGradients.blue,
      ctaTextColor: Colors.white,
      onCtaPressed: onCreateLiveTest,
      gradient: AppGlossyGradients.tintedPorcelain(
        const Color(0xFF0677E8),
        topAlpha: 26,
      ),
      borderColor: Colors.white,
      borderWidth: 2.0,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF0677E8)),
      leading: const GlossyIconPod(
        icon: Icons.add_circle_rounded,
        gradient: AppGlossyGradients.blue,
        color: Color(0xFF0677E8),
        size: 48,
        iconSize: 24,
        radius: 14,
      ),
    );
  }

  /// Factory preset for Daily Challenge banner
  factory AppPromoCard.dailyChallenge({
    required VoidCallback onPlay,
    String duration = '5 min',
    String subtitle = '10 questions • Earn 50 coins',
  }) {
    return AppPromoCard(
      title: 'Daily Challenge',
      watermarkIcon: Icons.assignment_rounded,
      subtitle: subtitle,
      ctaLabel: 'Play Now',
      ctaIcon: Icons.arrow_forward_rounded,
      onCtaPressed: onPlay,
      gradient: AppGlossyGradients.primaryCta,
      borderColor: Colors.white.withValues(alpha: 0.45),
      borderRadius: 22,
      boxShadow: const [
        BoxShadow(
          color: Color(0x474D26C4),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
        BoxShadow(
          color: Color(0x14182258),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
      badge: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: AppRadii.borderPill,
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.timer_outlined, color: Colors.white, size: 12),
            const SizedBox(width: 4),
            Text(
              duration,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
        ),
        child: const Center(
          child: Icon(
            Icons.assignment_rounded,
            color: Color(0xFFFFD633),
            size: 26,
          ),
        ),
      ),
    );
  }

  /// Factory preset for Fortune Wheel banner
  factory AppPromoCard.fortuneWheel({
    required VoidCallback onSpin,
    String badgeText = 'Free Spin',
    String subtitle = 'Spin daily & win up to 500 coins',
  }) {
    return AppPromoCard(
      title: 'Fortune Wheel',
      watermarkIcon: Icons.stars_rounded,
      subtitle: subtitle,
      ctaLabel: 'Spin Now',
      ctaIcon: Icons.arrow_forward_rounded,
      onCtaPressed: onSpin,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF2E7D), Color(0xFFE90F67), Color(0xFF9315B8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: Colors.white.withValues(alpha: 0.45),
      borderRadius: 22,
      boxShadow: const [
        BoxShadow(
          color: Color(0x47C70453),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
        BoxShadow(
          color: Color(0x14182258),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
      badge: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: AppRadii.borderPill,
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFFFE566),
              size: 11.5,
            ),
            const SizedBox(width: 4),
            Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
        ),
        child: const Center(
          child: FortuneWheelVectorIcon(size: 33),
        ),
      ),
    );
  }

  /// Factory preset for Refer & Earn banner
  factory AppPromoCard.referAndEarn({
    required VoidCallback onRefer,
    String badgeText = 'Bonus Coins',
    String subtitle = 'Invite friends & earn instant coins',
  }) {
    return AppPromoCard(
      title: 'Refer & Earn',
      watermarkIcon: Icons.group_add_rounded,
      subtitle: subtitle,
      ctaLabel: 'Refer Now',
      ctaIcon: Icons.arrow_forward_rounded,
      onCtaPressed: onRefer,
      gradient: const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF059669), Color(0xFF0284C7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: Colors.white.withValues(alpha: 0.45),
      borderRadius: 22,
      boxShadow: const [
        BoxShadow(
          color: Color(0x40059669),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
        BoxShadow(
          color: Color(0x14182258),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
      badge: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: AppRadii.borderPill,
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: Color(0xFFFFE566),
              size: 11.5,
            ),
            const SizedBox(width: 4),
            Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
        ),
        child: const Center(
          child: Icon(
            Icons.card_giftcard_rounded,
            color: Color(0xFFFFE566),
            size: 26,
          ),
        ),
      ),
    );
  }

  /// Factory preset for Score Card Download banner
  factory AppPromoCard.scoreCard({
    required VoidCallback onDownload,
    String badgeText = 'HD PNG',
    String subtitle = 'Preview & download your score card',
  }) {
    return AppPromoCard(
      title: 'Score Card',
      watermarkIcon: Icons.workspace_premium_rounded,
      subtitle: subtitle,
      ctaLabel: 'Download',
      ctaIcon: Icons.arrow_forward_rounded,
      onCtaPressed: onDownload,
      gradient: const LinearGradient(
        colors: [Color(0xFF9333EA), Color(0xFF6D28D9), Color(0xFF3730A3)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: Colors.white.withValues(alpha: 0.45),
      borderRadius: 22,
      boxShadow: const [
        BoxShadow(
          color: Color(0x475B21B6),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
        BoxShadow(
          color: Color(0x14182258),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
      badge: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: AppRadii.borderPill,
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.download_rounded,
              color: Color(0xFFFFE566),
              size: 11.5,
            ),
            const SizedBox(width: 4),
            Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
        ),
        child: const Center(
          child: Icon(
            Icons.workspace_premium_rounded,
            color: Color(0xFFFFE566),
            size: 27,
          ),
        ),
      ),
    );
  }

  /// Convenience helper to render two action promo cards in a responsive layout.
  /// Renders side-by-side (Row) on desktop/tablet (>= breakpoint), and stacked (Column) on mobile.
  static Widget responsivePair({
    required Widget first,
    required Widget second,
    double breakpoint = 720,
    double spacing = 14,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            children: [
              Expanded(child: first),
              SizedBox(width: spacing),
              Expanded(child: second),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            SizedBox(height: spacing - 2),
            second,
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : Border.all(color: Colors.white.withAlpha(30), width: 1),
        boxShadow: boxShadow ??
            const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            // --- Glossy Porcelain Sheen ---
            if (showGlossySheen)
              const Positioned.fill(
                child: GlossySheenOverlay(heightFraction: 0.46, opacity: 0.34),
              ),

            // --- Background Decorative Designs (Themed to Card Gradient) ---
            if (showBackgroundDecorations) ...[
              // 1. Top-Right Soft Glowing Halo
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(15),
                  ),
                ),
              ),

              // 2. Concentric Geometric Rings
              Positioned(
                top: -45,
                right: -45,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withAlpha(18),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -65,
                right: -65,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withAlpha(12),
                      width: 1.0,
                    ),
                  ),
                ),
              ),

              // 3. Modern Tech Dot-Matrix Pattern in Background
              Positioned(
                right: 85,
                top: 10,
                child: IgnorePointer(
                  child: CustomPaint(
                    size: const Size(55, 35),
                    painter: _PromoDotGridPainter(),
                  ),
                ),
              ),

              // 4. Large Faint Watermark Icon near CTA / right side
              if (watermarkIcon != null)
                Positioned(
                  right: 32,
                  bottom: -12,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.15,
                      child: Icon(
                        watermarkIcon,
                        size: 76,
                        color: Colors.white.withAlpha(20),
                      ),
                    ),
                  ),
                ),

              // 5. Soft Candy-Glass Sheen Dome + Top Specular Hairline
              const Positioned.fill(
                child: GlossySheenOverlay(
                  heightFraction: 0.44,
                  opacity: 0.14,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1.2,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withAlpha(90),
                        Colors.white.withAlpha(30),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // --- Foreground Content ---
            Padding(
              padding: padding,
              child: Row(
                children: [
                  // 1. Leading Graphic
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],

                  // 2. Title & Subtitle Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title Row with optional Badge
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (titleWidget != null)
                                titleWidget!
                              else
                                Text(
                                  title,
                                  style: TextStyle(
                                    color: titleColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              if (badge != null) ...[const SizedBox(width: 6), badge!],
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),

                        // Subtitle
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 3. Glossy CTA Action Button
                  Container(
                    decoration: AppGlossyDecorations.glossyButton(
                      color: ctaColor,
                      gradient: ctaGradient,
                      radius: 20,
                      blur: 10,
                      dy: 3,
                      borderOpacity: 0.65,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        onTap: onCtaPressed,
                        borderRadius: BorderRadius.circular(20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(19),
                          child: Stack(
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(opacity: 0.44),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      ctaLabel,
                                      style: TextStyle(
                                        color: ctaTextColor,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    if (ctaIcon != null) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        ctaIcon,
                                        color: ctaTextColor,
                                        size: 13,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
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

/// CustomPainter for rendering subtle dot matrix grid on promotional cards
class _PromoDotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 9.0;
    const dotRadius = 1.1;
    const cols = 5;
    const rows = 3;
    final dotPaint = Paint()
      ..color = Colors.white.withAlpha(25)
      ..style = PaintingStyle.fill;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawCircle(
          Offset(c * spacing, r * spacing),
          dotRadius,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Clean, high-definition vector illustration of a spinning prize Fortune Wheel
class FortuneWheelVectorIcon extends StatelessWidget {
  final double size;
  const FortuneWheelVectorIcon({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FortuneWheelVectorPainter(),
      ),
    );
  }
}

class _FortuneWheelVectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final wheelRadius = radius - 1.5;

    // 1. Subtle drop shadow under wheel
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(center + const Offset(0, 1), wheelRadius, shadowPaint);

    // 2. 8 Distinct colorful wheel sectors
    const sectorCount = 8;
    const sweep = (2 * math.pi) / sectorCount;
    const colors = [
      Color(0xFFFFD633), // Gold
      Color(0xFFF43F5E), // Coral Red
      Color(0xFF38BDF8), // Sky Blue
      Color(0xFF10B981), // Emerald
      Color(0xFFA855F7), // Purple
      Color(0xFFFF9F0A), // Orange
      Color(0xFF06B6D4), // Cyan
      Color(0xFFEC4899), // Pink
    ];

    final sectorPaint = Paint()..style = PaintingStyle.fill;
    final spokePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromCircle(center: center, radius: wheelRadius);

    for (int i = 0; i < sectorCount; i++) {
      sectorPaint.color = colors[i % colors.length];
      final startAngle = (i * sweep) - (math.pi / 2);
      canvas.drawArc(rect, startAngle, sweep, true, sectorPaint);

      // Radial spoke line
      final x = center.dx + wheelRadius * math.cos(startAngle);
      final y = center.dy + wheelRadius * math.sin(startAngle);
      canvas.drawLine(center, Offset(x, y), spokePaint);
    }

    // 3. Outer golden ring border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFE066)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, wheelRadius, borderPaint);

    // 4. Center Gold & White Hub
    final hubBorderPaint = Paint()
      ..color = const Color(0xFFFFD633)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.28, hubBorderPaint);

    final hubCenterPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.16, hubCenterPaint);

    // 5. Top indicator stopper / ticker (triangle pointer at 12 o'clock)
    final pointerWidth = radius * 0.28;
    final pointerPath = Path()
      ..moveTo(center.dx, radius * 0.36) // pointy tip pointing downward towards center
      ..lineTo(center.dx - pointerWidth / 2, 0)
      ..lineTo(center.dx + pointerWidth / 2, 0)
      ..close();

    final pointerShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
    canvas.drawPath(pointerPath, pointerShadow);

    final pointerPaint = Paint()
      ..color = const Color(0xFFFFD633)
      ..style = PaintingStyle.fill;
    canvas.drawPath(pointerPath, pointerPaint);

    final pointerBorderPaint = Paint()
      ..color = const Color(0xFFB45309)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawPath(pointerPath, pointerBorderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
