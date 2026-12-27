import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'poster_layout.dart';

/// Glossy porcelain Terms of Use screen matching the Rankearn brand poster design.
class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 18),
        _buildResponsiveGrid(isWide),
      ],
      footerContent: Row(
        children: [
          const GlossyIconPod(
            icon: Icons.verified_rounded,
            gradient: AppGlossyGradients.emerald,
            color: Color(0xFF10B981),
            size: 40,
            iconSize: 22,
            radius: 12,
          ),
          Container(
            width: 1.2,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white.withValues(alpha: 0.30),
          ),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  height: 1.38,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(text: 'By using '),
                  TextSpan(
                    text: 'Rankearn',
                    style: TextStyle(
                      color: RankearnPosterScaffold.gold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text:
                        ', you confirm that you have read, understood and agree to these Terms of Use.',
                  ),
                ],
              ),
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
                prefix: 'Terms of',
                highlighted: 'Use',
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
                    TextSpan(
                      text:
                          'These Terms of Use (“Terms”) govern your use of the ',
                    ),
                    TextSpan(
                      text: 'Rankearn',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    TextSpan(
                      text: ' mobile app and related services. By using ',
                    ),
                    TextSpan(
                      text: 'Rankearn',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    TextSpan(text: ', you agree to these Terms.'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 7,
          child: Center(
            child: SizedBox(
              width: isWide ? 240 : 150,
              height: isWide ? 188 : 138,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PosterHeroGlow(size: isWide ? 168 : 124),
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/terms_hero.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.gavel_rounded,
                        color: RankearnPosterScaffold.deepGreen,
                        size: 64,
                      ),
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

  Widget _buildResponsiveGrid(bool isWide) {
    final items = [
      (
        title: '1. Account & Eligibility',
        icon: Icons.groups_rounded,
        accent: const Color(0xFF16A34A),
        bullets: null,
        body:
            'You must be at least 13 years old to use Rankearn. You are responsible for providing accurate information and keeping your account secure.',
      ),
      (
        title: '2. Use of the Platform',
        icon: Icons.menu_book_rounded,
        accent: const Color(0xFF059669),
        bullets: null,
        body:
            'Rankearn is for educational and learning purposes, including tests, quizzes, practice, competitions and earning rewards. You agree to use the app only for lawful and ethical purposes.',
      ),
      (
        title: '3. Coins, Rewards & Withdrawals',
        icon: Icons.currency_rupee_rounded,
        accent: const Color(0xFFD97706),
        bullets: null,
        body:
            "You can earn coins through tests, battles, referrals and other activities. Coins can be withdrawn as real money (UPI) as per the app's withdrawal policy and minimum limit.",
      ),
      (
        title: '4. Prohibited Activities',
        icon: Icons.block_rounded,
        accent: const Color(0xFFDC2626),
        bullets: const [
          'Using multiple or fake accounts',
          'Any kind of cheating or unfair means',
          'Abusing, hacking or misusing the platform',
          'Posting illegal, harmful or inappropriate content',
        ],
        body: null,
      ),
      (
        title: '5. Intellectual Property',
        icon: Icons.copyright_rounded,
        accent: const Color(0xFF059669),
        bullets: null,
        body:
            'All content, design, logos, text, images and features in Rankearn are the property of Rankearn EdTech Pvt. Ltd. and are protected by applicable laws.',
      ),
      (
        title: '6. Data & Privacy',
        icon: Icons.verified_user_rounded,
        accent: const Color(0xFF16A34A),
        bullets: null,
        body:
            'Your use of Rankearn is also governed by our Privacy Policy, which explains how we collect, use and protect your information.',
      ),
      (
        title: '7. Changes & Updates',
        icon: Icons.bar_chart_rounded,
        accent: const Color(0xFFD97706),
        bullets: null,
        body:
            'We may update or modify these Terms, features or services at any time. The updated Terms will be posted in the app with a new “Last Updated” date.',
      ),
      (
        title: '8. Limitation of Liability',
        icon: Icons.warning_rounded,
        accent: const Color(0xFFEAB308),
        bullets: null,
        body:
            'Rankearn is provided “as is” for learning and practice. We are not liable for any direct or indirect loss, including loss of data, earnings or results, arising from the use of the app.',
      ),
      (
        title: '9. Account Suspension',
        icon: Icons.remove_circle_rounded,
        accent: const Color(0xFFDC2626),
        bullets: null,
        body:
            'We may suspend or permanently terminate your account if you violate these Terms or engage in any fraudulent or harmful activity.',
      ),
      (
        title: '10. Governing Law',
        icon: Icons.handshake_rounded,
        accent: const Color(0xFF16A34A),
        bullets: null,
        body:
            'These Terms are governed by the laws of India. Any disputes will be subject to the jurisdiction of the competent courts in Bihar, India.',
      ),
    ];

    Widget buildCard(({
      String title,
      IconData icon,
      Color accent,
      List<String>? bullets,
      String? body,
    }) item) {
      return PosterGlossyCard(
        accent: item.accent,
        radius: 18,
        padding: EdgeInsets.all(isWide ? 16 : 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlossyIconPod(
              icon: item.icon,
              gradient: AppGlossyGradients.glossyFromColor(item.accent),
              color: item.accent,
              size: isWide ? 40 : 36,
              iconSize: isWide ? 21 : 19,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 14.2 : 13.5,
                      fontWeight: FontWeight.w800,
                      color: RankearnPosterScaffold.forestText,
                      height: 1.2,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (item.body != null)
                    Text(
                      item.body!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.42,
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (item.bullets != null)
                    ...item.bullets!.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 3.5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 5.5),
                              child: CircleAvatar(
                                radius: 2.5,
                                backgroundColor: Color(0xFFDC2626),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                b,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  height: 1.36,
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

    if (!isWide) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            buildCard(items[i]),
            if (i + 1 < items.length) const SizedBox(height: 12),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildCard(items[i])),
                const SizedBox(width: 14),
                Expanded(child: buildCard(items[i + 1])),
              ],
            ),
          ),
          if (i + 2 < items.length) const SizedBox(height: 14),
        ],
      ],
    );
  }
}
