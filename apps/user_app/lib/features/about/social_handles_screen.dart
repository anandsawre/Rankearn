import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:url_launcher/url_launcher.dart';
import 'poster_layout.dart';

/// Glossy porcelain Social Handles screen matching the Rankearn poster design.
class SocialHandlesScreen extends StatelessWidget {
  const SocialHandlesScreen({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final isWide = screenW >= 680;
    final isDesktop = screenW >= 980;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 18),
        const PosterSectionDivider(title: 'Our Official Handles'),
        const SizedBox(height: 16),
        _buildHandlesGrid(isWide: isWide, isDesktop: isDesktop),
        const SizedBox(height: 16),
        _buildCommunityCard(isWide),
      ],
      footerContent: const Row(
        children: [
          GlossyIconPod(
            icon: Icons.public_rounded,
            gradient: AppGlossyGradients.amber,
            color: Color(0xFFF59E0B),
            size: 40,
            iconSize: 22,
            radius: 12,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Connect with ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Rankearn',
                        style: TextStyle(
                          fontFamily: 'Inter',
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
                  'Daily Quizzes  •  Exam Updates  •  Community Rewards',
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
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 11,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PosterHighlightedTitle(
                  prefix: 'Follow',
                  highlighted: 'Rankearn',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stay Connected & Updated!',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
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
                            'Join our growing student community for daily practice questions, ',
                      ),
                      TextSpan(
                        text: 'live contest alerts, exam strategies,',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.forestText,
                        ),
                      ),
                      TextSpan(text: ' and exciting coin giveaways.'),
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
                width: isWide ? 220 : 160,
                height: isWide ? 160 : 134,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PosterHeroGlow(size: isWide ? 148 : 118),
                    Container(
                      width: isWide ? 82 : 68,
                      height: isWide ? 82 : 68,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x24064E3B),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/rankearn_logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.share_rounded,
                          color: RankearnPosterScaffold.deepGreen,
                          size: 32,
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 18,
                      top: 14,
                      child: GlossyIconPod(
                        icon: Icons.play_arrow_rounded,
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF6B6B), Color(0xFFDC2626)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        color: Color(0xFFEF4444),
                        size: 32,
                        iconSize: 19,
                        circle: true,
                      ),
                    ),
                    const Positioned(
                      left: 18,
                      bottom: 14,
                      child: GlossyIconPod(
                        icon: Icons.send_rounded,
                        gradient: AppGlossyGradients.blue,
                        color: Color(0xFF0EA5E9),
                        size: 32,
                        iconSize: 16,
                        circle: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandlesGrid({required bool isWide, required bool isDesktop}) {
    final handles = [
      (
        platform: _SocialPlatform.youtube,
        name: 'YouTube',
        handle: '@RankearnOfficial',
        desc: 'Exam strategies, live quiz walkthroughs & topper tips.',
        action: 'Subscribe',
        color: const Color(0xFFEF4444),
        url: 'https://youtube.com/@rankearn',
      ),
      (
        platform: _SocialPlatform.instagram,
        name: 'Instagram',
        handle: '@rankearn.in',
        desc: 'Daily study reels, motivational posts & contest alerts.',
        action: 'Follow',
        color: const Color(0xFFE1306C),
        url: 'https://instagram.com/rankearn',
      ),
      (
        platform: _SocialPlatform.telegram,
        name: 'Telegram',
        handle: 't.me/rankearn',
        desc: 'Instant PDFs, current affairs & live test reminders.',
        action: 'Join Channel',
        color: const Color(0xFF0EA5E9),
        url: 'https://t.me/rankearn',
      ),
      (
        platform: _SocialPlatform.whatsapp,
        name: 'WhatsApp Channel',
        handle: 'Rankearn Official',
        desc: 'Quick exam alerts, coin drops & community polls.',
        action: 'Follow',
        color: const Color(0xFF16A34A),
        url: 'https://whatsapp.com/channel/rankearn',
      ),
      (
        platform: _SocialPlatform.x,
        name: 'X (Twitter)',
        handle: '@rankearn_in',
        desc: 'Platform updates, announcements & student spotlights.',
        action: 'Follow',
        color: const Color(0xFF0F172A),
        url: 'https://x.com/rankearn',
      ),
      (
        platform: _SocialPlatform.facebook,
        name: 'Facebook',
        handle: 'fb.com/rankearn',
        desc: 'Community discussions, exam news & live events.',
        action: 'Like Page',
        color: const Color(0xFF1877F2),
        url: 'https://facebook.com/rankearn',
      ),
    ];

    Widget buildCard(
      ({
        _SocialPlatform platform,
        String name,
        String handle,
        String desc,
        String action,
        Color color,
        String url,
      }) item,
    ) {
      return PosterGlossyCard(
        accent: item.color,
        radius: 18,
        padding: const EdgeInsets.all(15),
        onTap: () => _openUrl(item.url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item.color.withValues(alpha: 0.16),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: item.color.withValues(alpha: 0.16),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: _SocialBrandIcon(
                    platform: item.platform,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        item.handle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: item.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.desc,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                height: 1.38,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                decoration: AppGlossyDecorations.glossyButton(
                  color: item.color,
                  radius: 10,
                  blur: 8,
                  dy: 3,
                  borderOpacity: 0.55,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.48,
                          opacity: 0.30,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        child: Text(
                          item.action,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isDesktop) {
      return Column(
        children: [
          for (int i = 0; i < handles.length; i += 3) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: buildCard(handles[i])),
                  const SizedBox(width: 16),
                  Expanded(child: buildCard(handles[i + 1])),
                  const SizedBox(width: 16),
                  Expanded(child: buildCard(handles[i + 2])),
                ],
              ),
            ),
            if (i + 3 < handles.length) const SizedBox(height: 16),
          ],
        ],
      );
    }

    if (!isWide) {
      return Column(
        children: [
          for (int i = 0; i < handles.length; i++) ...[
            buildCard(handles[i]),
            if (i + 1 < handles.length) const SizedBox(height: 12),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (int i = 0; i < handles.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildCard(handles[i])),
                const SizedBox(width: 14),
                Expanded(child: buildCard(handles[i + 1])),
              ],
            ),
          ),
          if (i + 2 < handles.length) const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildCommunityCard(bool isWide) {
    return PosterGlossyCard(
      accent: const Color(0xFF10B981),
      radius: 20,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 15,
        vertical: isWide ? 16 : 14,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white, width: 1.6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1E064E3B),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/rankearn_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.groups_rounded,
                  color: RankearnPosterScaffold.deepGreen,
                  size: 26,
                ),
              ),
            ),
            Container(
              width: 1.2,
              margin: EdgeInsets.symmetric(horizontal: isWide ? 18 : 12),
              color: const Color(0xFFA7F3D0),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Why Follow Us?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 16.5 : 15,
                      fontWeight: FontWeight.w800,
                      color: RankearnPosterScaffold.forestText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Get instant notifications for live mock tests, bonus coin events, weekly leaderboard winners, and free study resources.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.2,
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
      ),
    );
  }
}

enum _SocialPlatform {
  youtube,
  instagram,
  telegram,
  whatsapp,
  x,
  facebook,
}

class _SocialBrandIcon extends StatelessWidget {
  final _SocialPlatform platform;
  final double size;

