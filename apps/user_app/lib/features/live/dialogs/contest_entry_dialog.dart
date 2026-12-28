import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Pure Vector CustomPainter for Contest Entry Dialog background decoration
/// (Ambient watermark rings on top-left + flowing waves on top-right + subtle dots)
class _DialogBackgroundPainter extends CustomPainter {
  final Color themeColor;

  const _DialogBackgroundPainter({required this.themeColor});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Top-Left Concentric Watermark Rings
    canvas.drawCircle(
      Offset.zero,
      82,
      Paint()..color = themeColor.withValues(alpha: 0.06),
    );
    canvas.drawCircle(
      Offset.zero,
      108,
      Paint()
        ..color = themeColor.withValues(alpha: 0.09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 2. Top-Right Ambient Flowing Waves
    final wavePath = Path()
      ..moveTo(size.width * 0.42, 0)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.12,
        size.width * 0.78,
        size.height * 0.22,
        size.width,
        size.height * 0.14,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(
      wavePath,
      Paint()..color = themeColor.withValues(alpha: 0.07),
    );

    final waveInnerPath = Path()
      ..moveTo(size.width * 0.62, 0)
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.16,
        size.width * 0.88,
        size.height * 0.26,
        size.width,
        size.height * 0.22,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(
      waveInnerPath,
      Paint()..color = themeColor.withValues(alpha: 0.05),
    );

    // 3. Subtle floating accent dots
    final dotPaint = Paint()..color = themeColor.withValues(alpha: 0.28);
    canvas.drawCircle(Offset(size.width * 0.90, 42), 3.0, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.20, 56), 2.5, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.11, 122), 2.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _DialogBackgroundPainter oldDelegate) =>
      oldDelegate.themeColor != themeColor;
}

/// Glossy Contest Entry Confirmation Modal:
/// - Centered porcelain [Dialog] on desktop/tablet (`>= 650px`)
/// - Flush-bottom glossy sheet on mobile (`< 650px`)
Future<bool?> showContestEntryDialog({
  required BuildContext context,
  required TestModel test,
  required int userCoins,
  bool isPreRegister = false,
  VoidCallback? onOpenWallet,
}) {
  final isMobile = MediaQuery.sizeOf(context).width < 650;

  if (isMobile) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8A0F172A),
      builder: (ctx) => SafeArea(
        top: false,
        child: _ContestEntrySheetBody(
          test: test,
          userCoins: userCoins,
          isPreRegister: isPreRegister,
          isBottomSheet: true,
          onOpenWallet: onOpenWallet,
        ),
      ),
    );
  }

  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x8A0F172A),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: _ContestEntrySheetBody(
          test: test,
          userCoins: userCoins,
          isPreRegister: isPreRegister,
          isBottomSheet: false,
          onOpenWallet: onOpenWallet,
        ),
      ),
    ),
  );
}

class _ContestEntrySheetBody extends StatelessWidget {
  final TestModel test;
  final int userCoins;
  final bool isPreRegister;
  final bool isBottomSheet;
  final VoidCallback? onOpenWallet;

  const _ContestEntrySheetBody({
    required this.test,
    required this.userCoins,
    required this.isPreRegister,
    required this.isBottomSheet,
    this.onOpenWallet,
  });

