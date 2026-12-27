import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'wallet_icons.dart';

/// Desktop Wallet Hero Banner matching the Contest / Rewards / Tests glossy
/// lavender-violet hero template via [GlossyHeroBannerTemplate].
class DesktopWalletHeroBanner extends StatelessWidget {
  final VoidCallback? onBuyCoinsTap;

  const DesktopWalletHeroBanner({super.key, this.onBuyCoinsTap});

  @override
  Widget build(BuildContext context) {
    return GlossyHeroBannerTemplate(
      leadingText: 'My',
      pillText: 'Wallet',
      desktopHeadlineFontSize: 52,
      desktopCtaFontSize: 30,
      subtitle:
          'Your coins, earnings and rewards\nall in one place.',
      ctaLabel: 'Buy / Top-up Coins',
      showCta: onBuyCoinsTap != null,
      onCtaTap: onBuyCoinsTap,
      cards: const [
        GlossyHeroFeatureCardData(
          line1: 'Add',
          line2: 'Coins',
          icon: Icons.add_circle_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Track',
          line2: 'Earnings',
          icon: Icons.analytics_rounded,
        ),
        GlossyHeroFeatureCardData(
          line1: 'Redeem',
          line2: 'Rewards',
          icon: Icons.card_giftcard_rounded,
        ),
      ],
      scenePainter: _paintWalletCenterpieceScene,
    );
  }
}

