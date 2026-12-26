import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

enum DailyTaskActionType { goNow, progressPill, claim, completed }

/// Single Daily Task Card for the Rewards Tab styled in glossy porcelain.
class DailyTaskCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String description;
  final int coinsReward;
  final DailyTaskActionType actionType;
  final String progressText;
  final VoidCallback? onAction;

  const DailyTaskCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.coinsReward,
    this.actionType = DailyTaskActionType.goNow,
    this.progressText = '0/1',
    this.onAction,
  });

  Color get _effectiveAccent =>
      iconColor.computeLuminance() > 0.85 ? iconBgColor : iconColor;

  @override
  Widget build(BuildContext context) {
    final accent = _effectiveAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 20,
        accent: accent,
        borderWidth: 1.8,
        topAlpha: 22,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isVeryCompact = constraints.maxWidth < 360;

          if (isVeryCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildIcon(),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextContent()),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_buildCoinBadge(), _buildActionButton()],
                ),
              ],
            );
          }

          return Row(
            children: [
              _buildIcon(),
              const SizedBox(width: 14),
              Expanded(child: _buildTextContent()),
              const SizedBox(width: 12),
              _buildCoinBadge(),
              const SizedBox(width: 14),
              _buildActionButton(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildIcon() {
    final accent = _effectiveAccent;
    return GlossyIconPod(
      icon: icon,
      gradient: AppGlossyGradients.glossyFromColor(accent),
      color: accent,
      size: 44,
      iconSize: 22,
      radius: 13,
      showShadow: true,
    );
  }

  Widget _buildTextContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppGlossyColors.navyHeading,
            letterSpacing: -0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          description,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppGlossyColors.navyBody,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildCoinBadge() {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFBEB), Color(0xFFFFF0B8)],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: const Color(0xFFFDE68A),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1FF59E0B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GlossyIconPod(
            icon: Icons.monetization_on_rounded,
            gradient: AppGlossyGradients.amber,
            color: Color(0xFFF59E0B),
            size: 22,
            iconSize: 14,
            circle: true,
            showShadow: false,
          ),
          const SizedBox(width: 5),
          Text(
            '+$coinsReward',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF92400E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (actionType == DailyTaskActionType.goNow) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minWidth: 88),
            decoration: BoxDecoration(
              gradient: AppGlossyGradients.emerald,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.72),
                width: 1.2,
              ),
              boxShadow: AppGlossyShadows.glow(
                const Color(0xFF19960B),
                blur: 10,
                dy: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.36,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Go Now',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: Colors.white,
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

    if (actionType == DailyTaskActionType.claim) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minWidth: 88),
            decoration: BoxDecoration(
              gradient: AppGlossyGradients.amber,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.80),
                width: 1.2,
              ),
              boxShadow: AppGlossyShadows.glow(
                const Color(0xFFF59E0B),
                blur: 10,
                dy: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.40,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      'Claim',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4E2305),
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

    if (actionType == DailyTaskActionType.completed) {
      return Container(
        constraints: const BoxConstraints(minWidth: 88),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF6EE7B7), width: 1.2),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 14,
              color: Color(0xFF059669),
            ),
            SizedBox(width: 4),
            Text(
              'Done',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF065F46),
              ),
            ),
          ],
        ),
      );
    }

    // Default: Frosted porcelain progress pill (e.g., '0/1')
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      constraints: const BoxConstraints(minWidth: 88),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FC)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E2F2), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E182258),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          progressText,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: AppGlossyColors.navyBody,
          ),
        ),
      ),
    );
  }
}
