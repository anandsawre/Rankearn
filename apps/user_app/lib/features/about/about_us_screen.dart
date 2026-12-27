import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'poster_layout.dart';

/// Glossy porcelain About Us screen reusing [RankearnPosterScaffold].
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return RankearnPosterScaffold(
      heroContent: _buildHero(isWide),
      bodySections: [
        const SizedBox(height: 18),
        _buildWhatWeDoCard(isWide),
        const SizedBox(height: 22),
        _buildKeyFeaturesSection(isWide),
        const SizedBox(height: 20),
        _buildMissionVisionRow(isWide),
        const SizedBox(height: 16),
        _buildCommitmentCard(isWide),
      ],
      footerContent: Row(
        children: [
          const GlossyIconPod(
            icon: Icons.groups_rounded,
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
                        text: 'Join ',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Rankearn',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: RankearnPosterScaffold.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Learn Smarter  •  Practice Better  •  Earn Real Rewards',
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
                  prefix: 'About',
                  highlighted: 'Us',
                ),
                const SizedBox(height: 12),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 13.8 : 12.5,
                      height: 1.48,
                      color: const Color(0xFF1E293B),
                      fontWeight: FontWeight.w500,
                    ),
                    children: const [
                      TextSpan(text: 'Rankearn is '),
                      TextSpan(
                        text: " India's 1st Learning with Earning Platform, ",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          backgroundColor: Color(0xFFFEF08A),
                        ),
                      ),
                      TextSpan(
                        text:
                            ' designed to help students prepare for competitive exams while also giving them real earning opportunities.',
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
          child: Center(
            child: SizedBox(
              width: isWide ? 290 : 180,
              height: isWide ? 216 : 164,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: 8,
                    child: PosterHeroGlow(size: isWide ? 186 : 138),
                  ),
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/about_students.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      errorBuilder: (_, _, _) => const Align(
                        alignment: Alignment.bottomCenter,
                        child: Icon(
                          Icons.groups_rounded,
                          size: 92,
                          color: RankearnPosterScaffold.deepGreen,
                        ),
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

  Widget _buildWhatWeDoCard(bool isWide) {
    final header = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossyIconPod(
          icon: Icons.school_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF10B981),
          size: 46,
          iconSize: 24,
          radius: 14,
        ),
        const SizedBox(width: 12),
        Text(
          'What We Do?',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: isWide ? 17 : 15.5,
            fontWeight: FontWeight.w800,
            color: RankearnPosterScaffold.forestText,
          ),
        ),
      ],
    );

    final copy = Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: isWide ? 13 : 12.2,
          height: 1.46,
          color: const Color(0xFF1E293B),
        ),
        children: const [
          TextSpan(
            text:
                'We empower aspirants with structured mock tests, real-time quiz battles, and smart performance analytics — paired with a motivating reward system where you ',
          ),
          TextSpan(
            text:
                'earn coins for consistent practice, top ranks, and daily achievements.',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );

    return PosterGlossyCard(
      accent: const Color(0xFF10B981),
      radius: 20,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 15,
        vertical: isWide ? 18 : 15,
      ),
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                children: [
                  header,
                  Container(
                    width: 1.2,
                    margin: const EdgeInsets.symmetric(horizontal: 18),
                    color: const Color(0xFFA7F3D0),
                  ),
                  Expanded(child: copy),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 10),
                copy,
              ],
            ),
    );
  }

  Widget _buildKeyFeaturesSection(bool isWide) {
    final features = [
      (
        icon: Icons.computer_rounded,
        color: const Color(0xFF2563EB),
        title: 'Mock Test\nSeries',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.layers_rounded,
        color: const Color(0xFF0D9488),
        title: 'Sectional\nTests',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.description_rounded,
        color: const Color(0xFF059669),
        title: 'Previous\nYear Papers',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.sports_kabaddi_rounded,
        color: const Color(0xFF16A34A),
        title: '1v1 Quiz\nBattle',
        badge: 'VS',
        isWheel: false,
      ),
      (
        icon: Icons.sensors_rounded,
        color: const Color(0xFFDC2626),
        title: 'Live\nTest',
        badge: 'LIVE',
        isWheel: false,
      ),
      (
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFF59E0B),
        title: 'Live\nContest',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.casino_rounded,
        color: const Color(0xFF9333EA),
        title: 'Fortune\nWheel',
        badge: null,
        isWheel: true,
      ),
      (
        icon: Icons.monetization_on_rounded,
        color: const Color(0xFFF59E0B),
        title: 'Earn\nCoins',
        badge: null,
        isWheel: false,
      ),
    ];

    Widget buildFeatureTile(int i) {
      final f = features[i];
      return PosterGlossyCard(
        accent: f.color,
        radius: 16,
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 8 : 6,
          vertical: isWide ? 13 : 11,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (f.isWheel)
                  Container(
                    width: isWide ? 42 : 38,
                    height: isWide ? 42 : 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x289333EA),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _FortuneWheelIcon(size: isWide ? 28 : 25),
                  )
                else
                  GlossyIconPod(
                    icon: f.icon,
                    gradient: AppGlossyGradients.glossyFromColor(f.color),
                    color: f.color,
                    size: isWide ? 42 : 38,
                    iconSize: isWide ? 21 : 19,
                    radius: 12,
                  ),
                if (f.badge != null)
                  Positioned(
                    bottom: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5.5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: f.badge == 'LIVE'
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.white, width: 1.0),
                      ),
                      child: Text(
                        f.badge!,
                        style: const TextStyle(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              f.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: isWide ? 11.8 : 10.6,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
                height: 1.2,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildRow(int start, int end) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = start; i < end; i++) ...[
              Expanded(child: buildFeatureTile(i)),
              if (i < end - 1) SizedBox(width: isWide ? 12 : 8),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        const PosterSectionDivider(title: 'Our Key Features'),
        const SizedBox(height: 16),
        if (isWide) ...[
          buildRow(0, 4),
          const SizedBox(height: 12),
          buildRow(4, 8),
        ] else ...[
          buildRow(0, 2),
          const SizedBox(height: 10),
          buildRow(2, 4),
          const SizedBox(height: 10),
          buildRow(4, 6),
          const SizedBox(height: 10),
          buildRow(6, 8),
        ],
      ],
    );
  }

  Widget _buildMissionVisionRow(bool isWide) {
    final missionCard = PosterGlossyCard(
      accent: const Color(0xFF10B981),
      radius: 20,
      padding: EdgeInsets.all(isWide ? 18 : 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.track_changes_rounded,
                gradient: AppGlossyGradients.emerald,
                color: Color(0xFF10B981),
                size: 38,
                iconSize: 20,
                radius: 12,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Our Mission',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isWide ? 17 : 15.5,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'To make quality exam preparation accessible, affordable, and rewarding for every student, especially from Hindi-medium and tier-2/3 regions.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: isWide ? 13 : 12.2,
              height: 1.46,
              color: const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    final visionCard = PosterGlossyCard(
      accent: const Color(0xFFF59E0B),
      radius: 20,
      padding: EdgeInsets.all(isWide ? 18 : 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GlossyIconPod(
                icon: Icons.visibility_rounded,
                gradient: AppGlossyGradients.amber,
                color: Color(0xFFF59E0B),
                size: 38,
                iconSize: 20,
                radius: 12,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Our Vision',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isWide ? 17 : 15.5,
                    fontWeight: FontWeight.w800,
                    color: RankearnPosterScaffold.forestText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "To build India's most trusted learning and earning platform and empower millions of students to achieve their career goals.",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: isWide ? 13 : 12.2,
              height: 1.46,
              color: const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (!isWide) {
      return Column(
        children: [
          missionCard,
          const SizedBox(height: 12),
          visionCard,
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: missionCard),
          const SizedBox(width: 14),
          Expanded(child: visionCard),
        ],
      ),
    );
  }

  Widget _buildCommitmentCard(bool isWide) {
    return PosterGlossyCard(
      accent: const Color(0xFF16A34A),
      radius: 20,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 22 : 15,
        vertical: isWide ? 18 : 15,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white, width: 1.6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22064E3B),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/rankearn_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.verified_rounded,
                  color: RankearnPosterScaffold.deepGreen,
                  size: 30,
                ),
              ),
            ),
            Container(
              width: 1.2,
              margin: EdgeInsets.symmetric(horizontal: isWide ? 18 : 12),
              color: const Color(0xFFBBF7D0),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Our Commitment',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 17 : 15.5,
                      fontWeight: FontWeight.w800,
                      color: RankearnPosterScaffold.forestText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'We are committed to continuous improvement, reliable content, fair rewards, and a student-first experience.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.2,
                      height: 1.44,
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

class _FortuneWheelIcon extends StatelessWidget {
  final double size;

  const _FortuneWheelIcon({this.size = 22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FortuneWheelPainter(),
    );
  }
}

class _FortuneWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.46;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const colors = [
      Color(0xFFEF4444),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF3B82F6),
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
    ];

    final sweep = (2 * math.pi) / colors.length;
    for (int i = 0; i < colors.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, -math.pi / 2 + i * sweep, sweep, true, paint);
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      center,
      radius * 0.28,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center,
      radius * 0.16,
      Paint()..color = const Color(0xFFF59E0B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
