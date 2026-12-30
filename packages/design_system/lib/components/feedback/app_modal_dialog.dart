import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/radii.dart';
import '../../tokens/typography.dart';

/// A rich, responsive, and visually stunning modal dialog component.
///
/// Features:
/// - Full-width vibrant gradient hero header banner with glassmorphic icon pod.
/// - Crisp white typography with soft translucent subtitles.
/// - Responsive adaptive layout for mobile (<640px), tablet, and desktop.
/// - Soft shadow, rounded corners, and clean separation between header, content, and footer.
/// - Integrated standard input decoration helper for forms.
/// - Smooth scale-fade cubic transition animation (`AppModalDialog.show`).
class AppModalDialog extends StatelessWidget {
  final Widget? icon;
  final IconData? iconData;
  final String title;
  final String? subtitle;
  final Widget? headerTrailing;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final Gradient? headerGradient;
  final List<Color>? gradientColors;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry? contentPadding;
  final bool scrollable;
  final bool fullScreenOnMobile;
  final Widget child;
  final Widget? footerLeft;
  final List<Widget>? actions;

  const AppModalDialog({
    super.key,
    this.icon,
    this.iconData,
    required this.title,
    this.subtitle,
    this.headerTrailing,
    this.showCloseButton = true,
    this.onClose,
    this.headerGradient,
    this.gradientColors,
    this.maxWidth = 640,
    this.maxHeight,
    this.contentPadding,
    this.scrollable = true,
    this.fullScreenOnMobile = true,
    required this.child,
    this.footerLeft,
    this.actions,
  });

