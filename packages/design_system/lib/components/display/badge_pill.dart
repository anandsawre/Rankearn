import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/radii.dart';
import '../../tokens/typography.dart';
import '../../tokens/glossy_theme.dart';

/// Rankearn Coin Display Pill (Header & Wallet) matching reference image
class AppCoinPill extends StatelessWidget {
  final int coins;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;
  final bool compact;

  const AppCoinPill({
    super.key,
    required this.coins,
    this.onTap,
    this.onAddTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFDF2), Color(0xFFFFF3C4), Color(0xFFFFE79E)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: AppRadii.borderPill,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33D97706),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
          BoxShadow(
            color: Color(0x14B45309),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadii.borderPill,
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.48, opacity: 0.42),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.horizontal(
                    left: const Radius.circular(999),
                    right: compact ? const Radius.circular(999) : Radius.zero,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: compact ? 3 : 4,
                      top: compact ? 2 : 3,
                      bottom: compact ? 2 : 3,
                      right: compact ? 6 : 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: compact ? 18 : 22,
                          height: compact ? 18 : 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFEC70),
                                Color(0xFFF59E0B),
                                Color(0xFFD97706),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.72),
                              width: 1.0,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x40D97706),
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.monetization_on,
                              color: Colors.white,
                              size: compact ? 13 : 15,
                            ),
                          ),
                        ),
                        SizedBox(width: compact ? 4 : 6),
                        Text(
                          _formatCoins(coins),
                          style: TextStyle(
                            fontSize: compact ? 11 : 13,
                            fontWeight: FontWeight.w800,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!compact)
                  InkWell(
                    onTap: onAddTap ?? onTap,
                    borderRadius: AppRadii.borderPill,
                    child: Container(
                      margin: const EdgeInsets.only(right: 3, left: 2),
                      width: 21,
                      height: 21,
                      decoration: BoxDecoration(
                        gradient: AppGlossyGradients.emerald,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.72),
                          width: 1.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x4710B981),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.add, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCoins(int amount) {
    if (amount >= 1000) {
      final str = amount.toString();
      final regex = RegExp(r'(\d+?)(?=(\d{3})+$)');
      return str.replaceAllMapped(regex, (match) => '${match[1]},');
    }
    return '$amount';
  }
}

/// Rankearn PRO Member Badge
class AppProBadge extends StatelessWidget {
  final double scale;

  const AppProBadge({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 2 * scale),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: AppRadii.borderPill,
        boxShadow: [
          BoxShadow(
            color: AppColors.coinGold.withAlpha(80),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: Colors.white, size: 10 * scale),
          SizedBox(width: 3 * scale),
          Text(
            'PRO',
            style: AppTypography.microTag.copyWith(
              color: Colors.white,
              fontSize: 9 * scale,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic Status Pill (Active, Pending, Suspended, Completed, etc.)
class AppStatusPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const AppStatusPill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
  });

  factory AppStatusPill.active({String label = 'Active'}) => AppStatusPill(
    label: label,
    bg: AppColors.brandPrimaryLight,
    fg: AppColors.brandPrimaryDark,
  );

  factory AppStatusPill.pending({String label = 'Pending'}) => AppStatusPill(
    label: label,
    bg: AppColors.coinGoldLight,
    fg: const Color(0xFFB45309),
  );

  factory AppStatusPill.rejected({String label = 'Rejected'}) => AppStatusPill(
    label: label,
    bg: AppColors.errorRoseLight,
    fg: AppColors.errorRose,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.borderPill),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.microTag.copyWith(
          color: fg,
          fontSize: 9,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Tokenized Live Status Indicator Pill (Header, Battle Tables, Contests)
class AppLivePill extends StatelessWidget {
  final String label;
  final bool showDot;

  const AppLivePill({
    super.key,
    this.label = 'Live',
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: const BoxDecoration(
        color: AppColors.liveRedLight,
        borderRadius: AppRadii.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.liveRed,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontHeading,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.liveRed,
            ),
          ),
        ],
      ),
    );
  }
}

