import 'package:flutter/material.dart';
import '../buttons/app_view_all_button.dart';
import '../display/pro_avatar_ring.dart';
import '../../tokens/glossy_theme.dart';

/// Individual leaderboard entry row matching the Top Performers reference design
class LeaderboardRow extends StatelessWidget {
  final int rank;
  final String name;
  final int coins;
  final String? avatarUrl;
  final Color? avatarColor;
  final String? initial;
  final bool isCurrentUser;
  final bool isPro;
  final VoidCallback? onTap;

  const LeaderboardRow({
    super.key,
    required this.rank,
    required this.name,
    required this.coins,
    this.avatarUrl,
    this.avatarColor,
    this.initial,
    this.isCurrentUser = false,
    this.isPro = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<Color> rankColors;
    final Color rankTextColor;
    final Color rankBorderColor;
    final Color? rankGlowColor;

    switch (rank) {
      case 1:
        rankColors = const [
          Color(0xFFFFFBEB),
          Color(0xFFFDE68A),
          Color(0xFFF6C453),
        ];
        rankTextColor = const Color(0xFF92400E);
        rankBorderColor = Colors.white;
        rankGlowColor = const Color(0xFFF59E0B);
        break;
      case 2:
        rankColors = const [
          Color(0xFFFFFFFF),
          Color(0xFFE2E8F0),
          Color(0xFFCBD5E1),
        ];
        rankTextColor = const Color(0xFF475569);
        rankBorderColor = Colors.white;
        rankGlowColor = const Color(0xFF64748B);
        break;
      case 3:
        rankColors = const [
          Color(0xFFFFF7ED),
          Color(0xFFFED7AA),
          Color(0xFFFB923C),
        ];
        rankTextColor = const Color(0xFF9A3412);
        rankBorderColor = Colors.white;
        rankGlowColor = const Color(0xFFEA580C);
        break;
      default:
        rankColors = const [Color(0xFFFFFFFF), Color(0xFFEEF2FA)];
        rankTextColor = AppGlossyColors.navyBody;
        rankBorderColor = AppGlossyColors.divider;
        rankGlowColor = null;
    }

    final effectiveAvatarColor = avatarColor ?? _getAvatarColor(rank);
    final letter =
        initial ?? (name.isNotEmpty ? name.trim()[0].toUpperCase() : '?');
    final cleanAvatarUrl = avatarUrl?.trim();
    final hasAvatar = cleanAvatarUrl != null && cleanAvatarUrl.isNotEmpty;

    final Widget initialAvatarContent = Center(
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          shadows: [
            Shadow(
              color: Color(0x330F172A),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.5, horizontal: 14),
          child: Row(
            children: [
              // 1. Glossy Rank Circle Badge
              Container(
                width: 29,
                height: 29,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: rankColors,
                  ),
                  border: Border.all(color: rankBorderColor, width: 1.3),
                  boxShadow: rankGlowColor != null
                      ? [
                          BoxShadow(
                            color: rankGlowColor.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: rank >= 10 ? 11 : 12.5,
                      fontWeight: FontWeight.w800,
                      color: rankTextColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // 2. Glossy Profile Avatar Circle (Animated golden ring for PRO members)
              ProAvatarRing(
                isPro: isPro,
                ringWidth: 2.4,
                innerGap: 1.2,
                fallback: Container(
                  width: 33,
                  height: 33,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGlossyGradients.glossyFromColor(
                      effectiveAvatarColor,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: hasAvatar ? 0.92 : 0.7),
                      width: 1.4,
                    ),
                    boxShadow: AppGlossyShadows.glow(
                      effectiveAvatarColor,
                      blur: 6,
                      dy: 2,
                    ),
                  ),
                  child: hasAvatar
                      ? ClipOval(
                          child: Image.network(
                            cleanAvatarUrl,
                            width: 33,
                            height: 33,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => initialAvatarContent,
                          ),
                        )
                      : initialAvatarContent,
                ),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGlossyGradients.glossyFromColor(
                      effectiveAvatarColor,
                    ),
                  ),
                  child: hasAvatar
                      ? ClipOval(
                          child: Image.network(
                            cleanAvatarUrl,
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => initialAvatarContent,
                          ),
                        )
                      : initialAvatarContent,
                ),
              ),
              const SizedBox(width: 12),

              // 3. User Name + optional PRO badge
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppGlossyColors.navyHeading,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isPro) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppGlossyGradients.amber,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.78),
                            width: 0.75,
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
                                letterSpacing: 0.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // 4. Glossy Coin Disc + Coin Amount
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GlossyIconPod(
                    icon: Icons.attach_money_rounded,
                    gradient: AppGlossyGradients.amber,
                    color: Color(0xFFF59E0B),
                    size: 20,
                    iconSize: 13,
                    circle: true,
                    showShadow: false,
                  ),
                  const SizedBox(width: 5.5),
                  Text(
                    _formatCoins(coins),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppGlossyColors.navyHeading,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getAvatarColor(int r) {
    const colors = [
      Color(0xFF3B82F6), // Blue
      Color(0xFFEC4899), // Pink
      Color(0xFF10B981), // Emerald
      Color(0xFF8B5CF6), // Purple
      Color(0xFFF97316), // Orange
      Color(0xFF06B6D4), // Cyan
      Color(0xFF6366F1), // Indigo
      Color(0xFFEF4444), // Red
      Color(0xFF14B8A6), // Teal
      Color(0xFF84CC16), // Lime
    ];
    return colors[(r - 1) % colors.length];
  }

  String _formatCoins(int count) {
    return count.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

/// Top Performers / Weekly Leaderboard Sidebar Card
class WeeklyLeaderboardCard extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> topUsers;
  final VoidCallback? onViewAll;
  final Function(Map<String, dynamic>)? onUserTap;

  static const List<Map<String, dynamic>> defaultTopUsers = [];

  const WeeklyLeaderboardCard({
    super.key,
    this.title = 'Weekly Leaderboard',
    this.topUsers = defaultTopUsers,
    this.onViewAll,
    this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFFF59E0B);

    return Container(
      width: double.infinity,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 22,
        accent: accentColor,
        topAlpha: 22,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Soft Halo Glow in Top Right
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withAlpha(18),
              ),
            ),
          ),

          // 2. Concentric Arc Ring
          Positioned(
            top: -45,
            right: -45,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accentColor.withAlpha(16),
                  width: 1.0,
                ),
              ),
            ),
          ),

