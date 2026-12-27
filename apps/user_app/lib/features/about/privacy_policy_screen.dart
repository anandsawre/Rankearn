import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'poster_layout.dart';

/// Glossy porcelain Privacy Policy screen matching the Rankearn brand poster design.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 18),
        _buildSplitCard(
          isWide: isWide,
          accent: const Color(0xFF16A34A),
          icon: Icons.groups_rounded,
          title: '1. Information We Collect',
          subtitle:
              'We may collect the following information when you use Rankearn:',
          bullets: const [
            'Account information (name, email, mobile number)',
            'Profile details (profile photo, state, etc.)',
            'App usage data (tests taken, scores, progress, rewards)',
            'Device & technical data (device type, OS, app version, IP)',
          ],
          bulletColor: const Color(0xFF16A34A),
        ),
        const SizedBox(height: 14),
        _buildSplitCard(
          isWide: isWide,
          accent: const Color(0xFFD97706),
          icon: Icons.settings_rounded,
          title: '2. How We Use Your Information',
          subtitle: 'We use your information to:',
          bullets: const [
            'Create and manage your account',
            'Provide and improve our features (tests, quizzes, rewards)',
            'Process rewards, withdrawals and payments (UPI)',
            'Send important updates, offers and notifications',
            'Ensure security, prevent fraud and maintain app performance',
          ],
          bulletColor: const Color(0xFFD97706),
        ),
        const SizedBox(height: 14),
        _buildSplitCard(
          isWide: isWide,
          accent: const Color(0xFF059669),
          icon: Icons.share_rounded,
          title: '3. Information Sharing',
          subtitle:
              'We do not sell your personal information. We may share limited information only:',
          bullets: const [
            'With trusted service providers (e.g., payment, analytics, cloud storage)',
            'When required by law or government authority',
            'To prevent misuse, fraud or security threats',
          ],
          bulletColor: const Color(0xFF059669),
        ),
        const SizedBox(height: 14),
        _buildResponsivePair(
          isWide: isWide,
          left: _buildCompactCard(
            accent: const Color(0xFF16A34A),
            icon: Icons.verified_user_rounded,
            title: '4. Data Security',
            body:
                'We take appropriate technical and organizational measures to keep your data safe, including encryption, secure servers and access controls.',
          ),
          right: _buildCompactCard(
            accent: const Color(0xFF0D9488),
            icon: Icons.storage_rounded,
            title: '5. Data Retention',
            body:
                'We keep your information only as long as necessary to provide our services or as required by law.',
          ),
        ),
        const SizedBox(height: 14),
        _buildResponsivePair(
          isWide: isWide,
          left: _buildRightsCard(),
          right: _buildCompactCard(
            accent: const Color(0xFFD97706),
            icon: Icons.cookie_rounded,
            title: '7. Cookies & Analytics',
            body:
                'We may use cookies and similar technologies to understand app usage, improve performance and enhance your experience.',
          ),
        ),
        const SizedBox(height: 14),
        _buildResponsivePair(
          isWide: isWide,
          left: _buildCompactCard(
            accent: const Color(0xFF2563EB),
            icon: Icons.sync_rounded,
            title: '8. Policy Updates',
            body:
                'We may update this Privacy Policy from time to time. Any changes will be posted on this page with a new “Last Updated” date.',
          ),
          right: _buildContactCard(),
        ),
      ],
      footerContent: Row(
        children: [
          const GlossyIconPod(
            icon: Icons.shield_rounded,
            gradient: AppGlossyGradients.emerald,
            color: Color(0xFF10B981),
            size: 40,
            iconSize: 22,
            radius: 12,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Your ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Privacy Matters',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'We are committed to protecting your personal information and providing a safe and trusted learning platform.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    height: 1.32,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFECFDF5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(bool isWide) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PosterHighlightedTitle(
                prefix: 'Privacy',
                highlighted: 'Policy',
              ),
              const SizedBox(height: 6),
              const Text(
                'Last Updated: 05 December 2026',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isWide ? 13.5 : 12.5,
                    height: 1.45,
                    color: const Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                  children: const [
                    TextSpan(text: 'This Privacy Policy explains how '),
                    TextSpan(
                      text: 'Rankearn',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    TextSpan(
                      text:
                          ' (“we”, “our”, or “us”) collects, uses, shares, and protects your information when you use our mobile app and services.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: Center(
            child: SizedBox(
              width: isWide ? 240 : 140,
              height: isWide ? 184 : 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PosterHeroGlow(size: isWide ? 160 : 112),
                  Image.asset(
                    'assets/images/privacy_hero.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.verified_user_rounded,
                      size: 74,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSplitCard({
    required bool isWide,
    required Color accent,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<String> bullets,
    required Color bulletColor,
  }) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlossyIconPod(
          icon: icon,
          gradient: AppGlossyGradients.glossyFromColor(accent),
          color: accent,
          size: isWide ? 42 : 36,
          iconSize: isWide ? 22 : 19,
          radius: 13,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: isWide ? 14.8 : 13.8,
                  fontWeight: FontWeight.w800,
                  color: RankearnPosterScaffold.forestText,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.38,
                  color: Color(0xFF334155),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final bulletList = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets
          .map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5.5),
                    child: CircleAvatar(
                      radius: 2.6,
                      backgroundColor: bulletColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      b,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.35,
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );

    return PosterGlossyCard(
      accent: accent,
      radius: 20,
      padding: EdgeInsets.all(isWide ? 18 : 14),
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 10, child: header),
                  Container(
                    width: 1.2,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: accent.withValues(alpha: 0.22),
                  ),
                  Expanded(flex: 11, child: bulletList),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Divider(
                    height: 1,
                    color: accent.withValues(alpha: 0.18),
                  ),
                ),
                bulletList,
              ],
            ),
    );
  }

  Widget _buildResponsivePair({
    required bool isWide,
    required Widget left,
    required Widget right,
  }) {
    if (!isWide) {
      return Column(
        children: [
          left,
          const SizedBox(height: 12),
          right,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 14),
          Expanded(child: right),
        ],
      ),
    );
  }

  Widget _buildCompactCard({
    required Color accent,
    required IconData icon,
    required String title,
    required String body,
  }) {
    return PosterGlossyCard(
      accent: accent,
      radius: 18,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossyIconPod(
            icon: icon,
            gradient: AppGlossyGradients.glossyFromColor(accent),
            color: accent,
            size: 38,
            iconSize: 20,
            radius: 12,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.8,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    height: 1.42,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightsCard() {
    const rights = [
      'Access and update your profile information',
      'Request deletion of your account and data',
      'Opt out of promotional communications',
    ];
    const accent = Color(0xFF16A34A);
    return PosterGlossyCard(
      accent: accent,
      radius: 18,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossyIconPod(
            icon: Icons.manage_accounts_rounded,
            gradient: AppGlossyGradients.glossyFromColor(accent),
            color: accent,
            size: 38,
            iconSize: 20,
            radius: 12,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '6. Your Rights',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.8,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'You have the right to:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 4),
                ...rights.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            r,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              height: 1.35,
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    const accent = Color(0xFF059669);
    return PosterGlossyCard(
      accent: accent,
      radius: 18,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossyIconPod(
            icon: Icons.email_rounded,
            gradient: AppGlossyGradients.glossyFromColor(accent),
            color: accent,
            size: 38,
            iconSize: 20,
            radius: 12,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '9. Contact Us',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.8,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'If you have any questions or concerns about this Privacy Policy or your data, you can contact us at:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5.5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFBE0), Color(0xFFFEF08A)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1FD97706),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mail_rounded,
                        size: 14,
                        color: RankearnPosterScaffold.forestText,
                      ),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'support@rankearn.in',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: RankearnPosterScaffold.forestText,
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
    );
  }
}
