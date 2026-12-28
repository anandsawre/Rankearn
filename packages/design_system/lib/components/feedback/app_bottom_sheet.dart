import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/radii.dart';
import '../../tokens/shadows.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// Reusable, fully tokenized bottom sheet component for Rankearn.
///
/// Features:
/// - Smooth slide-down gesture dismissal (`enableDrag: true`, `isDismissible: true`).
/// - Subtle drag handle pill at the top indicating slide-down interactivity.
/// - Flexible header support (custom widget or standard leading icon, title, subtitle & badges).
/// - Optional close button (disabled by default for a clean slide-down experience).
/// - Sticky bottom action CTA support.
/// - Responsive max-width constraints for tablet/desktop centering.
/// - Built with 100% centralized design system tokens.
class AppBottomSheet extends StatelessWidget {
  /// Custom header widget. If provided, overrides [title], [subtitle], and [leadingIcon].
  final Widget? header;

  /// Main title text for the standard header.
  final String? title;

  /// Subtitle or secondary caption text.
  final String? subtitle;

  /// Icon or graphic pod displayed on the left of the title.
  final Widget? leadingIcon;

  /// Additional trailing widget in the header (e.g. status badge, counter).
  final Widget? headerTrailing;

  /// Whether to display the top drag handle pill (slide down indicator). Defaults to true.
  final bool showDragHandle;

  /// Whether to display a close 'X' button in the header. Defaults to false.
  final bool showCloseButton;

  /// Callback when the sheet or close button is tapped.
  final VoidCallback? onClose;

  /// Ratio of screen height for maximum sheet expansion. Defaults to 0.88 (88%).
  final double maxHeightRatio;

  /// Maximum horizontal width for the sheet (centered on larger screens). Defaults to 640px.
  final double maxWidth;

  /// Custom padding around the sheet content.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether the body [child] should automatically be wrapped in a scroll view. Defaults to true.
  final bool scrollable;

  /// Main body content widget.
  final Widget child;

  /// Optional sticky bottom action widget (e.g. CTA button, primary submit).
  final Widget? bottomAction;

  /// Opt-in glossy porcelain surface styling matching the user_app visual language.
  final bool glossy;

  /// Optional accent color for tinting the glossy porcelain surface.
  final Color? accentColor;

  const AppBottomSheet({
    super.key,
    this.header,
    this.title,
    this.subtitle,
    this.leadingIcon,
    this.headerTrailing,
    this.showDragHandle = true,
    this.showCloseButton = false,
    this.onClose,
    this.maxHeightRatio = 0.88,
    this.maxWidth = AppSpacing.bottomSheetMaxWidth,
    this.contentPadding,
    this.scrollable = true,
    required this.child,
    this.bottomAction,
    this.glossy = false,
    this.accentColor,
  });

  static const double dialogBreakpoint = 650.0;

