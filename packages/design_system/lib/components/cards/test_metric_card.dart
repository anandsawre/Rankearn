import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import 'app_metric_card.dart';

/// TestMetricCard matching the 4 statistics cards in the Home & Tests screens.
/// Powered by the unified [AppMetricCard] engine with glossy porcelain styling.
class TestMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final bool showChevron;

  const TestMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.backgroundColor,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppMetricCard(
      icon: icon,
      iconColor: Colors.white,
      iconBgColor: accentColor,
      iconGradient: AppGlossyGradients.glossyFromColor(accentColor),
      iconBorderRadius: BorderRadius.circular(12),
      iconShadow: AppGlossyShadows.glow(accentColor, blur: 8, dy: 3),
      label: label,
      value: value,
      backgroundColor: backgroundColor,
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      showChevron: showChevron,
      watermarkIcon: icon,
      showDecorativeBackground: true,
      useGlossyPorcelain: true,
      maxLabelLines: 2,
      labelStyle: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        color: AppGlossyColors.navyBody,
        height: 1.15,
      ),
      valueStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: AppGlossyColors.navyHeading,
        letterSpacing: -0.3,
      ),
    );
  }
}