  const _SocialBrandIcon({
    required this.platform,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return switch (platform) {
      _SocialPlatform.youtube => Container(
          width: size,
          height: size * 0.72,
          decoration: BoxDecoration(
            color: const Color(0xFFFF0000),
            borderRadius: BorderRadius.circular(size * 0.22),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: size * 0.62,
          ),
        ),
      _SocialPlatform.instagram => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF58529),
                Color(0xFFDD2A7B),
                Color(0xFF8134AF),
              ],
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
            ),
          ),
          child: CustomPaint(painter: _InstagramGlyphPainter()),
        ),
      _SocialPlatform.telegram => Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFF0EA5E9),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.send_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
        ),
      _SocialPlatform.whatsapp => SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _WhatsAppSocialBubblePainter(),
              ),
              Icon(
                Icons.call_rounded,
                size: size * 0.54,
                color: Colors.white,
              ),
            ],
          ),
        ),
      _SocialPlatform.x => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(size * 0.24),
          ),
          alignment: Alignment.center,
          child: Text(
            '𝕏',
            style: TextStyle(
              fontSize: size * 0.62,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
      _SocialPlatform.facebook => Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFF1877F2),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            'f',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size * 0.72,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
    };
  }
}

class _InstagramGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09;

    final inset = size.width * 0.22;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
        Radius.circular(size.width * 0.16),
      ),
      stroke,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.14,
      stroke,
    );
    canvas.drawCircle(
      Offset(size.width * 0.67, size.height * 0.33),
      size.width * 0.045,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WhatsAppSocialBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF16A34A)
      ..style = PaintingStyle.fill;

    final r = size.width * 0.48;
    canvas.drawCircle(Offset(size.width * 0.52, size.height * 0.48), r, paint);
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