  /// Opens as a slide-up bottom sheet on mobile (`< 650px`) and as a centered
  /// glossy pop-up dialog on tablet/desktop (`>= 650px`).
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isDismissible = true,
    bool enableDrag = true,
    bool isScrollControlled = true,
    bool useRootNavigator = true,
    Color? barrierColor,
  }) {
    final isDesktopOrTablet =
        MediaQuery.sizeOf(context).width >= dialogBreakpoint;

    if (isDesktopOrTablet) {
      return showGeneralDialog<T>(
        context: context,
        useRootNavigator: useRootNavigator,
        barrierDismissible: isDismissible,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: barrierColor ?? AppColors.bottomSheetBarrier,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (dialogCtx, animation, secondaryAnimation) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Material(
                type: MaterialType.transparency,
                child: builder(dialogCtx),
              ),
            ),
          );
        },
        transitionBuilder: (dialogCtx, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      );
    }

    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      elevation: 0,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      barrierColor: barrierColor ?? AppColors.bottomSheetBarrier,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final screenHeight = screenSize.height;
    final isDialogMode = screenSize.width >= dialogBreakpoint;
    final resolvedPadding = (contentPadding ?? AppSpacing.bottomSheetPadding)
        .resolve(Directionality.of(context));
    final hPad = EdgeInsets.only(
      left: resolvedPadding.left,
      right: resolvedPadding.right,
    );
    final effectiveRadius = isDialogMode
        ? BorderRadius.circular(24)
        : AppRadii.bottomSheet;
    final effectiveMaxWidth = isDialogMode
        ? maxWidth.clamp(0.0, 560.0)
        : maxWidth;

    final sheetBody = Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        bottom: !isDialogMode,
        child: Padding(
          padding: EdgeInsets.only(
            top: isDialogMode ? 20 : resolvedPadding.top,
            bottom: isDialogMode ? 20 : resolvedPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Drag Handle Pill (mobile bottom sheet only)
              if (showDragHandle && !isDialogMode) ...[
                Padding(
                  padding: hPad,
                  child: Center(
                    child: Container(
                      width: AppSpacing.bottomSheetDragHandleWidth,
                      height: AppSpacing.bottomSheetDragHandleHeight,
                      margin: const EdgeInsets.only(top: 4, bottom: 14),
                      decoration: BoxDecoration(
                        color: glossy
                            ? AppGlossyColors.navyBody.withValues(alpha: 0.25)
                            : AppColors.bottomSheetDragHandle,
                        borderRadius: AppRadii.bottomSheetDragHandle,
                      ),
                    ),
                  ),
                ),
              ],

              // 2. Header Section
              if (header != null) ...[
                Padding(padding: hPad, child: header!),
                const SizedBox(height: 14),
                Padding(
                  padding: hPad,
                  child: Divider(
                    color: glossy
                        ? AppGlossyColors.divider
                        : AppColors.bottomSheetBorder,
                    height: 1,
                  ),
                ),
                if (scrollable) const SizedBox(height: 6),
              ] else if (title != null) ...[
                Padding(
                  padding: hPad,
                  child: _buildStandardHeader(
                    context,
                    isDialogMode: isDialogMode,
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: hPad,
                  child: Divider(
                    color: glossy
                        ? AppGlossyColors.divider
                        : AppColors.bottomSheetBorder,
                    height: 1,
                  ),
                ),
                if (scrollable) const SizedBox(height: 6),
              ],

              // 3. Scrollable or Flexible Body (padding INSIDE scroll view so BoxShadows never clip!)
              if (scrollable)
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      resolvedPadding.left,
                      8,
                      resolvedPadding.right,
                      12,
                    ),
                    child: child,
                  ),
                )
              else
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      resolvedPadding.left,
                      0,
                      resolvedPadding.right,
                      4,
                    ),
                    child: child,
                  ),
                ),

              // 4. Sticky Bottom Action CTA
              if (bottomAction != null) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: hPad,
                  child: SizedBox(
                    width: double.infinity,
                    child: bottomAction!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Align(
      alignment: isDialogMode ? Alignment.center : Alignment.bottomCenter,
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: screenHeight * maxHeightRatio,
          maxWidth: effectiveMaxWidth,
        ),
        decoration: glossy
            ? BoxDecoration(
                gradient: accentColor != null
                    ? AppGlossyGradients.tintedPorcelain(
                        accentColor!,
                        topAlpha: 16,
                      )
                    : AppGlossyGradients.porcelainSurface,
                borderRadius: effectiveRadius,
                border: isDialogMode
                    ? Border.all(color: Colors.white, width: 1.8)
                    : const Border(
                        top: BorderSide(color: Colors.white, width: 2.0),
                        left: BorderSide(color: Colors.white, width: 1.5),
                        right: BorderSide(color: Colors.white, width: 1.5),
                      ),
                boxShadow: isDialogMode
                    ? AppGlossyShadows.porcelainCard
                    : AppShadows.bottomSheet,
              )
            : BoxDecoration(
                color: AppColors.bottomSheetBg,
                borderRadius: effectiveRadius,
                boxShadow: AppShadows.bottomSheet,
              ),
        child: glossy
            ? ClipRRect(
                borderRadius: effectiveRadius,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: GlossySheenOverlay(
                        heightFraction: 0.24,
                        opacity: 0.34,
                      ),
                    ),
                    sheetBody,
                  ],
                ),
              )
            : sheetBody,
      ),
    );
  }

  Widget _buildStandardHeader(
    BuildContext context, {
    bool isDialogMode = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leadingIcon != null) ...[
          leadingIcon!,
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Text(
                  title!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: glossy
                      ? AppTypography.bottomSheetTitle.copyWith(
                          color: AppGlossyColors.navyHeading,
                        )
                      : AppTypography.bottomSheetTitle,
                ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: glossy
                      ? AppTypography.bottomSheetSubtitle.copyWith(
                          color: AppGlossyColors.navyBody,
                        )
                      : AppTypography.bottomSheetSubtitle,
                ),
              ],
            ],
          ),
        ),
        if (headerTrailing != null) ...[
          const SizedBox(width: 10),
          headerTrailing!,
        ],
        if (showCloseButton || isDialogMode) ...[
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: glossy
                  ? Colors.white.withValues(alpha: 0.85)
                  : const Color(0xFFF1F5F9),
              border: Border.all(
                color: glossy
                    ? AppGlossyColors.divider
                    : const Color(0xFFE2E8F0),
                width: 1.0,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClose ?? () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
