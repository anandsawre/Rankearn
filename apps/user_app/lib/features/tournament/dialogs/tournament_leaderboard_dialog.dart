import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Modal bottom sheet displaying All-India Tournament Leaderboard.
/// Built using the centralized [AppBottomSheet] component from the Design System.
class TournamentLeaderboardDialog extends StatelessWidget {
  final List<Map<String, dynamic>> leaderboardUsers;
  final String? currentUserId;

  const TournamentLeaderboardDialog({
    super.key,
    required this.leaderboardUsers,
    this.currentUserId,
  });

  static Future<void> show(
    BuildContext context, {
    required List<Map<String, dynamic>> leaderboardUsers,
    String? currentUserId,
  }) {
    return AppBottomSheet.show(
      context: context,
      builder: (context) => TournamentLeaderboardDialog(
        leaderboardUsers: leaderboardUsers,
        currentUserId: currentUserId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      glossy: true,
      accentColor: const Color(0xFFF59E0B),
      showDragHandle: true,
      showCloseButton: false,
      scrollable: false,
      header: _buildHeader(),
      bottomAction: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFEDF2FA)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppGlossyColors.divider,
                width: 1.4,
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Close Leaderboard',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppGlossyColors.navyHeading,
              ),
            ),
          ),
        ),
      ),
      child: leaderboardUsers.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.leaderboard_outlined,
                      size: 48,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No participants ranked yet',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
              shrinkWrap: true,
              itemCount: leaderboardUsers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = leaderboardUsers[index];
                final rank = index + 1;
                final name = (user['name'] ?? user['email'] ?? 'Aspirant').toString();
                final coins = (user['coins'] as num?)?.toInt() ?? 0;
                final isMe = user['id'] == currentUserId;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: AppGlossyDecorations.porcelainCard(
                    radius: 14,
                    accent: isMe ? const Color(0xFF16A34A) : null,
                    borderWidth: isMe ? 1.8 : 1.3,
                    topAlpha: isMe ? 30 : 14,
                  ),
                  child: Row(
                    children: [
                      _buildRankBadge(rank),
                      const SizedBox(width: 12),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppGlossyGradients.glossyFromColor(
                            _getAvatarBg(index),
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'A',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isMe
                                          ? FontWeight.w900
                                          : FontWeight.w800,
                                      color: AppGlossyColors.navyHeading,
                                    ),
                                  ),
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppGlossyGradients.emerald,
                                      borderRadius: AppRadii.borderPill,
                                    ),
                                    child: const Text(
                                      'YOU',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const GlossyIconPod(
                            icon: Icons.monetization_on_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: Color(0xFFF59E0B),
                            size: 18,
                            iconSize: 11,
                            circle: true,
                            showShadow: false,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            coins.toString(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppGlossyColors.navyHeading,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const GlossyIconPod(
          icon: Icons.emoji_events_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 46,
          iconSize: 24,
          radius: 13,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contest Leaderboard',
                style: AppTypography.bottomSheetTitle.copyWith(
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'All-India rankings and prize leaders',
                style: AppTypography.bottomSheetSubtitle.copyWith(
                  color: AppGlossyColors.navyBody,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRankBadge(int rank) {
    Color bg;
    Color fg = Colors.white;

    switch (rank) {
      case 1:
        bg = const Color(0xFFF59E0B);
        break;
      case 2:
        bg = const Color(0xFF7D22E8);
        break;
      case 3:
        bg = const Color(0xFFB45309);
        break;
      default:
        bg = const Color(0xFFE2E8F0);
        fg = AppGlossyColors.navyHeading;
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        gradient: rank <= 3
            ? AppGlossyGradients.glossyFromColor(bg)
            : const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFE7EDF7)],
              ),
        shape: BoxShape.circle,
        border: Border.all(
          color: rank <= 3
              ? Colors.white.withValues(alpha: 0.7)
              : AppGlossyColors.divider,
          width: 1.0,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        rank.toString(),
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getAvatarBg(int index) {
    const colors = [
      Color(0xFF3B82F6),
      Color(0xFFEC4899),
      Color(0xFFF97316),
      Color(0xFF10B981),
      Color(0xFF8B5CF6),
      Color(0xFF06B6D4),
    ];
    return colors[index % colors.length];
  }
}
