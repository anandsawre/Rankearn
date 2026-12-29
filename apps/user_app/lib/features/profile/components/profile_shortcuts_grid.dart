import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';

/// Six Profile Shortcut Cards:
/// 1. Edit Profile
/// 2. My Progress
/// 3. My Achievements
/// 4. Test History
/// 5. Downloads
/// 6. My Wishlist
class ProfileShortcutsGrid extends StatelessWidget {
  final VoidCallback onEditProfile;
  final VoidCallback onMyProgress;
  final VoidCallback onMyAchievements;
  final VoidCallback onTestHistory;
  final VoidCallback onDownloads;
  final VoidCallback onMyWishlist;
  final bool isDesktop;

  const ProfileShortcutsGrid({
    super.key,
    required this.onEditProfile,
    required this.onMyProgress,
    required this.onMyAchievements,
    required this.onTestHistory,
    required this.onDownloads,
    required this.onMyWishlist,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _ShortcutItem(
        title: 'Edit Profile',
        icon: Icons.person_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFF43F5E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onEditProfile,
      ),
      _ShortcutItem(
        title: 'My Progress',
        icon: Icons.bar_chart_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onMyProgress,
      ),
      _ShortcutItem(
        title: 'My Achievements',
        icon: Icons.military_tech_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onMyAchievements,
      ),
      _ShortcutItem(
        title: 'Test History',
        icon: Icons.access_time_filled_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onTestHistory,
      ),
      _ShortcutItem(
        title: 'Downloads',
        icon: Icons.file_download_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFF34D399), Color(0xFF059669)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onDownloads,
      ),
      _ShortcutItem(
        title: 'My Wishlist',
        icon: Icons.favorite_rounded,
        gradient: const LinearGradient(
          colors: [Color(0xFFF472B6), Color(0xFFDB2777)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onMyWishlist,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktop && constraints.maxWidth >= 520) {
          // Desktop: Flush single horizontal row of 6 items (no outer inset)
          return Row(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: _ShortcutCard(item: items[i])),
              ],
            ],
          );
        }

        // Mobile: 3 columns x 2 rows
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: _ShortcutCard(item: items[0])),
                const SizedBox(width: 10),
                Expanded(child: _ShortcutCard(item: items[1])),
                const SizedBox(width: 10),
                Expanded(child: _ShortcutCard(item: items[2])),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _ShortcutCard(item: items[3])),
                const SizedBox(width: 10),
                Expanded(child: _ShortcutCard(item: items[4])),
                const SizedBox(width: 10),
                Expanded(child: _ShortcutCard(item: items[5])),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ShortcutCard extends StatefulWidget {
  final _ShortcutItem item;

  const _ShortcutCard({required this.item});

  @override
  State<_ShortcutCard> createState() => _ShortcutCardState();
}

class _ShortcutCardState extends State<_ShortcutCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final accent = item.gradient.colors.last;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppGlossyGradients.tintedPorcelain(
              accent,
              topAlpha: _hovered ? 32 : 22,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? accent.withValues(alpha: 0.42)
                  : Colors.white,
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: _hovered ? 0.24 : 0.14),
                blurRadius: _hovered ? 18 : 14,
                offset: const Offset(0, 6),
              ),
              const BoxShadow(
                color: Color(0x101E293B),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(18),
                hoverColor: accent.withValues(alpha: 0.04),
                splashColor: accent.withValues(alpha: 0.12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glossy dome sheen across top half
                    const Positioned.fill(
                      child: GlossySheenOverlay(
                        heightFraction: 0.48,
                        opacity: 0.46,
                      ),
                    ),
                    // Home-tab matched decorative background (halo + arc + watermark)
                    Positioned(
                      top: -20,
                      right: -20,
                      child: IgnorePointer(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withAlpha(20),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -30,
                      right: -30,
                      child: IgnorePointer(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: accent.withAlpha(18),
                              width: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -6,
                      child: IgnorePointer(
                        child: Transform.rotate(
                          angle: -0.12,
                          child: Icon(
                            item.icon,
                            size: 46,
                            color: accent.withAlpha(20),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Glossy Squircle Icon
                          GlossyIconPod(
                            icon: item.icon,
                            gradient: item.gradient,
                            color: accent,
                            size: 48,
                            iconSize: 25,
                            radius: 15,
                            showShadow: true,
                          ),
                          const SizedBox(height: 10),

                          // Title Label
                          Text(
                            item.title,
                            style: AppTypography.labelLarge.copyWith(
                              color: AppGlossyColors.navyHeading,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutItem {
  final String title;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ShortcutItem({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
}