          // 3. Faint Trophy Watermark Icon in lower-right
          Positioned(
            right: 14,
            bottom: 12,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.12,
                child: Icon(
                  Icons.military_tech_rounded,
                  size: 92,
                  color: accentColor.withAlpha(18),
                ),
              ),
            ),
          ),

          // 4. Top glass sheen overlay
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.32, opacity: 0.36),
          ),

          // 5. Foreground Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row Inside the Card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const GlossyIconPod(
                            icon: Icons.emoji_events_rounded,
                            gradient: AppGlossyGradients.amber,
                            color: accentColor,
                            size: 32,
                            iconSize: 17,
                            radius: 10,
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppGlossyColors.navyHeading,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onViewAll != null) ...[
                      const SizedBox(width: 8),
                      AppViewAllButton(onTap: onViewAll!),
                    ],
                  ],
                ),
              ),

              // User list rows
              if (topUsers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Center(
                    child: Text(
                      'No rankings recorded yet.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ),
                )
              else
                for (int i = 0; i < topUsers.length; i++) ...[
                  LeaderboardRow(
                    rank: topUsers[i]['rank'] as int,
                    name: topUsers[i]['name'] as String,
                    coins: topUsers[i]['coins'] as int,
                    avatarUrl: (topUsers[i]['avatarUrl'] ??
                            topUsers[i]['profile_photo_url'] ??
                            topUsers[i]['avatar_url'])
                        ?.toString(),
                    avatarColor: topUsers[i]['avatarColor'] as Color?,
                    initial: topUsers[i]['initial'] as String?,
                    isCurrentUser: topUsers[i]['isCurrentUser'] as bool? ?? false,
                    isPro: _resolveIsPro(topUsers[i]),
                    onTap: () => onUserTap?.call(topUsers[i]),
                  ),
                ],
            ],
          ),
        ],
      ),
    );
  }

  static bool _resolveIsPro(Map<String, dynamic> user) {
    final flag = user['isPro'];
    if (flag is bool) return flag;
    final status =
        user['subscription_status']?.toString().toLowerCase() ?? 'free';
    if (status != 'premium') return false;
    final endRaw = user['subscription_end_date']?.toString();
    final end = endRaw != null ? DateTime.tryParse(endRaw) : null;
    return end == null || end.isAfter(DateTime.now());
  }
}
