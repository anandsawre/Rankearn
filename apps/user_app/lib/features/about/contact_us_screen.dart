import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'poster_layout.dart';

/// Pixel-accurate Contact Us screen matching the Rankearn brand poster design.
class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  Future<void> _launchUri(String uriString) async {
    final uri = Uri.tryParse(uriString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 16),
        _buildReachUsAnytime(isWide),
        const SizedBox(height: 20),
        _buildContactDetailsSection(isWide),
        const SizedBox(height: 16),
        _buildStillNeedHelpCard(isWide),
      ],
      footerContent: Row(
        children: [
          const Icon(Icons.headset_mic_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Rank',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'earn ',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.gold,
                        ),
                      ),
                      TextSpan(
                        text: 'Support',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Learn Better  •  Practice More  •  Earn with Confidence',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: isWide ? 6 : 11,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PosterHighlightedTitle(
                  prefix: 'Contact',
                  highlighted: 'Us',
                ),
                const SizedBox(height: 8),
                const Text(
                  "We're here to help you!",
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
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
                            'Have a question, need support, or facing any issue? Get in touch with the ',
                      ),
                      TextSpan(
                        text: 'Rankearn',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.forestText,
                        ),
                      ),
                      TextSpan(
                        text: " team. We're always ready to assist you.",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: isWide ? 5 : 8,
          child: SizedBox(
            height: isWide ? 178 : 148,
            child: Image.asset(
              'assets/images/contact_hero.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.support_agent_rounded,
                size: 84,
                color: RankearnPosterScaffold.deepGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReachUsAnytime(bool isWide) {
    final actions = [
      (
        icon: Icons.chat_rounded,
        color: const Color(0xFF16A34A),
        title: 'Get Quick\nSupport',
      ),
      (
        icon: Icons.help_rounded,
        color: const Color(0xFFF59E0B),
        title: 'Ask Your\nQueries',
      ),
      (
        icon: Icons.bug_report_rounded,
        color: const Color(0xFF15803D),
        title: 'Report\nan Issue',
      ),
      (
        icon: Icons.lightbulb_rounded,
        color: const Color(0xFFEAB308),
        title: 'Share\nSuggestions',
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Divider(color: Color(0xFFD9E2EC), thickness: 1.2),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF9C3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Text(
                'Reach Us Anytime',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: RankearnPosterScaffold.forestText,
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: Color(0xFFD9E2EC), thickness: 1.2),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: actions.map((a) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 10 : 4,
                  vertical: isWide ? 14 : 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3FBF7),
                  borderRadius: BorderRadius.circular(isWide ? 16 : 12),
                  border: Border.all(
                    color: const Color(0xFFD1FAE5),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(a.icon, color: a.color, size: isWide ? 32 : 24),
                    const SizedBox(height: 6),
                    Text(
                      a.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 12.5 : 9.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContactDetailsSection(bool isWide) {
    final leftCard = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(14, 24, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _contactRow(
                icon: Icons.email_rounded,
                title: 'Email Support',
                value: 'support@rankearn.in',
                subtitle: null,
                onTap: () => _launchUri('mailto:support@rankearn.in'),
              ),
              const Divider(height: 18, color: Color(0xFFE2E8F0)),
              _contactRow(
                icon: Icons.chat_bubble_rounded,
                customIcon: const _WhatsAppLogoIcon(size: 18),
                title: 'WhatsApp Support',
                value: '+91 98765 43210',
                subtitle: null,
                onTap: () => _launchUri('https://wa.me/919876543210'),
              ),
              const Divider(height: 18, color: Color(0xFFE2E8F0)),
              _contactRow(
                icon: Icons.call_rounded,
                title: 'Call Us',
                value: '+91 98765 43210',
                subtitle: '(Mon – Sat, 10:00 AM – 6:00 PM)',
                onTap: () => _launchUri('tel:+919876543210'),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF047857), Color(0xFF10B981)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF059669).withAlpha(50),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'Our Contact Details',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final rightColumn = Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 14 : 10),
          decoration: BoxDecoration(
            color: RankearnPosterScaffold.creamCardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RankearnPosterScaffold.creamBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: isWide ? 20 : 15,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.location_on_rounded,
                  color: const Color(0xFFDC2626),
                  size: isWide ? 24 : 18,
                ),
              ),
              SizedBox(width: isWide ? 12 : 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Office',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: isWide ? 16 : 12.5,
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Rankearn EdTech Pvt. Ltd.\nEast Champaran, Bihar – 8454XX, India',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 12 : 9.8,
                        height: 1.35,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isWide ? 12 : 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 14 : 10),
          decoration: BoxDecoration(
            color: RankearnPosterScaffold.mintCardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RankearnPosterScaffold.mintBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: isWide ? 20 : 15,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.event_available_rounded,
                  color: const Color(0xFF16A34A),
                  size: isWide ? 24 : 18,
                ),
              ),
              SizedBox(width: isWide ? 12 : 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Support Hours',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: isWide ? 16 : 12.5,
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Monday – Saturday\n10:00 AM – 6:00 PM (IST)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 12.2 : 9.8,
                        height: 1.35,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '(Closed on Sundays & Public Holidays)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 11 : 8.8,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 11, child: leftCard),
        SizedBox(width: isWide ? 14 : 8),
        Expanded(flex: 10, child: rightColumn),
      ],
    );
  }

  Widget _contactRow({
    required IconData icon,
    Widget? customIcon,
    required String title,
    required String value,
    required String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: customIcon ??
                Icon(icon, color: const Color(0xFF16A34A), size: 16),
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
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 9,
                      color: Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStillNeedHelpCard(bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 14,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF2F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFCE7F3)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: Color(0xFFDCFCE7),
              child: Icon(
                Icons.support_agent_rounded,
                color: RankearnPosterScaffold.deepGreen,
                size: 26,
              ),
            ),
            Container(
              width: 1.2,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: const Color(0xFFE2E8F0),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Still need help?',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: RankearnPosterScaffold.forestText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF1E293B),
                      ),
                      children: [
                        TextSpan(text: 'Write to us at '),
                        TextSpan(
                          text: 'support@rankearn.in',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        TextSpan(
                          text:
                              ', and our team will get back to you as soon as possible.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.send_rounded,
              color: Color(0xFF16A34A),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _WhatsAppLogoIcon extends StatelessWidget {
  final double size;

  const _WhatsAppLogoIcon({this.size = 18});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _WhatsAppBubblePainter(),
          ),
          Icon(
            Icons.call_rounded,
            size: size * 0.56,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _WhatsAppBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF16A34A)
      ..style = PaintingStyle.fill;

    final r = size.width * 0.48;
    final center = Offset(size.width * 0.52, size.height * 0.48);
    canvas.drawCircle(center, r, paint);

    // Bottom-left speech bubble tail
    final tail = Path()
      ..moveTo(size.width * 0.16, size.height * 0.68)
      ..lineTo(size.width * 0.04, size.height * 0.96)
      ..lineTo(size.width * 0.34, size.height * 0.84)
      ..close();
    canvas.drawPath(tail, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