void _paintWalletCenterpieceScene(Canvas canvas, double cx) {
  paintGlossyHeroLaurel(canvas, cx - 2, 118, mirror: false);
  paintGlossyHeroLaurel(canvas, cx + 2, 118, mirror: true);

  canvas.drawCircle(
    Offset(cx, 118),
    108,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF5B8).withValues(alpha: 0.85),
          const Color(0xFF6EE7B7).withValues(alpha: 0.25),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, 118), radius: 108)),
  );

  canvas.save();
  canvas.translate(cx, 122);
  canvas.rotate(-0.06);

  // Peeking emerald cash note behind wallet
  final noteRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-64, -76, 112, 68),
    const Radius.circular(12),
  );
  canvas.save();
  canvas.rotate(-0.14);
  canvas.drawRRect(
    noteRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6CE824), Color(0xFF10B981), Color(0xFF047857)],
      ).createShader(noteRect.outerRect),
  );
  canvas.drawRRect(
    noteRect,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
  canvas.restore();

  // Wallet 3D base shadow
  final walletRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-86, -42, 172, 120),
    const Radius.circular(24),
  );
  canvas.drawRRect(
    walletRect.shift(const Offset(0, 10)),
    Paint()
      ..color = const Color(0xFF2E086E).withValues(alpha: 0.42)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 8),
  );

  // Glossy royal-purple wallet leather body
  canvas.drawRRect(
    walletRect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9E3DF5), Color(0xFF6D19D9), Color(0xFF42069E)],
      ).createShader(walletRect.outerRect),
  );
  canvas.drawRRect(
    walletRect,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8,
  );

  // Subtle dashed stitch line along wallet perimeter
  canvas.drawRRect(
    walletRect.deflate(10),
    Paint()
      ..color = const Color(0xFFE9D5FF).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );

  // Golden clasp strap on right side
  final clasp = RRect.fromRectAndRadius(
    const Rect.fromLTWH(24, -2, 68, 42),
    const Radius.circular(14),
  );
  canvas.drawRRect(
    clasp,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFF57C00)],
      ).createShader(clasp.outerRect),
  );
  canvas.drawRRect(
    clasp,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2,
  );
  canvas.drawCircle(
    const Offset(46, 19),
    9,
    Paint()..color = const Color(0xFFFFFFFF),
  );

  // Glossy upper specular sheen
  canvas.save();
  canvas.clipRRect(walletRect);
  canvas.drawPath(
    Path()
      ..moveTo(-86, -42)
      ..lineTo(86, -42)
      ..lineTo(-86, 32)
      ..close(),
    Paint()..color = Colors.white.withValues(alpha: 0.16),
  );
  canvas.restore();
  canvas.restore();

  // Floating golden "$" coin hovering above wallet top-right
  final coinCenter = Offset(cx + 42, 48);
  canvas.drawCircle(
    coinCenter.translate(0, 6),
    36,
    Paint()
      ..color = const Color(0xFF92400E).withValues(alpha: 0.36)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 6),
  );
  canvas.drawCircle(
    coinCenter,
    36,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFBC2), Color(0xFFFFDC2E), Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: coinCenter, radius: 36)),
  );
  canvas.drawCircle(
    coinCenter,
    36,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6,
  );
  final dollarTp = TextPainter(
    text: const TextSpan(
      text: r'$',
      style: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 40,
        fontWeight: FontWeight.w900,
        color: Color(0xFF9A3E00),
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  dollarTp.paint(
    canvas,
    Offset(
      coinCenter.dx - dollarTp.width / 2,
      coinCenter.dy - dollarTp.height / 2,
    ),
  );

  paintGlossyHeroSparkle(canvas, Offset(cx - 100, 34), 15);
  paintGlossyHeroSparkle(canvas, Offset(cx + 106, 70), 14);
  paintGlossyHeroSparkle(canvas, Offset(cx - 90, 184), 11);
  paintGlossyHeroSparkle(canvas, Offset(cx + 96, 200), 12);
}

/// Mobile Wallet Hero Card & Header (Glossy Emerald Porcelain)
class MobileWalletHeroSection extends StatelessWidget {
  final int coins;
  final VoidCallback? onHowItWorksTap;
  final VoidCallback? onInfoTap;
  final VoidCallback? onBuyCoinsTap;
  final bool showWithdrawalInfo;

  const MobileWalletHeroSection({
    super.key,
    required this.coins,
    this.onHowItWorksTap,
    this.onInfoTap,
    this.onBuyCoinsTap,
    this.showWithdrawalInfo = true,
  });

  @override
  Widget build(BuildContext context) {
    final rupeeValue = (coins * 0.10).toStringAsFixed(2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glossy Mint Total Coins Hero Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: AppColors.walletHeroGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2.0),
            boxShadow: AppGlossyShadows.accentedCard(const Color(0xFF00B96B)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.34),
                ),
                // Soft warm-gold radial halo behind the right-side coin stack
                Positioned(
                  right: -12,
                  top: 10,
                  child: IgnorePointer(
                    child: Container(
                      width: 138,
                      height: 138,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFD54F).withValues(alpha: 0.28),
                            const Color(0xFFFFD54F).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Left side: Total Coins amount & INR value
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Total Coins',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const RankearnCurrencyCoin(size: 28),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _formatCoins(coins),
                                      style: const TextStyle(
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF007A43),
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.2,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1400A86B),
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '≈ ₹$rupeeValue',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0A3A2E),
                                ),
                              ),
                            ),
                            if (onBuyCoinsTap != null) ...[
                              const SizedBox(height: 11),
                              Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                                child: InkWell(
                                  onTap: onBuyCoinsTap,
                                  borderRadius: BorderRadius.circular(11),
                                  child: Container(
                                    decoration:
                                        AppGlossyDecorations.glossyButton(
                                      color: const Color(0xFF00A864),
                                      gradient: AppGlossyGradients.emerald,
                                      radius: 11,
                                      blur: 9,
                                      dy: 3,
                                      borderOpacity: 0.62,
                                    ),
                                    child: const ClipRRect(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: GlossySheenOverlay(
                                              heightFraction: 0.48,
                                              opacity: 0.30,
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 13,
                                              vertical: 7.5,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.add_circle_rounded,
                                                  color: Colors.white,
                                                  size: 15,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  'Add Coins',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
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
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Right side: Coins illustration + Glossy Rate Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 22),
                          const MobileCoinsIllustration(size: 62),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppGlossyGradients.amber,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x38D97706),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const ClipRRect(
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.50,
                                      opacity: 0.42,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      '1 Coin = ₹0.10',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF4E2305),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            showWithdrawalInfo
                                ? 'Minimum withdrawal'
                                : 'Redeem for rewards',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppGlossyColors.navyBody,
                            ),
                          ),
                          Text(
                            showWithdrawalInfo
                                ? '1,000 Coins (₹100)'
                                : 'Unlock Test Series',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF007A43),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Tooltip(
                    message: 'How it works?',
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onHowItWorksTap,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFFFFF), Color(0xFFE6F9F0)],
                            ),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x2600A86B),
                                blurRadius: 7,
                                offset: Offset(0, 2.5),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.info_outline_rounded,
                            size: 16.5,
                            color: AppColors.walletPrimaryGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatCoins(int amount) {
    if (amount >= 1000) {
      final s = amount.toString();
      final lastThree = s.substring(s.length - 3);
      final remaining = s.substring(0, s.length - 3);
      return '$remaining,$lastThree';
    }
    return amount.toString();
  }
}
