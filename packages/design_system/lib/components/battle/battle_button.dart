import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/radii.dart';
import '../buttons/app_button.dart';

/// Primary Battle Action Button
/// Standardized through Rankearn centralized AppButton (variant: primary)
class BattlePrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const BattlePrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height = 48.0,
    this.borderRadius = AppRadii.borderMd,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.primary,
      size: AppButtonSize.large,
      glossy: true,
      isLoading: isLoading,
      disabled: !isEnabled,
      fullWidth: width == null,
      width: width,
      height: height,
      borderRadius: borderRadius,
      leadingIcon: icon != null
          ? Icon(icon, color: AppColors.textOnPrimary, size: 20)
          : null,
    );
  }
}

/// Secondary Battle Action Button (Outlined or Soft Tinted)
/// Standardized through Rankearn centralized AppButton (variant: outlined / secondary)
class BattleSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isSoftTint;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const BattleSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isSoftTint = false,
    this.width,
    this.height = 48.0,
    this.borderRadius = AppRadii.borderMd,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isSoftTint ? const Color(0xFF047857) : AppColors.brandPrimary;
    final radius = borderRadius ?? AppRadii.borderMd;

    if (isSoftTint) {
      return Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Container(
            width: width ?? double.infinity,
            height: height ?? 48.0,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
              ),
              borderRadius: radius,
              border: Border.all(
                color: const Color(0xFF16A34A).withValues(alpha: 0.34),
                width: 1.4,
              ),
              boxShadow: AppGlossyShadows.accentedCard(
                const Color(0xFF16A34A),
              ),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.42,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: fg, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AppButton(
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.outlined,
      size: AppButtonSize.large,
      backgroundColor: Colors.white,
      foregroundColor: fg,
      borderColor: AppColors.brandPrimary,
      fullWidth: width == null,
      width: width,
      height: height,
      borderRadius: radius,
      leadingIcon: icon != null ? Icon(icon, color: fg, size: 20) : null,
    );
  }
}
