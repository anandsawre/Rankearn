import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../../tokens/typography.dart';

/// Reusable 3-metric glossy porcelain statistics banner for Authentication Hero
class AuthStatsCard extends StatelessWidget {
  final String activeLearners;
  final String practiceQuestions;
  final String userRating;

  const AuthStatsCard({
    super.key,
    this.activeLearners = '1L+',
    this.practiceQuestions = '10,000+',
    this.userRating = '4.8',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 18,
        borderWidth: 1.8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(heightFraction: 0.44, opacity: 0.36),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 460;

                  if (isCompact) {
                    return Wrap(
                      alignment: WrapAlignment.spaceAround,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        _buildStatItem(
                          icon: Icons.groups_rounded,
                          iconColor: const Color(0xFF0677E8),
                          gradient: AppGlossyGradients.blue,
                          value: activeLearners,
                          label: 'Active Learners',
                        ),
                        _buildStatItem(
                          icon: Icons.article_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          gradient: AppGlossyGradients.purple,
                          value: practiceQuestions,
                          label: 'Practice Questions',
                        ),
                        _buildStatItem(
                          icon: Icons.star_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          gradient: AppGlossyGradients.amber,
                          value: userRating,
                          label: 'User Rating',
                        ),
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        flex: 10,
                        child: _buildStatItem(
                          icon: Icons.groups_rounded,
                          iconColor: const Color(0xFF0677E8),
                          gradient: AppGlossyGradients.blue,
                          value: activeLearners,
                          label: 'Active Learners',
                        ),
                      ),
                      _buildDivider(),
                      Expanded(
                        flex: 12,
                        child: _buildStatItem(
                          icon: Icons.article_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          gradient: AppGlossyGradients.purple,
                          value: practiceQuestions,
                          label: 'Practice Questions',
                        ),
                      ),
                      _buildDivider(),
                      Expanded(
                        flex: 9,
                        child: _buildStatItem(
                          icon: Icons.star_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          gradient: AppGlossyGradients.amber,
                          value: userRating,
                          label: 'User Rating',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 32,
      width: 1,
      color: AppGlossyColors.divider,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required Gradient gradient,
    required String value,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlossyIconPod(
          icon: icon,
          gradient: gradient,
          color: iconColor,
          size: 32,
          iconSize: 17,
          radius: 10,
          showShadow: false,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metricValue.copyWith(
                  fontSize: 13.5,
                  letterSpacing: -0.3,
                  color: AppGlossyColors.navyHeading,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metricLabel.copyWith(
                  fontSize: 10.0,
                  letterSpacing: -0.1,
                  color: AppGlossyColors.navyBody,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
