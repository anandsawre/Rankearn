import 'package:flutter/material.dart';
import '../display/wave_background.dart';
import '../../tokens/glossy_theme.dart';

class ExamCategoryPalette {
  final Color waveLight;
  final Color waveDark;
  final Color border;
  final Color accent;
  final Color pillBg;
  final Color pillFg;
  final Color ctaStart;
  final Color ctaEnd;
  final Color ctaFg;

  const ExamCategoryPalette({
    required this.waveLight,
    required this.waveDark,
    required this.border,
    required this.accent,
    required this.pillBg,
    required this.pillFg,
    required this.ctaStart,
    required this.ctaEnd,
    this.ctaFg = Colors.white,
  });

  static const List<ExamCategoryPalette> defaultPalettes = [
    // 0: Golden Yellow (All Exams)
    ExamCategoryPalette(
      waveLight: Color(0xFFFEF08A),
      waveDark: Color(0xFFFACC15),
      border: Color(0xFFFDE047),
      accent: Color(0xFFF59E0B),
      pillBg: Color(0xFFFEF08A),
      pillFg: Color(0xFF713F12),
      ctaStart: Color(0xFFFDE047),
      ctaEnd: Color(0xFFF59E0B),
      ctaFg: Color(0xFF4E2305),
    ),
    // 1: Emerald Green (Railway / Target)
    ExamCategoryPalette(
      waveLight: Color(0xFFBBF7D0),
      waveDark: Color(0xFF22C55E),
      border: Color(0xFF86EFAC),
      accent: Color(0xFF16A34A),
      pillBg: Color(0xFFDCFCE7),
      pillFg: Color(0xFF166534),
      ctaStart: Color(0xFF22C55E),
      ctaEnd: Color(0xFF15803D),
    ),
    // 2: Indigo
    ExamCategoryPalette(
      waveLight: Color(0xFFC7D2FE),
      waveDark: Color(0xFF6366F1),
      border: Color(0xFFA5B4FC),
      accent: Color(0xFF4F46E5),
      pillBg: Color(0xFFE0E7FF),
      pillFg: Color(0xFF3730A3),
      ctaStart: Color(0xFF6366F1),
      ctaEnd: Color(0xFF4338CA),
    ),
    // 3: Purple
    ExamCategoryPalette(
      waveLight: Color(0xFFE9D5FF),
      waveDark: Color(0xFFA855F7),
      border: Color(0xFFD8B4FE),
      accent: Color(0xFF7C3AED),
      pillBg: Color(0xFFF3E8FF),
      pillFg: Color(0xFF6B21A8),
      ctaStart: Color(0xFF9333EA),
      ctaEnd: Color(0xFF6D28D9),
    ),
    // 4: Rose
    ExamCategoryPalette(
      waveLight: Color(0xFFFECDD3),
      waveDark: Color(0xFFF43F5E),
      border: Color(0xFFFDA4AF),
      accent: Color(0xFFE11D48),
      pillBg: Color(0xFFFFE4E6),
      pillFg: Color(0xFF9F1239),
      ctaStart: Color(0xFFF43F5E),
      ctaEnd: Color(0xFFBE123C),
    ),
    // 5: Cyan
    ExamCategoryPalette(
      waveLight: Color(0xFFA5F3FC),
      waveDark: Color(0xFF06B6D4),
      border: Color(0xFF67E8F9),
      accent: Color(0xFF0891B2),
      pillBg: Color(0xFFCFFAFE),
      pillFg: Color(0xFF155E75),
      ctaStart: Color(0xFF06B6D4),
      ctaEnd: Color(0xFF0E7490),
    ),
    // 6: Orange
    ExamCategoryPalette(
      waveLight: Color(0xFFFED7AA),
      waveDark: Color(0xFFF97316),
      border: Color(0xFFFDBA74),
      accent: Color(0xFFEA580C),
      pillBg: Color(0xFFFFEDD5),
      pillFg: Color(0xFF9A3412),
      ctaStart: Color(0xFFF97316),
      ctaEnd: Color(0xFFC2410C),
    ),
    // 7: Teal
    ExamCategoryPalette(
      waveLight: Color(0xFF99F6E4),
      waveDark: Color(0xFF14B8A6),
      border: Color(0xFF5EEAD4),
      accent: Color(0xFF0D9488),
      pillBg: Color(0xFFCCFBF1),
      pillFg: Color(0xFF115E59),
      ctaStart: Color(0xFF14B8A6),
      ctaEnd: Color(0xFF0F766E),
    ),
  ];

