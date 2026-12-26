import 'package:flutter/material.dart';
import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';

/// Upcoming Contest Card Tokenized with Centralized Design System
class UpcomingTournamentCard extends StatefulWidget {
  final TestModel tournament;
  final bool isDesktop;
  final VoidCallback? onRemindMe;

  const UpcomingTournamentCard({
    super.key,
    required this.tournament,
    required this.isDesktop,
    this.onRemindMe,
  });

  @override
  State<UpcomingTournamentCard> createState() => _UpcomingTournamentCardState();
}

class _UpcomingTournamentCardState extends State<UpcomingTournamentCard> {
  bool _isReminded = false;

  @override
  Widget build(BuildContext context) {
    final entryFee = widget.tournament.entryFeeCoins;
    final isFree = entryFee == 0;
    final prizePool = widget.tournament.prizePoolInRupees > 0
        ? '₹${widget.tournament.prizePoolInRupees.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}'
        : (widget.tournament.winningRewardCoins > 0
            ? '${widget.tournament.winningRewardCoins} Coins'
            : (widget.tournament.entryFeeCoins > 0 ? '₹${widget.tournament.entryFeeCoins * 10}' : 'Rewards Pool'));

    return Container(
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 16,
        accent: AppColors.contestPurple,
        borderWidth: 1.7,
        topAlpha: 22,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: GlossySheenOverlay(
                heightFraction: 0.40,
                opacity: 0.34,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Left Glossy Trophy Icon Pod
                  const GlossyIconPod(
                    icon: Icons.emoji_events_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: AppColors.contestPurple,
                    size: 44,
                    iconSize: 22,
                    radius: 12,
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Center Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.tournament.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppGlossyColors.navyHeading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.tournament.datesFormatted.isNotEmpty
                              ? 'Starts: ${widget.tournament.datesFormatted}'
                              : (widget.tournament.startsAt != null
                                  ? 'Starts: ${widget.tournament.startsAt!.day}/${widget.tournament.startsAt!.month}/${widget.tournament.startsAt!.year}'
                                  : 'Coming Soon'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppGlossyColors.navyBody,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 10,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GlossyIconPod(
                                  icon: Icons.monetization_on_rounded,
                                  gradient: AppGlossyGradients.amber,
                                  color: Color(0xFFF59E0B),
                                  size: 16,
                                  iconSize: 10,
                                  circle: true,
                                  showShadow: false,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isFree ? 'Free' : '₹$entryFee',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isFree
                                        ? const Color(0xFF047857)
                                        : AppGlossyColors.navyHeading,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GlossyIconPod(
                                  icon: Icons.emoji_events_rounded,
                                  gradient: AppGlossyGradients.amber,
                                  color: Color(0xFFF59E0B),
                                  size: 16,
                                  iconSize: 10,
                                  circle: true,
                                  showShadow: false,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  prizePool,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppGlossyColors.navyHeading,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),

                  // Right Glossy Remind Me Button
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      onTap: () {
                        setState(() => _isReminded = !_isReminded);
                        widget.onRemindMe?.call();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isReminded
                                  ? 'Reminder set for ${widget.tournament.title}!'
                                  : 'Reminder cancelled.',
                            ),
                            duration: const Duration(seconds: 2),
                            backgroundColor: AppColors.brandPurple,
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: _isReminded
                              ? AppGlossyGradients.purple
                              : const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFFFFFFF), Color(0xFFEDE9FE)],
                                ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: _isReminded
                                ? Colors.white.withValues(alpha: 0.65)
                                : AppColors.contestPurple
                                    .withValues(alpha: 0.36),
                            width: 1.2,
                          ),
                          boxShadow: _isReminded
                              ? AppGlossyShadows.glow(
                                  const Color(0xFF7D22E8),
                                  blur: 8,
                                  dy: 2,
                                )
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned.fill(
                                child: GlossySheenOverlay(
                                  heightFraction: 0.48,
                                  opacity: 0.38,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _isReminded
                                          ? Icons.notifications_active_rounded
                                          : Icons.notifications_none_rounded,
                                      size: 15,
                                      color: _isReminded
                                          ? Colors.white
                                          : const Color(0xFF6D28D9),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _isReminded ? 'Reminded' : 'Remind Me',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: _isReminded
                                            ? Colors.white
                                            : const Color(0xFF6D28D9),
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
