import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Redesigned Luxury Glossy Porcelain Profile Hero Card.
/// - Matches Rankearn's unified 28px double-rim white glass edge across tabs
/// - Soft pearlescent silk backdrop (subtle golden ambient aura for PRO members)
/// - Crisp animated golden [ProAvatarRing], single clean PRO crown pill,
///   frosted contact chips, exam goal selector, and elevated floating My Rank card.
class ProfileHeroCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onEditProfile;
  final VoidCallback onChangeAvatar;
  final VoidCallback onSelectRole;
  final VoidCallback? onRankTap;
  final String? rankLabel;
  final bool isDesktop;

  const ProfileHeroCard({
    super.key,
    required this.profile,
    required this.onEditProfile,
    required this.onChangeAvatar,
    required this.onSelectRole,
    this.onRankTap,
    this.rankLabel,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPro = profile.isPro;
    final outerAccent = isPro
        ? const Color(0xFFF59E0B)
        : const Color(0xFF7C3AED);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: isDesktop ? 196.0 : 0.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.0),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPro
              ? const [
                  Color(0xFFFFFDF5), // Warm pearl cream
                  Color(0xFFFFFFFF), // Pure porcelain
                  Color(0xFFF5F3FF), // Soft lavender silk
                  Color(0xFFFFF7E6), // Champagne glow edge
                ]
              : const [
                  Color(0xFFF8FAFF), // Soft sky porcelain
                  Color(0xFFFFFFFF), // Pure porcelain
                  Color(0xFFF5F3FF), // Soft lavender silk
                  Color(0xFFEEF2FF), // Cool indigo tint
                ],
          stops: const [0.0, 0.34, 0.72, 1.0],
        ),
        border: Border.all(color: Colors.white, width: 3.0),
        boxShadow: [
          BoxShadow(
            color: outerAccent.withValues(alpha: isPro ? 0.14 : 0.10),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          const BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25.0),
        child: Stack(
          children: [
            // Inner crisp satin hairline matching unified hero cards
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25.0),
                    border: Border.all(
                      color: isPro
                          ? const Color(0xFFFDE68A).withValues(alpha: 0.72)
                          : const Color(0xFFE9E2FF).withValues(alpha: 0.85),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),

            // Top-left soft aura orb
            Positioned(
              top: -70,
              left: -50,
              child: IgnorePointer(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (isPro
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFFC4B5FD))
                            .withValues(alpha: 0.36),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Top-right ambient halo + concentric silk arc rings
            Positioned(
              top: -85,
              right: -55,
              child: IgnorePointer(
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isPro
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF7C3AED))
                        .withValues(alpha: 0.055),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -110,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  width: 330,
                  height: 330,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (isPro
                              ? const Color(0xFFD97706)
                              : const Color(0xFF6D28D9))
                          .withValues(alpha: 0.08),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),

            // Faint decorative watermark icon
            Positioned(
              left: isDesktop ? 210 : null,
              right: isDesktop ? null : -14,
              bottom: -26,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -0.14,
                  child: Icon(
                    isPro
                        ? Icons.workspace_premium_rounded
                        : Icons.auto_awesome_rounded,
                    size: isDesktop ? 132 : 108,
                    color: (isPro
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF8B5CF6))
                        .withValues(alpha: 0.065),
                  ),
                ),
              ),
            ),

            // Top glossy dome sheen
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.34),
            ),

            // Foreground Content
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 28.0 : 16.0,
                vertical: isDesktop ? 24.0 : 18.0,
              ),
              child: isDesktop
                  ? _buildDesktopLayout(context)
                  : _buildMobileLayout(context),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DESKTOP LAYOUT (Identity Left | Floating My Rank Card Right)
  // ---------------------------------------------------------------------------
  Widget _buildDesktopLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return _buildMobileLayout(context);
        }

        final rankWidth = constraints.maxWidth > 760 ? 316.0 : 254.0;
        final avatarRadius = constraints.maxWidth > 720 ? 54.0 : 46.0;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAvatar(radius: avatarRadius),
                  const SizedBox(width: 22),
                  Expanded(
                    child: _buildUserDetails(
                      context,
                      compact: constraints.maxWidth < 720,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: rankWidth,
              child: _buildRankCard(context, compact: rankWidth < 285),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // MOBILE / TABLET LAYOUT
  // ---------------------------------------------------------------------------
  Widget _buildMobileLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 520;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(radius: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildUserDetails(
                      context,
                      compact: true,
                      showContactChips: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildRankCard(context, compact: true),
            ],
          );
        }

        final cardWidth = constraints.maxWidth > 680 ? 260.0 : 210.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAvatar(radius: 42),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildUserDetails(
                      context,
                      compact: constraints.maxWidth < 680,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: cardWidth,
              child: _buildRankCard(
                context,
                compact: constraints.maxWidth < 680,
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // AVATAR (Animated Golden PRO Ring + Refined White-Rimmed Camera Button)
  // ---------------------------------------------------------------------------
  Widget _buildAvatar({double radius = 48}) {
    final photoWidget = ClipOval(
      child: profile.profilePhotoUrl != null &&
              profile.profilePhotoUrl!.isNotEmpty
          ? Image.network(
              profile.profilePhotoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallbackAvatarImage(),
            )
          : _buildFallbackAvatarImage(),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ProAvatarRing(
          isPro: profile.isPro,
          ringWidth: radius >= 50 ? 3.8 : 3.2,
          innerGap: 2.0,
          fallback: Container(
            width: radius * 2,
            height: radius * 2,
            padding: const EdgeInsets.all(3.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: const Color(0xFFE0E7FF),
                width: 1.4,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E4F46E5),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: photoWidget,
          ),
          child: SizedBox(
            width: (radius - (radius >= 50 ? 5.8 : 5.2)) * 2,
            height: (radius - (radius >= 50 ? 5.8 : 5.2)) * 2,
            child: photoWidget,
          ),
        ),

        // Sleek glossy camera badge
        Positioned(
          bottom: 0,
          right: 0,
          child: Tooltip(
            message: 'Change Photo',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onChangeAvatar,
                customBorder: const CircleBorder(),
                child: Container(
                  width: radius >= 50 ? 32 : 28,
                  height: radius >= 50 ? 32 : 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: profile.isPro
                        ? AppGlossyGradients.amber
                        : AppGlossyGradients.purple,
                    border: Border.all(color: Colors.white, width: 2.2),
                    boxShadow: AppGlossyShadows.glow(
                      profile.isPro
                          ? const Color(0xFFD97706)
                          : const Color(0xFF7D22E8),
                      blur: 8,
                      dy: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: radius >= 50 ? 15 : 13.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackAvatarImage() {
    return Image.asset(
      'assets/images/student_profile_avatar.jpg',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        decoration: const BoxDecoration(
          gradient: AppGlossyGradients.blue,
        ),
        alignment: Alignment.center,
        child: Text(
          profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'A',
          style: AppTypography.displayMedium.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // USER DETAILS (Clean Name + Single PRO Pill + Edit + Contact Chips + Badges)
  // ---------------------------------------------------------------------------
  Widget _buildUserDetails(
    BuildContext context, {
    bool compact = false,
    bool showContactChips = true,
  }) {
    final displayName = profile.name.isNotEmpty ? profile.name : 'Learner';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + Compact Membership Pill (PRO / Free) + Edit Button
        Row(
          children: [
            Flexible(
              child: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.displayMedium.copyWith(
                  fontSize: compact ? 21 : 26,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                  letterSpacing: -0.5,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Single Compact Membership Badge (PRO / Free)
            Container(
              padding: EdgeInsets.fromLTRB(
                compact ? 5 : 6,
                compact ? 3 : 3.5,
                compact ? 8 : 9,
                compact ? 3 : 3.5,
              ),
              decoration: BoxDecoration(
                gradient: profile.isPro
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFD54F),
                          Color(0xFFF59E0B),
                          Color(0xFFD97706),
                        ],
                      )
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFFEF3C7)],
                      ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: profile.isPro
                      ? Colors.white.withValues(alpha: 0.9)
                      : const Color(0xFFFDE68A),
                  width: 1.1,
                ),
                boxShadow: profile.isPro
                    ? const [
                        BoxShadow(
                          color: Color(0x40F59E0B),
                          blurRadius: 8,
                          offset: Offset(0, 2.5),
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: Color(0x14D97706),
                          blurRadius: 5,
                          offset: Offset(0, 1.5),
                        ),
                      ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: compact ? 15 : 17,
                    height: compact ? 15 : 17,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: profile.isPro
                          ? Colors.white.withValues(alpha: 0.28)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.16),
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: compact ? 10.5 : 11.5,
                      color: profile.isPro
                          ? Colors.white
                          : const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 4.5),
                  Text(
                    profile.isPro ? 'PRO' : 'Free',
                    style: AppTypography.captionBold.copyWith(
                      color: profile.isPro
                          ? Colors.white
                          : const Color(0xFF92400E),
                      fontSize: compact ? 10.5 : 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: profile.isPro ? 0.35 : 0.1,
                      shadows: profile.isPro
                          ? const [
                              Shadow(
                                color: Color(0x3378350F),
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Tooltip(
              message: 'Edit Profile',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onEditProfile,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: compact ? 28 : 31,
                    height: compact ? 28 : 31,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                      ),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140F172A),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      size: compact ? 13.5 : 15,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        if (showContactChips) ...[
          SizedBox(height: compact ? 8 : 10),
          _buildContactChips(compact: compact),
        ],
      ],
    );
  }

  Widget _buildContactChips({bool compact = false}) {
    final displayEmail = profile.email.isNotEmpty
        ? profile.email
        : 'Add email address';
    final displayPhone = (profile.phone != null && profile.phone!.isNotEmpty)
        ? profile.phone!
        : 'Add phone';
    final displayLocation = (profile.state != null && profile.state!.isNotEmpty)
        ? profile.state!
        : 'Add location';
    final gap = compact ? 5.0 : 6.0;

    final phoneItem = _buildInfoChip(
      icon: Icons.phone_rounded,
      text: displayPhone,
      accent: const Color(0xFF059669),
      gradient: AppGlossyGradients.emerald,
      compact: compact,
    );
    final addressItem = _buildInfoChip(
      icon: Icons.location_on_rounded,
      text: displayLocation,
      accent: const Color(0xFF7C3AED),
      gradient: AppGlossyGradients.purple,
      compact: compact,
    );
    final goalItem = InkWell(
      onTap: onSelectRole,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlossyIconPod(
            icon: Icons.school_rounded,
            gradient: AppGlossyGradients.purple,
            color: const Color(0xFF7C3AED),
            size: compact ? 20.0 : 22.0,
            iconSize: compact ? 11.5 : 12.5,
            circle: true,
            showShadow: true,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              profile.examPreparingFor ?? 'Select Goal',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11 : 13,
                fontWeight: FontWeight.w700,
                color: AppGlossyColors.navyHeading,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
    final joinedItem = _buildInfoChip(
      icon: Icons.calendar_today_rounded,
      text: 'Joined ${_formatJoinedDate(profile.createdAt)}',
      accent: const Color(0xFFD97706),
      gradient: AppGlossyGradients.amber,
      compact: compact,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInfoChip(
          icon: Icons.email_rounded,
          text: displayEmail,
          accent: const Color(0xFF2563EB),
          gradient: AppGlossyGradients.blue,
          compact: compact,
        ),
        SizedBox(height: gap),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 265) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  phoneItem,
                  SizedBox(height: gap),
                  addressItem,
                  SizedBox(height: gap),
                  goalItem,
                  SizedBox(height: gap),
                  joinedItem,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.42,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      phoneItem,
                      SizedBox(height: gap),
                      goalItem,
                    ],
                  ),
                ),
                SizedBox(width: compact ? 8 : 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      addressItem,
                      SizedBox(height: gap),
                      joinedItem,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  static String _formatJoinedDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color accent,
    required Gradient gradient,
    bool compact = false,
  }) {
    final podSize = compact ? 20.0 : 22.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: icon,
          gradient: gradient,
          color: accent,
          size: podSize,
          iconSize: compact ? 11.5 : 12.5,
          circle: true,
          showShadow: true,
        ),
        SizedBox(width: compact ? 5.5 : 8),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.w600,
              color: AppGlossyColors.navyHeading.withValues(alpha: 0.85),
              letterSpacing: -0.1,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // FLOATING MY RANK CARD (Elevated Glossy Porcelain with Real Rank & Goal)
  // ---------------------------------------------------------------------------
  Widget _buildRankCard(BuildContext context, {bool compact = false}) {
    final rawRank = rankLabel?.trim() ?? '';
    final hasValidRank =
        rawRank.isNotEmpty && rawRank != '-' && rawRank != '#-';
    final displayRank = hasValidRank
        ? (rawRank.startsWith('#') ? rawRank : '#$rawRank')
        : '—';

    final coins = profile.coins < 0 ? 0 : profile.coins;
    const step = 1000;
    final nextMilestone = ((coins ~/ step) + 1) * step;
    final remaining = nextMilestone - coins;
    final progress = (coins % step) / step;
    final isPro = profile.isPro;
    final accent = isPro
        ? const Color(0xFFF59E0B)
        : const Color(0xFF2563EB);

    String fmt(int n) => n.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onRankTap,
            borderRadius: BorderRadius.circular(20),
            hoverColor: accent.withValues(alpha: 0.04),
            splashColor: accent.withValues(alpha: 0.10),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.44,
                    opacity: 0.46,
                  ),
                ),
                Positioned(
                  top: -22,
                  right: -22,
                  child: IgnorePointer(
                    child: Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withAlpha(20),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -36,
                  right: -36,
                  child: IgnorePointer(
                    child: Container(
                      width: 114,
                      height: 114,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withAlpha(18),
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -6,
                  bottom: -12,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.14,
                      child: Icon(
                        Icons.emoji_events_rounded,
                        size: 68,
                        color: accent.withAlpha(16),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 14.0 : 18.0,
                    vertical: compact ? 14.0 : 17.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildRankShieldBadge(
                            size: compact ? 42 : 48,
                            isPro: isPro,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MY RANK',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppGlossyColors.navyBody,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  displayRank,
                                  style: AppTypography.metricValue.copyWith(
                                    fontSize: compact ? 24 : 28,
                                    color: AppGlossyColors.navyHeading,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFF1F5FF),
                                ],
                              ),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.22),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.16),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.chevron_right_rounded,
                              color: isPro
                                  ? const Color(0xFFB45309)
                                  : const Color(0xFF1D4ED8),
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),

                      // Thick glossy progress bar
                      Container(
                        height: 10,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isPro
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFE2EBF7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                            width: 0.9,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: progress > 0
                              ? FractionallySizedBox(
                                  widthFactor: progress.clamp(0.05, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: isPro
                                          ? AppGlossyGradients.amber
                                          : AppGlossyGradients.emerald,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: AppGlossyShadows.glow(
                                        isPro
                                            ? const Color(0xFFF59E0B)
                                            : const Color(0xFF16A34A),
                                        blur: 6,
                                        dy: 0,
                                      ),
                                    ),
                                    child: const GlossySheenOverlay(
                                      heightFraction: 0.5,
                                      opacity: 0.44,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 9),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.monetization_on_rounded,
                                  size: 13.5,
                                  color: isPro
                                      ? const Color(0xFFD97706)
                                      : const Color(0xFF059669),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Goal: ${fmt(nextMilestone)} Coins',
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.microTag.copyWith(
                                      color: AppGlossyColors.navyHeading,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${fmt(remaining)} to go',
                              style: AppTypography.microTag.copyWith(
                                color: isPro
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF1D4ED8),
                                fontWeight: FontWeight.w800,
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
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3D GLOSSY RANK BADGE (Gold Trophy for PRO | Royal Blue Star for Free)
  // ---------------------------------------------------------------------------
  Widget _buildRankShieldBadge({double size = 46, bool isPro = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isPro ? AppGlossyGradients.amber : AppGlossyGradients.blue,
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: AppGlossyShadows.glow(
          isPro ? const Color(0xFFD97706) : const Color(0xFF2563EB),
          blur: 12,
          dy: 4,
        ),
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.48,
                opacity: 0.48,
              ),
            ),
            Icon(
              isPro ? Icons.emoji_events_rounded : Icons.shield_rounded,
              color: isPro
                  ? Colors.white.withValues(alpha: 0.30)
                  : Colors.white.withValues(alpha: 0.28),
              size: size * 0.60,
            ),
            Icon(
              isPro ? Icons.emoji_events_rounded : Icons.star_rounded,
              color: isPro ? Colors.white : const Color(0xFFFFE033),
              size: size * 0.48,
              shadows: [
                Shadow(
                  color: isPro
                      ? const Color(0x5578350F)
                      : const Color(0x551E3A8A),
                  blurRadius: 4,
                  offset: const Offset(0, 1.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
