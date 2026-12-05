import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pixel-accurate About Us screen matching the Rankearn brand poster design.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  static const _deepGreen = Color(0xFF065F46);
  static const _forestText = Color(0xFF064E3B);
  static const _gold = Color(0xFFFACC15);
  static const _amber = Color(0xFFF59E0B);
  static const _mintCardBg = Color(0xFFEBF9F1);
  static const _mintBorder = Color(0xFFD1FAE5);
  static const _creamCardBg = Color(0xFFFEFCE8);
  static const _creamBorder = Color(0xFFFEF08A);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Top Curved Emerald & Gold Header + Hero Section
                      _buildTopHeaderAndHero(context, isWide),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 28 : 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 18),

                            // 2. What We Do? Card
                            _buildWhatWeDoCard(isWide),
                            const SizedBox(height: 22),

                            // 3. Our Key Features Section
                            _buildKeyFeaturesSection(isWide),
                            const SizedBox(height: 20),

                            // 4. Our Mission & Our Vision Cards
                            _buildMissionVisionRow(isWide),
                            const SizedBox(height: 16),

                            // 5. Our Commitment Card
                            _buildCommitmentCard(isWide),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),

                      // 6. Bottom Curved Emerald & Gold Footer
                      _buildBottomFooter(isWide),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHeaderAndHero(BuildContext context, bool isWide) {
    final topPad = MediaQuery.paddingOf(context).top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Subtle soft radial background behind hero
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF0FDF4),
                  Colors.white.withAlpha(240),
                  Colors.white,
                ],
              ),
            ),
          ),
        ),

        // Top Curved Green & Gold Wave Banner
        SizedBox(
          height: topPad + 84,
          width: double.infinity,
          child: CustomPaint(
            painter: _TopWavePainter(),
          ),
        ),

        // Header Brand + Back Button + Hero Content
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(14, topPad + 10, 16, 0),
              child: Row(
                children: [
                  Material(
                    color: Colors.white.withAlpha(36),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(28),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: _gold,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Rank',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              TextSpan(
                                text: 'earn',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: _gold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Learn • Practice • Earn',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD1FAE5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Hero Row: Left Copy + Right Students Cutout
            Padding(
              padding: EdgeInsets.fromLTRB(isWide ? 28 : 16, 16, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left Text Column
                  Expanded(
                    flex: isWide ? 6 : 11,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About Us',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: _forestText,
                              letterSpacing: -0.8,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 3),
                          SizedBox(
                            width: 162,
                            height: 8,
                            child: CustomPaint(
                              painter: _CurvedUnderlinePainter(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: isWide ? 14 : 12.5,
                                height: 1.48,
                                color: const Color(0xFF1E293B),
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                const TextSpan(text: 'Rankearn is '),
                                TextSpan(
                                  text:
                                      " India's 1st Learning with Earning Platform, ",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: isWide ? 13.5 : 12,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                    backgroundColor: const Color(0xFFFEF08A),
                                  ),
                                ),
                                const TextSpan(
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

                  // Right Students Illustration with Yellow Blob + Burst Lines
                  Expanded(
                    flex: isWide ? 5 : 9,
                    child: SizedBox(
                      height: isWide ? 215 : 178,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned(
                            right: 6,
                            bottom: 8,
                            child: Container(
                              width: isWide ? 170 : 132,
                              height: isWide ? 170 : 132,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    _gold.withAlpha(225),
                                    _amber.withAlpha(190),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 2,
                            top: 22,
                            child: CustomPaint(
                              size: const Size(22, 22),
                              painter: _BurstLinesPainter(),
                            ),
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
                                  color: _deepGreen,
                                ),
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
      ],
    );
  }

  Widget _buildWhatWeDoCard(bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 20 : 14,
        vertical: isWide ? 18 : 14,
      ),
      decoration: BoxDecoration(
        color: _mintCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _mintBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withAlpha(10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Graduation Cap + Books Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 8,
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: _amber,
                      size: 24,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    child: Icon(
                      Icons.school_rounded,
                      color: _deepGreen,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'What We Do?',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: isWide ? 17 : 14.5,
                  fontWeight: FontWeight.w800,
                  color: _forestText,
                ),
              ),
            ),
            Container(
              width: 1.2,
              margin: EdgeInsets.symmetric(horizontal: isWide ? 16 : 10),
              color: const Color(0xFFA7F3D0),
            ),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 13 : 11.8,
                      height: 1.45,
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyFeaturesSection(bool isWide) {
    final features = [
      (
        icon: Icons.computer_rounded,
        color: const Color(0xFF2563EB),
        bg: const Color(0xFFEFF6FF),
        title: 'Mock Test\nSeries',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.layers_rounded,
        color: const Color(0xFF0D9488),
        bg: const Color(0xFFF0FDFA),
        title: 'Sectional\nTests',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.description_rounded,
        color: const Color(0xFF059669),
        bg: const Color(0xFFECFDF5),
        title: 'Previous\nYear Papers',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.sports_kabaddi_rounded,
        color: const Color(0xFF16A34A),
        bg: const Color(0xFFF0FDF4),
        title: '1v1 Quiz\nBattle',
        badge: 'VS',
        isWheel: false,
      ),
      (
        icon: Icons.sensors_rounded,
        color: const Color(0xFFDC2626),
        bg: const Color(0xFFFEF2F2),
        title: 'Live\nTest',
        badge: 'LIVE',
        isWheel: false,
      ),
      (
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFF59E0B),
        bg: const Color(0xFFFFFBEB),
        title: 'Live\nContest',
        badge: null,
        isWheel: false,
      ),
      (
        icon: Icons.casino_rounded,
        color: const Color(0xFF9333EA),
        bg: const Color(0xFFFAF5FF),
        title: 'Fortune\nWheel',
        badge: null,
        isWheel: true,
      ),
      (
        icon: Icons.monetization_on_rounded,
        color: const Color(0xFFF59E0B),
        bg: const Color(0xFFFFFBEB),
        title: 'Earn\nCoins',
        badge: null,
        isWheel: false,
      ),
    ];

    Widget buildFeatureRow(int start, int end) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = start; i < end; i++) ...[
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 8 : 4,
                    vertical: isWide ? 12 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: isWide ? 44 : 36,
                            height: isWide ? 44 : 36,
                            decoration: BoxDecoration(
                              color: features[i].bg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: features[i].isWheel
                                ? _FortuneWheelIcon(size: isWide ? 26 : 22)
                                : Icon(
                                    features[i].icon,
                                    color: features[i].color,
                                    size: isWide ? 24 : 20,
                                  ),
                          ),
                          if (features[i].badge != null)
                            Positioned(
                              bottom: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: features[i].badge == 'LIVE'
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  features[i].badge!,
                                  style: const TextStyle(
                                    fontSize: 7,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        features[i].title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: isWide ? 11.5 : 9.8,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (i < end - 1) SizedBox(width: isWide ? 10 : 7),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        // Centered Section Title Pill with Side Lines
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
                border: Border.all(color: const Color(0xFFFDE68A), width: 1),
              ),
              child: const Text(
                'Our Key Features',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _forestText,
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: Color(0xFFD9E2EC), thickness: 1.2),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4 + 4 Feature Cards Grid
        buildFeatureRow(0, 4),
        SizedBox(height: isWide ? 10 : 8),
        buildFeatureRow(4, 8),
      ],
    );
  }

  Widget _buildMissionVisionRow(bool isWide) {
    final missionCard = Container(
      padding: EdgeInsets.all(isWide ? 18 : 14),
      decoration: BoxDecoration(
        color: _mintCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _mintBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withAlpha(10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.track_changes_rounded,
                  color: _deepGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Our Mission',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: isWide ? 18 : 15.5,
                    fontWeight: FontWeight.w800,
                    color: _forestText,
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
              fontSize: isWide ? 13 : 11.8,
              height: 1.48,
              color: const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    final visionCard = Container(
      padding: EdgeInsets.all(isWide ? 18 : 14),
      decoration: BoxDecoration(
        color: _creamCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _creamBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _amber.withAlpha(14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.visibility_rounded,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Our Vision',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: isWide ? 18 : 15.5,
                    fontWeight: FontWeight.w800,
                    color: _forestText,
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
              fontSize: isWide ? 13 : 11.8,
              height: 1.48,
              color: const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: missionCard),
          const SizedBox(width: 12),
          Expanded(child: visionCard),
        ],
      ),
    );
  }

  Widget _buildCommitmentCard(bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 22 : 16,
        vertical: isWide ? 18 : 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2FBF6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCFCE7), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withAlpha(8),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD1FAE5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: _deepGreen.withAlpha(22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/rankearn_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.verified_rounded,
                  color: _deepGreen,
                  size: 30,
                ),
              ),
            ),
            Container(
              width: 1.2,
              margin: EdgeInsets.symmetric(horizontal: isWide ? 20 : 14),
              color: const Color(0xFFBBF7D0),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Our Commitment',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: isWide ? 18 : 16,
                      fontWeight: FontWeight.w800,
                      color: _forestText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'We are committed to continuous improvement, reliable content, fair rewards, and a student-first experience.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isWide ? 13 : 12,
                      height: 1.45,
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
    );
  }

  Widget _buildBottomFooter(bool isWide) {
    return SizedBox(
      height: 108,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BottomWavePainter(),
            ),
          ),
          Positioned(
            left: isWide ? 28 : 18,
            right: 18,
            bottom: 18,
            child: Row(
              children: [
                const Icon(Icons.eco_rounded, color: _gold, size: 22),
                const SizedBox(width: 4),
                const Icon(Icons.groups_rounded, color: Colors.white, size: 34),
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
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: 'Rankearn',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: _gold,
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
          ),
        ],
      ),
    );
  }
}

class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final goldPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.42)
      ..cubicTo(
        w * 0.78,
        h * 0.62,
        w * 0.42,
        h * 0.94,
        0,
        h * 0.90,
      )
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    final greenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.94, 0)
      ..cubicTo(
        w * 0.76,
        h * 0.44,
        w * 0.50,
        h * 0.86,
        0,
        h * 0.88,
      )
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withAlpha(45), 6, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(14)
      ..style = PaintingStyle.fill;
    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.65, 0)
      ..cubicTo(
        w * 0.48,
        h * 0.34,
        w * 0.25,
        h * 0.56,
        0,
        h * 0.62,
      )
      ..close();
    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final goldPath = Path()
      ..moveTo(0, h * 0.28)
      ..cubicTo(
        w * 0.28,
        h * 0.02,
        w * 0.64,
        h * 0.38,
        w,
        h * 0.12,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    final greenPath = Path()
      ..moveTo(0, h * 0.38)
      ..cubicTo(
        w * 0.26,
        h * 0.14,
        w * 0.64,
        h * 0.44,
        w,
        h * 0.22,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(greenPath, Colors.black.withAlpha(40), 5, false);

    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(greenPath, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CurvedUnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.5,
        0,
        size.width,
        size.height * 0.65,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BurstLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF065F46)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final angles = [-math.pi * 0.72, -math.pi * 0.5, -math.pi * 0.28];
    final origin = Offset(size.width * 0.5, size.height * 0.9);
    for (final a in angles) {
      final p1 = origin + Offset(math.cos(a) * 6, math.sin(a) * 6);
      final p2 = origin + Offset(math.cos(a) * 14, math.sin(a) * 14);
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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

    // Crisp outer ring & center hub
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
