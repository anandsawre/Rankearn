import 'package:flutter/material.dart';
import '../display/wave_background.dart';
import '../../tokens/radii.dart';

/// UpcomingLiveTestCard:
/// Calendar Date Tile | Title, Badges & Metadata | Starts in Countdown | Notify Me CTA
class UpcomingLiveTestCard extends StatelessWidget {
  final String day;
  final String month;
  final String title;
  final String typeBadge;
  final Color? typeBadgeColor;
  final int questionsCount;
  final int durationMinutes;
  final int entryFeeCoins;
  final int prizePoolCoins;
  final String startsIn;
  final bool isNotified;
  final VoidCallback? onToggleNotification;

  const UpcomingLiveTestCard({
    super.key,
    required this.day,
    required this.month,
    required this.title,
    required this.typeBadge,
    this.typeBadgeColor,
    required this.questionsCount,
    required this.durationMinutes,
    this.entryFeeCoins = 0,
    this.prizePoolCoins = 0,
    required this.startsIn,
    this.isNotified = false,
    this.onToggleNotification,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 600;
        return isDesktop ? _buildDesktopLayout() : _buildMobileLayout();
      },
    );
  }

  Color get _accent => typeBadgeColor ?? const Color(0xFF2563EB);

  BoxDecoration _cardDecoration({bool isCompact = false}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: AppRadii.borderLg,
      border: Border.all(color: _accent.withValues(alpha: 0.24), width: 1.1),
      boxShadow: [
        BoxShadow(
          color: _accent.withValues(alpha: isCompact ? 0.08 : 0.1),
          blurRadius: isCompact ? 12 : 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildWaveBackground() {
    return Positioned.fill(
      child: WaveBackground(
        primaryColor: _accent,
        secondaryColor: Color.lerp(_accent, const Color(0xFFF59E0B), 0.45)!,
        accentColor: Color.lerp(_accent, Colors.white, 0.45)!,
        intensity: 1.05,
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      decoration: _cardDecoration(),
      child: ClipRRect(
        borderRadius: AppRadii.borderLg,
        child: Stack(
          children: [
            _buildWaveBackground(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildDateTile(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        _buildBadgesRow(),
                        const SizedBox(height: 7),
                        _buildMetadataRow(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(width: 1, height: 46, color: const Color(0xFFE2E8F0)),
                  const SizedBox(width: 18),
                  _buildCountdownBlock(),
                  const SizedBox(width: 20),
                  _buildNotifyButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Container(
      decoration: _cardDecoration(isCompact: true),
      child: ClipRRect(
        borderRadius: AppRadii.borderLg,
        child: Stack(
          children: [
            _buildWaveBackground(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildDateTile(isCompact: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _buildUpcomingPill(),
                              ],
                            ),
                            const SizedBox(height: 6),
                            _buildCoinsRow(),
                            const SizedBox(height: 6),
                            _buildMetadataRow(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildCountdownInline(),
                        ),
                        const SizedBox(width: 10),
                        _buildNotifyButton(isCompact: true),
                      ],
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

  /// Calendar-style Date Tile with colored top month ribbon and crisp day number
  Widget _buildDateTile({bool isCompact = false}) {
    final width = isCompact ? 54.0 : 60.0;
    final accent = typeBadgeColor ?? const Color(0xFF2563EB);

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.22), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: isCompact ? 3 : 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withValues(alpha: 0.82)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              month.toUpperCase(),
              style: TextStyle(
                fontSize: isCompact ? 9.5 : 10,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: isCompact ? 6 : 7),
            child: Text(
              day,
              style: TextStyle(
                fontSize: isCompact ? 19 : 21,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFED7AA), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.circle, color: Color(0xFFEA580C), size: 6),
          SizedBox(width: 4),
          Text(
            'UPCOMING',
            style: TextStyle(
              color: Color(0xFFC2410C),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinsRow() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildEntryPill(),
          if (prizePoolCoins > 0) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 7),
              child: Text(
                '•',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ),
            _buildRewardPill(),
          ],
        ],
      ),
    );
  }

  Widget _buildEntryPill() {
    final color = entryFeeCoins > 0
        ? const Color(0xFF1D4ED8)
        : const Color(0xFF059669);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          entryFeeCoins > 0
              ? Icons.monetization_on_rounded
              : Icons.verified_rounded,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          entryFeeCoins > 0 ? 'Entry: $entryFeeCoins Coins' : 'Free Entry',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _buildRewardPill() {
    const color = Color(0xFFB45309);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.emoji_events_rounded,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          'Win $prizePoolCoins Coins',
          style: const TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesRow() {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _buildUpcomingPill(),
        _buildEntryPill(),
        if (prizePoolCoins > 0) _buildRewardPill(),
      ],
    );
  }

  Widget _buildMetadataRow() {
    const questionsColor = Color(0xFFE11D48);
    const durationColor = Color(0xFF0D9488);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.assignment_outlined,
            size: 13.5,
            color: questionsColor,
          ),
          const SizedBox(width: 4),
          Text(
            '$questionsCount Questions',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: questionsColor,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 7),
            child: Text(
              '•',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFCBD5E1),
              ),
            ),
          ),
          const Icon(
            Icons.timer_outlined,
            size: 13.5,
            color: durationColor,
          ),
          const SizedBox(width: 4),
          Text(
            '$durationMinutes Minutes',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: durationColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.hourglass_top_rounded,
              size: 12.5,
              color: Color(0xFF64748B),
            ),
            SizedBox(width: 4),
            Text(
              'Starts in',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          startsIn,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownInline() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.hourglass_top_rounded,
            size: 14,
            color: _accent,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Starts in',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                startsIn,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotifyButton({bool isCompact = false}) {
    final bgColor = isNotified ? const Color(0xFFECFDF5) : _accent;
    final fgColor = isNotified ? const Color(0xFF059669) : Colors.white;
    final borderColor = isNotified ? const Color(0xFFA7F3D0) : _accent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggleNotification,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 18,
            vertical: isCompact ? 8 : 11,
          ),
          decoration: BoxDecoration(
            color: isNotified ? bgColor : null,
            gradient: isNotified
                ? null
                : LinearGradient(
                    colors: [_accent, _accent.withValues(alpha: 0.84)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: isNotified
                ? null
                : [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.24),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isNotified
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                size: isCompact ? 16 : 18,
                color: fgColor,
              ),
              const SizedBox(width: 6),
              Text(
                isNotified ? 'Notified' : 'Notify Me',
                style: TextStyle(
                  fontSize: isCompact ? 12 : 13.5,
                  fontWeight: FontWeight.w800,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