  /// Opens the dialog with an attractive scale-fade motion and backdrop blur.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Modal',
      barrierColor: const Color(0x730F172A),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) => builder(ctx),
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final isMobile = MediaQuery.sizeOf(ctx).width < 640;
        final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        if (isMobile) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.08),
              end: Offset.zero,
            ).animate(curve),
            child: FadeTransition(
              opacity: curve,
              child: child,
            ),
          );
        }
        return ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curve),
          child: FadeTransition(
            opacity: curve,
            child: child,
          ),
        );
      },
    );
  }

  /// Displays a standardized tokenized confirmation dialog.
  /// Ideal for delete, danger, or critical confirmation prompts across Rankearn.
  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String? subtitle,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    IconData iconData = Icons.warning_amber_rounded,
    bool isDestructive = false,
    List<Color>? gradientColors,
    double maxWidth = 460,
  }) async {
    final colors = gradientColors ??
        (isDestructive
            ? const [Color(0xFFDC2626), Color(0xFFEF4444)]
            : defaultGradientColors);

    final res = await show<bool>(
      context: context,
      builder: (ctx) => AppModalDialog(
        title: title,
        subtitle: subtitle ?? (isDestructive ? 'Permanent action warning' : null),
        iconData: iconData,
        gradientColors: colors,
        maxWidth: maxWidth,
        fullScreenOnMobile: false,
        actions: [
          secondaryButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelLabel,
              style: const TextStyle(
                fontFamily: AppTypography.fontHeading,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? const Color(0xFFDC2626) : defaultPrimaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: AppRadii.borderSm),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirmLabel,
              style: const TextStyle(
                fontFamily: AppTypography.fontHeading,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
    return res == true;
  }

  /// Default header gradient colors (exact user_app Play Again glossy amber tone)
  static const List<Color> defaultGradientColors = [
    Color(0xFFFFD524),
    Color(0xFFF57C08),
  ];

  /// Default primary action button color matching the Play Again golden-amber header
  static const Color defaultPrimaryColor = Color(0xFFF57C08);

  /// Standard primary action button style matching the dialog's glossy golden-amber theme
  static ButtonStyle primaryButtonStyle({Color? backgroundColor}) {
    final bg = backgroundColor ?? defaultPrimaryColor;
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: Colors.white,
      shadowColor: bg.withValues(alpha: 0.45),
      minimumSize: const Size(0, 40),
      visualDensity: VisualDensity.standard,
      alignment: Alignment.center,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.35), width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 1.5),
      textStyle: TextStyle(
        fontFamily: AppTypography.fontHeading,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.0,
        leadingDistribution: TextLeadingDistribution.even,
      ),
      elevation: 3,
    );
  }

  /// Convenience factory for a dialog primary action button
  static Widget primaryButton({
    required VoidCallback? onPressed,
    required Widget child,
    Color? backgroundColor,
    Widget? icon,
  }) {
    final style = primaryButtonStyle(backgroundColor: backgroundColor);
    if (icon != null) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon,
        label: child,
      );
    }
    return ElevatedButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
  }

  /// Standard secondary / outlined action button style matching Rankearn dialog footer
  static ButtonStyle secondaryButtonStyle({Color? borderColor, Color? foregroundColor}) {
    return OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: foregroundColor ?? AppColors.textSecondary,
      minimumSize: const Size(0, 40),
      visualDensity: VisualDensity.standard,
      alignment: Alignment.center,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: borderColor ?? const Color(0xFFD5DFEF), width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
      textStyle: TextStyle(
        fontFamily: AppTypography.fontHeading,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.0,
        leadingDistribution: TextLeadingDistribution.even,
      ),
    );
  }

  /// Convenience factory for a standardized outlined secondary button (e.g. Cancel / Close / Secondary action)
  static Widget secondaryButton({
    required VoidCallback? onPressed,
    required Widget child,
    Color? borderColor,
    Color? foregroundColor,
    Widget? icon,
  }) {
    final style = secondaryButtonStyle(
      borderColor: borderColor,
      foregroundColor: foregroundColor,
    );
    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon,
        label: child,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
  }

  /// Convenience factory for a standardized Cancel / Close outlined dialog button
  static Widget cancelButton(
    BuildContext context, {
    String label = 'Cancel',
    VoidCallback? onPressed,
  }) {
    return secondaryButton(
      onPressed: onPressed ?? () => Navigator.of(context).pop(),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: AppTypography.fontHeading,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Standard input decoration matching Rankearn design system
  static InputDecoration inputDecoration(
    String hint, {
    String? labelText,
    TextStyle? hintStyle,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    TextStyle? prefixStyle,
    String? suffixText,
    TextStyle? suffixStyle,
    Color? focusColor,
    Color? fillColor,
    Color? borderColor,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? contentPadding,
    bool? isDense,
    BoxConstraints? constraints,
    bool isMultiline = false,
  }) {
    final activeFocus = focusColor ?? defaultPrimaryColor;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(10);
    final effectiveBorderColor = borderColor ?? AppColors.border;

    final isActuallyMultiline = isMultiline ||
        (constraints != null && (constraints.maxHeight > 42.0 || constraints.minHeight > 42.0));

    final effectiveConstraints = constraints ??
        (isActuallyMultiline
            ? const BoxConstraints(minHeight: 42.0)
            : const BoxConstraints(minHeight: 42.0, maxHeight: 42.0));

    final double emptySuffixWidth = suffixText != null ? 14.0 : 0.0;

    final effectiveSuffixConstraints = suffixIcon != null
        ? const BoxConstraints(minWidth: 36, minHeight: 40, maxHeight: 40)
        : BoxConstraints(
            minWidth: emptySuffixWidth,
            maxWidth: emptySuffixWidth,
            minHeight: 40,
            maxHeight: 40,
          );

    final effectiveSuffix = suffixIcon ?? SizedBox(width: emptySuffixWidth, height: 40);

    final effectiveContentPadding = contentPadding ??
        (isActuallyMultiline
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 0));

    return InputDecoration(
      labelText: labelText,
      hintText: hint.isEmpty ? null : hint,
      hintStyle: hintStyle ?? AppTypography.formHint.copyWith(color: AppColors.textMuted),
      errorStyle: AppTypography.formError,
      prefixText: prefixText,
      prefixStyle: prefixStyle,
      suffixText: suffixText,
      suffixStyle: suffixStyle ??
          AppTypography.formHint.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
      filled: true,
      fillColor: fillColor ?? AppColors.surface,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      isDense: isDense ?? true,
      contentPadding: effectiveContentPadding,
      constraints: effectiveConstraints,
      prefixIconConstraints: isActuallyMultiline
          ? (prefixIcon != null ? const BoxConstraints(minWidth: 36, minHeight: 36) : null)
          : const BoxConstraints(minWidth: 36, minHeight: 40, maxHeight: 40),
      suffixIconConstraints: effectiveSuffixConstraints,
      prefixIcon: prefixIcon,
      suffixIcon: effectiveSuffix,
      border: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: BorderSide(color: effectiveBorderColor, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: BorderSide(color: effectiveBorderColor, width: 1.0),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: BorderSide(color: effectiveBorderColor, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: BorderSide(color: activeFocus, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: const BorderSide(color: AppColors.error, width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: effectiveRadius,
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  /// Centralized tokenized modal text field with inline hint, optional leading icon,
  /// soft ambient card shadow, and unified orange focus ring.
  static Widget textField({
    Key? key,
    TextEditingController? controller,
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? suffixText,
    TextStyle? suffixStyle,
    FormFieldValidator<String>? validator,
    TextInputType? keyboardType,
    int? maxLines = 1,
    int? minLines,
    bool enabled = true,
    bool obscureText = false,
    ValueChanged<String>? onChanged,
    Color? focusColor,
    EdgeInsetsGeometry? contentPadding,
    TextStyle? style,
  }) {
    final multiline = (maxLines != null && maxLines > 1) || (minLines != null && minLines > 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B0F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        key: key,
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: minLines ?? 1,
        textAlignVertical: (minLines != null && minLines > 1)
            ? TextAlignVertical.top
            : TextAlignVertical.center,
        enabled: enabled,
        obscureText: obscureText,
        onChanged: onChanged,
        style: style ??
            AppTypography.formInput.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: enabled ? AppColors.textPrimary : AppColors.textMuted,
            ),
        decoration: inputDecoration(
          hint,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          suffixText: suffixText,
          suffixStyle: suffixStyle,
          focusColor: focusColor,
          fillColor: enabled ? AppColors.surface : AppColors.surfaceSubtle,
          contentPadding: contentPadding,
          isMultiline: multiline,
        ),
      ),
    );
  }

  /// Checks whether a button color is explicitly destructive (danger/delete)
  static bool _isDestructiveButton(Color bg) {
    final argb = bg.toARGB32();
    return argb == 0xFFDC2626 || argb == 0xFFEF4444 || argb == 0xFFE11D48 || argb == 0xFFF43F5E;
  }

  /// Automatically standardizes action buttons to the unified orange theme.
  /// Safely filters out layout spacers ([Spacer], [Expanded], empty [SizedBox])
  /// so [Wrap] enforces consistent spacing across every dialog.
  static List<Widget>? _processActions(List<Widget>? rawActions) {
    if (rawActions == null) return null;
    return rawActions
        .where(
          (w) =>
              w is! Spacer &&
              w is! Expanded &&
              !(w is SizedBox && w.child == null),
        )
        .map((widget) {
      if (widget is ElevatedButton) {
        final bg = widget.style?.backgroundColor?.resolve({WidgetState.selected}) ??
            widget.style?.backgroundColor?.resolve({});
        if (bg != null && _isDestructiveButton(bg)) {
          return widget; // Preserve red destructive button
        }
        return ElevatedButton(
          key: widget.key,
          onPressed: widget.onPressed,
          onLongPress: widget.onLongPress,
          onHover: widget.onHover,
          onFocusChange: widget.onFocusChange,
          clipBehavior: widget.clipBehavior,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          style: primaryButtonStyle().merge(
            widget.style?.copyWith(
              backgroundColor: const WidgetStatePropertyAll(defaultPrimaryColor),
              foregroundColor: const WidgetStatePropertyAll(Colors.white),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(20, 0, 20, 1.5),
              ),
              minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
            ),
          ),
          child: widget.child,
        );
      }
      return widget;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isMobile = fullScreenOnMobile && (media.size.width < 640);

    final effectiveMaxWidth = isMobile ? media.size.width : maxWidth;
    final effectiveMaxHeight = isMobile ? media.size.height : (maxHeight ?? (media.size.height * 0.88));

    final topPadding = isMobile ? media.padding.top : 0.0;
    final bottomPadding = (isMobile && media.viewInsets.bottom == 0) ? media.padding.bottom : 0.0;

    // If actions contains a Spacer/Expanded and footerLeft is not provided, split left items to footerLeft
    Widget? effectiveFooterLeft = footerLeft;
    List<Widget>? processedActionInput = actions;
    if (actions != null && actions!.any((w) => w is Spacer || w is Expanded)) {
      final spacerIdx = actions!.indexWhere((w) => w is Spacer || w is Expanded);
      if (effectiveFooterLeft == null && spacerIdx > 0) {
        final leftList = actions!.sublist(0, spacerIdx);
        effectiveFooterLeft = leftList.length == 1
            ? leftList.first
            : Row(mainAxisSize: MainAxisSize.min, children: leftList);
      }
      processedActionInput = actions!.sublist(spacerIdx + 1);
    }

    final effectiveActions = _processActions(processedActionInput);

    // Preserve caller-supplied gradientColors (defaulting to Rankearn signature gradient)
    final effectiveGradientColors =
        (gradientColors != null && gradientColors!.isNotEmpty)
            ? gradientColors!
            : defaultGradientColors;

    final resolvedGradient = headerGradient ??
        LinearGradient(
          colors: effectiveGradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

    final hasFooter = (effectiveActions != null && effectiveActions.isNotEmpty) || effectiveFooterLeft != null;
    final bodyBottomPadding = (!hasFooter && isMobile && media.viewInsets.bottom == 0)
        ? (16.0 + bottomPadding)
        : (isMobile ? 16.0 : 22.0);

    final effectiveContentPadding = contentPadding ??
        EdgeInsets.fromLTRB(
          isMobile ? 16 : 22,
          isMobile ? 16 : 22,
          isMobile ? 16 : 22,
          bodyBottomPadding,
        );

    final dialogWidget = Dialog(
      shape: isMobile
          ? const RoundedRectangleBorder()
          : const RoundedRectangleBorder(borderRadius: AppRadii.borderLg),
      backgroundColor: Colors.transparent,
      insetPadding: isMobile
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: isMobile ? double.infinity : null,
        height: isMobile ? double.infinity : null,
        decoration: BoxDecoration(
          gradient: isMobile ? null : AppGlossyGradients.porcelainSurface,
          color: isMobile ? Colors.white : null,
          borderRadius: isMobile ? BorderRadius.zero : BorderRadius.circular(20),
          boxShadow: isMobile
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withAlpha(42),
                    blurRadius: 38,
                    offset: const Offset(0, 18),
                  ),
                  BoxShadow(
                    color: effectiveGradientColors.first.withValues(alpha: 0.16),
                    blurRadius: 22,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        constraints: isMobile
            ? const BoxConstraints.expand()
            : BoxConstraints(
                maxWidth: effectiveMaxWidth,
                maxHeight: effectiveMaxHeight,
              ),
        child: Material(
          color: Colors.transparent,
          shape: isMobile
              ? const RoundedRectangleBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white, width: 1.8),
                ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, layoutConstraints) {
              if (layoutConstraints.maxWidth < 120 || layoutConstraints.maxHeight < 140) {
                return const SizedBox.shrink();
              }
              return Column(
                mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rich Gradient Hero Header with subtle geometric ambient design
              AnnotatedRegion<SystemUiOverlayStyle>(
                value: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
                child: ClipRRect(
                  borderRadius: isMobile
                      ? BorderRadius.zero
                      : const BorderRadius.vertical(top: Radius.circular(18)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: resolvedGradient),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _ModalHeaderPatternPainter(),
                            ),
                          ),
                        ),
                        const Positioned.fill(
                          child: GlossySheenOverlay(
                            heightFraction: 0.48,
                            opacity: 0.24,
                          ),
                        ),
                        Padding(
                          padding: isMobile
                              ? EdgeInsets.fromLTRB(14, topPadding, 12, 0)
                              : EdgeInsets.fromLTRB(22, 18 + topPadding, 16, 18),
                          child: SizedBox(
                            height: isMobile ? 60 : null,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Glossy Glassmorphic Icon Pod
                                if (icon != null)
                                  icon!
                                else if (iconData != null)
                                  Container(
                                    width: isMobile ? 36 : 40,
                                    height: isMobile ? 36 : 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white.withAlpha(88),
                                          Colors.white.withAlpha(34),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: Colors.white.withAlpha(115),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(32),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(iconData, color: Colors.white, size: isMobile ? 20 : 22),
                                  ),
                                if (icon != null || iconData != null) SizedBox(width: isMobile ? 10 : 14),

                                // Title & Subtitle in crisp white
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        title,
                                        style: TextStyle(
                                          fontFamily: AppTypography.fontHeading,
                                          fontSize: isMobile ? 15.5 : 16.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: -0.2,
                                          shadows: const [
                                            Shadow(
                                              color: Color(0x527C2D12),
                                              blurRadius: 5,
                                              offset: Offset(0, 1.2),
                                            ),
                                          ],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          subtitle!,
                                          style: TextStyle(
                                            fontFamily: AppTypography.fontHeading,
                                            fontSize: isMobile ? 11 : 11.5,
                                            color: Colors.white.withAlpha(242),
                                            height: 1.25,
                                            shadows: const [
                                              Shadow(
                                                color: Color(0x427C2D12),
                                                blurRadius: 4,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          maxLines: isMobile ? 1 : 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                // Trailing widget or badge
                                if (headerTrailing != null) ...[
                                  const SizedBox(width: 8),
                                  headerTrailing!,
                                ],

                                // Glossy Circular Glass Close Button
                                if (showCloseButton) ...[
                                  const SizedBox(width: 8),
                                  Material(
                                    color: Colors.transparent,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      hoverColor: Colors.white.withAlpha(72),
                                      onTap: onClose ?? () => Navigator.of(context).pop(),
                                      child: Container(
                                        width: isMobile ? 34 : 32,
                                        height: isMobile ? 34 : 32,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.white.withAlpha(72),
                                              Colors.white.withAlpha(28),
                                            ],
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withAlpha(110),
                                            width: 1.1,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: isMobile ? 19 : 17,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Body Content with subtle executive ambient backdrop
              if (scrollable)
                isMobile
                    ? Expanded(
                        child: _buildBodyBackdrop(
                          accentColor: effectiveGradientColors.first,
                          child: SingleChildScrollView(
                            padding: effectiveContentPadding,
                            child: child,
                          ),
                        ),
                      )
                    : Flexible(
                        child: _buildBodyBackdrop(
                          accentColor: effectiveGradientColors.first,
                          child: SingleChildScrollView(
                            padding: effectiveContentPadding,
                            child: child,
                          ),
                        ),
                      )
              else
                isMobile
                    ? Expanded(
                        child: _buildBodyBackdrop(
                          accentColor: effectiveGradientColors.first,
                          child: Padding(
                            padding: effectiveContentPadding,
                            child: child,
                          ),
                        ),
                      )
                    : Flexible(
                        child: _buildBodyBackdrop(
                          accentColor: effectiveGradientColors.first,
                          child: Padding(
                            padding: effectiveContentPadding,
                            child: child,
                          ),
                        ),
                      ),

              // Footer Section
              if (hasFooter) ...[
                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                Theme(
                  data: Theme.of(context).copyWith(
                    elevatedButtonTheme: ElevatedButtonThemeData(
                      style: primaryButtonStyle(),
                    ),
                    outlinedButtonTheme: OutlinedButtonThemeData(
                      style: secondaryButtonStyle(),
                    ),
                  ),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 16 : 22,
                      isMobile ? 12 : 14,
                      isMobile ? 16 : 22,
                      (isMobile ? 12 : 14) + bottomPadding,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FD)],
                      ),
                      borderRadius: isMobile
                          ? BorderRadius.zero
                          : const BorderRadius.only(
                              bottomLeft: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                            ),
                    ),
                    child: isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (effectiveFooterLeft != null) ...[
                                effectiveFooterLeft,
                                const SizedBox(height: 10),
                              ],
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                alignment: WrapAlignment.end,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: effectiveActions ?? [],
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (effectiveFooterLeft != null)
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: 1.0,
                                    child: effectiveFooterLeft,
                                  ),
                                )
                              else
                                const SizedBox.shrink(),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.end,
                                  children: effectiveActions ?? [],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          );
            },
          ),
        ),
      ),
    );

    if (isMobile) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        sized: false,
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: dialogWidget,
      );
    }
    return dialogWidget;
  }

  static Widget _buildBodyBackdrop({
    required Color accentColor,
    required Widget child,
  }) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ModalBodyBackdropPainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _ModalHeaderPatternPainter extends CustomPainter {
  const _ModalHeaderPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft radiant glow orb behind the leading icon pod
    final leftGlowRect = Rect.fromCenter(
      center: Offset(44, h * 0.48),
      width: 140,
      height: 120,
    );
    canvas.drawOval(
      leftGlowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha(56),
            Colors.white.withAlpha(0),
          ],
        ).createShader(leftGlowRect),
    );

    // 2. Diagonal sweeping glossy silk light beams
    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withAlpha(34),
          Colors.white.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final beam1 = Path()
      ..moveTo(w * 0.48, 0)
      ..lineTo(w * 0.64, 0)
      ..lineTo(w * 0.42, h)
      ..lineTo(w * 0.28, h)
      ..close();
    canvas.drawPath(beam1, beamPaint);

    final beam2 = Path()
      ..moveTo(w * 0.69, 0)
      ..lineTo(w * 0.77, 0)
      ..lineTo(w * 0.56, h)
      ..lineTo(w * 0.49, h)
      ..close();
    canvas.drawPath(
      beam2,
      Paint()..color = Colors.white.withAlpha(18),
    );

    // 3. Layered translucent glass orbs & concentric rings on the right
    canvas.drawCircle(
      Offset(w * 0.90, h * 0.14),
      52,
      Paint()..color = Colors.white.withAlpha(26),
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.96),
      38,
      Paint()..color = Colors.white.withAlpha(18),
    );
    canvas.drawCircle(
      Offset(w * 0.92, h * 0.72),
      60,
      Paint()
        ..color = Colors.white.withAlpha(42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.drawCircle(
      Offset(w * 0.92, h * 0.72),
      42,
      Paint()
        ..color = Colors.white.withAlpha(26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 4. Delicate 4-point sparkle stars
    _drawSparkle(canvas, Offset(w * 0.74, h * 0.26), 5.5, 0.65);
    _drawSparkle(canvas, Offset(w * 0.84, h * 0.58), 4.0, 0.50);
    _drawSparkle(canvas, Offset(w * 0.62, h * 0.72), 3.2, 0.40);

    // 5. Crisp bottom glass highlight rim
    canvas.drawLine(
      Offset(0, h - 0.8),
      Offset(w, h - 0.8),
      Paint()
        ..color = Colors.white.withAlpha(78)
        ..strokeWidth = 1.2,
    );
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, double alpha) {
    final inner = r * 0.28;
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + inner, c.dy - inner)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + inner, c.dy + inner)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - inner, c.dy + inner)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - inner, c.dy - inner)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.white.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(covariant _ModalHeaderPatternPainter oldDelegate) => false;
}

class _ModalBodyBackdropPainter extends CustomPainter {
  const _ModalBodyBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Crisp, clean architectural dot-matrix accent (no muddy gradients)
    final dotPaint = Paint()
      ..color = const Color(0xFF94A3B8).withAlpha(22)
      ..style = PaintingStyle.fill;
    const spacing = 14.0;
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 6; col++) {
        final x = size.width - 18 - (col * spacing);
        final y = 16.0 + (row * spacing);
        if (x > 0 && y < size.height) {
          canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ModalBodyBackdropPainter oldDelegate) => false;
}
