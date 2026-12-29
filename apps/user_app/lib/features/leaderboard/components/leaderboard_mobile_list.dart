import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Mobile Glossy Porcelain Ranked User List Component (Ranks 4+).
class LeaderboardMobileList extends StatelessWidget {
  final List<LeaderboardUserEntry> entries;
  final bool isLoading;
  final Widget? filterTabs;
  final void Function(LeaderboardUserEntry user)? onUserTap;

  const LeaderboardMobileList({
    super.key,
    required this.entries,
    this.isLoading = false,
    this.filterTabs,
    this.onUserTap,
  });

  String _formatCoins(int amount) {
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
    final listEntries = entries.where((e) => e.rank >= 4).toList();

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: AppColors.leaderboardGreen,
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (filterTabs != null) ...[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: filterTabs!,
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppGlossyColors.divider,
              ),
            ],
            _buildListHeader(),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.leaderboardGreen,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: listEntries.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 0.8,
                  color: AppGlossyColors.divider,
                ),
                itemBuilder: (context, index) => _buildUserRow(listEntries[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildListHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F7FE),
        border: Border(
          bottom: BorderSide(color: AppGlossyColors.divider, width: 1),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'User',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'Level',
                style: TextStyle(
                  color: AppGlossyColors.navyBody,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'Win Rate',
                style: TextStyle(
                  color: AppGlossyColors.navyBody,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Coins',
                style: TextStyle(
                  color: AppGlossyColors.navyBody,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(LeaderboardUserEntry entry) {
    final isCurrentUser = entry.isCurrentUser;

    return InkWell(
      onTap: () => onUserTap?.call(entry),
      child: Container(
        color: isCurrentUser ? const Color(0xFFECFDF5) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${entry.rank}',
                style: TextStyle(
                  color: isCurrentUser
                      ? const Color(0xFF007A43)
                      : AppGlossyColors.navyHeading,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  ProAvatarRing(
                    isPro: entry.isPro,
                    ringWidth: 2.2,
                    innerGap: 1.1,
                    fallback: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: entry.avatarBgColor,
                        child: ClipOval(
                          child:
                              (entry.avatarUrl != null &&
                                  entry.avatarUrl!.isNotEmpty)
                              ? Image.network(
                                  entry.avatarUrl!,
                                  width: 30,
                                  height: 30,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_rounded,
                                    color: AppGlossyColors.navyHeading,
                                    size: 18,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  color: AppGlossyColors.navyHeading,
                                  size: 18,
                                ),
                        ),
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 14.5,
                      backgroundColor: entry.avatarBgColor,
                      child: ClipOval(
                        child:
                            (entry.avatarUrl != null &&
                                entry.avatarUrl!.isNotEmpty)
                            ? Image.network(
                                entry.avatarUrl!,
                                width: 29,
                                height: 29,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.person_rounded,
                                  color: AppGlossyColors.navyHeading,
                                  size: 18,
                                ),
                              )
                            : const Icon(
                                Icons.person_rounded,
                                color: AppGlossyColors.navyHeading,
                                size: 18,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                entry.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppGlossyColors.navyHeading,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (entry.isPro) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGlossyGradients.amber,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    width: 0.7,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x38F59E0B),
                                      blurRadius: 4,
                                      offset: Offset(0, 1.5),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 9.5,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 1.5),
                                    Text(
                                      'PRO',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (entry.state.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            entry.state,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppGlossyColors.navyBody,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFFA7F3D0),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'Lv. ${entry.level}',
                    style: const TextStyle(
                      color: Color(0xFF007A43),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child: Text(
                  '${entry.winRate}%',
                  style: const TextStyle(
                    color: Color(0xFF008C52),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GlossyIconPod(
                      icon: Icons.monetization_on_rounded,
                      gradient: AppGlossyGradients.amber,
                      color: Color(0xFFD97706),
                      size: 16,
                      iconSize: 10,
                      circle: true,
                      showShadow: false,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatCoins(entry.coinsEarned),
                      style: const TextStyle(
                        color: AppGlossyColors.navyHeading,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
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
