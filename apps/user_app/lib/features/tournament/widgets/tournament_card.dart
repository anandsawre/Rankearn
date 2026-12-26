import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

/// Responsive Tournament Card:
/// - Desktop: Original horizontal layout with left thumbnail, middle metadata, and right action buttons.
/// - Mobile: Redesigned based on reference design (media_1794906325104_8041b3e2.jpg).
class TournamentCard extends StatelessWidget {
  final TestModel tournament;
  final bool isDesktop;
  final bool isRegistered;
  final VoidCallback onParticipate;
  final VoidCallback onViewDetails;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.isDesktop,
    required this.isRegistered,
    required this.onParticipate,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final entryFee = tournament.entryFeeCoins;
    final isFree = entryFee == 0;
    final prizePool = tournament.prizePoolInRupees > 0
        ? '₹${tournament.prizePoolInRupees.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}'
        : (tournament.winningRewardCoins > 0
            ? '${tournament.winningRewardCoins} Coins'
            : (tournament.entryFeeCoins > 0 ? '₹${tournament.entryFeeCoins * 10}' : 'Rewards Pool'));

    // Real date & progress calculation without fake date subtraction
    final now = DateTime.now();
    final start = tournament.startsAt;
    final end = tournament.endsAt;
    final int totalDays;
    final int passedDays;
    final double progress;

    if (start != null && end != null) {
      totalDays = (end.difference(start).inDays + 1).clamp(1, 365);
      passedDays = (now.difference(start).inDays + 1).clamp(1, totalDays);
      progress = (passedDays / totalDays).clamp(0.0, 1.0);
    } else if (start != null) {
      totalDays = 1;
      passedDays = now.isAfter(start) ? 1 : 0;
      progress = passedDays.toDouble();
    } else {
      totalDays = 1;
      passedDays = 1;
      progress = 1.0;
    }
    final progressPercent = (progress * 100).round();

    // Desktop view: Original desktop layout preserved
    if (isDesktop) {
      return _buildDesktopCard(
        context: context,
        isFree: isFree,
        entryFee: entryFee,
        prizePool: prizePool,
        passedDays: passedDays,
        totalDays: totalDays,
        progress: progress,
        progressPercent: progressPercent,
      );
    }

