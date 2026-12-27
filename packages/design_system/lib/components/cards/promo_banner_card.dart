import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import 'app_promo_card.dart';

/// Promotional Banner for Daily Challenge, Fortune Wheel, Refer & Earn, and Score Card.
/// Powered by the unified [AppPromoCard] engine.
class PromoBannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String ctaLabel;
  final Widget leadingIllustration;
  final Gradient gradient;
  final VoidCallback onCtaPressed;
  final Widget? badge;
  final Color ctaColor;
  final Color ctaTextColor;
  final IconData? watermarkIcon;
  final IconData? ctaIcon;
  final double borderRadius;

  const PromoBannerCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.leadingIllustration,
    required this.gradient,
    required this.onCtaPressed,
    this.badge,
    this.ctaColor = AppColors.brandYellow,
    this.ctaTextColor = AppColors.textPrimary,
    this.watermarkIcon,
    this.ctaIcon = Icons.arrow_forward_rounded,
    this.borderRadius = 22,
  });

  factory PromoBannerCard.dailyChallenge({
    required VoidCallback onPlay,
    String duration = '5 min',
    String subtitle = '10 questions • Earn 50 coins',
  }) {
    final card = AppPromoCard.dailyChallenge(
      onPlay: onPlay,
      duration: duration,
      subtitle: subtitle,
    );
    return PromoBannerCard(
      title: card.title,
      subtitle: card.subtitle,
      ctaLabel: card.ctaLabel,
      leadingIllustration: card.leading!,
      gradient: card.gradient,
      onCtaPressed: onPlay,
      badge: card.badge,
      ctaColor: card.ctaColor,
      ctaTextColor: card.ctaTextColor,
      watermarkIcon: card.watermarkIcon ?? Icons.assignment_rounded,
      ctaIcon: card.ctaIcon,
      borderRadius: card.borderRadius,
    );
  }

  factory PromoBannerCard.fortuneWheel({
    required VoidCallback onSpin,
    String badgeText = 'Free Spin',
    String subtitle = 'Spin daily & win up to 500 coins',
  }) {
    final card = AppPromoCard.fortuneWheel(
      onSpin: onSpin,
      badgeText: badgeText,
      subtitle: subtitle,
    );
    return PromoBannerCard(
      title: card.title,
      subtitle: card.subtitle,
      ctaLabel: card.ctaLabel,
      leadingIllustration: card.leading!,
      gradient: card.gradient,
      onCtaPressed: onSpin,
      badge: card.badge,
      ctaColor: card.ctaColor,
      ctaTextColor: card.ctaTextColor,
      watermarkIcon: card.watermarkIcon,
      ctaIcon: card.ctaIcon,
      borderRadius: card.borderRadius,
    );
  }

  factory PromoBannerCard.referAndEarn({
    required VoidCallback onRefer,
    String badgeText = 'Bonus Coins',
    String subtitle = 'Invite friends & earn instant coins',
  }) {
    final card = AppPromoCard.referAndEarn(
      onRefer: onRefer,
      badgeText: badgeText,
      subtitle: subtitle,
    );
    return PromoBannerCard(
      title: card.title,
      subtitle: card.subtitle,
      ctaLabel: card.ctaLabel,
      leadingIllustration: card.leading!,
      gradient: card.gradient,
      onCtaPressed: onRefer,
      badge: card.badge,
      ctaColor: card.ctaColor,
      ctaTextColor: card.ctaTextColor,
      watermarkIcon: card.watermarkIcon,
      ctaIcon: card.ctaIcon,
      borderRadius: card.borderRadius,
    );
  }

  factory PromoBannerCard.scoreCard({
    required VoidCallback onDownload,
    String badgeText = 'HD PNG',
    String subtitle = 'Preview & download your score card',
  }) {
    final card = AppPromoCard.scoreCard(
      onDownload: onDownload,
      badgeText: badgeText,
      subtitle: subtitle,
    );
    return PromoBannerCard(
      title: card.title,
      subtitle: card.subtitle,
      ctaLabel: card.ctaLabel,
      leadingIllustration: card.leading!,
      gradient: card.gradient,
      onCtaPressed: onDownload,
      badge: card.badge,
      ctaColor: card.ctaColor,
      ctaTextColor: card.ctaTextColor,
      watermarkIcon: card.watermarkIcon,
      ctaIcon: card.ctaIcon,
      borderRadius: card.borderRadius,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPromoCard(
      title: title,
      subtitle: subtitle,
      ctaLabel: ctaLabel.replaceAll(' →', '').replaceAll('→', ''),
      onCtaPressed: onCtaPressed,
      leading: leadingIllustration,
      gradient: gradient,
      badge: badge,
      ctaColor: ctaColor,
      ctaTextColor: ctaTextColor,
      watermarkIcon: watermarkIcon,
      ctaIcon: ctaIcon,
      borderRadius: borderRadius,
    );
  }
}
