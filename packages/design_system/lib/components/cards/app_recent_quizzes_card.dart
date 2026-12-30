import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/radii.dart';
import '../../tokens/typography.dart';
import '../buttons/app_view_all_button.dart';

/// Data model representing a single quiz item in [AppRecentQuizzesCard].
class RecentQuizItem {
  final String title;
  final String subtitle;
  final String status;
  final bool isPublished;
  final String date;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  const RecentQuizItem({
    required this.title,
    required this.subtitle,
    required this.status,
    this.isPublished = true,
    required this.date,
    required this.icon,
    required this.color,
    this.onTap,
    this.onMoreTap,
  });
}

/// Centralized, theme-tokenized Recent Quizzes Card component.
///
/// Features:
/// - Header with category icon, title, and "View All" link
/// - Responsive quiz rows with rounded icon badge, title/subtitle, status badge, date, and options menu
/// - Design token support (`AppColors`, `AppTypography`, `AppRadii`, `AppShadows`)
class AppRecentQuizzesCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<RecentQuizItem> quizzes;
  final VoidCallback? onViewAll;
  final String viewAllText;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final String emptyText;

  const AppRecentQuizzesCard({
    super.key,
    this.title = 'Recent Quizzes',
    this.icon = Icons.description_outlined,
    this.iconColor = const Color(0xFFEF4444),
    this.quizzes = const [],
    this.onViewAll,
    this.viewAllText = 'View All',
    this.height = 300,
    this.padding,
    this.isLoading = false,
    this.emptyText = 'No quizzes found yet',
  });

  @override
  Widget build(BuildContext context) {
    final isExpandedMode = height != null;

    Widget body;
    if (isLoading && quizzes.isEmpty) {
      body = const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
          ),
        ),
      );
    } else if (quizzes.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.quiz_outlined, size: 28, color: AppColors.textMuted),
              const SizedBox(height: 8),
              Text(
                emptyText,
                style: TextStyle(
                  fontFamily: AppTypography.fontHeading,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    } else {
      final listColumn = Column(
        mainAxisSize: MainAxisSize.min,
        children: quizzes.map((quiz) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: InkWell(
              onTap: quiz.onTap,
              borderRadius: AppRadii.borderSm,
              child: Row(
                children: [
                  // Glossy 3D Leading Icon Pod
                  GlossyIconPod(
                    icon: quiz.icon,
                    color: quiz.color,
                    size: 36,
                    iconSize: 18,
                    radius: 10,
                  ),
                  const SizedBox(width: 10),

                  // Title & Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quiz.title,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          quiz.subtitle,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Status & Date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: quiz.isPublished
                                ? const [Color(0xFFFFFFFF), Color(0xFFD1FAE5)]
                                : const [Color(0xFFFFFFFF), Color(0xFFDBEAFE)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: (quiz.isPublished
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF3B82F6))
                                .withValues(alpha: 0.30),
                          ),
                        ),
                        child: Text(
                          quiz.status,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: quiz.isPublished
                                ? const Color(0xFF047857)
                                : const Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        quiz.date,
                        style: TextStyle(
                          fontFamily: AppTypography.fontHeading,
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  if (quiz.onMoreTap != null) ...[
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: quiz.onMoreTap,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.more_vert, size: 16, color: Color(0xFF94A3B8)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      );

      body = isExpandedMode
          ? SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: listColumn,
            )
          : listColumn;
    }

    return Container(
      height: height,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        accent: iconColor,
        borderWidth: 1.8,
        topAlpha: 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.34,
                opacity: 0.44,
              ),
            ),
            Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: isExpandedMode ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            GlossyIconPod(
                              icon: icon,
                              color: iconColor,
                              size: 28,
                              iconSize: 15,
                              radius: 9,
                            ),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontHeading,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppGlossyColors.navyHeading,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onViewAll != null) ...[
                        const SizedBox(width: 6),
                        AppViewAllButton(
                          label: viewAllText,
                          onTap: onViewAll!,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (isExpandedMode) Expanded(child: body) else body,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
