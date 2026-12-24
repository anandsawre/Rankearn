import 'package:flutter/material.dart';
import '../../tokens/radii.dart';
import '../../tokens/glossy_theme.dart';

enum UserNavTab {
  home,
  tests,
  live,
  battle,
  tournament,
  rewards,
  profile,
  // Backward compatibility aliases & new routes
  earn,
  spin,
  wallet,
  leaderboard,
  categories,
}

/// Rankearn Mobile Bottom Navigation Bar (6 Tabs)
/// Supports standard dashboard navigation and leaderboard context navigation
class AppBottomNav extends StatelessWidget {
  final UserNavTab currentTab;
  final ValueChanged<UserNavTab> onTabSelected;
  final List<(UserNavTab, IconData, String)>? customItems;

  const AppBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    this.customItems,
  });

  bool _isSelected(UserNavTab tab) {
    if (currentTab == tab) {
      return true;
    }
    if (tab == UserNavTab.live && currentTab == UserNavTab.earn) {
      return true;
    }
    if (tab == UserNavTab.rewards && currentTab == UserNavTab.spin) {
      return true;
    }
    if (tab == UserNavTab.tests && currentTab == UserNavTab.categories) {
      return true;
    }
    return false;
  }

  (Color, Gradient) _tabStyle(UserNavTab tab) {
    switch (tab) {
      case UserNavTab.home:
        return (const Color(0xFF059669), AppGlossyGradients.emerald);
      case UserNavTab.tests:
      case UserNavTab.categories:
        return (const Color(0xFF0677E8), AppGlossyGradients.blue);
      case UserNavTab.live:
      case UserNavTab.earn:
        return (const Color(0xFFE11D48), AppGlossyGradients.crimson);
      case UserNavTab.battle:
        return (const Color(0xFF7D22E8), AppGlossyGradients.purple);
      case UserNavTab.tournament:
        return (const Color(0xFFD97706), AppGlossyGradients.amber);
      case UserNavTab.leaderboard:
        return (const Color(0xFFD97706), AppGlossyGradients.amber);
      case UserNavTab.rewards:
        return (const Color(0xFF7C3AED), AppGlossyGradients.primaryCta);
      case UserNavTab.spin:
        return (const Color(0xFF7C3AED), AppGlossyGradients.purple);
      case UserNavTab.wallet:
        return (const Color(0xFF059669), AppGlossyGradients.emerald);
      case UserNavTab.profile:
        return (const Color(0xFF0677E8), AppGlossyGradients.blue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultDashboardItems = [
      (UserNavTab.home, Icons.home_rounded, 'Home'),
      (UserNavTab.tests, Icons.feed_outlined, 'Tests'),
      (UserNavTab.live, Icons.sensors_rounded, 'Live'),
      (UserNavTab.battle, Icons.sports_kabaddi_rounded, 'Battle'),
      (UserNavTab.tournament, Icons.emoji_events_rounded, 'Contest'),
      (UserNavTab.rewards, Icons.card_giftcard_rounded, 'Rewards'),
    ];

    final leaderboardItems = [
      (UserNavTab.home, Icons.home_rounded, 'Home'),
      (UserNavTab.tests, Icons.feed_outlined, 'Tests'),
      (UserNavTab.live, Icons.sensors_rounded, 'Live'),
      (UserNavTab.leaderboard, Icons.emoji_events_rounded, 'Leaderboard'),
      (UserNavTab.rewards, Icons.card_giftcard_rounded, 'Rewards'),
    ];

    final walletItems = [
      (UserNavTab.home, Icons.home_rounded, 'Home'),
      (UserNavTab.tests, Icons.feed_outlined, 'Tests'),
      (UserNavTab.live, Icons.sensors_rounded, 'Live'),
      (UserNavTab.leaderboard, Icons.emoji_events_rounded, 'Leaderboard'),
      (UserNavTab.wallet, Icons.account_balance_wallet_rounded, 'Wallet'),
    ];

    final items =
        customItems ??
        (currentTab == UserNavTab.wallet
            ? walletItems
            : (currentTab == UserNavTab.leaderboard
                  ? leaderboardItems
                  : defaultDashboardItems));

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 30 || constraints.maxWidth < 60) {
          return const SizedBox.shrink();
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFFAFBFD),
                Color(0xFFF0F4FF),
              ],
              stops: [0.0, 0.55, 1.0],
            ),
            border: Border(
              top: BorderSide(color: Color(0xFFDCE5F7), width: 1.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x141E2A6E),
                blurRadius: 14,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: items.map((item) {
                  final isSelected = _isSelected(item.$1);
                  final style = _tabStyle(item.$1);
                  final activeColor = style.$1;
                  final tabGradient = style.$2;

                  return Expanded(
                    child: InkWell(
                      onTap: () => onTabSelected(item.$1),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected)
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: tabGradient,
                                    borderRadius: AppRadii.borderPill,
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.65),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: AppRadii.borderPill,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Positioned.fill(
                                          child: GlossySheenOverlay(
                                            heightFraction: 0.50,
                                            opacity: 0.34,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 4,
                                          ),
                                          child: Icon(
                                            item.$2,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 1),
                                  child: GlossyIconPod(
                                    icon: item.$2,
                                    gradient: tabGradient,
                                    color: activeColor,
                                    size: 26,
                                    iconSize: 15,
                                    radius: 8,
                                    showShadow: false,
                                  ),
                                ),
                              const SizedBox(height: 3),
                              Text(
                                item.$3,
                                style: TextStyle(
                                  color: isSelected
                                      ? activeColor
                                      : AppGlossyColors.navyHeading,
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w900
                                      : FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}
