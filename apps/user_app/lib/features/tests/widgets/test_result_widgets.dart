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

  Widget _buildDesktopHeader(BuildContext context) {
    return Row(
      children: [
        // Logo & Tagline
        InkWell(
          onTap: () => onNavTabSelected?.call(UserNavTab.home),
          borderRadius: BorderRadius.circular(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9E6),
                  borderRadius: AppRadii.borderMd,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFF59E0B),
                  size: 22,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Rank',
                          style: TextStyle(
                            color: Color(0xFF10194F),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                        TextSpan(
                          text: 'earn',
                          style: TextStyle(
                            color: Color(0xFF00B96B),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Learn · Practice · Earn',
                    style: TextStyle(
                      color: Color(0xFF586B9B),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),

        // Navigation Links (Tests Tab is Highlighted!)
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNavItem(
                  Icons.home_outlined,
                  'Home',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.home),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.feed_rounded,
                  'Tests',
                  true,
                  () => onNavTabSelected?.call(UserNavTab.tests),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.sensors_rounded,
                  'Live',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.live),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.sports_esports_outlined,
                  '1v1 Battle',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.battle),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.leaderboard_outlined,
                  'Leaderboard',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.leaderboard),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.wallet),
                ),
                const SizedBox(width: 6),
                _buildNavItem(
                  Icons.card_giftcard_outlined,
                  'Rewards',
                  false,
                  () => onNavTabSelected?.call(UserNavTab.rewards),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),

        // Coin Balance Pill
        _buildCoinPill(),
        const SizedBox(width: 12),

        // Notification Bell
        _buildNotificationButton(),
        const SizedBox(width: 16),

        // Student Profile Menu
        _buildProfileMenu(),
      ],
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF10194F),
            size: 24,
          ),
          onPressed: onBack ?? () => Navigator.maybePop(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          tooltip: 'Back',
        ),
        const SizedBox(width: 6),
        const Text(
          'Result',
          style: TextStyle(
            color: Color(0xFF10194F),
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE8FAF2) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive
                  ? const Color(0xFF00B96B)
                  : const Color(0xFF586B9B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color: isActive
                    ? const Color(0xFF008C52)
                    : const Color(0xFF586B9B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoinPill({bool compact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF10194F),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFC928),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 14,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            coins.toString().replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (m) => '${m[1]},',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onAddCoins,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF00B96B),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Color(0xFF586B9B),
            size: 24,
          ),
          onPressed: onNotificationTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          tooltip: 'Notifications',
        ),
        if (unreadNotifications > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Color(0xFFF52245),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              alignment: Alignment.center,
              child: Text(
                '$unreadNotifications',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileMenu() {
    return InkWell(
      onTap: onProfileTap,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFFE8FAF2),
            backgroundImage: studentPhotoUrl != null
                ? NetworkImage(studentPhotoUrl!)
                : null,
            child: studentPhotoUrl == null
                ? const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF00B96B),
                    size: 20,
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                studentName,
                style: const TextStyle(
                  color: Color(0xFF10194F),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Student',
                style: TextStyle(
                  color: Color(0xFF586B9B),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF586B9B),
            size: 18,
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2ECFA), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10194F).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 22),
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
                          color: Color(0xFF10194F),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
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
                  ? Colors.white.withValues(alpha: 0.45)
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
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isActive ? Colors.white : const Color(0xFF475B87),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                    color: isActive ? Colors.white : const Color(0xFF334B78),
                    letterSpacing: isActive ? 0.1 : 0.0,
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
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4016870A),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Colors.white,
                  size: 20,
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

          // Numbered Questions Grid (10 Columns responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 0) return const SizedBox.shrink();
              final int columns = constraints.maxWidth >= 320 ? 10 : 8;
              final double spacing = 7.0;
              final double totalSpacing = spacing * (columns - 1);
              if (constraints.maxWidth <= totalSpacing) {
                return const SizedBox.shrink();
              }
              final double itemWidth =
                  (constraints.maxWidth - totalSpacing) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: filtered.map((item) {
                  return SizedBox(
                    width: itemWidth,
                    height: itemWidth.clamp(30.0, 38.0),
                    child: _buildQuestionBox(item),
                  );
                }).toList(),
              );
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

    return InkWell(
      onTap: () => setState(() => _activeFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: activeGradient,
                )
              : null,
          color: isSelected ? null : const Color(0xFFF3F6FD),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.45)
                : const Color(0xFFDCE5F8),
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
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF334B78),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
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
      gradientColors = const [Color(0xFFF8FAFC), Color(0xFFE8EEF8)];
      borderColor = const Color(0xFFD5E0F0);
      textColor = const Color(0xFF475569);
      shadowColor = const Color(0x101E293B);
    } else if (item.isCorrect) {
      gradientColors = const [Color(0xFFDCFCE7), Color(0xFFBBF7D0)];
      borderColor = const Color(0xFF4ADE80);
      textColor = const Color(0xFF065F46);
      shadowColor = const Color(0x2416A34A);
    } else {
      gradientColors = const [Color(0xFFFFE4E6), Color(0xFFFECDD3)];
      borderColor = const Color(0xFFFB7185);
      textColor = const Color(0xFF9F1239);
      shadowColor = const Color(0x24E11D48);
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => widget.onQuestionTap(item.questionNumber - 1),
        borderRadius: BorderRadius.circular(10),
        child: Ink(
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
          child: Center(
            child: Text(
              '${item.questionNumber}',
              style: TextStyle(
                color: textColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
              ),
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
                          colors: [Color(0xFF1DB8FF), Color(0xFF0677E8)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3D0677E8),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: Colors.white,
                        size: 20,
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
                  flex: 3,
                  child: Text(
                    'Subject',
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
                    'Correct / Total',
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
    final pct = subj.accuracy.clamp(0.0, 100.0);
    final List<Color> barColors;
    final List<Color> pillColors;
    final Color trackColor;
    final Color washColor;
    if (pct >= 70) {
      barColors = const [Color(0xFF63DE18), Color(0xFF36B512)];
      pillColors = const [Color(0xFF6CE824), Color(0xFF19960B)];
      trackColor = const Color(0xFFDFF4DB);
      washColor = const Color(0x66DCFCE7);
    } else if (pct >= 40) {
      barColors = const [Color(0xFFFFB814), Color(0xFFEE6100)];
      pillColors = const [Color(0xFFFFC124), Color(0xFFD95200)];
      trackColor = const Color(0xFFFFEDD6);
      washColor = const Color(0x66FFEDD5);
    } else {
      barColors = const [Color(0xFFFF5D6C), Color(0xFFE11D48)];
      pillColors = const [Color(0xFFFF5D6C), Color(0xFFBE123C)];
      trackColor = const Color(0xFFFFE4E6);
      washColor = const Color(0x66FFE4E6);
    }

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
                colors: [Colors.white.withValues(alpha: 0.45), washColor],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE6ECF8)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Row(
              children: [
                // Subject Icon Halo & Name
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: subj.backgroundColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: subj.color.withValues(alpha: 0.18),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(subj.icon, color: subj.color, size: 18),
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

                // Correct / Total + Glossy Progress Bar
                Expanded(
                  flex: 2,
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
                      LayoutBuilder(
                        builder: (context, bc) {
                          if (bc.maxWidth <= 0) return const SizedBox.shrink();
                          final ratio = subj.totalQuestions > 0
                              ? (subj.correctCount / subj.totalQuestions)
                                  .clamp(0.0, 1.0)
                              : 0.0;
                          final fillW =
                              ratio > 0 ? (bc.maxWidth * ratio).clamp(8.0, bc.maxWidth) : 0.0;
                          return Container(
                            width: double.infinity,
                            height: 8,
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(
                              color: trackColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: fillW > 0
                                ? Container(
                                    width: fillW,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      gradient:
                                          LinearGradient(colors: barColors),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  )
                                : null,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Glossy Accuracy Pill
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: pillColors,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x24000000),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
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

  const PerformanceInsightCard({super.key, required this.insights});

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
                          colors: [Color(0xFFFFD524), Color(0xFFF57C08)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x45D97706),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.lightbulb_rounded,
                        color: Colors.white,
                        size: 20,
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
class ResultActionButtons extends StatelessWidget {
  final VoidCallback onReviewAnswers;
  final VoidCallback onPracticeAgain;
  final VoidCallback onMoreTests;

  const ResultActionButtons({
    super.key,
    required this.onReviewAnswers,
    required this.onPracticeAgain,
    required this.onMoreTests,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackSecondary = constraints.maxWidth < 240;

        Widget buildPracticeBtn() => SizedBox(
              height: 46,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onPracticeAgain,
                  borderRadius: BorderRadius.circular(14),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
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
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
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

        Widget buildMoreTestsBtn() => SizedBox(
              height: 46,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onMoreTests,
                  borderRadius: BorderRadius.circular(14),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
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
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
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

        return Column(
          children: [
            // Primary Glossy Gradient CTA: Review Answers
            SizedBox(
              width: double.infinity,
              height: 54,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: onReviewAnswers,
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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
            const SizedBox(height: 12),

            // Secondary Actions Row or Column
            if (stackSecondary) ...[
              SizedBox(width: double.infinity, child: buildPracticeBtn()),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: buildMoreTestsBtn()),
            ] else ...[
              Row(
                children: [
                  Expanded(child: buildPracticeBtn()),
                  const SizedBox(width: 12),
                  Expanded(child: buildMoreTestsBtn()),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
