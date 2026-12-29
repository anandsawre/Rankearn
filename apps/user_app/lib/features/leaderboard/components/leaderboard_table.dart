import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Desktop Glossy Porcelain 7-Column Leaderboard Rankings Table.
class LeaderboardTable extends StatelessWidget {
  final List<LeaderboardUserEntry> entries;
  final bool isLoading;
  final Widget? filterTabs;
  final void Function(LeaderboardUserEntry user)? onUserTap;

  const LeaderboardTable({
    super.key,
    required this.entries,
    this.isLoading = false,
    this.filterTabs,
    this.onUserTap,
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
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: AppColors.leaderboardGreen,
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (filterTabs != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: filterTabs!,
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppGlossyColors.divider,
              ),
            ],
            _buildTableHeader(),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.huge),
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
                itemCount: entries.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppGlossyColors.divider,
                ),
                itemBuilder: (context, index) => _buildTableRow(entries[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F7FE),
        border: Border(
          bottom: BorderSide(color: AppGlossyColors.divider, width: 1),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '#',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              'User',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Level',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Tests',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Win Rate',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'Coins Earned',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Badge',
              style: TextStyle(
                color: AppGlossyColors.navyBody,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(LeaderboardUserEntry entry) {
    final isCurrentUser = entry.isCurrentUser;

    return InkWell(
      onTap: () => onUserTap?.call(entry),
      hoverColor: const Color(0xFFF3F7FF),
      child: Container(
        color: isCurrentUser ? const Color(0xFFECFDF5) : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            SizedBox(width: 44, child: _buildRankBadge(entry.rank)),
            Expanded(
              flex: 6,
              child: Row(
                children: [
                  ProAvatarRing(
                    isPro: entry.isPro,
                    ringWidth: 2.4,
                    innerGap: 1.2,
                    fallback: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: entry.avatarBgColor,
                        child: ClipOval(
                          child:
                              (entry.avatarUrl != null &&
                                  entry.avatarUrl!.isNotEmpty)
                              ? Image.network(
                                  entry.avatarUrl!,
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_rounded,
                                    color: AppGlossyColors.navyHeading,
                                    size: 20,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  color: AppGlossyColors.navyHeading,
                                  size: 20,
                                ),
                        ),
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 16.5,
                      backgroundColor: entry.avatarBgColor,
                      child: ClipOval(
                        child:
                            (entry.avatarUrl != null &&
                                entry.avatarUrl!.isNotEmpty)
                            ? Image.network(
                                entry.avatarUrl!,
                                width: 33,
                                height: 33,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.person_rounded,
                                  color: AppGlossyColors.navyHeading,
                                  size: 20,
                                ),
                              )
                            : const Icon(
                                Icons.person_rounded,
                                color: AppGlossyColors.navyHeading,
                                size: 20,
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
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (entry.isVerified) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                color: AppColors.leaderboardSky600,
                                size: 15,
                              ),
                            ],
                            if (entry.isPro) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGlossyGradients.amber,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    width: 0.8,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x38F59E0B),
                                      blurRadius: 5,
                                      offset: Offset(0, 1.5),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 10.5,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 2),
                                    Text(
                                      'PRO',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (entry.state.isNotEmpty) ...[
                          const SizedBox(height: 1.5),
                          Text(
                            entry.state,
                            style: const TextStyle(
                              color: AppGlossyColors.navyBody,
                              fontSize: 11,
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
              flex: 3,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFA7F3D0),
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    'Lv. ${entry.level}',
                    style: const TextStyle(
                      color: Color(0xFF007A43),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                _formatNumber(entry.testsCompleted),
                style: const TextStyle(
                  color: AppGlossyColors.navyHeading,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                '${entry.winRate}%',
                style: const TextStyle(
                  color: Color(0xFF008C52),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GlossyIconPod(
                      icon: Icons.monetization_on_rounded,
                      gradient: AppGlossyGradients.amber,
                      color: Color(0xFFD97706),
                      size: 18,
                      iconSize: 12,
                      circle: true,
                      showShadow: false,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatNumber(entry.coinsEarned),
                      style: const TextStyle(
                        color: AppGlossyColors.navyHeading,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: entry.badgeBgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: entry.badgeColor.withValues(alpha: 0.16),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          entry.badgeIcon,
                          color: entry.badgeColor,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          entry.badgeLabel,
                          style: TextStyle(
                            color: entry.badgeColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    if (rank == 1) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          gradient: AppGlossyGradients.amber,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.2),
          boxShadow: AppGlossyShadows.glow(const Color(0xFFD97706), blur: 6, dy: 2),
        ),
        alignment: Alignment.center,
        child: const Text(
          '1',
          style: TextStyle(
            color: Color(0xFF4E2305),
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      );
    }
    if (rank == 2) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        alignment: Alignment.center,
        child: const Text(
          '2',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      );
    }
    if (rank == 3) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDBA74), Color(0xFFC2410C)],
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        alignment: Alignment.center,
        child: const Text(
          '3',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      );
    }
    return SizedBox(
      width: 26,
      child: Center(
        child: Text(
          '$rank',
          style: const TextStyle(
            color: AppGlossyColors.navyHeading,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
