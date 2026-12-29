import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

// ============================================================================
// 1. Test Result Header (Desktop & Mobile)
// ============================================================================
class TestResultHeader extends StatelessWidget implements PreferredSizeWidget {
  final int coins;
  final String studentName;
  final String? studentPhotoUrl;
  final int unreadNotifications;
  final VoidCallback? onBack;
  final VoidCallback? onAddCoins;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final ValueChanged<UserNavTab>? onNavTabSelected;

  const TestResultHeader({
    super.key,
    required this.coins,
    required this.studentName,
    this.studentPhotoUrl,
    this.unreadNotifications = 3,
    this.onBack,
    this.onAddCoins,
    this.onNotificationTap,
    this.onProfileTap,
    this.onNavTabSelected,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56.0);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 850;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Container(
        color: Colors.white,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 56.0,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2ECFA), width: 1.0),
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24.0 : 12.0,
            ),
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onBack ?? () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF10194F),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Back to Tests',
                      style: TextStyle(
                        color: Color(0xFF10194F),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. Result Metric Card (Reusable)
// ============================================================================
class ResultMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String label;
  final String value;
  final Widget? trailingBadge;

  const ResultMetricCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.label,
    required this.value,
    this.trailingBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: iconColor,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.44,
                opacity: 0.36,
              ),
            ),
            // Home-tab matched decorative background (halo + arc + tilted watermark)
            Positioned(
              top: -20,
              right: -20,
              child: IgnorePointer(
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withAlpha(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -30,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: iconColor.withAlpha(18),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -6,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -0.12,
                  child: Icon(
                    icon,
                    size: 48,
                    color: iconColor.withAlpha(22),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  GlossyIconPod(
                    icon: icon,
                    gradient: AppGlossyGradients.glossyFromColor(iconColor),
                    color: iconColor,
                    size: 42,
                    iconSize: 22,
                    circle: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppGlossyColors.navyBody,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                value,
                                style: const TextStyle(
                                  color: AppGlossyColors.navyHeading,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              if (trailingBadge != null) ...[
                                const SizedBox(width: 6),
                                trailingBadge!,
                              ],
                            ],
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
      ),
    );
  }
}

// ============================================================================
// 3. Result Hero Banner (Celebratory Banner with Mascot & Metrics)
// ============================================================================
class ResultHeroBanner extends StatelessWidget {
  final TestResultModel result;
  final VoidCallback? onBackToTests;

  const ResultHeroBanner({super.key, required this.result, this.onBackToTests});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1000;

    return CelebrationConfettiMotion(
      particleCount: 45,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE6FAF1), Color(0xFFD6F5E9), Color(0xFFE2F8F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFB9F0DA), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00B96B).withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: isDesktop ? _buildDesktopHero(context) : _buildMobileHero(context),
      ),
    );
  }

  Widget _buildDesktopHero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left Column: Subject Badge & Test Date
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Subject badge row
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00B96B),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF00B96B,
                          ).withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.directions_run_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.testTitle,
                          style: const TextStyle(
                            color: Color(0xFF10194F),
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          result.testSubtitle,
                          style: const TextStyle(
                            color: Color(0xFF008C52),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Date & Time
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF586B9B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      result.formattedDate,
                      style: const TextStyle(
                        color: Color(0xFF586B9B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Center Column: Large Congratulations Heading & Mascot
        Expanded(
          flex: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Great Job,\n',
                            style: TextStyle(
                              color: Color(0xFF10194F),
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                              letterSpacing: -0.5,
                            ),
                          ),
                          TextSpan(
                            text: '${result.studentName}! 🎉',
                            style: const TextStyle(
                              color: Color(0xFF00B96B),
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You have completed the test. Keep practicing to improve your score!',
                      style: TextStyle(
                        color: Color(0xFF586B9B),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Mascot Image
              _buildMascotImage(size: 130),
            ],
          ),
        ),

        const SizedBox(width: 16),

        // Right Column: New Best Score Badge & 2x2 Metric Cards Grid
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (result.isNewBestScore) ...[
                _buildNewBestScoreBadge(),
                const SizedBox(height: 8),
              ],
              _buildMetricsGrid(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileHero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top row: Subject Badge + Date
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00B96B),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.directions_run_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.testTitle,
                          style: const TextStyle(
                            color: Color(0xFF10194F),
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          result.testSubtitle,
                          style: const TextStyle(
                            color: Color(0xFF008C52),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: Color(0xFF586B9B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      result.formattedDate,
                      style: const TextStyle(
                        color: Color(0xFF586B9B),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Middle Row: Greeting + Mascot
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Great Job,\n',
                          style: TextStyle(
                            color: Color(0xFF10194F),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                        TextSpan(
                          text: '${result.studentName}! 🎉',
                          style: const TextStyle(
                            color: Color(0xFF00B96B),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'You have completed the test. Keep practicing to improve your score!',
                    style: TextStyle(
                      color: Color(0xFF586B9B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildMascotImage(size: 110),
          ],
        ),
        const SizedBox(height: 16),

        // Bottom 2x2 Grid of Metrics
        _buildMetricsGrid(),
      ],
    );
  }

  Widget _buildMascotImage({required double size}) {
    return TrophyBounceMotion(
      size: size * 0.72,
      icon: Icons.emoji_events_rounded,
      primaryColor: const Color(0xFFFFB800),
      secondaryColor: const Color(0xFFEA580C),
      badgeText: result.isNewBestScore ? 'TOP 5% 🏆' : 'COMPLETED ✓',
    );
  }

  Widget _buildNewBestScoreBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7D6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE082), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
          SizedBox(width: 4),
          Text(
            'New Best Score!',
            style: TextStyle(
              color: Color(0xFFB45309),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 12) return const SizedBox.shrink();
        final halfWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            SizedBox(
              width: halfWidth,
              child: ResultMetricCard(
                icon: Icons.star_rounded,
                iconColor: const Color(0xFF00B96B),
                iconBgColor: const Color(0xFFE8FAF2),
                label: 'Your Score',
                value: result.formattedScore,
                trailingBadge:
                    result.isNewBestScore &&
                        MediaQuery.of(context).size.width < 1000
                    ? _buildNewBestScoreBadge()
                    : null,
              ),
            ),
            SizedBox(
              width: halfWidth,
              child: ResultMetricCard(
                icon: Icons.track_changes_rounded,
                iconColor: const Color(0xFFF52245),
                iconBgColor: const Color(0xFFFEECEE),
                label: 'Accuracy',
                value: result.formattedAccuracy,
              ),
            ),
            SizedBox(
              width: halfWidth,
              child: ResultMetricCard(
                icon: Icons.workspace_premium_rounded,
                iconColor: const Color(0xFFFFC928),
                iconBgColor: const Color(0xFFFEF9E6),
                label: 'Your Rank',
                value: result.formattedRank,
                trailingBadge: result.rankChange != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8FAF2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.arrow_drop_up_rounded,
                              color: Color(0xFF00B96B),
                              size: 16,
                            ),
                            Text(
                              '+${result.rankChange}',
                              style: const TextStyle(
                                color: Color(0xFF008C52),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )
                    : null,
              ),
            ),
            SizedBox(
              width: halfWidth,
              child: ResultMetricCard(
                icon: Icons.access_time_rounded,
                iconColor: const Color(0xFF2587F8),
                iconBgColor: const Color(0xFFEFF6FF),
                label: 'Time Taken',
                value: result.formattedTimeTaken,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================================
// 4. Answer Statistics Cards (Correct, Incorrect, Unattempted, Total, Score Comparison)
// ============================================================================
class AnswerStatisticsCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String label;
  final int count;
  final double percentage;
  final Color percentageColor;

  const AnswerStatisticsCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.label,
    required this.count,
    required this.percentage,
    required this.percentageColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2ECFA), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10194F).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF586B9B),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count',
                        style: const TextStyle(
                          color: Color(0xFF10194F),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${percentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: percentageColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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

class ScoreComparisonCard extends StatelessWidget {
  final double userScore;
  final double maxScore;
  final double classAverageScore;

  const ScoreComparisonCard({
    super.key,
    required this.userScore,
    required this.maxScore,
    required this.classAverageScore,
  });

  @override
  Widget build(BuildContext context) {
    final userFraction = maxScore > 0
        ? (userScore / maxScore).clamp(0.0, 1.0)
        : 0.0;
    final avgFraction = maxScore > 0
        ? (classAverageScore / maxScore).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2ECFA), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10194F).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: const [
              Icon(Icons.bar_chart_rounded, color: Color(0xFF586B9B), size: 16),
              SizedBox(width: 6),
              Text(
                'Score Comparison',
                style: TextStyle(
                  color: Color(0xFF10194F),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Your Score Progress Row
          Row(
            children: [
              const SizedBox(
                width: 80,
                child: Text(
                  'Your Score',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF586B9B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: userFraction,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE2ECFA),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF00B96B),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${userScore.toInt()} / ${maxScore.toInt()}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF10194F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Class Average Progress Row
          Row(
            children: [
              const SizedBox(
                width: 80,
                child: Text(
                  'Class Average',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF586B9B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: avgFraction,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE2ECFA),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF93C5FD),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${classAverageScore.toInt()} / ${maxScore.toInt()}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF586B9B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. Result Analysis Navigation Tabs
// ============================================================================
enum ResultAnalysisTab { questions, subjects, time, rankRewards }

class ResultAnalysisTabs extends StatelessWidget {
  final ResultAnalysisTab activeTab;
  final ValueChanged<ResultAnalysisTab> onTabChanged;

  const ResultAnalysisTabs({
    super.key,
    required this.activeTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 850;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFBFF), Color(0xFFF0F4FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E2C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: isDesktop ? _buildDesktopRow() : _buildMobileScrollableRow(),
    );
  }

  Widget _buildDesktopRow() {
    return Row(
      children: [
        Expanded(
          child: _buildTabItem(
            tab: ResultAnalysisTab.questions,
            icon: Icons.checklist_rounded,
            label: 'Question Analysis',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildTabItem(
            tab: ResultAnalysisTab.subjects,
            icon: Icons.bar_chart_rounded,
            label: 'Subject Analysis',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildTabItem(
            tab: ResultAnalysisTab.time,
            icon: Icons.schedule_rounded,
            label: 'Time Analysis',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildTabItem(
            tab: ResultAnalysisTab.rankRewards,
            icon: Icons.emoji_events_outlined,
            label: 'Rank & Rewards',
          ),
        ),
      ],
    );
  }

  Widget _buildMobileScrollableRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildTabItem(
            tab: ResultAnalysisTab.questions,
            icon: Icons.checklist_rounded,
            label: 'Question Analysis',
          ),
          const SizedBox(width: 6),
          _buildTabItem(
            tab: ResultAnalysisTab.subjects,
            icon: Icons.bar_chart_rounded,
            label: 'Subject Analysis',
          ),
          const SizedBox(width: 6),
          _buildTabItem(
            tab: ResultAnalysisTab.time,
            icon: Icons.schedule_rounded,
            label: 'Time Analysis',
          ),
          const SizedBox(width: 6),
          _buildTabItem(
            tab: ResultAnalysisTab.rankRewards,
            icon: Icons.emoji_events_outlined,
            label: 'Rank & Rewards',
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required ResultAnalysisTab tab,
    required IconData icon,
    required String label,
  }) {
    final isActive = activeTab == tab;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => onTabChanged(tab),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(
                    begin: Alignment(-1.0, -0.4),
                    end: Alignment(1.0, 0.4),
                    colors: [
                      Color(0xFF006CF2),
                      Color(0xFF2B4AE8),
                      Color(0xFF8621EB),
                      Color(0xFFC70DB8),
                    ],
                    stops: [0.0, 0.36, 0.68, 1.0],
                  )
                : null,
            color: isActive ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive
                  ? Colors.white.withValues(alpha: 0.48)
                  : Colors.transparent,
              width: 1.2,
            ),
            boxShadow: isActive
                ? const [
                    BoxShadow(
                      color: Color(0x474D26C4),
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isActive)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 20,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 18,
                          color: isActive
                              ? Colors.white
                              : const Color(0xFF475B87),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isActive ? FontWeight.w800 : FontWeight.w700,
                            color: isActive
                                ? Colors.white
                                : const Color(0xFF334B78),
                            letterSpacing: isActive ? 0.1 : 0.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 6. Question Analysis Grid & Legend
// ============================================================================
class QuestionStatusLegend extends StatelessWidget {
  final int correctCount;
  final int incorrectCount;
  final int unattemptedCount;

  const QuestionStatusLegend({
    super.key,
    required this.correctCount,
    required this.incorrectCount,
    required this.unattemptedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 6,
      children: [
        _buildDot(
          const Color(0xFF16A34A),
          const Color(0xFFECFDF5),
          const Color(0xFFBBF7D0),
          'Correct ($correctCount)',
        ),
        _buildDot(
          const Color(0xFFE11D48),
          const Color(0xFFFFF1F2),
          const Color(0xFFFECDD3),
          'Incorrect ($incorrectCount)',
        ),
        _buildDot(
          const Color(0xFF64748B),
          const Color(0xFFF1F5F9),
          const Color(0xFFE2E8F0),
          'Not Attempted ($unattemptedCount)',
        ),
      ],
    );
  }

  Widget _buildDot(Color color, Color bg, Color border, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF1E3A5F),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class QuestionAnalysisGrid extends StatefulWidget {
  final List<QuestionAnalysisItem> questions;
  final void Function(int questionIndex) onQuestionTap;

  const QuestionAnalysisGrid({
    super.key,
    required this.questions,
    required this.onQuestionTap,
  });

  @override
  State<QuestionAnalysisGrid> createState() => _QuestionAnalysisGridState();
}

class _QuestionAnalysisGridState extends State<QuestionAnalysisGrid> {
  String _activeFilter = 'all'; // 'all', 'correct', 'incorrect', 'unattempted'

  @override
  Widget build(BuildContext context) {
    final total = widget.questions.length;
    final correct = widget.questions.where((q) => q.isCorrect).length;
    final incorrect = widget.questions.where((q) => q.isIncorrect).length;
    final unattempted = widget.questions.where((q) => !q.isAttempted).length;

    final filtered = widget.questions.where((q) {
      if (_activeFilter == 'correct') return q.isCorrect;
      if (_activeFilter == 'incorrect') return q.isIncorrect;
      if (_activeFilter == 'unattempted') return !q.isAttempted;
      return true;
    }).toList();

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Glossy Header with Emerald 3D Icon Pod
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF6CE824),
                      Color(0xFF32BF11),
                      Color(0xFF19960B),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.68),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4016870A),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 16,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: 0.48),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.assignment_turned_in_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Question-wise Analysis',
                  style: TextStyle(
                    color: Color(0xFF0A1F44),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDCE5F8)),
                ),
                child: Text(
                  '$total Qs',
                  style: const TextStyle(
                    color: Color(0xFF0A3497),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Glossy Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip(
                  'all',
                  'All ($total)',
                  const [Color(0xFF1DB8FF), Color(0xFF0677E8)],
                  const Color(0x3D0677E8),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'correct',
                  'Correct ($correct)',
                  const [Color(0xFF6CE824), Color(0xFF19960B)],
                  const Color(0x4016870A),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'incorrect',
                  'Incorrect ($incorrect)',
                  const [Color(0xFFFF5D6C), Color(0xFFE11D48)],
                  const Color(0x40E11D48),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'unattempted',
                  'Not Attempted ($unattempted)',
                  const [Color(0xFF64748B), Color(0xFF334155)],
                  const Color(0x33334155),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Numbered Questions Grid (10 Columns, IntrinsicHeight-safe pure Rows)
          Builder(
            builder: (context) {
              const int columns = 10;
              const double spacing = 7.0;
              final rows = <Widget>[];
              for (int start = 0; start < filtered.length; start += columns) {
                final end = (start + columns).clamp(0, filtered.length);
                final rowItems = filtered.sublist(start, end);
                if (rows.isNotEmpty) {
                  rows.add(const SizedBox(height: spacing));
                }
                rows.add(
                  Row(
                    children: [
                      for (int c = 0; c < columns; c++) ...[
                        if (c > 0) const SizedBox(width: spacing),
                        Expanded(
                          child: c < rowItems.length
                              ? SizedBox(
                                  height: 36,
                                  child: _buildQuestionBox(rowItems[c]),
                                )
                              : const SizedBox(height: 36),
                        ),
                      ],
                    ],
                  ),
                );
              }
              return Column(children: rows);
            },
          ),
          const SizedBox(height: 18),

          // Legend
          QuestionStatusLegend(
            correctCount: correct,
            incorrectCount: incorrect,
            unattemptedCount: unattempted,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String key,
    String label,
    List<Color> activeGradient,
    Color shadowColor,
  ) {
    final isSelected = _activeFilter == key;
    final dotColor = key == 'correct'
        ? const Color(0xFF16A34A)
        : key == 'incorrect'
            ? const Color(0xFFE11D48)
            : key == 'unattempted'
                ? const Color(0xFF64748B)
                : const Color(0xFF0677E8);

    return InkWell(
      onTap: () => setState(() => _activeFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: activeGradient,
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.52)
                : const Color(0xFFD5E0F5),
            width: 1.1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x101E293B),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isSelected && key != 'all') ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF334B78),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionBox(QuestionAnalysisItem item) {
    List<Color> gradientColors;
    Color borderColor;
    Color textColor;
    Color shadowColor;

    if (!item.isAttempted) {
      gradientColors = const [Color(0xFFF8FAFC), Color(0xFFE2E9F5)];
      borderColor = const Color(0xFFD0DCF0);
      textColor = const Color(0xFF475569);
      shadowColor = const Color(0x141E293B);
    } else if (item.isCorrect) {
      gradientColors = const [Color(0xFFDCFCE7), Color(0xFFBBF7D0)];
      borderColor = const Color(0xFF4ADE80);
      textColor = const Color(0xFF065F46);
      shadowColor = const Color(0x2816A34A);
    } else {
      gradientColors = const [Color(0xFFFFE4E6), Color(0xFFFECDD3)];
      borderColor = const Color(0xFFFB7185);
      textColor = const Color(0xFF9F1239);
      shadowColor = const Color(0x28E11D48);
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => widget.onQuestionTap(item.questionNumber - 1),
          borderRadius: BorderRadius.circular(10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 14,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.58),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  '${item.questionNumber}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. Subject Performance Card (Desktop Table & Mobile Stacked Rows)
// ============================================================================
class SubjectPerformanceCard extends StatelessWidget {
  final List<SubjectPerformance> subjects;
  final void Function(SubjectPerformance subject)? onSubjectTap;

  const SubjectPerformanceCard({
    super.key,
    required this.subjects,
    this.onSubjectTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x212C3E78),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x0D182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Glossy Header with Blue-Indigo 3D Icon Pod
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF2CC5FF), Color(0xFF0677E8)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.68),
                          width: 1.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3D0677E8),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 16,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.46),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.bar_chart_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Subject-wise Performance',
                        style: TextStyle(
                          color: Color(0xFF0A1F44),
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF0A3497),
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tinted Column Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E9F8)),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 4,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF475B87),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Correct / Total',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF475B87),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Accuracy',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF475B87),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Score',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF475B87),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Subject Rows
          ...subjects.asMap().entries.map(
                (entry) => _buildSubjectRow(context, entry.value, entry.key),
              ),
        ],
      ),
    );
  }

  Widget _buildSubjectRow(
    BuildContext context,
    SubjectPerformance subj,
    int index,
  ) {
    const palettes = [
      (
        bar: [Color(0xFF63DE18), Color(0xFF36B512)],
        pill: [Color(0xFF6CE824), Color(0xFF19960B)],
        track: Color(0xFFDFF4DB),
        glow: Color(0x451E9B10),
        wash: Color(0x70DCFCE7),
        icon: Icons.science_rounded,
      ),
      (
        bar: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
        pill: [Color(0xFF28CBF0), Color(0xFF037AB3)],
        track: Color(0xFFDAF0FF),
        glow: Color(0x450677E8),
        wash: Color(0x70E0F2FE),
        icon: Icons.biotech_rounded,
      ),
      (
        bar: [Color(0xFFC342FF), Color(0xFF771DE0)],
        pill: [Color(0xFFB44CFF), Color(0xFF5C0EC2)],
        track: Color(0xFFEEE2FF),
        glow: Color(0x45771DE0),
        wash: Color(0x70F3E8FF),
        icon: Icons.eco_rounded,
      ),
      (
        bar: [Color(0xFFFFB814), Color(0xFFEE6100)],
        pill: [Color(0xFFFFC124), Color(0xFFD95200)],
        track: Color(0xFFFFEDD6),
        glow: Color(0x45D95200),
        wash: Color(0x78FFEDD5),
        icon: Icons.settings_rounded,
      ),
    ];

    final p = palettes[index % palettes.length];
    final ratio = subj.totalQuestions > 0
        ? (subj.correctCount / subj.totalQuestions).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(top: index > 0 ? 8 : 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => onSubjectTap?.call(subj),
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(-0.2, 0),
                end: Alignment.centerRight,
                colors: [Colors.white.withValues(alpha: 0.55), p.wash],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE6ECF8)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Row(
              children: [
                // Matched Glossy 3D Subject Icon Pod & Name
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: p.pill,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: p.glow,
                              blurRadius: 7,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 2,
                              left: 5,
                              right: 5,
                              height: 12,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.52),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Icon(p.icon, color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          subj.subjectName,
                          style: const TextStyle(
                            color: Color(0xFF0A1F44),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Correct / Total + Glossy Progress Bar (IntrinsicHeight-safe)
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        subj.formattedRatio,
                        style: const TextStyle(
                          color: Color(0xFF0A1F44),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: double.infinity,
                        height: 9.5,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: p.track,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.78),
                            width: 0.8,
                          ),
                        ),
                        child: ratio > 0
                            ? FractionallySizedBox(
                                widthFactor: ratio,
                                heightFactor: 1.0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: p.bar),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: p.glow.withValues(alpha: 0.30),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1.5),
                                      ),
                                    ],
                                  ),
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      height: 3.5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.white
                                                .withValues(alpha: 0.52),
                                            Colors.white.withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Glossy Accuracy Pill
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: p.pill,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.58),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.glow,
                            blurRadius: 6,
                            offset: const Offset(0, 2.5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: 11,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.44),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                subj.formattedAccuracy,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Score
                Expanded(
                  flex: 2,
                  child: Text(
                    subj.formattedScore,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Color(0xFF0A1F44),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 8. Performance Insights Card
// ============================================================================
class PerformanceInsightCard extends StatelessWidget {
  final List<String> insights;
  final VoidCallback? onPracticeAgain;
  final VoidCallback? onMoreTests;
  final bool expandHeight;

  const PerformanceInsightCard({
    super.key,
    required this.insights,
    this.onPracticeAgain,
    this.onMoreTests,
    this.expandHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFBEB), Color(0xFFFFF3C7), Color(0xFFFFEAB5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24D97706),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
          BoxShadow(
            color: Color(0x10B45309),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFDE3B), Color(0xFFF57C08)],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.72),
                          width: 1.3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x45D97706),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 2,
                            left: 5,
                            right: 5,
                            height: 13,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.56),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.lightbulb_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Performance Insights',
                        style: TextStyle(
                          color: Color(0xFF78350F),
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFB45309),
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Frosted white insight pill rows with glossy green check badges
          ...insights.map((insight) => _buildInsightBullet(insight)),

          if (onPracticeAgain != null || onMoreTests != null) ...[
            if (expandHeight) const Spacer() else const SizedBox(height: 8),
            const SizedBox(height: 8),
            ResultSecondaryActionButtons(
              onPracticeAgain: onPracticeAgain,
              onMoreTests: onMoreTests,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightBullet(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10B45309),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 1),
            width: 19,
            height: 19,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF6CE824), Color(0xFF19960B)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x3316A34A),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 13),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF451A03),
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. Result Action Buttons
// ============================================================================
class ResultSecondaryActionButtons extends StatelessWidget {
  final VoidCallback? onPracticeAgain;
  final VoidCallback? onMoreTests;

  const ResultSecondaryActionButtons({
    super.key,
    this.onPracticeAgain,
    this.onMoreTests,
  });

  @override
  Widget build(BuildContext context) {
    final hasPractice = onPracticeAgain != null;
    final hasMoreTests = onMoreTests != null;
    if (!hasPractice && !hasMoreTests) return const SizedBox.shrink();

    final stackSecondary = MediaQuery.sizeOf(context).width < 340;

        Widget buildPracticeBtn() => Container(
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF10B981),
                  width: 1.3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F10B981),
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onPracticeAgain,
                  borderRadius: BorderRadius.circular(14),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.sync_rounded,
                              size: 18,
                              color: Color(0xFF047857),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Practice Again',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

        Widget buildMoreTestsBtn() => Container(
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF7C3AED),
                  width: 1.3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F7C3AED),
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onMoreTests,
                  borderRadius: BorderRadius.circular(14),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.description_rounded,
                              size: 18,
                              color: Color(0xFF6D28D9),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'More Tests',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF6D28D9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

        if (hasPractice && !hasMoreTests) {
          return SizedBox(width: double.infinity, child: buildPracticeBtn());
        }
        if (!hasPractice && hasMoreTests) {
          return SizedBox(width: double.infinity, child: buildMoreTestsBtn());
        }

        if (stackSecondary) {
          return Column(
            children: [
              SizedBox(width: double.infinity, child: buildPracticeBtn()),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: buildMoreTestsBtn()),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: buildPracticeBtn()),
            const SizedBox(width: 10),
            Expanded(child: buildMoreTestsBtn()),
          ],
        );
  }
}

class ResultActionButtons extends StatelessWidget {
  final VoidCallback onReviewAnswers;
  final VoidCallback? onPracticeAgain;
  final VoidCallback? onMoreTests;
  final bool showSecondaryActions;

  const ResultActionButtons({
    super.key,
    required this.onReviewAnswers,
    this.onPracticeAgain,
    this.onMoreTests,
    this.showSecondaryActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasSecondary =
        showSecondaryActions && (onPracticeAgain != null || onMoreTests != null);

    return Column(
      children: [
        // Primary Glossy Gradient CTA: Review Answers
        Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment(-1.0, -0.4),
              end: Alignment(1.0, 0.4),
              colors: [
                Color(0xFF006CF2),
                Color(0xFF2B4AE8),
                Color(0xFF8621EB),
                Color(0xFFC70DB8),
              ],
              stops: [0.0, 0.36, 0.68, 1.0],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.42),
              width: 1.4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D4D26C4),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onReviewAnswers,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 9),
                    const Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Review Answers',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x28000000),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: Color(0xFF5C14CF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasSecondary) ...[
          const SizedBox(height: 12),
          ResultSecondaryActionButtons(
            onPracticeAgain: onPracticeAgain,
            onMoreTests: onMoreTests,
          ),
        ],
      ],
    );
  }
}
