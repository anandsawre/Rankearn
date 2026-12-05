import 'package:flutter/material.dart';
import 'poster_layout.dart';

/// Pixel-accurate Privacy Policy screen matching the Rankearn brand poster design.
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
          isMint: true,
          icon: Icons.groups_rounded,
          iconColor: const Color(0xFF16A34A),
          title: '1. Information We Collect',
          subtitle: 'We may collect the following information when you use Rankearn:',
          bullets: const [
            'Account information (name, email, mobile number)',
            'Profile details (profile photo, state, etc.)',
            'App usage data (tests taken, scores, progress, rewards)',
            'Device & technical data (device type, OS, app version, IP)',
          ],
          bulletColor: const Color(0xFF16A34A),
        ),
        const SizedBox(height: 12),
        _buildSplitCard(
          isWide: isWide,
          isMint: false,
          icon: Icons.settings_rounded,
          iconColor: const Color(0xFF16A34A),
          title: '2. How We Use Your Information',
          subtitle: 'We use your information to:',
          bullets: const [
            'Create and manage your account',
            'Provide and improve our features (tests, quizzes, rewards)',
            'Process rewards, withdrawals and payments (UPI)',
            'Send important updates, offers and notifications',
            'Ensure security, prevent fraud and maintain app performance',
          ],
          bulletColor: const Color(0xFFEAB308),
        ),
        const SizedBox(height: 12),
        _buildSplitCard(
          isWide: isWide,
          isMint: true,
          icon: Icons.share_rounded,
          iconColor: const Color(0xFF16A34A),
          title: '3. Information Sharing',
          subtitle:
              'We do not sell your personal information. We may share limited information only:',
          bullets: const [
            'With trusted service providers (e.g., payment, analytics, cloud storage)',
            'When required by law or government authority',
            'To prevent misuse, fraud or security threats',
          ],
          bulletColor: const Color(0xFF16A34A),
        ),
        const SizedBox(height: 12),
        _buildTwoColPair(
          isWide: isWide,
          left: _buildCompactCard(
            isMint: false,
            icon: Icons.verified_user_rounded,
            iconColor: const Color(0xFF16A34A),
            title: '4. Data Security',
            body:
                'We take appropriate technical and organizational measures to keep your data safe, including encryption, secure servers and access controls.',
          ),
          right: _buildCompactCard(
            isMint: true,
            icon: Icons.storage_rounded,
            iconColor: const Color(0xFF16A34A),
            title: '5. Data Retention',
            body:
                'We keep your information only as long as necessary to provide our services or as required by law.',
          ),
        ),
        const SizedBox(height: 12),
        _buildTwoColPair(
          isWide: isWide,
          left: _buildRightsCard(),
          right: _buildCompactCard(
            isMint: false,
            icon: Icons.cookie_rounded,
            iconColor: const Color(0xFFD97706),
            title: '7. Cookies & Analytics',
            body:
                'We may use cookies and similar technologies to understand app usage, improve performance and enhance your experience.',
          ),
        ),
        const SizedBox(height: 12),
        _buildTwoColPair(
          isWide: isWide,
          left: _buildCompactCard(
            isMint: false,
            icon: Icons.sync_rounded,
            iconColor: const Color(0xFF16A34A),
            title: '8. Policy Updates',
            body:
                'We may update this Privacy Policy from time to time. Any changes will be posted on this page with a new “Last Updated” date.',
          ),
          right: _buildContactCard(),
        ),
      ],
      footerContent: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: Colors.white,
              size: 24,
            ),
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
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Privacy Matters',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 17,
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
                    fontSize: 11,
                    height: 1.3,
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
                    fontSize: isWide ? 13.5 : 12,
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
          child: SizedBox(
            height: isWide ? 160 : 132,
            child: Image.asset(
              'assets/images/privacy_hero.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.verified_user_rounded,
                size: 74,
                color: Color(0xFF16A34A),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSplitCard({
    required bool isWide,
    required bool isMint,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<String> bullets,
    required Color bulletColor,
  }) {
    final leftSide = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: isWide ? 22 : 16,
          backgroundColor: Colors.white,
          child: Icon(icon, color: iconColor, size: isWide ? 24 : 18),
        ),
        SizedBox(width: isWide ? 12 : 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: isWide ? 15 : 11,
                  fontWeight: FontWeight.w800,
                  color: RankearnPosterScaffold.forestText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: isWide ? 11.8 : 9.2,
                  height: 1.32,
                  color: const Color(0xFF334155),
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
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: isWide ? 5 : 4),
                    child: CircleAvatar(
                      radius: isWide ? 2.8 : 2.2,
                      backgroundColor: bulletColor,
                    ),
                  ),
                  SizedBox(width: isWide ? 8 : 5),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 11.8 : 9,
                        height: 1.3,
                        color: const Color(0xFF1E293B),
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

    return Container(
      padding: EdgeInsets.all(isWide ? 16 : 10),
      decoration: BoxDecoration(
        color: isMint
            ? RankearnPosterScaffold.mintCardBg
            : RankearnPosterScaffold.creamCardBg,
        borderRadius: BorderRadius.circular(isWide ? 18 : 14),
        border: Border.all(
          color: isMint
              ? RankearnPosterScaffold.mintBorder
              : RankearnPosterScaffold.creamBorder,
          width: 1.1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 10, child: leftSide),
            Container(
              width: 1.2,
              margin: EdgeInsets.symmetric(horizontal: isWide ? 14 : 8),
              color: const Color(0xFFD1FAE5),
            ),
            Expanded(flex: 11, child: bulletList),
          ],
        ),
      ),
    );
  }

  Widget _buildTwoColPair({
    required bool isWide,
    required Widget left,
    required Widget right,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          SizedBox(width: isWide ? 12 : 8),
          Expanded(child: right),
        ],
      ),
    );
  }

  Widget _buildCompactCard({
    required bool isMint,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMint
            ? RankearnPosterScaffold.mintCardBg
            : RankearnPosterScaffold.creamCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isMint
              ? RankearnPosterScaffold.mintBorder
              : RankearnPosterScaffold.creamBorder,
          width: 1.1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: Colors.white,
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9.5,
                    height: 1.35,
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
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: RankearnPosterScaffold.mintCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: RankearnPosterScaffold.mintBorder,
          width: 1.1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 15,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.manage_accounts_rounded,
              color: Color(0xFF16A34A),
              size: 17,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '6. Your Rights',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'You have the right to:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9.5,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 3),
                ...rights.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1.5),
                          child: Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            r,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 9.2,
                              height: 1.3,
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
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: RankearnPosterScaffold.mintCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: RankearnPosterScaffold.mintBorder,
          width: 1.1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 15,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.email_rounded,
              color: Color(0xFF16A34A),
              size: 17,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '9. Contact Us',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'If you have any questions or concerns about this Privacy Policy or your data, you can contact us at:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9.2,
                    height: 1.35,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF9C3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mail_outline_rounded,
                        size: 13,
                        color: RankearnPosterScaffold.forestText,
                      ),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'support@rankearn.in',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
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
