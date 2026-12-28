import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

/// Clean glossy porcelain player ranking row matching the Rankearn UI language.
class BattlePlayerCard extends StatelessWidget {
  final int rank;
  final String name;
  final int score;
  final String? avatarUrl;
  final String? avatarAssetPath;
  final Color avatarBgColor;
  final VoidCallback? onTap;

  const BattlePlayerCard({
    super.key,
    required this.rank,
    required this.name,
    required this.score,
    this.avatarUrl,
    this.avatarAssetPath,
    this.avatarBgColor = const Color(0xFFE0F2FE),
    this.onTap,
  });

  ({
    Color accent,
    LinearGradient cardGradient,
    LinearGradient ringGradient,
    LinearGradient rankPodGradient,
    Color subtitleColor,
    String subtitle,
  }) _rankTheme() {
    switch (rank) {
      case 1:
        return (
          accent: const Color(0xFFF59E0B),
          cardGradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFFAEB), Color(0xFFFFF0C7)],
            stops: [0.0, 0.55, 1.0],
          ),
          ringGradient: AppGlossyGradients.amber,
          rankPodGradient: AppGlossyGradients.amber,
          subtitleColor: const Color(0xFFB45309),
          subtitle: 'Champion',
        );
      case 2:
        return (
          accent: const Color(0xFF64748B),
          cardGradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF7F9FC), Color(0xFFEBF1F8)],
            stops: [0.0, 0.55, 1.0],
          ),
          ringGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
          ),
          rankPodGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF94A3B8), Color(0xFF475569)],
          ),
          subtitleColor: const Color(0xFF475569),
          subtitle: 'Runner-up',
        );
      case 3:
        return (
          accent: const Color(0xFFEA580C),
          cardGradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFF7F0), Color(0xFFFFEBDC)],
            stops: [0.0, 0.55, 1.0],
          ),
          ringGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFB923C), Color(0xFFC2410C)],
          ),
          rankPodGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFB923C), Color(0xFFC2410C)],
          ),
          subtitleColor: const Color(0xFFC2410C),
          subtitle: '3rd Place',
        );
      default:
        return (
          accent: const Color(0xFF2563EB),
          cardGradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF6F9FF), Color(0xFFECF3FF)],
            stops: [0.0, 0.55, 1.0],
          ),
          ringGradient: AppGlossyGradients.blue,
          rankPodGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
          ),
          subtitleColor: AppGlossyColors.navyBody,
          subtitle: 'Rank #$rank',
        );
    }
  }

  String _initials(String raw) {
    final parts = raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String _formatScore(int s) {
    return s.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _rankTheme();
    final radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(
        gradient: theme.cardGradient,
        borderRadius: radius,
        border: Border.all(
          color: Colors.white,
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.accent.withValues(alpha: rank <= 3 ? 0.16 : 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.2),
            child: Stack(
              children: [
                // Subtle upper candy-glass dome sheen (clean, no muddy stains!)
                const Positioned.fill(
                  child: IgnorePointer(
                    child: GlossySheenOverlay(
                      heightFraction: 0.44,
                      opacity: 0.42,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      // 1. 3D Glossy Rank Badge on Left
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: theme.rankPodGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.accent.withValues(alpha: 0.30),
                              blurRadius: 6,
                              offset: const Offset(0, 2.5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.40,
                                ),
                              ),
                              if (rank == 1)
                                const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Colors.white,
                                  size: 16.5,
                                )
                              else
                                Text(
                                  '$rank',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // 2. Glossy Avatar with Rank Ring (live uploaded photo or 3D initials)
                      Container(
                        width: 44,
                        height: 44,
                        padding: const EdgeInsets.all(2.2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: theme.ringGradient,
                          boxShadow: [
                            BoxShadow(
                              color: theme.accent.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _buildAvatarContent(theme.rankPodGradient),
                        ),
                      ),
                      const SizedBox(width: 11),

                      // 3. Name & Clean Rank Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppGlossyColors.navyHeading,
                                letterSpacing: -0.1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              theme.subtitle,
                              style: TextStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w700,
                                color: theme.subtitleColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // 4. Right Glossy Coins Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white,
                            width: 1.3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1FD97706),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGlossyGradients.amber,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  width: 1.0,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '₹',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _formatScore(score),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF92400E),
                                letterSpacing: -0.2,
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
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarContent(LinearGradient fallbackGradient) {
    final networkUrl = avatarUrl?.trim() ?? '';
    if (networkUrl.startsWith('http')) {
      return Image.network(
        networkUrl,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) =>
            _buildInitialsAvatar(fallbackGradient),
      );
    }
    if (avatarAssetPath != null && avatarAssetPath!.trim().isNotEmpty) {
      return Image.asset(
        avatarAssetPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildInitialsAvatar(fallbackGradient),
      );
    }
    return _buildInitialsAvatar(fallbackGradient);
  }

  Widget _buildInitialsAvatar(LinearGradient grad) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: grad),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: GlossySheenOverlay(
              heightFraction: 0.48,
              opacity: 0.36,
            ),
          ),
          Text(
            _initials(name),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}
