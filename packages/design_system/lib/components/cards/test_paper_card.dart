import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final accent = isFree ? const Color(0xFF16A34A) : const Color(0xFFD97706);

    return ThemedCardBackground(
      accentColor: accent,
      showWatermark: false,
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: isFree ? -8 : -6,
            right: -6,
            width: isMobile ? 120 : 150,
            height: 92,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.78,
                child: CustomPaint(
                  painter: isFree
                      ? FreeTestCardDecorationPainter(isMobile: true)
                      : const CoinsTestCardDecorationPainter(
                          isMobile: true,
                          customStackY: 18,
                        ),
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
                  Container(
                    width: isMobile ? 48 : 54,
                    height: isMobile ? 48 : 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.14),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isFree ? Icons.calculate_rounded : Icons.science_rounded,
                      color: accent,
                      size: isMobile ? 25 : 28,
                    ),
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
                            color: const Color(0xFF0F172A),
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
                              bgColor: accent.withValues(alpha: 0.14),
                              fgColor: accent,
                              iconColor: accent,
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
                                bgColor: accent.withValues(alpha: 0.14),
                                fgColor: accent,
                                iconColor: accent,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Bottom White Strip: 3 Two-Line Stats + Gradient Attempt Button
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 10 : 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A0F172A),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _buildTwoLineStat(
                            Icons.assignment_outlined,
                            '$totalQuestions Qs',
                            isMobile ? 'Questions' : 'Total Questions',
                            accent,
                          ),
                          _buildTwoLineStat(
                            Icons.timer_outlined,
                            '$durationMinutes mins',
                            isMobile ? 'Duration' : 'Time Duration',
                            accent,
                          ),
                          _buildTwoLineStat(
                            Icons.trending_up_rounded,
                            '-${negativeMarking % 1 == 0 ? negativeMarking.toInt() : negativeMarking} Neg',
                            isMobile ? 'Negative' : 'Negative Marking',
                            accent,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 12 : 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isFree
                              ? const [Color(0xFF22C55E), Color(0xFF15803D)]
                              : const [Color(0xFFFBBF24), Color(0xFFD97706)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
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
                            ),
                          ),
                        ],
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
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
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
    Color accent,
  ) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: accent),
          const SizedBox(width: 5),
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
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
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