  static ExamCategoryPalette forIndex(int index) {
    return defaultPalettes[index % defaultPalettes.length];
  }
}

class ExamStatItem {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const ExamStatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });
}

class ExamFeatureTile {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String label;

  const ExamFeatureTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.label,
  });
}

/// Rich Exam Category Showcase Card matching the Rankearn Explore by Exam design.
class ExamCategoryCard extends StatelessWidget {
  final int index;
  final String id;
  final String name;
  final String badgeText;
  final String? description;
  final IconData? icon;
  final String? illustrationAssetPath;
  final List<ExamStatItem>? stats;
  final List<ExamFeatureTile>? features;
  final String? ctaLabel;
  final bool isSelected;
  final VoidCallback onTap;
  final double? width;

  const ExamCategoryCard({
    super.key,
    required this.index,
    required this.id,
    required this.name,
    required this.badgeText,
    this.description,
    this.icon,
    this.illustrationAssetPath,
    this.stats,
    this.features,
    this.ctaLabel,
    this.isSelected = false,
    required this.onTap,
    this.width,
  });

  static IconData resolveIcon(String name, String id) {
    final lower = ('$name $id').toLowerCase();
    if (id == 'all') return Icons.layers_rounded;
    if (lower.contains('bpsc') ||
        lower.contains('state pcs') ||
        lower.contains('civil') ||
        lower.contains('pcs')) {
      return Icons.account_balance_rounded;
    }
    if (lower.contains('upsc') ||
        lower.contains('ias') ||
        lower.contains('ips')) {
      return Icons.military_tech_rounded;
    }
    if (lower.contains('ssc') ||
        lower.contains('cgl') ||
        lower.contains('chsl') ||
        lower.contains('mts')) {
      return Icons.assignment_rounded;
    }
    if (lower.contains('railway') ||
        lower.contains('rrb') ||
        lower.contains('ntpc') ||
        lower.contains('technician')) {
      return Icons.directions_transit_rounded;
    }
    if (lower.contains('bank') ||
        lower.contains('ibps') ||
        lower.contains('sbi')) {
      return Icons.savings_rounded;
    }
    if (lower.contains('police') ||
        lower.contains('defence') ||
        lower.contains('nda') ||
        lower.contains('cds')) {
      return Icons.shield_rounded;
    }
    if (lower.contains('neet') ||
        lower.contains('jee') ||
        lower.contains('gate')) {
      return Icons.science_rounded;
    }
    if (lower.contains('teach') ||
        lower.contains('ctet') ||
        lower.contains('tet')) {
      return Icons.menu_book_rounded;
    }
    return Icons.school_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final palette = ExamCategoryPalette.forIndex(index);
    final iconData = icon ?? resolveIcon(name, id);
    final cardWidth = width ?? 336.0;

    final effectiveDesc = description ??
        (id == 'all'
            ? 'Practice, learn and compete across all available competitive exams.'
            : 'Targeted practice, previous year papers and mock tests for $name exam.');

    final effectiveStats = stats ??
        [
          ExamStatItem(
            icon: Icons.assignment_turned_in_rounded,
            iconColor: palette.accent,
            value: id == 'all' ? '10,000+' : '1,250+',
            label: 'Tests',
          ),
          ExamStatItem(
            icon: Icons.layers_rounded,
            iconColor: const Color(0xFF16A34A),
            value: id == 'all' ? '50+' : '5,000+',
            label: id == 'all' ? 'Exams' : 'Questions',
          ),
          ExamStatItem(
            icon: id == 'all' ? Icons.help_rounded : Icons.bar_chart_rounded,
            iconColor: id == 'all'
                ? const Color(0xFFF59E0B)
                : const Color(0xFF16A34A),
            value: id == 'all' ? '5 Lakh+' : '100%',
            label: id == 'all' ? 'Questions' : 'Exam Focused',
          ),
        ];

    final effectiveFeatures = features ??
        const [
          ExamFeatureTile(
            icon: Icons.track_changes_rounded,
            iconColor: Color(0xFFEF4444),
            bgColor: Color(0xFFFFF7ED),
            label: 'Mock\nTest',
          ),
          ExamFeatureTile(
            icon: Icons.layers_rounded,
            iconColor: Color(0xFF0284C7),
            bgColor: Color(0xFFF0F9FF),
            label: 'Sectional\nTest',
          ),
          ExamFeatureTile(
            icon: Icons.description_rounded,
            iconColor: Color(0xFF7C3AED),
            bgColor: Color(0xFFF5F3FF),
            label: 'PYQ\nPapers',
          ),
          ExamFeatureTile(
            icon: Icons.sports_kabaddi_rounded,
            iconColor: Color(0xFFF59E0B),
            bgColor: Color(0xFFFFFBEB),
            label: 'Quiz\nBattle',
          ),
        ];

    return Container(
      width: cardWidth,
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(palette.waveDark, topAlpha: 22),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSelected ? palette.accent : Colors.white,
          width: isSelected ? 2.2 : 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.waveDark.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
          const BoxShadow(
            color: Color(0x0F182258),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: WaveBackground(
                    primaryColor: palette.waveDark,
                    secondaryColor: palette.accent,
                    accentColor: palette.waveLight,
                    intensity: 1.35,
                  ),
                ),
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.40, opacity: 0.34),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Header + 3D Illustration
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GlossyIconPod(
                                      icon: iconData,
                                      gradient: AppGlossyGradients.glossyFromColor(
                                        palette.accent,
                                      ),
                                      color: palette.accent,
                                      size: 42,
                                      iconSize: 22,
                                      radius: 13,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              color: AppGlossyColors.navyHeading,
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.white.withValues(
                                                    alpha: 0.90,
                                                  ),
                                                  palette.pillBg,
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: palette.accent
                                                    .withValues(alpha: 0.24),
                                                width: 1.0,
                                              ),
                                            ),
                                            child: Text(
                                              badgeText,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: palette.pillFg,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  effectiveDesc,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppGlossyColors.navyBody,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildIllustration(palette, iconData),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 2. Glossy Frosted Stats Band
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        decoration: AppGlossyDecorations.porcelainCard(
                          radius: 14,
                          borderWidth: 1.5,
                        ),
                        child: Row(
                          children: effectiveStats.take(3).map((s) {
                            return Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  GlossyIconPod(
                                    icon: s.icon,
                                    color: s.iconColor,
                                    size: 27,
                                    iconSize: 14,
                                    circle: true,
                                    showShadow: false,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          s.value,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: AppGlossyColors.navyHeading,
                                          ),
                                        ),
                                        Text(
                                          s.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 9.5,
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
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 3. 4 Mini Feature Tiles
                      Row(
                        children: List.generate(effectiveFeatures.take(4).length,
                            (i) {
                          final f = effectiveFeatures[i];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < 3 ? 6 : 0,
                              ),
                              child: Container(
                                height: 60,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.white, f.bgColor],
                                  ),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: f.iconColor.withValues(alpha: 0.14),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(f.icon, size: 18, color: f.iconColor),
                                    const SizedBox(height: 4),
                                    Text(
                                      f.label,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppGlossyColors.navyHeading,
                                        height: 1.15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      // 4. Glossy CTA Button
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 40,
                          decoration: AppGlossyDecorations.glossyButton(
                            color: palette.ctaEnd,
                            gradient: LinearGradient(
                              colors: [palette.ctaStart, palette.ctaEnd],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            radius: 14,
                            blur: 12,
                            dy: 4,
                            borderOpacity: 0.55,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(opacity: 0.34),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Text(
                                  ctaLabel ?? 'Explore $name',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: palette.ctaFg,
                                    shadows: palette.ctaFg == Colors.white
                                        ? const [
                                            Shadow(
                                              color: Color(0x330F172A),
                                              blurRadius: 4,
                                              offset: Offset(0, 1),
                                            ),
                                          ]
                                        : const [
                                            Shadow(
                                              color: Color(0x66FFFBEB),
                                              blurRadius: 1.5,
                                              offset: Offset(0, 0.8),
                                            ),
                                          ],
                                  ),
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
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(ExamCategoryPalette palette, IconData iconData) {
    if (illustrationAssetPath != null) {
      return SizedBox(
        width: 86,
        height: 82,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            illustrationAssetPath!,
            fit: BoxFit.contain,
            colorBlendMode: BlendMode.multiply,
            color: Colors.white,
          ),
        ),
      );
    }

    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            palette.waveLight.withValues(alpha: 0.72),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: palette.waveDark.withValues(alpha: 0.20),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -6,
            bottom: -6,
            child: Icon(
              iconData,
              size: 46,
              color: palette.accent.withAlpha(22),
            ),
          ),
          Icon(
            iconData,
            size: 38,
            color: palette.accent,
          ),
        ],
      ),
    );
  }
}

/// Lightweight data transfer object for [ExamCategoryCarousel].
class ExamCategoryCardData {
  final String id;
  final String name;
  final int totalTests;
  final int totalMocks;
  final int totalSectional;

  const ExamCategoryCardData({
    required this.id,
    required this.name,
    this.totalTests = 0,
    this.totalMocks = 0,
    this.totalSectional = 0,
  });
}

/// Reusable horizontal carousel of [ExamCategoryCard]s ("All Exams" + categories),
/// shared across Home and Tests tabs without duplicating card or layout code.
class ExamCategoryCarousel extends StatelessWidget {
  final List<ExamCategoryCardData> categories;
  final String? selectedId;
  final VoidCallback onTapAll;
  final void Function(ExamCategoryCardData category) onTapCategory;
  final String emptyMessage;
  final double? cardWidth;
  final bool showOnlyAllCard;

  const ExamCategoryCarousel({
    super.key,
    required this.categories,
    this.selectedId,
    required this.onTapAll,
    required this.onTapCategory,
    this.emptyMessage = 'No exam categories available right now.',
    this.cardWidth,
    this.showOnlyAllCard = false,
  });

  static const List<ExamFeatureTile> _categoryFeatures = [
    ExamFeatureTile(
      icon: Icons.computer_rounded,
      iconColor: Color(0xFF2563EB),
      bgColor: Color(0xFFEFF6FF),
      label: 'Mock\nTest',
    ),
    ExamFeatureTile(
      icon: Icons.layers_rounded,
      iconColor: Color(0xFF7C3AED),
      bgColor: Color(0xFFF5F3FF),
      label: 'Previous\nYear Paper',
    ),
    ExamFeatureTile(
      icon: Icons.menu_book_rounded,
      iconColor: Color(0xFF16A34A),
      bgColor: Color(0xFFF0FDF4),
      label: 'Topic Wise\nPractice',
    ),
    ExamFeatureTile(
      icon: Icons.bar_chart_rounded,
      iconColor: Color(0xFFEC4899),
      bgColor: Color(0xFFFDF2F8),
      label: 'Performance\nAnalysis',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: AppGlossyDecorations.porcelainCard(radius: 16),
        child: Center(
          child: Text(
            emptyMessage,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppGlossyColors.navyBody,
            ),
          ),
        ),
      );
    }

    final totalTestsAll = categories.fold<int>(0, (sum, c) => sum + c.totalTests);
    final allExamsCard = ExamCategoryCard(
      index: 0,
      id: 'all',
      name: 'All Exams',
      badgeText: 'Multiple Exams',
      isSelected: selectedId == 'all',
      width: showOnlyAllCard ? double.infinity : cardWidth,
      stats: [
        ExamStatItem(
          icon: Icons.assignment_turned_in_rounded,
          iconColor: const Color(0xFF7C3AED),
          value: '$totalTestsAll',
          label: 'Tests',
        ),
        ExamStatItem(
          icon: Icons.layers_rounded,
          iconColor: const Color(0xFF16A34A),
          value: '${categories.length}+',
          label: 'Exams',
        ),
        const ExamStatItem(
          icon: Icons.help_rounded,
          iconColor: Color(0xFFF59E0B),
          value: '100%',
          label: 'Bilingual',
        ),
      ],
      onTap: onTapAll,
    );

    if (showOnlyAllCard) {
      return allExamsCard;
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          allExamsCard,
          const SizedBox(width: 12),
          for (int i = 0; i < categories.length; i++) ...[
            Builder(
              builder: (context) {
                final cat = categories[i];
                final badgeText = cat.totalMocks > 0 || cat.totalSectional > 0
                    ? '${cat.totalMocks} Mock • ${cat.totalSectional} Sec'
                    : (cat.totalTests > 0
                        ? '${cat.totalTests} Tests'
                        : 'Exam Series');

                return ExamCategoryCard(
                  index: i + 1,
                  id: cat.id,
                  name: cat.name,
                  badgeText: badgeText,
                  isSelected: selectedId == cat.id,
                  width: cardWidth,
                  stats: [
                    ExamStatItem(
                      icon: Icons.assignment_turned_in_rounded,
                      iconColor: ExamCategoryPalette.forIndex(i + 1).accent,
                      value: '${cat.totalTests}',
                      label: 'Tests',
                    ),
                    ExamStatItem(
                      icon: Icons.track_changes_rounded,
                      iconColor: const Color(0xFFEF4444),
                      value: '${cat.totalMocks}',
                      label: 'Mocks',
                    ),
                    ExamStatItem(
                      icon: Icons.bar_chart_rounded,
                      iconColor: const Color(0xFF16A34A),
                      value: '${cat.totalSectional}',
                      label: 'Sectional',
                    ),
                  ],
                  features: _categoryFeatures,
                  onTap: () => onTapCategory(cat),
                );
              },
            ),
            if (i < categories.length - 1) const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}
