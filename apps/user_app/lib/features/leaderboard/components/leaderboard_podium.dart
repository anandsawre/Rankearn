import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import '../models/leaderboard_model.dart';

/// Mobile Glossy Porcelain Top-Three 3D Podium Component
/// - 2nd place on left, 1st place elevated in center, 3rd place on right
/// - Glossy porcelain upper cards with sheen + 3D gradient step platforms
class LeaderboardPodium extends StatelessWidget {
  final LeaderboardUserEntry? first;
  final LeaderboardUserEntry? second;
  final LeaderboardUserEntry? third;
  final void Function(LeaderboardUserEntry user)? onUserTap;

  const LeaderboardPodium({
    super.key,
    this.first,
    this.second,
    this.third,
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
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place (Left)
          Expanded(
            child: _buildPodiumColumn(
              entry: second,
              rank: 2,
              stepHeight: 38,
              accentColor: const Color(0xFF64748B),
              badgeGradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
              ),
              stepGradient: AppColors.leaderboardStepSilver,
            ),
          ),
          const SizedBox(width: 8),

          // 1st Place (Center - Elevated)
          Expanded(
            child: _buildPodiumColumn(
              entry: first,
              rank: 1,
              stepHeight: 56,
              isFirstPlace: true,
              accentColor: const Color(0xFFD97706),
              badgeGradient: AppGlossyGradients.amber,
              stepGradient: AppColors.leaderboardStepGold,
            ),
          ),
          const SizedBox(width: 8),

          // 3rd Place (Right)
          Expanded(
            child: _buildPodiumColumn(
              entry: third,
              rank: 3,
              stepHeight: 28,
              accentColor: const Color(0xFFEA580C),
              badgeGradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFDBA74), Color(0xFFC2410C)],
              ),
              stepGradient: AppColors.leaderboardStepBronze,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumColumn({
    required LeaderboardUserEntry? entry,
    required int rank,
    required double stepHeight,
    required Color accentColor,
    required Gradient badgeGradient,
    required Gradient stepGradient,
    bool isFirstPlace = false,
  }) {
    final avatarRadius = isFirstPlace ? 27.0 : 23.0;
    final isEmpty = entry == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: InkWell(
            onTap: isEmpty ? null : () => onUserTap?.call(entry),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Container(
              width: double.infinity,
              decoration: isEmpty
                  ? BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(isFirstPlace ? 20 : 18),
                        bottom: const Radius.circular(6),
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 1.6,
                      ),
                    )
                  : isFirstPlace
                  ? BoxDecoration(
                      gradient: AppGlossyGradients.warmAmberSurface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                        bottom: Radius.circular(6),
                      ),
                      border: Border.all(color: Colors.white, width: 2.0),
                      boxShadow: AppGlossyShadows.accentedCard(accentColor),
                    )
                  : BoxDecoration(
                      gradient: AppGlossyGradients.tintedPorcelain(
                        accentColor,
                        topAlpha: 24,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                        bottom: Radius.circular(6),
                      ),
                      border: Border.all(color: Colors.white, width: 1.8),
                      boxShadow: AppGlossyShadows.porcelainCard,
                    ),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(isFirstPlace ? 18 : 16),
                ),
                child: Stack(
                  children: [
                    if (!isEmpty)
                      const Positioned.fill(
                        child: GlossySheenOverlay(
                          heightFraction: 0.42,
                          opacity: 0.34,
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: isFirstPlace ? 12 : 10,
                      ),
                      child: Center(
                        child: isEmpty
                            ? _buildEmptySlotContent(
                                rank: rank,
                                avatarRadius: avatarRadius,
                                accentColor: accentColor,
                                isFirstPlace: isFirstPlace,
                              )
                            : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Glossy Rank Medal Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                gradient: badgeGradient,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  width: 1.0,
                                ),
                                boxShadow: AppGlossyShadows.glow(
                                  accentColor,
                                  blur: 6,
                                  dy: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isFirstPlace
                                        ? Icons.emoji_events_rounded
                                        : Icons.workspace_premium_rounded,
                                    color: isFirstPlace
                                        ? const Color(0xFF4E2305)
                                        : Colors.white,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 2.5),
                                  Text(
                                    '#$rank',
                                    style: TextStyle(
                                      color: isFirstPlace
                                          ? const Color(0xFF4E2305)
                                          : Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),

                            // White-rimmed glowing avatar (Animated golden ring for PRO)
                            ProAvatarRing(
                              isPro: entry.isPro,
                              ringWidth: isFirstPlace ? 3.2 : 2.6,
                              innerGap: 1.5,
                              fallback: Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: AppGlossyShadows.glow(
                                    accentColor,
                                    blur: isFirstPlace ? 12 : 7,
                                    dy: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: avatarRadius,
                                  backgroundColor: entry.avatarBgColor,
                                  child: ClipOval(
                                    child:
                                        (entry.avatarUrl != null &&
                                            entry.avatarUrl!.isNotEmpty)
                                        ? Image.network(
                                            entry.avatarUrl!,
                                            width: avatarRadius * 2,
                                            height: avatarRadius * 2,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Icon(
                                              Icons.person_rounded,
                                              color: AppGlossyColors.navyHeading,
                                              size: avatarRadius * 1.2,
                                            ),
                                          )
                                        : Icon(
                                            Icons.person_rounded,
                                            color: AppGlossyColors.navyHeading,
                                            size: avatarRadius * 1.2,
                                          ),
                                  ),
                                ),
                              ),
                              child: CircleAvatar(
                                radius: avatarRadius - 1,
                                backgroundColor: entry.avatarBgColor,
                                child: ClipOval(
                                  child:
                                      (entry.avatarUrl != null &&
                                          entry.avatarUrl!.isNotEmpty)
                                      ? Image.network(
                                          entry.avatarUrl!,
                                          width: (avatarRadius - 1) * 2,
                                          height: (avatarRadius - 1) * 2,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Icon(
                                            Icons.person_rounded,
                                            color: AppGlossyColors.navyHeading,
                                            size: avatarRadius * 1.15,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person_rounded,
                                          color: AppGlossyColors.navyHeading,
                                          size: avatarRadius * 1.15,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),

                            Text(
                              entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppGlossyColors.navyHeading,
                                fontSize: isFirstPlace ? 13 : 11.5,
                                fontWeight: FontWeight.w900,
                                fontFamilyFallback: AppTypography.fontFallbacks,
                              ),
                            ),
                            if (entry.isPro) ...[
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5.5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGlossyGradients.amber,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.8),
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
                                    SizedBox(width: 2),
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
                            if (entry.state.isNotEmpty)
                              Text(
                                entry.state,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppGlossyColors.navyBody,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  fontFamilyFallback:
                                      AppTypography.fontFallbacks,
                                ),
                              ),
                            const SizedBox(height: 5),

                            // Level Pill
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFF59E0B),
                                    size: 13,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'Lv. ${entry.level}',
                                    style: const TextStyle(
                                      color: AppGlossyColors.navyHeading,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),

                            // Glossy Coin Pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFDE68A),
                                  width: 1.0,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const GlossyIconPod(
                                      icon: Icons.monetization_on_rounded,
                                      gradient: AppGlossyGradients.amber,
                                      color: Color(0xFFD97706),
                                      size: 15,
                                      iconSize: 10,
                                      circle: true,
                                      showShadow: false,
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      _formatCoins(entry.coinsEarned),
                                      style: const TextStyle(
                                        color: AppGlossyColors.navyHeading,
                                        fontSize: 10.5,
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 3D Stepped Glossy Base Platform
        Container(
          height: stepHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: stepGradient,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1.4,
              ),
            ),
            boxShadow: AppGlossyShadows.glow(accentColor, blur: 10, dy: 4),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 18,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(
                  color: Color(0x33000000),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySlotContent({
    required int rank,
    required double avatarRadius,
    required Color accentColor,
    required bool isFirstPlace,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.22),
              width: 1.0,
            ),
          ),
          child: Text(
            '#$rank',
            style: TextStyle(
              color: accentColor.withValues(alpha: 0.72),
              fontWeight: FontWeight.w800,
              fontSize: 10.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.9),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.18),
              width: 1.2,
            ),
          ),
          child: CircleAvatar(
            radius: avatarRadius,
            backgroundColor: const Color(0xFFF1F5F9),
            child: Icon(
              Icons.person_outline_rounded,
              color: AppGlossyColors.navyBody.withValues(alpha: 0.45),
              size: avatarRadius * 1.1,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Open Spot',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppGlossyColors.navyBody.withValues(alpha: 0.62),
            fontSize: isFirstPlace ? 12 : 11,
            fontWeight: FontWeight.w700,
            fontFamilyFallback: AppTypography.fontFallbacks,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'No player yet',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppGlossyColors.navyBody.withValues(alpha: 0.42),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
