import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Data model for a single quick action item.
class QuickActionItemData {
  /// Label text displayed below the icon (supports \n for line breaks).
  final String label;

  /// Icon displayed inside the colored square.
  final IconData icon;

  /// Solid background color of the icon container (icon itself is white).
  final Color iconColor;

  /// Pastel background color of the action card.
  final Color cardColor;

  /// Callback when the action is tapped.
  final VoidCallback onTap;

  const QuickActionItemData({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.cardColor,
    required this.onTap,
  });
}

/// A reusable Quick Actions card component powered strictly by Rankearn design tokens.
///
/// Displays a header with a ⚡ icon, "Quick Actions" title, and an optional
/// "Customize" button, followed by a row of action tiles. Each tile has a
/// pastel card background with a solid-colored icon square (white icon).
///
/// Usage:
/// ```dart
/// QuickActionsCard(
///   actions: [
///     QuickActionItemData(
///       label: 'Add\nQuestion',
///       icon: Icons.add_circle_outline_rounded,
///       iconColor: AppColors.brandPurple,
///       cardColor: AppColors.brandPurpleLight,
///       onTap: () => {},
///     ),
///     // ...
///   ],
///   onCustomize: () => {},
/// )
/// ```
class QuickActionsCard extends StatelessWidget {
  /// Header title displayed next to the icon. Defaults to 'Quick Actions'.
  final String title;

  /// Optional custom icon in the header. Defaults to `Icons.bolt_rounded`.
  final IconData? titleIcon;

  /// List of quick action items to display.
  final List<QuickActionItemData> actions;

  /// Optional callback for the "Customize" button. If null, button is still
  /// shown but does nothing.
  final VoidCallback? onCustomize;

  /// Screen width threshold below which actions scroll horizontally.
  final double smallBreakpoint;

  /// Explicit height for the card (e.g. 124 to match adjacent hero cards).
  final double? height;

  /// Whether to render in compact mode (optimized for ~124px height matching hero banners).
  final bool compact;

  const QuickActionsCard({
    super.key,
    required this.actions,
    this.title = 'Quick Actions',
    this.titleIcon,
    this.onCustomize,
    this.smallBreakpoint = 480,
    this.height,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = compact || (height != null && height! <= 140);

    return Container(
      height: height,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: AppColors.brandPurple,
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.36,
                opacity: 0.44,
              ),
            ),
            Padding(
              padding: isCompact
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: isCompact
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    GlossyIconPod(
                      icon: titleIcon ?? Icons.bolt_rounded,
                      gradient: AppGlossyGradients.amber,
                      color: AppColors.coinGold,
                      size: isCompact ? 22 : 26,
                      iconSize: isCompact ? 13 : 16,
                      radius: isCompact ? 6 : 8,
                    ),
                    SizedBox(width: isCompact ? 6 : 8),
                    Flexible(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: AppTypography.fontHeading,
                          fontSize: isCompact ? 13 : 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(7),
                onTap: onCustomize,
                child: Container(
                  padding: isCompact
                      ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5)
                      : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFF0F4FC)],
                    ),
                    borderRadius: BorderRadius.circular(isCompact ? 7 : 9),
                    border: Border.all(color: Colors.white, width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x141E293B),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        size: isCompact ? 12 : 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Customize',
                        style: TextStyle(
                          fontFamily: AppTypography.fontHeading,
                          fontSize: isCompact ? 11 : 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!isCompact) const SizedBox(height: 14),
          if (isCompact) const SizedBox(height: 6),

          // ── Action Tiles ──
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmall =
                  MediaQuery.sizeOf(context).width < smallBreakpoint;
              final minNeededWidth = actions.length * (isCompact ? 60.0 : 76.0);
              final shouldScroll = isSmall || constraints.maxWidth < minNeededWidth;

              final tiles = actions
                  .map((a) => _QuickActionTile(data: a, compact: isCompact))
                  .toList();

              if (shouldScroll) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: tiles
                        .map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: SizedBox(
                              width: isCompact ? 64 : 76,
                              child: t,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: tiles
                    .map(
                      (t) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 2.5 : 4,
                          ),
                          child: t,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private: Single Action Tile
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActionTile extends StatefulWidget {
  final QuickActionItemData data;
  final bool compact;

  const _QuickActionTile({required this.data, this.compact = false});

  @override
  State<_QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<_QuickActionTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final compact = widget.compact;

    String displayLabel = d.label;
    if (!displayLabel.contains('\n')) {
      final words = displayLabel.trim().split(' ');
      if (words.length == 2) {
        displayLabel = '${words[0]}\n${words[1]}';
      } else if (words.length > 2) {
        final mid = (words.length / 2).ceil();
        displayLabel = '${words.sublist(0, mid).join(' ')}\n${words.sublist(mid).join(' ')}';
      }
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: d.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: compact
              ? const EdgeInsets.symmetric(vertical: 4, horizontal: 2)
              : const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _hovering
                  ? [
                      Color.alphaBlend(
                        Colors.white.withValues(alpha: 0.60),
                        d.cardColor,
                      ),
                      d.cardColor,
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.92),
                      d.cardColor.withValues(alpha: 0.72),
                    ],
            ),
            borderRadius: BorderRadius.circular(compact ? 11 : 14),
            border: Border.all(
              color: _hovering
                  ? d.iconColor.withValues(alpha: 0.34)
                  : Colors.white.withValues(alpha: 0.95),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: d.iconColor.withValues(alpha: _hovering ? 0.16 : 0.08),
                blurRadius: _hovering ? 10 : 6,
                offset: Offset(0, _hovering ? 3 : 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glossy 3D gradient icon pod
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: compact ? 32 : 44,
                height: compact ? 32 : 44,
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.glossyFromColor(d.iconColor),
                  borderRadius: BorderRadius.circular(compact ? 9 : 12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: d.iconColor.withValues(
                        alpha: _hovering ? 0.42 : 0.28,
                      ),
                      blurRadius: _hovering ? 10 : 6,
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  d.icon,
                  color: Colors.white,
                  size: compact ? 17 : 22,
                ),
              ),
              SizedBox(height: compact ? 3 : 6),
              SizedBox(
                height: compact ? 24 : 28,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      displayLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontHeading,
                        fontSize: compact ? 9.5 : 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: compact ? 1.15 : 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
