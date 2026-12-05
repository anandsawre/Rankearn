import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'poster_layout.dart';

/// Dedicated Social Handles screen matching the Rankearn poster design.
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
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 16),
        _buildSectionDivider('Our Official Handles'),
        const SizedBox(height: 14),
        _buildHandlesGrid(isWide),
        const SizedBox(height: 16),
        _buildCommunityCard(isWide),
      ],
      footerContent: const Row(
        children: [
          Icon(Icons.public_rounded, color: RankearnPosterScaffold.gold, size: 32),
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
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Rankearn',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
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
                    fontSize: 11.2,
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
      padding: const EdgeInsets.only(top: 12),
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
                  fontFamily: 'Plus Jakarta Sans',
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
                    fontSize: isWide ? 13.5 : 12,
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
          child: SizedBox(
            height: isWide ? 156 : 132,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: isWide ? 122 : 98,
                  height: isWide ? 122 : 98,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        RankearnPosterScaffold.gold.withAlpha(220),
                        RankearnPosterScaffold.amber.withAlpha(180),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                Container(
                  width: isWide ? 76 : 64,
                  height: isWide ? 76 : 64,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(24),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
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
                  right: 10,
                  top: 12,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFFEF4444),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const Positioned(
                  left: 10,
                  bottom: 14,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFF0EA5E9),
                    child: Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildSectionDivider(String title) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: Color(0xFFD9E2EC), thickness: 1.2),
        ),
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF9C3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: RankearnPosterScaffold.forestText,
                ),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: Color(0xFFD9E2EC), thickness: 1.2),
        ),
      ],
    );
  }

  Widget _buildHandlesGrid(bool isWide) {
    final handles = [
      (
        platform: _SocialPlatform.youtube,
        name: 'YouTube',
        handle: '@RankearnOfficial',
        desc: 'Exam strategies, live quiz walkthroughs & topper tips.',
        action: 'Subscribe',
        color: const Color(0xFFEF4444),
        bg: const Color(0xFFFEF2F2),
        border: const Color(0xFFFECACA),
        url: 'https://youtube.com/@rankearn',
      ),
      (
        platform: _SocialPlatform.instagram,
        name: 'Instagram',
        handle: '@rankearn.in',
        desc: 'Daily study reels, motivational posts & contest alerts.',
        action: 'Follow',
        color: const Color(0xFFE1306C),
        bg: const Color(0xFFFDF2F8),
        border: const Color(0xFFFBCFE8),
        url: 'https://instagram.com/rankearn',
      ),
      (
        platform: _SocialPlatform.telegram,
        name: 'Telegram',
        handle: 't.me/rankearn',
        desc: 'Instant PDFs, current affairs & live test reminders.',
        action: 'Join Channel',
        color: const Color(0xFF0EA5E9),
        bg: const Color(0xFFF0F9FF),
        border: const Color(0xFFBAE6FD),
        url: 'https://t.me/rankearn',
      ),
      (
        platform: _SocialPlatform.whatsapp,
        name: 'WhatsApp Channel',
        handle: 'Rankearn Official',
        desc: 'Quick exam alerts, coin drops & community polls.',
        action: 'Follow',
        color: const Color(0xFF16A34A),
        bg: const Color(0xFFECFDF5),
        border: const Color(0xFFA7F3D0),
        url: 'https://whatsapp.com/channel/rankearn',
      ),
      (
        platform: _SocialPlatform.x,
        name: 'X (Twitter)',
        handle: '@rankearn_in',
        desc: 'Platform updates, announcements & student spotlights.',
        action: 'Follow',
        color: const Color(0xFF0F172A),
        bg: const Color(0xFFF8FAFC),
        border: const Color(0xFFE2E8F0),
        url: 'https://x.com/rankearn',
      ),
      (
        platform: _SocialPlatform.facebook,
        name: 'Facebook',
        handle: 'fb.com/rankearn',
        desc: 'Community discussions, exam news & live events.',
        action: 'Like Page',
        color: const Color(0xFF1877F2),
        bg: const Color(0xFFEFF6FF),
        border: const Color(0xFFBFDBFE),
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
        Color bg,
        Color border,
        String url,
      }) item,
    ) {
      return Material(
        color: item.bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _openUrl(item.url),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(isWide ? 14 : 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: item.border, width: 1.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: isWide ? 38 : 32,
                      height: isWide ? 38 : 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: _SocialBrandIcon(
                        platform: item.platform,
                        size: isWide ? 24 : 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: isWide ? 14 : 11.2,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            item.handle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: isWide ? 11.5 : 9.2,
                              fontWeight: FontWeight.w700,
                              color: item.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.desc,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isWide ? 11.5 : 9.2,
                    height: 1.35,
                    color: const Color(0xFF334155),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.action,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 11 : 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
                SizedBox(width: isWide ? 12 : 8),
                Expanded(child: buildCard(handles[i + 1])),
              ],
            ),
          ),
          if (i + 2 < handles.length) SizedBox(height: isWide ? 12 : 8),
        ],
      ],
    );
  }

  Widget _buildCommunityCard(bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 14,
        vertical: isWide ? 16 : 12,
      ),
      decoration: BoxDecoration(
        color: RankearnPosterScaffold.mintCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RankearnPosterScaffold.mintBorder, width: 1.2),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: RankearnPosterScaffold.mintBorder),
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
              color: const Color(0xFFBBF7D0),
            ),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why Follow Us?',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: isWide ? 17 : 15,
                        fontWeight: FontWeight.w800,
                        color: RankearnPosterScaffold.forestText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Get instant notifications for live mock tests, bonus coin events, weekly leaderboard winners, and free study resources.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: isWide ? 12.5 : 11,
                        height: 1.4,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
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
              fontFamily: 'Plus Jakarta Sans',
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