  String _formatShortDate(DateTime? dt) {
    if (dt == null) return 'Live Now';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'pm' : 'am';
    return '${dt.day} $m, ${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final entryFee = test.entryFeeCoins;
    final isInsufficient = userCoins < entryFee;
    // Match Upcoming Live Quiz & Play Again golden-amber tone for pre-register
    final primaryColor = isPreRegister
        ? const Color(0xFFF57C08)
        : const Color(0xFF4F46E5);
    final primaryGradient = isPreRegister
        ? AppGlossyGradients.amber
        : AppGlossyGradients.glossyFromColor(const Color(0xFF4F46E5));
    final badgeLight = isPreRegister
        ? const Color(0xFFFFFBEB)
        : const Color(0xFFEEF2FF);
    final badgeTextColor = isPreRegister
        ? const Color(0xFFD97706)
        : const Color(0xFF4338CA);
    final borderRadius = isBottomSheet
        ? const BorderRadius.vertical(top: Radius.circular(28))
        : BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        gradient: isPreRegister
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFFAF0),
                  Color(0xFFFFF1D6),
                ],
                stops: [0.0, 0.55, 1.0],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF7F8FF),
                  Color(0xFFEEF2FF),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
        borderRadius: borderRadius,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: [
          const BoxShadow(
            color: Color(0x380F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            // Background Vector Decoration
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _DialogBackgroundPainter(themeColor: primaryColor),
                ),
              ),
            ),

            // Upper Candy-Glass Dome Sheen
            const Positioned.fill(
              child: IgnorePointer(
                child: GlossySheenOverlay(
                  heightFraction: 0.28,
                  opacity: 0.52,
                ),
              ),
            ),

            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                isBottomSheet ? 10 : 24,
                20,
                isBottomSheet ? 22 : 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBottomSheet) ...[
                    Center(
                      child: Container(
                        width: 42,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 1. 3D Glossy Hero Dome Badge with LivePulseMotion
                  LivePulseMotion(
                    pulseColor: primaryColor,
                    maxRadius: isPreRegister ? 0.0 : 12.0,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor.withValues(alpha: 0.14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.72),
                          width: 1.4,
                        ),
                      ),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: primaryGradient,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withValues(alpha: 0.40),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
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
                              Icon(
                                isPreRegister
                                    ? Icons.how_to_reg_rounded
                                    : (test.isTournament
                                        ? Icons.emoji_events_rounded
                                        : Icons.podcasts_rounded),
                                color: Colors.white,
                                size: 28,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Title & Glossy Status Pill
                  Text(
                    isPreRegister
                        ? (test.isTournament
                            ? 'Pre-Register Tournament'
                            : 'Pre-Register Live Quiz')
                        : (test.isTournament
                            ? 'Confirm Tournament Entry'
                            : 'Confirm Live Quiz Entry'),
                    style: const TextStyle(
                      fontSize: 19.5,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 7),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white, badgeLight],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 2.5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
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
                              horizontal: 12,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isPreRegister
                                      ? Icons.calendar_today_rounded
                                      : (test.isTournament
                                          ? Icons.emoji_events_outlined
                                          : Icons.sensors_rounded),
                                  size: 12,
                                  color: badgeTextColor,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isPreRegister
                                      ? (test.isTournament
                                          ? 'UPCOMING TOURNAMENT'
                                          : 'UPCOMING LIVE QUIZ')
                                      : (test.isTournament
                                          ? 'LIVE TOURNAMENT'
                                          : 'LIVE QUIZ NOW'),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.3,
                                    color: badgeTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Glossy Test Title Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFF)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        GlossyIconPod(
                          icon: Icons.school_rounded,
                          gradient: primaryGradient,
                          color: primaryColor,
                          size: 30,
                          iconSize: 16,
                          circle: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            test.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppGlossyColors.navyHeading,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. Glossy Financial Breakdown Card
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF6F8FE)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 1.6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x141E293B),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          icon: Icons.confirmation_number_rounded,
                          iconGradient: AppGlossyGradients.amber,
                          iconColor: const Color(0xFFF59E0B),
                          label: 'Entry Fee',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppGlossyGradients.amber,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    width: 1.0,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x33D97706),
                                      blurRadius: 4,
                                      offset: Offset(0, 1.5),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '₹',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '$entryFee Coins',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (isPreRegister && test.scheduledStartTime != null) ...[
                          const SizedBox(height: 8),
                          _buildDetailRow(
                            icon: Icons.access_time_filled_rounded,
                            iconGradient: AppGlossyGradients.blue,
                            iconColor: const Color(0xFF2563EB),
                            label: 'Starts At',
                            value: _formatShortDate(test.scheduledStartTime),
                          ),
                        ],

                        const SizedBox(height: 8),
                        _buildDetailRow(
                          icon: Icons.account_balance_wallet_rounded,
                          iconGradient: AppGlossyGradients.emerald,
                          iconColor: const Color(0xFF10B981),
                          label: 'Your Wallet',
                          value: '$userCoins Coins',
                          valueColor: isInsufficient
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF059669),
                        ),

                        if (!isInsufficient && entryFee > 0) ...[
                          const SizedBox(height: 8),
                          _buildDetailRow(
                            icon: Icons.receipt_long_rounded,
                            iconGradient: AppGlossyGradients.glossyFromColor(
                              const Color(0xFF64748B),
                            ),
                            iconColor: const Color(0xFF64748B),
                            label: 'Balance After',
                            value: '${userCoins - entryFee} Coins',
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 5. Warning banner if insufficient coins
                  if (isInsufficient) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
                        ),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: const Color(0xFFFECDD3),
                          width: 1.2,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Insufficient coins in wallet to enter this contest.',
                              style: TextStyle(
                                color: Color(0xFFDC2626),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // 6. Action Buttons: Glossy Porcelain Cancel + Glossy Primary CTA
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: _buildCancelButton(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: isInsufficient
                            ? _buildPrimaryButton(
                                context: context,
                                label: 'Top-up Coins',
                                icon: Icons.add_circle_outline_rounded,
                                gradient: AppGlossyGradients.emerald,
                                glowColor: const Color(0xFF00A864),
                                onTap: () {
                                  Navigator.of(context).pop(false);
                                  onOpenWallet?.call();
                                },
                              )
                            : _buildPrimaryButton(
                                context: context,
                                label: isPreRegister
                                    ? (entryFee > 0
                                        ? 'Pay & Register'
                                        : 'Register Free')
                                    : (entryFee > 0
                                        ? 'Pay & Join Test'
                                        : 'Join Test'),
                                icon: isPreRegister
                                    ? Icons.how_to_reg_rounded
                                    : Icons.play_arrow_rounded,
                                gradient: primaryGradient,
                                glowColor: primaryColor,
                                onTap: () => Navigator.of(context).pop(true),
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
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required LinearGradient iconGradient,
    required Color iconColor,
    required String label,
    String? value,
    Widget? trailing,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEFF4FA), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Row(
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: iconGradient,
            color: iconColor,
            size: 28,
            iconSize: 15,
            circle: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null)
            trailing
          else
            Text(
              value ?? '',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.2,
                color: valueColor ?? AppGlossyColors.navyHeading,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
        ),
        borderRadius: radius,
        border: Border.all(
          color: const Color(0xFFD5E0F5),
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
          onTap: () => Navigator.of(context).pop(false),
          borderRadius: radius,
          child: const Center(
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF334155),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required LinearGradient gradient,
    required Color glowColor,
    required VoidCallback onTap,
  }) {
    final radius = BorderRadius.circular(14);
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.62),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.38),
            blurRadius: 12,
            offset: const Offset(0, 5),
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
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.36,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 18),
                        const SizedBox(width: 7),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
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
