import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

/// Profile Hero Card: Iridescent pastel mesh gradient with student details,
/// circular avatar with camera action, role pills, and embedded Rank Card.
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
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: isDesktop ? 215.0 : 0.0),
      decoration: BoxDecoration(
        // Iridescent mint-cyan to electric violet pastel gradient matching reference
        gradient: const LinearGradient(
          colors: [
            Color(0xFF86EFAC), // Soft bright mint
            Color(0xFFA7F3D0), // Pastel seafoam
            Color(0xFF93C5FD), // Sky blue
            Color(0xFFC4B5FD), // Lavender purple
            Color(0xFFE9D5FF), // Soft lilac
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.25, 0.55, 0.85, 1.0],
        ),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.porcelainCard,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.0),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.40, opacity: 0.24),
            ),
            // Ambient soft light beam overlay
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(45),
                ),
              ),
            ),

            // Content padding with balanced vertical breathing room matching other tabs
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 26.0 : 16.0,
                vertical: isDesktop ? 24.0 : 16.0,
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
  // DESKTOP LAYOUT (Horizontal Row: User Info Left | Rank Card Right)
  // ---------------------------------------------------------------------------
  Widget _buildDesktopLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 580) {
          return _buildMobileLayout(context);
        }

        final rankWidth = constraints.maxWidth > 750 ? 310.0 : 240.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Avatar + Details
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAvatar(radius: constraints.maxWidth > 700 ? 52 : 44),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildUserDetails(
                      context,
                      compact: constraints.maxWidth < 700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),

            // Right: Rank Card
            SizedBox(
              width: rankWidth,
              child: _buildRankCard(context, compact: rankWidth < 280),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // MOBILE LAYOUT (Responsive Split or Stack)
  // ---------------------------------------------------------------------------
  Widget _buildMobileLayout(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 500;

        if (isCompact) {
          // Narrow mobile: Stack user details and Rank card vertically
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(radius: 36),
                  const SizedBox(width: 14),
                  Expanded(child: _buildUserDetails(context, compact: true)),
                ],
              ),
              const SizedBox(height: 16),
              _buildRankCard(context),
            ],
          );
        }

        // Tablet / larger mobile: Side-by-side with Rank Card on the right
        final cardWidth = constraints.maxWidth > 650 ? 250.0 : 190.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(radius: 38),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildUserDetails(
                      context,
                      compact: constraints.maxWidth < 650,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: cardWidth,
              child: _buildRankCard(
                context,
                compact: constraints.maxWidth < 650,
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // AVATAR WIDGET (With Camera Badge Action)
  // ---------------------------------------------------------------------------
  Widget _buildAvatar({double radius = 42}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Outer glow & circular ring (Animated golden ring for PRO members)
        ProAvatarRing(
          isPro: profile.isPro,
          ringWidth: 3.4,
          innerGap: 1.8,
          fallback: Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x220F172A),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child:
                  profile.profilePhotoUrl != null &&
                      profile.profilePhotoUrl!.isNotEmpty
                  ? Image.network(
                      profile.profilePhotoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildFallbackAvatarImage(),
                    )
                  : _buildFallbackAvatarImage(),
            ),
          ),
          child: SizedBox(
            width: (radius - 5.2) * 2,
            height: (radius - 5.2) * 2,
            child: ClipOval(
              child:
                  profile.profilePhotoUrl != null &&
                      profile.profilePhotoUrl!.isNotEmpty
                  ? Image.network(
                      profile.profilePhotoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildFallbackAvatarImage(),
                    )
                  : _buildFallbackAvatarImage(),
            ),
          ),
        ),

        // Camera Action Button
        Positioned(
          bottom: -2,
          right: -2,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onChangeAvatar,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.purple,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: AppGlossyShadows.glow(
                    const Color(0xFF7D22E8),
                    blur: 8,
                    dy: 2,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 14,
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
        color: const Color(0xFF0284C7),
        alignment: Alignment.center,
        child: Text(
          profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'A',
          style: AppTypography.displayMedium.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // USER DETAILS (Name, Edit Icon, Contact, Location, Role & Gold Member Badges)
  // ---------------------------------------------------------------------------
  Widget _buildUserDetails(BuildContext context, {bool compact = false}) {
    final displayName = profile.name.isNotEmpty ? profile.name : 'Aman Kumar';
    final displayEmail = profile.email.isNotEmpty
        ? profile.email
        : 'aman.kumar@example.com';
    final displayPhone = (profile.phone != null && profile.phone!.isNotEmpty)
        ? profile.phone!
        : '+91 98765 43210';
    final displayLocation = (profile.state != null && profile.state!.isNotEmpty)
        ? profile.state!
        : 'Patna, Bihar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + Gold Member Icon + Edit Button
        Row(
          children: [
            Flexible(
              child: Text(
                displayName,
                style: AppTypography.displayMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: profile.isPro ? 'PRO Member' : 'Gold Member',
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFEF08A), Color(0xFFFACC15)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 13,
                  color: Color(0xFF78350F),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: onEditProfile,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1C182258),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Email Address Row
        Row(
          children: [
            const Icon(
              Icons.email_rounded,
              size: 13,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                displayEmail,
                style: AppTypography.supporting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),

        // Phone Number Row
        Row(
          children: [
            const Icon(
              Icons.phone_rounded,
              size: 13,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                displayPhone,
                style: AppTypography.supporting.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Location Row
        Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 13,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                displayLocation,
                style: AppTypography.supporting.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Badges: Student Role Pill & Gold Member Badge
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Student Role Dropdown Pill (Glossy Frosted Porcelain)
            InkWell(
              onTap: onSelectRole,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 1.4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18182258),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 14,
                      color: Color(0xFF4F46E5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      profile.examPreparingFor ?? 'Student',
                      style: AppTypography.captionBold.copyWith(
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 15,
                      color: AppGlossyColors.navyBody,
                    ),
                  ],
                ),
              ),
            ),

            // Membership Badge (Glossy Gold Member / PRO Member)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
              decoration: BoxDecoration(
                gradient: AppGlossyGradients.amber,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1.2,
                ),
                boxShadow: AppGlossyShadows.glow(
                  const Color(0xFFF59E0B),
                  blur: 8,
                  dy: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      gradient: AppGlossyGradients.purple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 10,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    profile.isPro ? 'PRO Member' : 'Gold Member',
                    style: AppTypography.captionBold.copyWith(
                      color: const Color(0xFF4E2305),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // RANK CARD (Bright Glossy Porcelain with 3D Shield, Real Rank & Progress)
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
    const accent = Color(0xFF3B82F6);

    String fmt(int n) => n.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 24,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onRankTap,
            borderRadius: BorderRadius.circular(18),
            hoverColor: accent.withValues(alpha: 0.04),
            splashColor: accent.withValues(alpha: 0.10),
            child: Stack(
              children: [
                // Top-half glossy dome sheen
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.44,
                    opacity: 0.46,
                  ),
                ),
                // Home-tab matched decorative background (halo + arc + tilted shield)
                Positioned(
                  top: -22,
                  right: -22,
                  child: IgnorePointer(
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withAlpha(20),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -34,
                  right: -34,
                  child: IgnorePointer(
                    child: Container(
                      width: 108,
                      height: 108,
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
                  right: -4,
                  bottom: -10,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -0.12,
                      child: Icon(
                        Icons.shield_rounded,
                        size: 62,
                        color: accent.withAlpha(18),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 14.0 : 18.0,
                    vertical: compact ? 14.0 : 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Row: Glossy Shield + Real Rank + Frosted Chevron Pill
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildRankShieldBadge(size: compact ? 42 : 48),
                          const SizedBox(width: 12),

                          // Rank Header & Real Number
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'My Rank',
                                  style: AppTypography.metricLabel.copyWith(
                                    color: AppGlossyColors.navyBody,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  displayRank,
                                  style: AppTypography.metricValue.copyWith(
                                    color: AppGlossyColors.navyHeading,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Frosted circular chevron pill
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFEAF2FF),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x1F2563EB),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF1D4ED8),
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Glossy Emerald Progress Bar on bright porcelain track
                      Container(
                        height: 9,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2EBF7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                            width: 0.9,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x121E3A8A),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: progress > 0
                              ? FractionallySizedBox(
                                  widthFactor: progress.clamp(0.04, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: AppGlossyGradients.emerald,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: AppGlossyShadows.glow(
                                        const Color(0xFF16A34A),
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
                      const SizedBox(height: 8),

                      // Real Next Coin Milestone & Remaining
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Next Goal: ${fmt(nextMilestone)} Coins',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.microTag.copyWith(
                                color: AppGlossyColors.navyHeading,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${fmt(remaining)} to go',
                            style: AppTypography.microTag.copyWith(
                              color: AppGlossyColors.navyBody,
                              fontWeight: FontWeight.w700,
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
  // 3D GLOSSY RANK SHIELD BADGE (Double-rimmed Blue Dome + Gold Star)
  // ---------------------------------------------------------------------------
  Widget _buildRankShieldBadge({double size = 46}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGlossyGradients.blue,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.glow(
          const Color(0xFF2563EB),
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
              Icons.shield_rounded,
              color: Colors.white.withValues(alpha: 0.28),
              size: size * 0.62,
            ),
            Icon(
              Icons.star_rounded,
              color: const Color(0xFFFFE033),
              size: size * 0.48,
              shadows: const [
                Shadow(
                  color: Color(0x551E3A8A),
                  blurRadius: 4,
                  offset: Offset(0, 1.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
