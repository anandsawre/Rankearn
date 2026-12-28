import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../cards/battle_player_card.dart';
import 'app_bottom_sheet.dart';

/// Normalized entry rendered inside [AppLeaderboardSheet].
class AppLeaderboardEntry {
  final int rank;
  final String name;
  final int score;
  final String? avatarUrl;
  final String? avatarAssetPath;

  const AppLeaderboardEntry({
    required this.rank,
    required this.name,
    required this.score,
    this.avatarUrl,
    this.avatarAssetPath,
  });

  /// Builds a leaderboard list from raw Supabase user maps.
  static List<AppLeaderboardEntry> listFromMaps(
    Iterable<Map<String, dynamic>> users, {
    String? currentUserId,
    String fallbackName = 'Learner',
    bool markCurrentUser = true,
    int? limit,
  }) {
    final source = limit != null ? users.take(limit) : users;
    final entries = <AppLeaderboardEntry>[];
    var index = 0;

    for (final u in source) {
      index += 1;
      final isCurrentUser =
          currentUserId != null && u['id'] == currentUserId;
      final rawName = u['name']?.toString().trim();
      final rawEmail = u['email']?.toString().trim();
      final baseName = (rawName != null && rawName.isNotEmpty)
          ? rawName
          : (rawEmail != null && rawEmail.isNotEmpty
                ? rawEmail.split('@').first
                : fallbackName);
      final displayName = (markCurrentUser && isCurrentUser)
          ? '$baseName (You)'
          : baseName;

      final rawPhoto =
          (u['profile_photo_url'] ?? u['avatar_url'])?.toString().trim();
      final avatarUrl =
          (rawPhoto != null && rawPhoto.isNotEmpty) ? rawPhoto : null;

      entries.add(
        AppLeaderboardEntry(
          rank: index,
          name: displayName,
          score: (u['coins'] as num?)?.toInt() ?? 0,
          avatarUrl: avatarUrl,
        ),
      );
    }

    return entries;
  }
}

/// Shared glossy leaderboard modal used across Live, Battle, and Contest tabs.
///
/// - Mobile (`< 650px`): Flush-bottom glossy [AppBottomSheet] (outside-tap &
///   swipe-down dismiss, no redundant Close button).
/// - Desktop/Tablet (`>= 650px`): Centered glossy porcelain [Dialog] with a
///   clean porcelain Close button.
class AppLeaderboardSheet {
  AppLeaderboardSheet._();

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<AppLeaderboardEntry> entries,
    String emptyTitle = 'No leaderboard rankings yet',
    String emptySubtitle = 'Rankings will appear as learners participate.',
    Color accentColor = const Color(0xFFF59E0B),
    LinearGradient headerGradient = AppGlossyGradients.amber,
    IconData headerIcon = Icons.emoji_events_rounded,
    double maxHeightRatio = 0.78,
    double desktopMaxWidth = 460,
    double desktopMaxHeight = 440,
  }) {
    final isMobile = MediaQuery.sizeOf(context).width < 650;

    if (isMobile) {
      return AppBottomSheet.show(
        context: context,
        builder: (ctx) => AppBottomSheet(
          title: title,
          subtitle: subtitle,
          glossy: true,
          accentColor: accentColor,
          leadingIcon: GlossyIconPod(
            icon: headerIcon,
            gradient: headerGradient,
            color: accentColor,
            size: 40,
            iconSize: 21,
            radius: 12,
          ),
          showCloseButton: false,
          maxHeightRatio: maxHeightRatio,
          scrollable: false,
          child: _LeaderboardBody(
            entries: entries,
            emptyTitle: emptyTitle,
            emptySubtitle: emptySubtitle,
            accentColor: accentColor,
            headerGradient: headerGradient,
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 18),
          ),
        ),
      );
    }

    return showDialog(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktopMaxWidth),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppGlossyGradients.tintedPorcelain(
                  accentColor,
                  topAlpha: 22,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.92),
                  width: 1.5,
                ),
                boxShadow: AppGlossyShadows.porcelainCard,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                    child: Row(
                      children: [
                        GlossyIconPod(
                          icon: headerIcon,
                          gradient: headerGradient,
                          color: accentColor,
                          size: 42,
                          iconSize: 22,
                          radius: 13,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  color: AppGlossyColors.navyHeading,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppGlossyColors.navyBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppGlossyColors.divider),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: desktopMaxHeight),
                      child: _LeaderboardBody(
                        entries: entries,
                        emptyTitle: emptyTitle,
                        emptySubtitle: emptySubtitle,
                        accentColor: accentColor,
                        headerGradient: headerGradient,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppGlossyColors.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _GlossyCloseButton(
                        onTap: () => Navigator.pop(dialogCtx),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LeaderboardBody extends StatelessWidget {
  final List<AppLeaderboardEntry> entries;
  final String emptyTitle;
  final String emptySubtitle;
  final Color accentColor;
  final LinearGradient headerGradient;
  final EdgeInsets padding;

  const _LeaderboardBody({
    required this.entries,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.accentColor,
    required this.headerGradient,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossyIconPod(
              icon: Icons.emoji_events_outlined,
              gradient: headerGradient,
              color: accentColor,
              size: 48,
              iconSize: 24,
              radius: 14,
            ),
            const SizedBox(height: 14),
            Text(
              emptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppGlossyColors.navyHeading,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppGlossyColors.navyBody,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      padding: padding,
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return BattlePlayerCard(
          rank: entry.rank,
          name: entry.name,
          score: entry.score,
          avatarUrl: entry.avatarUrl,
          avatarAssetPath: entry.avatarAssetPath,
        );
      },
    );
  }
}

class _GlossyCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GlossyCloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.porcelainSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFDCE4F2),
          width: 1.1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x162C3E78),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              'Close',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: AppGlossyColors.navyHeading,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
