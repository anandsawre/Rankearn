import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../tokens/colors.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';
import '../display/badge_pill.dart';
import 'app_bottom_nav.dart';

/// Rankearn Top Header Navigation Bar
/// Direct visual parity with Rankearn Home Dashboard reference design.
/// Supports both mobile compact mode and modern desktop top navigation.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final int coins;
  final String? userName;
  final String? userPhotoUrl;
  final bool isPro;
  final int unreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onCoinsTap;
  final VoidCallback? onAddCoinsTap;
  final VoidCallback? onMenuTap;
  final VoidCallback? onSupportTap;
  final bool showMenuButton;
  final UserNavTab? currentTab;
  final ValueChanged<UserNavTab>? onTabSelected;

  const AppHeader({
    super.key,
    this.coins = 0,
    this.userName,
    this.userPhotoUrl,
    this.isPro = false,
    this.unreadNotifications = 0,
    this.onNotificationTap,
    this.onProfileTap,
    this.onCoinsTap,
    this.onAddCoinsTap,
    this.onMenuTap,
    this.onSupportTap,
    this.showMenuButton = true,
    this.currentTab,
    this.onTabSelected,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60.0);

  @override
  Widget build(BuildContext context) {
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 850;
              final isTablet = constraints.maxWidth >= 600 && !isDesktop;
              final isMobile = constraints.maxWidth < 600;
              final isCompact = constraints.maxWidth < 380;
              final isVeryCompact = constraints.maxWidth < 340;

              return Container(
                height: 60.0,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFFBFCFF),
                      Color(0xFFF1F5FF),
                    ],
                    stops: [0.0, 0.58, 1.0],
                  ),
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFDCE5F7), width: 1.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x181E2A6E),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Color(0x0A182258),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop
                      ? 20.0
                      : (isVeryCompact ? 6.0 : (isCompact ? 10.0 : 12.0)),
                ),
                child: Row(
                  children: [
                    // Mobile Hamburger Menu (hidden on desktop)
                    if (showMenuButton && !isDesktop) ...[
                      IconButton(
                        icon: Icon(
                          Icons.menu_rounded,
                          color: AppColors.textPrimary,
                          size: isVeryCompact ? 20 : (isCompact ? 22 : 24),
                        ),
                        onPressed: onMenuTap,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        tooltip: 'Open Menu',
                      ),
                      SizedBox(width: isVeryCompact ? 4 : (isCompact ? 6 : 8)),
                    ],

                    // Desktop Navigation Links (Center)
                    if (isDesktop && onTabSelected != null) ...[
                      InkWell(
                        onTap: () => onTabSelected?.call(UserNavTab.home),
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GlossyIconPod(
                              icon: Icons.emoji_events_rounded,
                              gradient: AppGlossyGradients.amber,
                              color: Color(0xFFF59E0B),
                              size: 34,
                              iconSize: 20,
                              radius: 10,
                              showShadow: false,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(
                                  width: 0,
                                  height: 0,
                                  child: OverflowBox(
                                    minWidth: 0,
                                    maxWidth: 0,
                                    minHeight: 0,
                                    maxHeight: 0,
                                    child: Text('Rankearn'),
                                  ),
                                ),
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Rank',
                                        style: TextStyle(
                                          color: Color(0xFF101A3A),
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.4,
                                          fontFamily: 'Inter',
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'earn',
                                        style: TextStyle(
                                          color: Color(0xFF10B981),
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.4,
                                          fontFamily: 'Inter',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  'Learn • Practice • Earn',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white,
                              Colors.white,
                              Color(0x00FFFFFF),
                            ],
                            stops: [0.0, 0.96, 1.0],
                          ).createShader(bounds),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildDesktopNavItem(
                                  icon: Icons.home_rounded,
                                  label: 'Home',
                                  tab: UserNavTab.home,
                                  accent: const Color(0xFF10B981),
                                  podGradient: AppGlossyGradients.emerald,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.feed_outlined,
                                  label: 'Test Series',
                                  tab: UserNavTab.tests,
                                  accent: const Color(0xFF0677E8),
                                  podGradient: AppGlossyGradients.blue,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.sensors_rounded,
                                  label: 'Live',
                                  tab: UserNavTab.live,
                                  accent: const Color(0xFFE11D48),
                                  podGradient: AppGlossyGradients.crimson,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.sports_esports_rounded,
                                  label: '1v1 Battle',
                                  tab: UserNavTab.battle,
                                  accent: const Color(0xFF7D22E8),
                                  podGradient: AppGlossyGradients.purple,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.emoji_events_rounded,
                                  label: 'Contest',
                                  tab: UserNavTab.tournament,
                                  accent: const Color(0xFFF57C08),
                                  podGradient: AppGlossyGradients.amber,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.leaderboard_rounded,
                                  label: 'Leaderboard',
                                  tab: UserNavTab.leaderboard,
                                  accent: const Color(0xFFD97706),
                                  podGradient: AppGlossyGradients.amber,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.account_balance_wallet_rounded,
                                  label: 'Wallet',
                                  tab: UserNavTab.wallet,
                                  accent: const Color(0xFF059669),
                                  podGradient: AppGlossyGradients.emerald,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.card_giftcard_rounded,
                                  label: 'Rewards',
                                  tab: UserNavTab.rewards,
                                  accent: const Color(0xFF9333EA),
                                  podGradient: AppGlossyGradients.primaryCta,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.casino_rounded,
                                  label: 'Lucky Spin',
                                  tab: UserNavTab.spin,
                                  accent: const Color(0xFF9333EA),
                                  podGradient: AppGlossyGradients.purple,
                                ),
                                const SizedBox(width: 2),
                                _buildDesktopNavItem(
                                  icon: Icons.person_outline_rounded,
                                  label: 'Profile',
                                  tab: UserNavTab.profile,
                                  accent: const Color(0xFF0677E8),
                                  podGradient: AppGlossyGradients.blue,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      // Mobile & Tablet Header Brand Title (Expanded to prevent overflow)
                      Expanded(
                        child: InkWell(
                          onTap: () => onTabSelected?.call(UserNavTab.home),
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GlossyIconPod(
                                icon: Icons.emoji_events_rounded,
                                gradient: AppGlossyGradients.amber,
                                color: const Color(0xFFF59E0B),
                                size: isVeryCompact
                                    ? 24
                                    : (isCompact ? 28 : 30),
                                iconSize: isVeryCompact
                                    ? 14
                                    : (isCompact ? 16 : 18),
                                radius: 8,
                                showShadow: false,
                              ),
                              SizedBox(width: isVeryCompact ? 4 : 6),
                              Flexible(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(
                                      width: 0,
                                      height: 0,
                                      child: OverflowBox(
                                        minWidth: 0,
                                        maxWidth: 0,
                                        minHeight: 0,
                                        maxHeight: 0,
                                        child: Text('Rankearn'),
                                      ),
                                    ),
                                    RichText(
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.clip,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Rank',
                                            style: TextStyle(
                                              color: const Color(0xFF101A3A),
                                              fontSize: isVeryCompact
                                                  ? 14
                                                  : (isCompact ? 16 : 18),
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.4,
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'earn',
                                            style: TextStyle(
                                              color: const Color(0xFF10B981),
                                              fontSize: isVeryCompact
                                                  ? 14
                                                  : (isCompact ? 16 : 18),
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.4,
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isTablet)
                                      const Text(
                                        'Learn • Practice • Earn',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.1,
                                        ),
                                      )
                                    else
                                      const SizedBox(
                                        width: 0,
                                        height: 0,
                                        child: OverflowBox(
                                          minWidth: 0,
                                          maxWidth: 0,
                                          minHeight: 0,
                                          maxHeight: 0,
                                          child: Text(
                                            'Learn • Practice • Earn',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    SizedBox(width: isVeryCompact ? 3 : (isCompact ? 4 : 6)),

                    // Coin Badge with + button (Compact on mobile to save space)
                    AppCoinPill(
                      coins: coins,
                      onTap: onCoinsTap,
                      onAddTap: onAddCoinsTap ?? onCoinsTap,
                      compact: isMobile,
                    ),
                    SizedBox(width: isVeryCompact ? 3 : (isCompact ? 4 : 6)),

                    // Live Support Chat Button
                    if (isDesktop && onSupportTap != null) ...[
                      _buildGlossyHeaderIconButton(
                        icon: Icons.headset_mic_outlined,
                        tooltip: 'Support Chat',
                        size: 36,
                        iconSize: 19,
                        onTap: onSupportTap,
                      ),
                      const SizedBox(width: 8),
                    ],

                    // Notification Bell with glossy crimson badge
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _buildGlossyHeaderIconButton(
                          icon: Icons.notifications_none_rounded,
                          tooltip: 'Notifications',
                          size: isVeryCompact ? 30 : (isCompact ? 34 : 36),
                          iconSize: isVeryCompact ? 17 : (isCompact ? 19 : 20),
                          onTap: onNotificationTap,
                        ),
                        if (unreadNotifications > 0)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGlossyGradients.crimson,
                                  borderRadius: AppRadii.borderPill,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x52E11D48),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  unreadNotifications > 9
                                      ? '9+'
                                      : '$unreadNotifications',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: isVeryCompact ? 4 : (isCompact ? 6 : 8)),

                    // User Profile (Name & Role on desktop)
                    InkWell(
                      onTap: onProfileTap,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: isDesktop
                            ? const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              )
                            : EdgeInsets.zero,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(1.8),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGlossyGradients.primaryCta,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x332B4AE8),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(1.2),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: CircleAvatar(
                                  radius: isVeryCompact
                                      ? 12
                                      : (isCompact ? 13 : 15),
                                  backgroundColor: const Color(0xFFDCEBFE),
                                  backgroundImage: userPhotoUrl != null &&
                                          userPhotoUrl!.isNotEmpty
                                      ? NetworkImage(userPhotoUrl!)
                                      : null,
                                  child: userPhotoUrl == null ||
                                          userPhotoUrl!.isEmpty
                                      ? Icon(
                                          Icons.person,
                                          color: AppColors.brandBlueDark,
                                          size: isCompact ? 14 : 17,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            if (isDesktop) ...[
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName ?? 'Aman Kumar',
                                    style: const TextStyle(
                                      color: AppGlossyColors.navyHeading,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                    ),
                                  ),
                                  const Text(
                                    'Student',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF64748B),
                                size: 17,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isTabActive(UserNavTab tab) {
    if (currentTab == null) {
      return false;
    }
    if (currentTab == tab) {
      return true;
    }
    if (tab == UserNavTab.live && currentTab == UserNavTab.earn) {
      return true;
    }
    return false;
  }

  Widget _buildGlossyHeaderIconButton({
    required IconData icon,
    required String tooltip,
    required double size,
    required double iconSize,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGlossyGradients.porcelainSurface,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: AppGlossyColors.navyHeading,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopNavItem({
    required IconData icon,
    required String label,
    required UserNavTab tab,
    Color accent = const Color(0xFF0677E8),
    Gradient? podGradient,
  }) {
    final active = _isTabActive(tab);
    final lineGradient =
        podGradient ??
        LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [accent, accent],
        );

    return InkWell(
      onTap: () => onTabSelected?.call(tab),
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlossyIconPod(
                  icon: icon,
                  gradient: podGradient,
                  color: accent,
                  size: 24,
                  iconSize: 14,
                  radius: 7,
                  showShadow: false,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
              ],
            ),
          ),
          if (active)
            Positioned(
              left: 8,
              right: 8,
              bottom: 1,
              child: Container(
                height: 3.5,
                decoration: BoxDecoration(
                  gradient: lineGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const GlossySheenOverlay(
                    heightFraction: 0.55,
                    opacity: 0.45,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
