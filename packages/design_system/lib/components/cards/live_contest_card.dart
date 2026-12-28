import 'package:flutter/material.dart';
import '../buttons/app_button.dart';
import 'test_card_decoration_painters.dart';
import '../../tokens/colors.dart';
import '../../tokens/icons.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../../tokens/glossy_theme.dart';

/// LiveContestCard strictly adhering to the centralized Rankearn Design System.
/// Supports both LIVE contests (Red theme) and UPCOMING / MEGA contests (Blue theme).
/// Uses centralized tokens for all colors, typography, spacing, radii, shadows, and icons.
class LiveContestCard extends StatelessWidget {
  final String title;
  final String tagline;
  final IconData? icon;
  final String questions;
  final String duration;
  final String joined;
  final String prizePool;
  final String entryFee;
  final String? endsIn;
  final String? countdownTime;
  final String? countdownLabel;
  final String startsAt;
  final bool isLive;
  final String? statusLabel;
  final Color? accentColor;
  final Color? accentLightColor;
  final Color? accentBorderColor;
  final String? primaryButtonLabel;
  final Widget? primaryButtonLeadingIcon;
  final VoidCallback? onJoin;
  final VoidCallback? onShare;

  const LiveContestCard({
    super.key,
    this.title = 'PHYSICS',
    this.tagline = 'TEST & WIN REWARDS!',
    this.icon,
    this.questions = '10 Qs',
    this.duration = '10 Mins',
    this.joined = '0 Joined',
    this.prizePool = '0',
    this.entryFee = '10',
    this.endsIn,
    this.countdownTime,
    this.countdownLabel,
    this.startsAt = '21 Oct, 05:38 am',
    this.isLive = true,
    this.statusLabel,
    this.accentColor,
    this.accentLightColor,
    this.accentBorderColor,
    this.primaryButtonLabel,
    this.primaryButtonLeadingIcon,
    this.onJoin,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent =
        accentColor ?? (isLive ? AppColors.liveRed : AppColors.brandBlue);
    final effectiveAccentLight =
        accentLightColor ??
        (isLive ? AppColors.liveRedLight : AppColors.infoBlueLight);
    final effectiveIcon =
        icon ?? (isLive ? AppIcons.live : Icons.emoji_events_rounded);
    final effectiveStatus = statusLabel ?? (isLive ? 'LIVE NOW' : 'UPCOMING');
    final effectiveCountdown = countdownTime ?? endsIn ?? '210:06:33';
    final effectiveCountdownLabel =
        countdownLabel ?? (isLive ? 'ENDS IN' : 'STARTS IN');
    final effectivePrimaryLabel =
        primaryButtonLabel ?? (isLive ? 'JOIN & WIN COINS' : 'NOTIFY ME');
    final effectivePrimaryIcon =
        primaryButtonLeadingIcon ??
        (isLive
            ? null
            : const Icon(
                Icons.notifications_none_rounded,
                size: 15,
                color: Colors.white,
              ));

    final isAmberTone = effectiveAccent == const Color(0xFFF57C08);
    final effectiveAccentGradient = isAmberTone
        ? AppGlossyGradients.amber
        : AppGlossyGradients.glossyFromColor(effectiveAccent);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: isAmberTone
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFF8E6),
                  Color(0xFFFFEDC2),
                ],
                stops: [0.0, 0.54, 1.0],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFFFFFFF),
                  Color.alphaBlend(
                    effectiveAccent.withAlpha(14),
                    Colors.white,
                  ),
                  Color.alphaBlend(
                    effectiveAccent.withAlpha(28),
                    Colors.white,
                  ),
                ],
                stops: const [0.0, 0.56, 1.0],
              ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white,
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: effectiveAccent.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
          const BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Upper Candy-Glass Dome Sheen across the card
          const Positioned.fill(
            child: IgnorePointer(
              child: GlossySheenOverlay(
                heightFraction: 0.44,
                opacity: 0.42,
              ),
            ),
          ),

          // 2. Soft Radial Accent Glow Bloom (Top-Right / Center Balance)
          Positioned(
            top: -38,
            right: -28,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isAmberTone
                              ? const Color(0xFFFFD524)
                              : effectiveAccent)
                          .withValues(alpha: 0.24),
                      effectiveAccent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Full-Card Flowing Glossy Vector Waves
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: ThemedWaveCardDecorationPainter(
                  accentColor: effectiveAccent,
                  isMobile: true,
                ),
              ),
            ),
          ),

          // 4. Top-Left Curved Diagonal Glossy Corner Accent
          Positioned(
            top: 0,
            left: 0,
            child: CustomPaint(
              size: const Size(112, 112),
              painter: _CornerAccentPainter(
                color: effectiveAccent,
                gradient: effectiveAccentGradient,
              ),
            ),
          ),

          // 2. Main Card Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Row: Floating Broadcast / Award Icon + Title & Tagline
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 3D Glossy Accent Circle Pod with Signal / Trophy Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: effectiveAccentGradient,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 2.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: effectiveAccent.withValues(alpha: 0.34),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.48,
                                opacity: 0.38,
                              ),
                            ),
                            Icon(
                              effectiveIcon,
                              color: Colors.white,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),

                    // Title & Tagline
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              title,
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.surfaceDark,
                                letterSpacing: 0.1,
                              ),
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                isLive
                                    ? AppIcons.trendingUp
                                    : Icons.stars_rounded,
                                color: isLive
                                    ? AppColors.brandOrange
                                    : effectiveAccent,
                                size: 14,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  tagline,
                                  style: AppTypography.captionBold.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Meta Row: Questions • Duration • Joined
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _buildMetaPill(
                          icon: AppIcons.target,
                          accentColor: effectiveAccent,
                          label: questions,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: _buildMetaPill(
                          icon: AppIcons.timer,
                          accentColor: effectiveAccent,
                          label: duration,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: _buildMetaPill(
                          icon: AppIcons.participants,
                          accentColor: effectiveAccent,
                          label: joined,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Middle Stats Container: Glossy Porcelain (Prize Pool | Entry Fee | Ends / Starts In)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.96),
                        Color.lerp(
                          Colors.white,
                          effectiveAccent,
                          0.06,
                        )!,
                      ],
                    ),
                    borderRadius: AppRadii.borderLg,
                    border: Border.all(
                      color: Colors.white,
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: effectiveAccent.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                      const BoxShadow(
                        color: Color(0x0D0F172A),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14.5),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.42,
                            opacity: 0.40,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.md,
                          ),
                          child: Row(
                            children: [
                              // Column 1: PRIZE POOL
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      'PRIZE POOL',
                                      style: AppTypography.microTag.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: effectiveAccentGradient,
                                              border: Border.all(
                                                color: Colors.white.withValues(
                                                  alpha: 0.72,
                                                ),
                                                width: 1.2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: effectiveAccent
                                                      .withValues(alpha: 0.34),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: ClipOval(
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  const Positioned.fill(
                                                    child: GlossySheenOverlay(
                                                      heightFraction: 0.48,
                                                      opacity: 0.42,
                                                    ),
                                                  ),
                                                  Text(
                                                    '₹',
                                                    style: AppTypography
                                                        .microTag
                                                        .copyWith(
                                                          color: AppColors
                                                              .textOnPrimary,
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                prizePool,
                                                style: AppTypography.metricValue
                                                    .copyWith(
                                                      fontSize: 20,
                                                      color: effectiveAccent,
                                                      height: 1.0,
                                                    ),
                                              ),
                                              Text(
                                                'COINS',
                                                style: AppTypography.microTag
                                                    .copyWith(
                                                      fontSize: 8,
                                                      color: effectiveAccent,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Beveled Fading Divider 1
                              _buildStatDivider(effectiveAccent),

                              // Column 2: ENTRY FEE
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      'ENTRY FEE',
                                      style: AppTypography.microTag.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Column(
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            entryFee,
                                            style: AppTypography.metricValue
                                                .copyWith(
                                                  fontSize: 20,
                                                  color: AppColors.surfaceDark,
                                                  height: 1.0,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          entryFee == 'FREE'
                                              ? 'ENTRY'
                                              : 'COINS',
                                          style: AppTypography.microTag
                                              .copyWith(
                                                fontSize: 8,
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Beveled Fading Divider 2
                              _buildStatDivider(effectiveAccent),

                              // Column 3: ENDS IN / STARTS IN
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      effectiveCountdownLabel,
                                      style: AppTypography.microTag.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        effectiveCountdown,
                                        style: AppTypography.metricValue
                                            .copyWith(
                                              fontSize: 17,
                                              color: effectiveAccent,
                                              height: 1.1,
                                            ),
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'HRS  MINS  SECS',
                                        style: AppTypography.microTag.copyWith(
                                          fontSize: 8,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Starts At & Status Pill Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Starts At
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFFFFF), Color(0xFFEEF4FF)],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: effectiveAccent.withValues(alpha: 0.14),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                AppIcons.calendar,
                                color: effectiveAccent,
                                size: 15.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STARTS:',
                                  style: AppTypography.microTag.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  startsAt,
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.surfaceDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),

                    // Glossy Status Badge (LIVE NOW / UPCOMING)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white,
                              effectiveAccentLight,
                            ],
                          ),
                          borderRadius: AppRadii.borderPill,
                          border: Border.all(
                            color: Colors.white,
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: effectiveAccent.withValues(alpha: 0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 2.5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: AppRadii.borderPill,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.42,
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
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: effectiveAccent,
                                        boxShadow: [
                                          BoxShadow(
                                            color: effectiveAccent
                                                .withValues(alpha: 0.55),
                                            blurRadius: 5,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      effectiveStatus,
                                      style: AppTypography.microTag.copyWith(
                                        color: effectiveAccent,
                                        fontWeight: FontWeight.w900,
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
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Bottom Action Buttons: Primary + SHARE
                Row(
                  children: [
                    // Primary Button (Join or Notify)
                    Expanded(
                      flex: 12,
                      child: AppButton(
                        label: effectivePrimaryLabel,
                        size: AppButtonSize.medium,
                        height: 44,
                        leadingIcon: effectivePrimaryIcon,
                        backgroundColor: effectiveAccent,
                        foregroundColor: AppColors.textOnPrimary,
                        gradient: isAmberTone ? AppGlossyGradients.amber : null,
                        borderRadius: BorderRadius.circular(12),
                        glossy: true,
                        onPressed: onJoin,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    // Crisp Glossy Porcelain Share Button
                    Expanded(
                      flex: 7,
                      child: _buildGlossyShareButton(onShare),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider(Color accent) {
    return Container(
      width: 1.4,
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.0),
            const Color(0xFFD5DFEE),
            const Color(0xFFD5DFEE),
            accent.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.2, 0.8, 1.0],
        ),
      ),
    );
  }

  Widget _buildGlossyShareButton(VoidCallback? onTap) {
    final radius = BorderRadius.circular(12);
    return Container(
      height: 44,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF4FF)],
        ),
        borderRadius: radius,
        border: Border.all(
          color: const Color(0xFFDCE5F5),
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x141E293B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.44,
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.share,
                      color: AppGlossyColors.navyHeading,
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'SHARE',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetaPill({
    required IconData icon,
    required Color accentColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.92),
            Color.lerp(Colors.white, accentColor, 0.05)!,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.12),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accentColor, size: 13.5),
          const SizedBox(width: 4.5),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: AppGlossyColors.navyHeading,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter for drawing a sculpted 3D glossy top-left corner ribbon.
class _CornerAccentPainter extends CustomPainter {
  final Color color;
  final LinearGradient? gradient;

  const _CornerAccentPainter({
    required this.color,
    this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.20, 0, size.height)
      ..close();

    // 1. Soft tinted drop shadow / glow behind the ribbon curve
    final shadowPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width + 5, 0)
      ..quadraticBezierTo(
        size.width * 0.40,
        size.height * 0.26,
        0,
        size.height + 5,
      )
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = color.withAlpha(72)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // 2. Rich multi-stop glossy gradient fill
    final fillShader = (gradient != null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient!.colors,
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  HSLColor.fromColor(color)
                      .withLightness(
                        (HSLColor.fromColor(color).lightness + 0.14)
                            .clamp(0.0, 0.90),
                      )
                      .toColor(),
                  color,
                  HSLColor.fromColor(color)
                      .withLightness(
                        (HSLColor.fromColor(color).lightness - 0.10)
                            .clamp(0.08, 1.0),
                      )
                      .toColor(),
                ],
              ))
        .createShader(rect);
    canvas.drawPath(
      path,
      Paint()
        ..shader = fillShader
        ..style = PaintingStyle.fill,
    );

    // 3. Clipped candy-glass diagonal sheen & specular dome glow
    canvas.save();
    canvas.clipPath(path);

    // Top-left specular radial bloom
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.14),
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha(135),
            Colors.white.withAlpha(0),
          ],
        ).createShader(rect),
    );

    // Swept glass reflection band
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.72, 0)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.18,
        0,
        size.height * 0.64,
      )
      ..close();
    canvas.drawPath(
      sheenPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha(95),
            Colors.white.withAlpha(16),
          ],
        ).createShader(rect),
    );

    // Crisp inner specular arc
    final innerArc = Path()
      ..moveTo(size.width * 0.14, 0)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.16,
        0,
        size.height * 0.76,
      );
    canvas.drawPath(
      innerArc,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.white.withAlpha(15),
            Colors.white.withAlpha(150),
            Colors.white.withAlpha(20),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    canvas.restore();

    // 4. Crisp outer curved rim highlight
    final rimPath = Path()
      ..moveTo(size.width * 0.96, 0)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.20,
        0,
        size.height * 0.96,
      );
    canvas.drawPath(
      rimPath,
      Paint()
        ..color = Colors.white.withAlpha(110)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerAccentPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.gradient != gradient;
}
