import 'package:flutter/material.dart';
import 'poster_layout.dart';

/// Pixel-accurate Terms of Use screen matching the Rankearn brand poster design.
class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 18),
        _buildTwoColGrid(isWide),
      ],
      footerContent: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.description_rounded,
                  color: RankearnPosterScaffold.deepGreen,
                  size: 24,
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: CircleAvatar(
                    radius: 7,
                    backgroundColor: Color(0xFF10B981),
                    child: Icon(Icons.check, size: 10, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1.2,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white.withAlpha(80),
          ),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  height: 1.35,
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
                    fontSize: isWide ? 13.5 : 12,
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
          child: SizedBox(
            height: isWide ? 164 : 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: isWide ? 128 : 104,
                  height: isWide ? 128 : 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: RankearnPosterScaffold.gold.withAlpha(200),
                  ),
                ),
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
      ],
    );
  }

  Widget _buildTwoColGrid(bool isWide) {
    final items = [
      (
        title: '1. Account & Eligibility',
        icon: Icons.groups_rounded,
        iconColor: const Color(0xFF16A34A),
        isMint: true,
        bullets: null,
        body:
            'You must be at least 13 years old to use Rankearn. You are responsible for providing accurate information and keeping your account secure.',
      ),
      (
        title: '2. Use of the Platform',
        icon: Icons.menu_book_rounded,
        iconColor: const Color(0xFF059669),
        isMint: false,
        bullets: null,
        body:
            'Rankearn is for educational and learning purposes, including tests, quizzes, practice, competitions and earning rewards. You agree to use the app only for lawful and ethical purposes.',
      ),
      (
        title: '3. Coins, Rewards & Withdrawals',
        icon: Icons.currency_rupee_rounded,
        iconColor: const Color(0xFFD97706),
        isMint: false,
        bullets: null,
        body:
            "You can earn coins through tests, battles, referrals and other activities. Coins can be withdrawn as real money (UPI) as per the app's withdrawal policy and minimum limit.",
      ),
      (
        title: '4. Prohibited Activities',
        icon: Icons.block_rounded,
        iconColor: const Color(0xFFDC2626),
        isMint: true,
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
        iconColor: const Color(0xFF059669),
        isMint: true,
        bullets: null,
        body:
            'All content, design, logos, text, images and features in Rankearn are the property of Rankearn EdTech Pvt. Ltd. and are protected by applicable laws.',
      ),
      (
        title: '6. Data & Privacy',
        icon: Icons.verified_user_rounded,
        iconColor: const Color(0xFF16A34A),
        isMint: false,
        bullets: null,
        body:
            'Your use of Rankearn is also governed by our Privacy Policy, which explains how we collect, use and protect your information.',
      ),
      (
        title: '7. Changes & Updates',
        icon: Icons.bar_chart_rounded,
        iconColor: const Color(0xFFD97706),
        isMint: false,
        bullets: null,
        body:
            'We may update or modify these Terms, features or services at any time. The updated Terms will be posted in the app with a new “Last Updated” date.',
      ),
      (
        title: '8. Limitation of Liability',
        icon: Icons.warning_rounded,
        iconColor: const Color(0xFFEAB308),
        isMint: true,
        bullets: null,
        body:
            'Rankearn is provided “as is” for learning and practice. We are not liable for any direct or indirect loss, including loss of data, earnings or results, arising from the use of the app.',
      ),
      (
        title: '9. Account Suspension',
        icon: Icons.remove_circle_rounded,
        iconColor: const Color(0xFFDC2626),
        isMint: true,
        bullets: null,
        body:
            'We may suspend or permanently terminate your account if you violate these Terms or engage in any fraudulent or harmful activity.',
      ),
      (
        title: '10. Governing Law',
        icon: Icons.handshake_rounded,
        iconColor: const Color(0xFF16A34A),
        isMint: false,
        bullets: null,
        body:
            'These Terms are governed by the laws of India. Any disputes will be subject to the jurisdiction of the competent courts in Bihar, India.',
      ),
    ];

    Widget buildCard(({
      String title,
      IconData icon,
      Color iconColor,
      bool isMint,
      List<String>? bullets,
      String? body,
    }) item) {
      return Container(
        padding: EdgeInsets.all(isWide ? 16 : 9),
        decoration: BoxDecoration(
          color: item.isMint
              ? RankearnPosterScaffold.mintCardBg
              : RankearnPosterScaffold.creamCardBg,
          borderRadius: BorderRadius.circular(isWide ? 16 : 12),
          border: Border.all(
            color: item.isMint
                ? RankearnPosterScaffold.mintBorder
                : RankearnPosterScaffold.creamBorder,
            width: 1.1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: isWide ? 42 : 28,
              height: isWide ? 42 : 28,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                color: item.iconColor,
                size: isWide ? 24 : 16,
              ),
            ),
            SizedBox(width: isWide ? 11 : 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: isWide ? 14.5 : 10.5,
                      fontWeight: FontWeight.w800,
                      color: RankearnPosterScaffold.forestText,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.body != null)
                    Text(
                      item.body!,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 11.8 : 9.2,
                        height: 1.35,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (item.bullets != null)
                    ...item.bullets!.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 2.5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: isWide ? 5 : 4),
                              child: const CircleAvatar(
                                radius: 2,
                                backgroundColor: Color(0xFFDC2626),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                b,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: isWide ? 11.5 : 8.8,
                                  height: 1.3,
                                  color: const Color(0xFF1E293B),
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

    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildCard(items[i])),
                SizedBox(width: isWide ? 12 : 8),
                Expanded(child: buildCard(items[i + 1])),
              ],
            ),
          ),
          if (i + 2 < items.length) SizedBox(height: isWide ? 12 : 8),
        ],
      ],
    );
  }
}
