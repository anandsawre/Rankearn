import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';
import '../display/google_logo.dart';

enum SocialAuthType { google, phone }

/// Rankearn Glossy Porcelain Social Authentication Button (Google / Phone)
class SocialAuthButton extends StatelessWidget {
  final SocialAuthType type;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool showChevron;
  final String? label;

  const SocialAuthButton({
    super.key,
    required this.type,
    required this.onPressed,
    this.isLoading = false,
    this.showChevron = false,
    this.label,
  });

  factory SocialAuthButton.google({
    Key? key,
    required VoidCallback? onPressed,
    bool isLoading = false,
    bool showChevron = false,
    String? label,
  }) {
    return SocialAuthButton(
      key: key,
      type: SocialAuthType.google,
      onPressed: onPressed,
      isLoading: isLoading,
      showChevron: showChevron,
      label: label,
    );
  }

  factory SocialAuthButton.phone({
    Key? key,
    required VoidCallback? onPressed,
    bool isLoading = false,
    bool showChevron = false,
    String? label,
  }) {
    return SocialAuthButton(
      key: key,
      type: SocialAuthType.phone,
      onPressed: onPressed,
      isLoading: isLoading,
      showChevron: showChevron,
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGoogle = type == SocialAuthType.google;
    final displayLabel =
        label ?? (isGoogle ? 'Continue with Google' : 'Continue with Phone');

    return Container(
      height: 44,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppGlossyColors.divider, width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10182258),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppGlossyColors.navyHeading,
                      ),
                    ),
                  )
                else if (isGoogle)
                  const GoogleLogo(size: 19)
                else
                  const GlossyIconPod(
                    icon: Icons.phone_rounded,
                    gradient: AppGlossyGradients.blue,
                    color: Color(0xFF0677E8),
                    size: 22,
                    iconSize: 13,
                    circle: true,
                    showShadow: false,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    displayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppGlossyColors.navyHeading,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
