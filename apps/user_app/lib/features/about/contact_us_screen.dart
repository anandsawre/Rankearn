import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:url_launcher/url_launcher.dart';
import 'poster_layout.dart';

/// Glossy porcelain Contact Us screen matching the Rankearn brand poster design.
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
        const SizedBox(height: 18),
        _buildReachUsAnytime(isWide),
        const SizedBox(height: 22),
        _buildContactDetailsSection(isWide),
        const SizedBox(height: 16),
        _buildStillNeedHelpCard(isWide),
      ],
      footerContent: Row(
        children: [
          const GlossyIconPod(
            icon: Icons.headset_mic_rounded,
            gradient: AppGlossyGradients.amber,
            color: Color(0xFFF59E0B),
            size: 40,
            iconSize: 22,
            radius: 12,
          ),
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
                          fontFamily: 'Inter',
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'earn ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.gold,
                        ),
                      ),
                      TextSpan(
                        text: 'Support',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17.5,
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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: isWide ? 6 : 11,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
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
                    fontFamily: 'Inter',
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
                      fontSize: isWide ? 13.5 : 12.5,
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
          flex: isWide ? 5 : 7,
          child: Center(
            child: SizedBox(
              width: isWide ? 250 : 150,
              height: isWide ? 194 : 144,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PosterHeroGlow(size: isWide ? 168 : 120),
                  Image.asset(
                    'assets/images/contact_hero.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.support_agent_rounded,
                      size: 84,
                      color: RankearnPosterScaffold.deepGreen,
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
        color: const Color(0xFF2563EB),
        title: 'Report\nan Issue',
      ),
      (
        icon: Icons.lightbulb_rounded,
        color: const Color(0xFF9333EA),
        title: 'Share\nSuggestions',
      ),
    ];

    Widget buildActionTile(
      ({IconData icon, Color color, String title}) a,
    ) {
      return PosterGlossyCard(
        accent: a.color,
        radius: 16,
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 10 : 8,
          vertical: isWide ? 14 : 12,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlossyIconPod(
              icon: a.icon,
              gradient: AppGlossyGradients.glossyFromColor(a.color),
              color: a.color,
              size: isWide ? 42 : 36,
              iconSize: isWide ? 21 : 19,
              radius: 12,
            ),
            const SizedBox(height: 8),
            Text(
              a.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: isWide ? 12.5 : 11.2,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
                height: 1.2,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const PosterSectionDivider(title: 'Reach Us Anytime'),
        const SizedBox(height: 16),
        if (isWide)
          Row(
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                Expanded(child: buildActionTile(actions[i])),
                if (i + 1 < actions.length) const SizedBox(width: 12),
              ],
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: buildActionTile(actions[0])),
                  const SizedBox(width: 10),
                  Expanded(child: buildActionTile(actions[1])),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: buildActionTile(actions[2])),
                  const SizedBox(width: 10),
                  Expanded(child: buildActionTile(actions[3])),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildContactDetailsSection(bool isWide) {
    final leftCard = Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: PosterGlossyCard(
            accent: const Color(0xFF10B981),
            radius: 20,
            padding: const EdgeInsets.fromLTRB(16, 26, 16, 16),
            child: Column(
              children: [
                _contactRow(
                  icon: Icons.email_rounded,
                  accent: const Color(0xFF2563EB),
                  title: 'Email Support',
                  value: 'support@rankearn.in',
                  subtitle: null,
                  onTap: () => _launchUri('mailto:support@rankearn.in'),
                ),
                const Divider(height: 20, color: Color(0xFFE2E8F0)),
                _contactRow(
                  icon: Icons.chat_bubble_rounded,
                  accent: const Color(0xFF16A34A),
                  customIcon: const _WhatsAppLogoIcon(size: 18),
                  title: 'WhatsApp Support',
                  value: '+91 98765 43210',
                  subtitle: null,
                  onTap: () => _launchUri('https://wa.me/919876543210'),
                ),
                const Divider(height: 20, color: Color(0xFFE2E8F0)),
                _contactRow(
                  icon: Icons.call_rounded,
                  accent: const Color(0xFF7C3AED),
                  title: 'Call Us',
                  value: '+91 98765 43210',
                  subtitle: '(Mon – Sat, 10:00 AM – 6:00 PM)',
                  onTap: () => _launchUri('tel:+919876543210'),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6.5),
              decoration: AppGlossyDecorations.glossyButton(
                color: const Color(0xFF059669),
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF047857)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                radius: 20,
                blur: 10,
                dy: 3,
                borderOpacity: 0.65,
              ),
              child: const Text(
                'Our Contact Details',
                style: TextStyle(
                  fontFamily: 'Inter',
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
        PosterGlossyCard(
          accent: const Color(0xFFD97706),
          radius: 18,
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlossyIconPod(
                icon: Icons.location_on_rounded,
                gradient: AppGlossyGradients.glossyFromColor(
                  const Color(0xFFDC2626),
                ),
                color: const Color(0xFFDC2626),
                size: 40,
                iconSize: 21,
                radius: 12,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Office',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Rankearn EdTech Pvt. Ltd.\nEast Champaran, Bihar – 8454XX, India',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const PosterGlossyCard(
          accent: Color(0xFF16A34A),
          radius: 18,
          padding: EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlossyIconPod(
                icon: Icons.event_available_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF16A34A),
                size: 40,
                iconSize: 21,
                radius: 12,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Support Hours',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Monday – Saturday\n10:00 AM – 6:00 PM (IST)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.2,
                        height: 1.38,
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '(Closed on Sundays & Public Holidays)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF475569),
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

    if (!isWide) {
      return Column(
        children: [
          leftCard,
          const SizedBox(height: 14),
          rightColumn,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 11, child: leftCard),
        const SizedBox(width: 14),
        Expanded(flex: 10, child: rightColumn),
      ],
    );
  }

  Widget _contactRow({
    required IconData icon,
    required Color accent,
    Widget? customIcon,
    required String title,
    required String value,
    required String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          children: [
            customIcon != null
                ? Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x2216A34A),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: customIcon,
                  )
                : GlossyIconPod(
                    icon: icon,
                    gradient: AppGlossyGradients.glossyFromColor(accent),
                    color: accent,
                    size: 36,
                    iconSize: 18,
                    radius: 11,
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
                      fontSize: 12.5,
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: accent.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStillNeedHelpCard(bool isWide) {
    return PosterGlossyCard(
      accent: const Color(0xFFEC4899),
      radius: 20,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 14,
        vertical: 15,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            const GlossyIconPod(
              icon: Icons.support_agent_rounded,
              gradient: AppGlossyGradients.emerald,
              color: Color(0xFF10B981),
              size: 46,
              iconSize: 25,
              circle: true,
            ),
            Container(
              width: 1.2,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: const Color(0xFFFBCFE8),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Still need help?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.5,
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
            InkWell(
              onTap: () => _launchUri('mailto:support@rankearn.in'),
              borderRadius: BorderRadius.circular(12),
              child: const GlossyIconPod(
                icon: Icons.send_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF10B981),
                size: 36,
                iconSize: 18,
                radius: 11,
              ),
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
