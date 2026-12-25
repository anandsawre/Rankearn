import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Soft glossy porcelain security notice at the bottom of the auth card
class AuthSecurityNotice extends StatelessWidget {
  final double? verticalPadding;
  final String title;
  final String description;
  final Color iconColor;

  const AuthSecurityNotice({
    super.key,
    this.verticalPadding,
    this.title = 'Authorized Access Only',
    this.description =
        'This area is protected by Rankearn multi-factor authentication. All activity is secured & encrypted.',
    this.iconColor = const Color(0xFF00B96B),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 14,
        accent: iconColor,
        borderWidth: 1.4,
        topAlpha: 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.45, opacity: 0.32),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: verticalPadding ?? 9,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Glossy Shield Icon Pod
                  GlossyIconPod(
                    icon: Icons.security_rounded,
                    color: iconColor,
                    size: 34,
                    iconSize: 18,
                    radius: 10,
                    showShadow: false,
                  ),
                  const SizedBox(width: 10),

                  // Title & Description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTypography.cardHeading.copyWith(
                            fontSize: 11.5,
                            height: 1.15,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                        const SizedBox(height: 1.5),
                        Text(
                          description,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 9.5,
                            height: 1.25,
                            color: AppGlossyColors.navyBody,
                          ),
                          maxLines: 2,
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
    );
  }
}
