import 'package:flutter/material.dart';

/// Individual player ranking card for the "Top Players" leaderboard section.
class BattlePlayerCard extends StatelessWidget {
  final int rank;
  final String name;
  final int score;
  final String? avatarAssetPath;
  final Color avatarBgColor;
  final VoidCallback? onTap;

  const BattlePlayerCard({
    super.key,
    required this.rank,
    required this.name,
    required this.score,
    this.avatarAssetPath,
    this.avatarBgColor = const Color(0xFFE0F2FE),
    this.onTap,
  });

  ({
    Color accent,
    Color tint,
    Color border,
    Color badgeBg,
    Color badgeFg,
  }) _rankTheme() {
    switch (rank) {
      case 1:
        return (
          accent: const Color(0xFFD97706),
          tint: const Color(0xFFFFFBEB),
          border: const Color(0xFFFDE68A),
          badgeBg: const Color(0xFFFEF3C7),
          badgeFg: const Color(0xFFB45309),
        );
      case 2:
        return (
          accent: const Color(0xFF64748B),
          tint: const Color(0xFFF8FAFC),
          border: const Color(0xFFCBD5E1),
          badgeBg: const Color(0xFFF1F5F9),
          badgeFg: const Color(0xFF475569),
        );
      case 3:
        return (
          accent: const Color(0xFFC2410C),
          tint: const Color(0xFFFFF7ED),
          border: const Color(0xFFFED7AA),
          badgeBg: const Color(0xFFFFEDD5),
          badgeFg: const Color(0xFFC2410C),
        );
      default:
        return (
          accent: const Color(0xFF475569),
          tint: Colors.white,
          border: const Color(0xFFE2E8F0),
          badgeBg: const Color(0xFFF1F5F9),
          badgeFg: const Color(0xFF64748B),
        );
    }
  }

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _rankTheme();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, theme.tint],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: theme.accent.withValues(alpha: rank <= 3 ? 0.08 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                // 1. Avatar with rank ring
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: avatarBgColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.accent.withValues(alpha: rank <= 3 ? 0.45 : 0.2),
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Center(
                    child: avatarAssetPath != null
                        ? Image.asset(
                            avatarAssetPath!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildInitialsAvatar(theme.accent),
                          )
                        : _buildInitialsAvatar(theme.accent),
                  ),
                ),
                const SizedBox(width: 9),

                // 2. Name & Score + Rank Pill
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          _buildRankPill(theme.badgeBg, theme.badgeFg),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Color(0xFFF59E0B),
                            size: 13.5,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _formatScore(score),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF334155),
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(Color accent) {
    return Text(
      _initials(name),
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
        color: accent,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildRankPill(Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rank == 1) ...[
            Icon(Icons.emoji_events_rounded, size: 10, color: fg),
            const SizedBox(width: 2),
          ],
          Text(
            '#$rank',
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int val) {
    final s = val.toString();
    if (s.length <= 3) return s;
    final res = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      res.write(s[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        res.write(',');
      }
    }
    return res.toString().split('').reversed.join();
  }
}
