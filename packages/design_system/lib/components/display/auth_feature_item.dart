import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Reusable educational feature bullet for the Authentication Hero section
class AuthFeatureItem extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String description;
  final Color? titleColor;
  final Color? descriptionColor;

  const AuthFeatureItem({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.description,
    this.titleColor,
    this.descriptionColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Glossy 3D Squircle Icon Pod
        GlossyIconPod(
          icon: icon,
          color: iconBgColor,
          size: 40,
          iconSize: 20,
          radius: 12,
        ),
        const SizedBox(width: 12),

        // Text content
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: titleColor ?? iconBgColor,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTypography.authSubtitle.copyWith(
                  color: descriptionColor ?? AppGlossyColors.navyBody,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