    // Mobile view: Newly redesigned layout
    return _buildMobileCard(
      context: context,
      isFree: isFree,
      entryFee: entryFee,
      prizePool: prizePool,
      passedDays: passedDays,
      totalDays: totalDays,
      progress: progress,
      progressPercent: progressPercent,
    );
  }

  // ==========================================
  // DESKTOP LAYOUT (PRESERVED AS IT WAS)
  // ==========================================
  Widget _buildDesktopCard({
    required BuildContext context,
    required bool isFree,
    required int entryFee,
    required String prizePool,
    required int passedDays,
    required int totalDays,
    required double progress,
    required int progressPercent,
  }) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: tournament.isLive
            ? const Color(0xFF16A34A)
            : (tournament.isUpcoming ? const Color(0xFF7D22E8) : null),
        borderWidth: 1.8,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.30, opacity: 0.30),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left Thumbnail
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 1.6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1E2C3E78),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 170,
                        height: 110,
                        child: _buildThumbnail(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg + 2),

                  // Middle Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Glossy Status Badge & LIVE CONTEST pill
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: tournament.isLive
                                    ? AppGlossyGradients.crimson
                                    : (tournament.isUpcoming
                                        ? AppGlossyGradients.purple
                                        : AppGlossyGradients.glossyFromColor(
                                            const Color(0xFF64748B),
                                          )),
                                borderRadius: AppRadii.borderPill,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  width: 1.0,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: AppRadii.borderPill,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Positioned.fill(
                                      child: GlossySheenOverlay(
                                        heightFraction: 0.50,
                                        opacity: 0.40,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            tournament.isLive
                                                ? Icons.circle
                                                : (tournament.isUpcoming
                                                    ? Icons
                                                        .calendar_today_rounded
                                                    : Icons
                                                        .check_circle_outline_rounded),
                                            size: 8,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            tournament.isLive
                                                ? 'Running'
                                                : (tournament.isUpcoming
                                                    ? 'Upcoming'
                                                    : 'Completed'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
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
                            if (tournament.isLiveContest) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFEDE9FE),
                                    ],
                                  ),
                                  borderRadius: AppRadii.borderPill,
                                  border: Border.all(
                                    color: AppColors.brandPurple
                                        .withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Text(
                                  'LIVE CONTEST',
                                  style: TextStyle(
                                    color: Color(0xFF6D28D9),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),

                        Text(
                          tournament.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.contestCardTitle.copyWith(
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Meta Row
                        Wrap(
                          spacing: AppSpacing.md + 2,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildMetaChip(
                              icon: Icons.calendar_today_rounded,
                              iconColor: const Color(0xFF7D22E8),
                              text: tournament.datesFormatted,
                            ),
                            _buildMetaChip(
                              icon: Icons.group_rounded,
                              iconColor: const Color(0xFF0677E8),
                              text:
                                  '${tournament.totalParticipants} Participants',
                            ),
                            _buildMetaChip(
                              icon: Icons.monetization_on_rounded,
                              iconColor: isFree
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFF59E0B),
                              text: isFree ? 'Entry: Free' : 'Entry: ₹$entryFee',
                              textColor: isFree
                                  ? const Color(0xFF047857)
                                  : AppGlossyColors.navyHeading,
                              isBoldText: true,
                            ),
                            _buildMetaChip(
                              icon: Icons.emoji_events_rounded,
                              iconColor: const Color(0xFFE11D48),
                              text: 'Prize Pool: $prizePool',
                              isBoldText: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Glossy Progress Row
                        Row(
                          children: [
                            Text(
                              'Day $passedDays of $totalDays',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Container(
                                  height: 8,
                                  color: const Color(0xFFE5ECF7),
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: progress,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: AppGlossyGradients.purple,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: const GlossySheenOverlay(
                                        heightFraction: 0.50,
                                        opacity: 0.42,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '$progressPercent%',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),

                  // Action Buttons (Column)
                  SizedBox(
                    width: 162,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppButton(
                          label: tournament.isPast
                              ? 'View Results'
                              : (tournament.isUpcoming
                                  ? (isRegistered
                                      ? 'Registered'
                                      : 'Register Now')
                                  : (isRegistered
                                      ? 'Play Quiz'
                                      : 'Participate Now')),
                          onPressed: onParticipate,
                          variant: AppButtonVariant.primary,
                          size: AppButtonSize.medium,
                          glossy: true,
                          gradient: AppGlossyGradients.purple,
                          backgroundColor: const Color(0xFF7D22E8),
                          foregroundColor: Colors.white,
                          fullWidth: true,
                          height: 40,
                          borderRadius: BorderRadius.circular(11),
                          leadingIcon: Icon(
                            tournament.isPast
                                ? Icons.leaderboard_rounded
                                : (tournament.isUpcoming
                                    ? (isRegistered
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.calendar_today_rounded)
                                    : Icons.play_arrow_rounded),
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            onTap: onViewDetails,
                            borderRadius: BorderRadius.circular(11),
                            child: Container(
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFEDF2FA),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: AppGlossyColors.divider,
                                  width: 1.3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: AppGlossyColors.navyBody,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MOBILE LAYOUT (REDESIGNED)
  // ==========================================
  Widget _buildMobileCard({
    required BuildContext context,
    required bool isFree,
    required int entryFee,
    required String prizePool,
    required int passedDays,
    required int totalDays,
    required double progress,
    required int progressPercent,
  }) {
    final datesText = tournament.datesFormatted.isNotEmpty
        ? tournament.datesFormatted
        : 'Live Today';

    final participantsCount = '${tournament.totalParticipants}';

    final subtitle = (tournament.syllabus != null && tournament.syllabus!.isNotEmpty)
        ? tournament.syllabus!
        : 'Compete • Live Ranking • Rewards';

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: tournament.isLive
            ? const Color(0xFF7D22E8)
            : (tournament.isUpcoming ? const Color(0xFF0677E8) : null),
        borderWidth: 1.8,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.24, opacity: 0.30),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Section: Title & Right-aligned Animated Live Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tournament.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                                letterSpacing: -0.3,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppGlossyColors.navyBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _buildStatusBadge(),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 2. Frosted Porcelain 3-Column Metadata Strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppGlossyColors.divider,
                        width: 1.1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // 1. Calendar
                        Expanded(
                          child: Row(
                            children: [
                              const GlossyIconPod(
                                icon: Icons.calendar_month_rounded,
                                gradient: AppGlossyGradients.purple,
                                color: Color(0xFF7D22E8),
                                size: 28,
                                iconSize: 15,
                                radius: 8,
                                showShadow: false,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  datesText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppGlossyColors.navyHeading,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          width: 1,
                          height: 24,
                          color: AppGlossyColors.divider,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                        ),

                        // 2. Participants
                        Expanded(
                          child: Row(
                            children: [
                              const GlossyIconPod(
                                icon: Icons.people_alt_rounded,
                                gradient: AppGlossyGradients.blue,
                                color: Color(0xFF0677E8),
                                size: 24,
                                iconSize: 14,
                                circle: true,
                                showShadow: false,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      participantsCount,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                    const Text(
                                      'Participants',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppGlossyColors.navyBody,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          width: 1,
                          height: 24,
                          color: AppGlossyColors.divider,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                        ),

                        // 3. Total Rewards
                        Expanded(
                          child: Row(
                            children: [
                              const GlossyIconPod(
                                icon: Icons.card_giftcard_rounded,
                                gradient: AppGlossyGradients.crimson,
                                color: Color(0xFFE11D48),
                                size: 24,
                                iconSize: 14,
                                circle: true,
                                showShadow: false,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      prizePool,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: AppGlossyColors.navyHeading,
                                      ),
                                    ),
                                    const Text(
                                      'Total Rewards',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppGlossyColors.navyBody,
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

                  const SizedBox(height: 12),

                  // 3. Glossy Progress Bar Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFF16A34A)
                                .withValues(alpha: 0.32),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF16A34A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Day $passedDays of $totalDays',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            height: 8,
                            color: const Color(0xFFE5ECF7),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: AppGlossyGradients.emerald,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: const GlossySheenOverlay(
                                  heightFraction: 0.50,
                                  opacity: 0.42,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$progressPercent%',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 4. Four Glossy Benefit Pods Row
                  Row(
                    children: [
                      _buildMobileBenefitPod(
                        icon: Icons.track_changes_rounded,
                        label: 'Daily\nQuiz',
                        bgColor: const Color(0xFFEFF6FF),
                        borderColor: const Color(0xFFDBEAFE),
                        iconColor: const Color(0xFF0677E8),
                      ),
                      const SizedBox(width: 6),
                      _buildMobileBenefitPod(
                        icon: Icons.bar_chart_rounded,
                        label: 'Live\nLeaderboard',
                        bgColor: const Color(0xFFFEFCE8),
                        borderColor: const Color(0xFFFEF08A),
                        iconColor: const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 6),
                      _buildMobileBenefitPod(
                        icon: Icons.card_giftcard_rounded,
                        label: 'Exciting\nRewards',
                        bgColor: const Color(0xFFFFF1F2),
                        borderColor: const Color(0xFFFECDD3),
                        iconColor: const Color(0xFFE11D48),
                      ),
                      const SizedBox(width: 6),
                      _buildMobileBenefitPod(
                        icon: Icons.workspace_premium_rounded,
                        label: 'E-Certificate\nfor Rankers',
                        bgColor: const Color(0xFFFAF5FF),
                        borderColor: const Color(0xFFE9D5FF),
                        iconColor: const Color(0xFF7D22E8),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 5. Glossy Action Buttons Row
                  Row(
                    children: [
                      // Participate Now Glossy Purple Button
                      Expanded(
                        flex: 5,
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: onParticipate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                gradient: AppGlossyGradients.purple,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.58),
                                  width: 1.2,
                                ),
                                boxShadow: AppGlossyShadows.glow(
                                  const Color(0xFF7D22E8),
                                  blur: 10,
                                  dy: 3,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11),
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 18,
                                            height: 18,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              tournament.isPast
                                                  ? Icons.leaderboard_rounded
                                                  : (tournament.isUpcoming
                                                      ? (isRegistered
                                                          ? Icons
                                                              .check_circle_outline_rounded
                                                          : Icons
                                                              .calendar_today_rounded)
                                                      : Icons
                                                          .play_arrow_rounded),
                                              color: const Color(0xFF7C3AED),
                                              size: 13,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              tournament.isPast
                                                  ? 'View Results'
                                                  : (tournament.isUpcoming
                                                      ? (isRegistered
                                                          ? 'Registered'
                                                          : 'Register Now')
                                                      : (isRegistered
                                                          ? 'Play Quiz'
                                                          : 'Participate Now')),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            color: Colors.white,
                                            size: 15,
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
                      ),
                      const SizedBox(width: 8),

                      // View Details Frosted Porcelain Button
                      Expanded(
                        flex: 4,
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: onViewDetails,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFEDE9FE),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF7D22E8)
                                      .withValues(alpha: 0.32),
                                  width: 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    color: Color(0xFF5B21B6),
                                    size: 15,
                                  ),
                                  SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'View Details',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Color(0xFF5B21B6),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileBenefitPod({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color borderColor,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, bgColor],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: iconColor.withValues(alpha: 0.24),
            width: 1.1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossyIconPod(
              icon: icon,
              color: iconColor,
              size: 24,
              iconSize: 13,
              radius: 7,
              showShadow: false,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyHeading,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helpers for Desktop Thumbnail & Metadata ---
  Widget _buildThumbnail() {
    final hasImg = tournament.thumbnailUrl != null &&
        tournament.thumbnailUrl!.trim().isNotEmpty;

    if (hasImg) {
      return Image.network(
        AppFormatters.webSafeImageUrl(tournament.thumbnailUrl!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallbackThumbnail(),
      );
    }

    return _buildFallbackThumbnail();
  }

  Widget _buildFallbackThumbnail() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGlossyGradients.purple,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: GlossySheenOverlay(
              heightFraction: 0.48,
              opacity: 0.36,
            ),
          ),
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              Icons.emoji_events_rounded,
              size: 62,
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const GlossyIconPod(
                  icon: Icons.emoji_events_rounded,
                  gradient: AppGlossyGradients.amber,
                  color: Color(0xFFF59E0B),
                  size: 36,
                  iconSize: 20,
                  circle: true,
                  showShadow: false,
                ),
                const SizedBox(height: 6),
                Text(
                  tournament.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    shadows: [
                      Shadow(
                        color: Color(0x45000000),
                        blurRadius: 4,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip({
    required IconData icon,
    Color? iconColor,
    required String text,
    Color? textColor,
    bool isBoldText = false,
  }) {
    final effectiveColor = iconColor ?? const Color(0xFF0677E8);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: icon,
          color: effectiveColor,
          size: 22,
          iconSize: 12.5,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isBoldText ? FontWeight.w800 : FontWeight.w700,
            color: textColor ?? AppGlossyColors.navyBody,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    if (tournament.isLive) {
      return _buildLiveBadge();
    } else if (tournament.isUpcoming) {
      return _buildUpcomingBadge();
    } else if (tournament.isPast) {
      return _buildCompletedBadge();
    }
    return _buildLiveBadge();
  }

  Widget _buildUpcomingBadge() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.purple,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1.2,
        ),
        boxShadow: AppGlossyShadows.glow(
          const Color(0xFF7D22E8),
          blur: 6,
          dy: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          alignment: Alignment.center,
          children: const [
            Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.42),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 10,
                    color: Colors.white,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'UPCOMING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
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

  Widget _buildCompletedBadge() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.glossyFromColor(const Color(0xFF64748B)),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          alignment: Alignment.center,
          children: const [
            Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.38),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 10,
                    color: Colors.white,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'ENDED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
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

  Widget _buildLiveBadge() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.crimson,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1.2,
        ),
        boxShadow: AppGlossyShadows.glow(
          const Color(0xFFE11D48),
          blur: 8,
          dy: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Stack(
          alignment: Alignment.center,
          children: const [
            Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.42),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _LiveWaveDot(),
                  SizedBox(width: 4),
                  Text(
                    'LIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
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

/// Animated pulsing ripple dot for the LIVE badge
class _LiveWaveDot extends StatefulWidget {
  const _LiveWaveDot();

  @override
  State<_LiveWaveDot> createState() => _LiveWaveDotState();
}

class _LiveWaveDotState extends State<_LiveWaveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final val = _controller.value;
        return SizedBox(
          width: 14,
          height: 14,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1.0 - val).clamp(0.0, 1.0),
                child: Container(
                  width: 6.0 + (val * 8.0),
                  height: 6.0 + (val * 8.0),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
