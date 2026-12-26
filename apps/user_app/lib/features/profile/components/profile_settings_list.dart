import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Account & Settings + Legal & About + Logout Section:
/// - Pure white rounded cards with distinct circular icons and subtitles
/// - Terms, Privacy, Version v1.0.0
/// - Vibrant pink/coral Logout Button with confirmation dialog
/// - Responsive: Stacks on mobile, dual-column on desktop
class ProfileSettingsList extends StatelessWidget {
  final VoidCallback onPersonalInformation;
  final VoidCallback onNotificationSettings;
  final VoidCallback onAppSettings;
  final VoidCallback onHelpSupport;
  final VoidCallback onInviteFriends;
  final VoidCallback onTermsConditions;
  final VoidCallback onPrivacyPolicy;
  final VoidCallback? onContactUs;
  final VoidCallback? onSocialHandles;
  final VoidCallback onAboutRankearn;
  final VoidCallback onLogout;
  final String appVersion;
  final bool isDesktop;
  final bool isSidebar;

  const ProfileSettingsList({
    super.key,
    required this.onPersonalInformation,
    required this.onNotificationSettings,
    required this.onAppSettings,
    required this.onHelpSupport,
    required this.onInviteFriends,
    required this.onTermsConditions,
    required this.onPrivacyPolicy,
    this.onContactUs,
    this.onSocialHandles,
    required this.onAboutRankearn,
    required this.onLogout,
    this.appVersion = 'v1.0.0',
    this.isDesktop = false,
    this.isSidebar = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isDesktop && !isSidebar) {
      // Desktop full-width: 2-column layout (Left: Account & Settings | Right: Legal & About + Logout)
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 6, child: _buildAccountSettingsSection()),
          const SizedBox(width: 24),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegalAboutSection(),
                const SizedBox(height: 18),
                _buildLogoutButton(context),
              ],
            ),
          ),
        ],
      );
    }

    // Mobile: Vertical stack
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAccountSettingsSection(),
        const SizedBox(height: 20),
        _buildLegalAboutSection(),
        const SizedBox(height: 20),
        _buildLogoutButton(context),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION 1: Account & Settings
  // ---------------------------------------------------------------------------
  Widget _buildAccountSettingsSection() {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        borderWidth: 1.8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header Inside
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Row(
                children: [
                  const GlossyIconPod(
                    icon: Icons.settings_rounded,
                    gradient: AppGlossyGradients.blue,
                    color: Color(0xFF2563EB),
                    size: 32,
                    iconSize: 17,
                    radius: 10,
                    showShadow: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Account & Settings',
                      style: AppTypography.cardHeading.copyWith(
                        color: AppGlossyColors.navyHeading,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            _buildDivider(),
            _buildSettingRow(
              icon: Icons.person_outline_rounded,
              iconColor: const Color(0xFF2563EB),
              iconBg: const Color(0xFFEFF6FF),
              title: 'Personal Information',
              subtitle: 'View and update your profile details',
              onTap: onPersonalInformation,
            ),
            _buildDivider(),
            _buildSettingRow(
              icon: Icons.notifications_none_rounded,
              iconColor: const Color(0xFF0284C7),
              iconBg: const Color(0xFFF0F9FF),
              title: 'Notification Settings',
              subtitle: 'Manage your push notifications',
              onTap: onNotificationSettings,
            ),
            _buildDivider(),
            _buildSettingRow(
              icon: Icons.tune_rounded,
              iconColor: const Color(0xFF4F46E5),
              iconBg: const Color(0xFFEEF2FF),
              title: 'App Settings',
              subtitle: 'Theme, language and other preferences',
              onTap: onAppSettings,
            ),
            _buildDivider(),
            _buildSettingRow(
              icon: Icons.help_outline_rounded,
              iconColor: const Color(0xFF7C3AED),
              iconBg: const Color(0xFFF5F3FF),
              title: 'Help & Support',
              subtitle: 'Get help, contact support or view FAQs',
              onTap: onHelpSupport,
            ),
            _buildDivider(),
            _buildSettingRow(
              icon: Icons.people_outline_rounded,
              iconColor: const Color(0xFF059669),
              iconBg: const Color(0xFFECFDF5),
              title: 'Invite Friends',
              subtitle: 'Share Rankearn and earn free coins',
              onTap: onInviteFriends,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION 2: Legal & About
  // ---------------------------------------------------------------------------
  Widget _buildLegalAboutSection() {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        borderWidth: 1.8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header Inside
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  const GlossyIconPod(
                    icon: Icons.description_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: Color(0xFF7C3AED),
                    size: 32,
                    iconSize: 17,
                    radius: 10,
                    showShadow: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Legal & About',
                      style: AppTypography.cardHeading.copyWith(
                        color: AppGlossyColors.navyHeading,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            _buildDivider(),
            _buildSimpleNavRow(
              icon: Icons.description_rounded,
              accent: const Color(0xFF2563EB),
              title: 'Terms & Conditions',
              onTap: onTermsConditions,
            ),
            _buildDivider(),
            _buildSimpleNavRow(
              icon: Icons.shield_rounded,
              accent: const Color(0xFF10B981),
              title: 'Privacy Policy',
              onTap: onPrivacyPolicy,
            ),
            if (onContactUs != null) ...[
              _buildDivider(),
              _buildSimpleNavRow(
                icon: Icons.mail_rounded,
                accent: const Color(0xFFF59E0B),
                title: 'Contact Us',
                onTap: onContactUs!,
              ),
            ],
            if (onSocialHandles != null) ...[
              _buildDivider(),
              _buildSimpleNavRow(
                icon: Icons.public_rounded,
                accent: const Color(0xFFEC4899),
                title: 'Social Handles',
                onTap: onSocialHandles!,
              ),
            ],
            _buildDivider(),
            _buildSimpleNavRow(
              icon: Icons.info_rounded,
              accent: const Color(0xFF6366F1),
              title: 'About Rankearn',
              trailingText: appVersion,
              onTap: onAboutRankearn,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION 3: Full-width Glossy Pink/Coral Logout Button
  // ---------------------------------------------------------------------------
  Widget _buildLogoutButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('profile_logout_button'),
        onTap: () => _confirmLogout(context),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.crimson,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.72),
              width: 1.4,
            ),
            boxShadow: AppGlossyShadows.glow(
              const Color(0xFFE11D48),
              blur: 14,
              dy: 4,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.34,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_open_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text('Logout', style: AppTypography.buttonText),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(22),
            decoration: AppGlossyDecorations.porcelainCard(
              radius: 26,
              accent: const Color(0xFFE11D48),
              borderWidth: 2.0,
              topAlpha: 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlossyIconPod(
                  icon: Icons.logout_rounded,
                  gradient: AppGlossyGradients.crimson,
                  color: Color(0xFFE11D48),
                  size: 56,
                  iconSize: 28,
                  circle: true,
                  showShadow: true,
                ),
                const SizedBox(height: 14),
                Text(
                  'Logout?',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppGlossyColors.navyHeading,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Are you sure you want to sign out from your Rankearn account?',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppGlossyColors.navyBody,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => Navigator.pop(dialogCtx),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFD8E2F2),
                                width: 1.4,
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppGlossyColors.navyHeading,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(dialogCtx);
                            onLogout();
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppGlossyGradients.crimson,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.72),
                                width: 1.2,
                              ),
                              boxShadow: AppGlossyShadows.glow(
                                const Color(0xFFE11D48),
                                blur: 10,
                                dy: 3,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Positioned.fill(
                                    child: GlossySheenOverlay(
                                      heightFraction: 0.48,
                                      opacity: 0.34,
                                    ),
                                  ),
                                  Text(
                                    'Sign Out',
                                    style: AppTypography.buttonText,
                                  ),
                                ],
                              ),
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
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Row Builders (Glossy Icon Pods)
  // ---------------------------------------------------------------------------
  Widget _buildSettingRow({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              GlossyIconPod(
                icon: icon,
                gradient: AppGlossyGradients.glossyFromColor(iconColor),
                color: iconColor,
                size: 42,
                iconSize: 21,
                circle: true,
                showShadow: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppGlossyColors.navyHeading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.supporting.copyWith(
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withValues(alpha: 0.10),
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: iconColor,
                  size: 17,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleNavRow({
    required IconData icon,
    required Color accent,
    required String title,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              GlossyIconPod(
                icon: icon,
                gradient: AppGlossyGradients.glossyFromColor(accent),
                color: accent,
                size: 32,
                iconSize: 16,
                radius: 10,
                showShadow: false,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
              ),
              if (trailingText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFFC7D2FE)),
                  ),
                  child: Text(
                    trailingText,
                    style: AppTypography.microTag.copyWith(
                      color: const Color(0xFF4338CA),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppGlossyColors.navyBody,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.borderSubtle,
      indent: 64,
    );
  }
}
