import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import 'themed_card_background.dart';
import 'test_card_decoration_painters.dart';

/// Reusable Test Paper Card used in Tests tab (Recommended Tests)
/// and Test Papers List screen (Free & Paid / Coins cards).
class TestPaperCard extends StatelessWidget {
  final String title;
  final String testMode;
  final String? categoryLabel;
  final int totalQuestions;
  final int durationMinutes;
  final double negativeMarking;
  final bool isFree;
  final int unlockPriceCoins;
  final VoidCallback onTap;

  const TestPaperCard({
    super.key,
    required this.title,
    required this.testMode,
    this.categoryLabel,
    required this.totalQuestions,
    required this.durationMinutes,
    this.negativeMarking = 0.0,
    required this.isFree,
    this.unlockPriceCoins = 0,
    required this.onTap,
  });

  IconData _resolveSubjectIcon() {
    final hint = '${categoryLabel ?? ''} $title'.toLowerCase();
    if (hint.contains('math') || hint.contains('quant') || hint.contains('algebra') || hint.contains('calc')) {
      return Icons.calculate_rounded;
    }
    if (hint.contains('science') ||
        hint.contains('physic') ||
        hint.contains('chem') ||
        hint.contains('bio') ||
        hint.contains('light')) {
      return Icons.science_rounded;
    }
    if (hint.contains('english') || hint.contains('grammar') || hint.contains('vocab') || hint.contains('hindi')) {
      return Icons.menu_book_rounded;
    }
    if (hint.contains('history') || hint.contains('polity') || hint.contains('gk') || hint.contains('geo')) {
      return Icons.public_rounded;
    }
    if (hint.contains('reason') || hint.contains('logic')) {
      return Icons.psychology_rounded;
    }
    return isFree ? Icons.assignment_rounded : Icons.workspace_premium_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final accent = isFree ? const Color(0xFF16A34A) : const Color(0xFFD97706);
    final hasNegative = negativeMarking > 0;
    final negLabel = hasNegative
        ? '-${negativeMarking % 1 == 0 ? negativeMarking.toInt() : negativeMarking} Neg'
        : 'No Neg';
    final durationLabel = isMobile ? '$durationMinutes min' : '$durationMinutes mins';

    return ThemedCardBackground(
      accentColor: accent,
      showWatermark: false,
      showSheen: true,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 2.0),
      boxShadow: AppGlossyShadows.accentedCard(accent),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: isFree ? -12 : -8,
            right: -6,
            width: isMobile ? 120 : 150,
            height: 92,
            child: IgnorePointer(
              child: CustomPaint(
                painter: isFree
                    ? const FreeTestCardDecorationPainter(
                        isMobile: true,
                        drawBackground: false,
                      )
                    : const CoinsTestCardDecorationPainter(
                        isMobile: true,
                        customStackY: 24,
                        drawBackground: false,
                      ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Section: Icon Pod + Title + Mode, Price & Category Pills
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GlossyIconPod(
                    icon: _resolveSubjectIcon(),
                    gradient: isFree
                        ? AppGlossyGradients.emerald
                        : AppGlossyGradients.amber,
                    color: accent,
                    size: isMobile ? 48 : 54,
                    iconSize: isMobile ? 25 : 28,
                    radius: 15,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isMobile ? 17 : 19,
                            fontWeight: FontWeight.w900,
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildPill(
                              icon: Icons.layers_rounded,
                              label: testMode.toUpperCase(),
                              bgColor: const Color(0xFFEFF6FF),
                              fgColor: const Color(0xFF1D4ED8),
                              iconColor: const Color(0xFF2563EB),
                            ),
                            _buildPill(
                              icon: isFree
                                  ? Icons.card_giftcard_rounded
                                  : Icons.monetization_on_rounded,
                              label: isFree
                                  ? '100% Free'
                                  : '$unlockPriceCoins Coins',
                              bgColor: isFree
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEF3C7),
                              fgColor: isFree
                                  ? const Color(0xFF166534)
                                  : const Color(0xFF92400E),
                              iconColor: accent,
                            ),
                            if ((categoryLabel ?? '').isNotEmpty)
                              _buildPill(
                                icon: Icons.school_rounded,
                                label: categoryLabel!,
                                bgColor: const Color(0xFFF5F3FF),
                                fgColor: const Color(0xFF6D28D9),
                                iconColor: const Color(0xFF7C3AED),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Bottom White Strip: 3 Two-Line Stats + Subtle Dividers + Gradient Attempt Button
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 10 : 12,
                  vertical: 9,
                ),
                decoration: AppGlossyDecorations.porcelainCard(
                  radius: 14,
                  accent: accent,
                  borderWidth: 1.3,
                  topAlpha: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildTwoLineStat(
                            Icons.assignment_rounded,
                            '$totalQuestions Qs',
                            isMobile ? 'Questions' : 'Total Questions',
                            accent,
                            compact: isMobile,
                          ),
                          _buildStatDivider(accent, compact: isMobile),
                          _buildTwoLineStat(
                            Icons.timer_rounded,
                            durationLabel,
                            isMobile ? 'Duration' : 'Time Duration',
                            accent,
                            compact: isMobile,
                          ),
                          _buildStatDivider(accent, compact: isMobile),
                          _buildTwoLineStat(
                            hasNegative
                                ? Icons.trending_down_rounded
                                : Icons.verified_rounded,
                            negLabel,
                            isMobile ? 'Negative' : 'Negative Marking',
                            accent,
                            compact: isMobile,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isMobile ? 6 : 8),
                    Container(
                      decoration: AppGlossyDecorations.glossyButton(
                        color: accent,
                        gradient: isFree
                            ? AppGlossyGradients.emerald
                            : AppGlossyGradients.amber,
                        radius: 12,
                        blur: 8,
                        dy: 3,
                        borderOpacity: 0.62,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Stack(
                          children: [
                            const Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.48,
                                opacity: 0.34,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 10 : 16,
                                vertical: 9,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isFree
                                        ? Icons.play_arrow_rounded
                                        : Icons.lock_open_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Attempt',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x330F172A),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider(Color accent, {bool compact = false}) {
    return Container(
      width: 1,
      height: compact ? 30 : 26,
      margin: EdgeInsets.symmetric(horizontal: compact ? 4 : 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.0),
            accent.withValues(alpha: 0.22),
            accent.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color fgColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.90),
            bgColor,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: fgColor.withValues(alpha: 0.22),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoLineStat(
    IconData icon,
    String value,
    String subtitle,
    Color accent, {
    bool compact = false,
  }) {
    if (compact) {
      return Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12, color: accent),
                  const SizedBox(width: 2.5),
                  Text(
                    value,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppGlossyColors.navyHeading,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 1.5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subtitle,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 8.8,
                  fontWeight: FontWeight.w600,
                  color: AppGlossyColors.navyBody,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.95),
                  accent.withValues(alpha: 0.14),
                ],
              ),
              border: Border.all(
                color: accent.withValues(alpha: 0.18),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 14.5, color: accent),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: AppGlossyColors.navyHeading,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
