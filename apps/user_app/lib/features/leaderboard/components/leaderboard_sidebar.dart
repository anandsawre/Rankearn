import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';
import 'personal_rank_summary.dart';

/// Desktop Glossy Porcelain Leaderboard Right Sidebar Component.
class LeaderboardSidebar extends StatelessWidget {
  final LeaderboardUserEntry currentUser;
  final String? currentUserPhotoUrl;
  final List<LeaderboardUserEntry> topWeekly;
  final LeaderboardScope selectedScope;
  final LeaderboardPeriod selectedPeriod;
  final String selectedSubject;
  final ValueChanged<LeaderboardScope> onScopeChanged;
  final ValueChanged<LeaderboardPeriod> onPeriodChanged;
  final ValueChanged<String> onSubjectChanged;
  final VoidCallback? onViewProfile;
  final VoidCallback? onViewAllWeekly;

  const LeaderboardSidebar({
    super.key,
    required this.currentUser,
    this.currentUserPhotoUrl,
    required this.topWeekly,
    required this.selectedScope,
    required this.selectedPeriod,
    required this.selectedSubject,
    required this.onScopeChanged,
    required this.onPeriodChanged,
    required this.onSubjectChanged,
    this.onViewProfile,
    this.onViewAllWeekly,
  });

  String _formatNumber(int amount) {
    if (amount >= 1000) {
      final s = amount.toString();
      final lastThree = s.substring(s.length - 3);
      final otherNumbers = s.substring(0, s.length - 3);
      return otherNumbers.isNotEmpty ? '$otherNumbers,$lastThree' : lastThree;
    }
    return amount.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PersonalRankSummary(
          userEntry: currentUser,
          profilePhotoUrl: currentUserPhotoUrl,
          onTap: onViewProfile,
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildTopWeeklyCard(),
        const SizedBox(height: AppSpacing.lg),
        _buildFilterCard(),
        const SizedBox(height: AppSpacing.lg),
        _buildClimbTipsCard(),
      ],
    );
  }

  Widget _glossyCard({
    required Color accent,
    required Widget child,
  }) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.32, opacity: 0.28),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. TOP 3 THIS WEEK CARD
  // ---------------------------------------------------------------------------
  Widget _buildTopWeeklyCard() {
    return _glossyCard(
      accent: const Color(0xFFD97706),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlossySectionHeader(
            icon: Icons.workspace_premium_rounded,
            gradient: AppGlossyGradients.amber,
            accentColor: const Color(0xFFD97706),
            title: 'Top 3 This Week',
            actionLabel: 'View All',
            onAction: onViewAllWeekly,
          ),
          const SizedBox(height: 12),
          ...topWeekly.take(3).map(_buildTopWeeklyRow),
        ],
      ),
    );
  }

  Widget _buildTopWeeklyRow(LeaderboardUserEntry user) {
    final Gradient medalGrad = switch (user.rank) {
      1 => AppGlossyGradients.amber,
      2 => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
      ),
      _ => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFDBA74), Color(0xFFC2410C)],
      ),
    };
    final textColor = user.rank == 1 ? const Color(0xFF4E2305) : Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: medalGrad,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              '${user.rank}',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CircleAvatar(
            radius: 14,
            backgroundColor: user.avatarBgColor,
            child: const Icon(
              Icons.person_rounded,
              color: AppGlossyColors.navyHeading,
              size: 16,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppGlossyColors.navyHeading,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  user.state,
                  style: const TextStyle(
                    color: AppGlossyColors.navyBody,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              gradient: AppGlossyGradients.amber,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.72),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFF4E2305),
                  size: 11,
                ),
                const SizedBox(width: 2.5),
                Text(
                  _formatNumber(user.coinsEarned),
                  style: const TextStyle(
                    color: Color(0xFF4E2305),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. LEADERBOARD FILTERS CARD
  // ---------------------------------------------------------------------------
  Widget _buildFilterCard() {
    return _glossyCard(
      accent: const Color(0xFF0677E8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlossySectionHeader(
            icon: Icons.tune_rounded,
            gradient: AppGlossyGradients.blue,
            accentColor: Color(0xFF0677E8),
            title: 'Leaderboard Filters',
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 1.2),
            ),
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                _buildScopePill('Global', LeaderboardScope.global),
                _buildScopePill('Friends', LeaderboardScope.friends),
                _buildScopePill('My State', LeaderboardScope.myState),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: 5),
            child: Text(
              'TIME PERIOD',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyBody,
                letterSpacing: 0.6,
              ),
            ),
          ),
          _buildDropdownTile(
            icon: Icons.calendar_today_rounded,
            label: switch (selectedPeriod) {
              LeaderboardPeriod.allTime => 'All Time',
              LeaderboardPeriod.weekly => 'This Week',
              LeaderboardPeriod.monthly => 'This Month',
            },
            items: const ['All Time', 'This Week', 'This Month'],
            onChanged: (val) {
              if (val == 'All Time') {
                onPeriodChanged(LeaderboardPeriod.allTime);
              } else if (val == 'This Week') {
                onPeriodChanged(LeaderboardPeriod.weekly);
              } else if (val == 'This Month') {
                onPeriodChanged(LeaderboardPeriod.monthly);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScopePill(String title, LeaderboardScope scope) {
    final isSelected = selectedScope == scope;

    return Expanded(
      child: InkWell(
        onTap: () => onScopeChanged(scope),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: isSelected
              ? AppGlossyDecorations.glossyButton(
                  color: const Color(0xFF00A864),
                  gradient: AppGlossyGradients.emerald,
                  radius: 9,
                  blur: 6,
                  dy: 2,
                )
              : null,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : AppGlossyColors.navyBody,
              fontSize: 11.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final selectedValue = items.contains(label) ? label : items.first;

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 14,
        accent: const Color(0xFF0677E8),
        borderWidth: 1.5,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.30),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 4, 9, 4),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedValue,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(14),
                  dropdownColor: const Color(0xFFF8FAFF),
                  elevation: 6,
                  icon: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF0677E8),
                      size: 16,
                    ),
                  ),
                  style: const TextStyle(
                    color: AppGlossyColors.navyHeading,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                  selectedItemBuilder: (context) => items.map((val) {
                    return Row(
                      children: [
                        GlossyIconPod(
                          icon: icon,
                          gradient: AppGlossyGradients.blue,
                          color: const Color(0xFF0677E8),
                          size: 28,
                          iconSize: 15,
                          radius: 9,
                          showShadow: false,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            val,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppGlossyColors.navyHeading,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                  onChanged: onChanged,
                  items: items.map((val) {
                    final isCurrent = val == selectedValue;
                    return DropdownMenuItem<String>(
                      value: val,
                      child: Row(
                        children: [
                          Icon(
                            icon,
                            color: isCurrent
                                ? const Color(0xFF0677E8)
                                : AppGlossyColors.navyBody,
                            size: 15,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              val,
                              style: TextStyle(
                                color: isCurrent
                                    ? const Color(0xFF0677E8)
                                    : AppGlossyColors.navyHeading,
                                fontSize: 12.5,
                                fontWeight: isCurrent
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isCurrent)
                            const Icon(
                              Icons.check_rounded,
                              color: Color(0xFF0677E8),
                              size: 16,
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. HOW TO CLIMB RANKS? CARD
  // ---------------------------------------------------------------------------
  Widget _buildClimbTipsCard() {
    return _glossyCard(
      accent: const Color(0xFF059669),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlossySectionHeader(
            icon: Icons.insights_rounded,
            gradient: AppGlossyGradients.emerald,
            accentColor: Color(0xFF059669),
            title: 'How to Climb Ranks?',
          ),
          const SizedBox(height: 14),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    _TipCheckItem('Attempt more tests'),
                    SizedBox(height: AppSpacing.sm),
                    _TipCheckItem('Win 1v1 battles'),
                    SizedBox(height: AppSpacing.sm),
                    _TipCheckItem('Maintain high accuracy'),
                    SizedBox(height: AppSpacing.sm),
                    _TipCheckItem('Earn more coins'),
                  ],
                ),
              ),
              SizedBox(width: 8),
              GlossyIconPod(
                icon: Icons.emoji_events_rounded,
                gradient: AppGlossyGradients.amber,
                color: Color(0xFFD97706),
                size: 58,
                iconSize: 32,
                radius: 18,
                showShadow: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipCheckItem extends StatelessWidget {
  final String text;

  const _TipCheckItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const GlossyIconPod(
          icon: Icons.check_rounded,
          gradient: AppGlossyGradients.emerald,
          color: Color(0xFF059669),
          size: 19,
          iconSize: 12,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppGlossyColors.navyHeading,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
