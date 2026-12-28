import 'dart:async';
import 'package:flutter/material.dart';
import '../display/wave_background.dart';
import '../../tokens/glossy_theme.dart';

/// UpcomingLiveTestCard:
/// Calendar Date Tile | Title, Badges & Metadata | Status | Live Starts-in Timer | Notify Me CTA
class UpcomingLiveTestCard extends StatefulWidget {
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
  final DateTime? scheduledStartTime;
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
    this.scheduledStartTime,
    this.isNotified = false,
    this.onToggleNotification,
  });

  @override
  State<UpcomingLiveTestCard> createState() => _UpcomingLiveTestCardState();
}

class _UpcomingLiveTestCardState extends State<UpcomingLiveTestCard> {
  Timer? _countdownTimer;
  String _formattedCountdown = '';

  String get day => widget.day;
  String get month => widget.month;
  String get title => widget.title;
  String get typeBadge => widget.typeBadge;
  Color? get typeBadgeColor => widget.typeBadgeColor;
  int get questionsCount => widget.questionsCount;
  int get durationMinutes => widget.durationMinutes;
  int get entryFeeCoins => widget.entryFeeCoins;
  int get prizePoolCoins => widget.prizePoolCoins;
  bool get isNotified => widget.isNotified;
  VoidCallback? get onToggleNotification => widget.onToggleNotification;
  String get startsIn =>
      widget.scheduledStartTime != null ? _formattedCountdown : widget.startsIn;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant UpcomingLiveTestCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scheduledStartTime != widget.scheduledStartTime) {
      _syncTimer();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _countdownTimer?.cancel();
    final target = widget.scheduledStartTime;
    if (target == null) {
      _formattedCountdown = widget.startsIn;
      return;
    }
    _formattedCountdown = _formatDuration(target.difference(DateTime.now()));
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final diff = target.difference(DateTime.now());
      final next = _formatDuration(diff);
      if (next != _formattedCountdown) {
        setState(() => _formattedCountdown = next);
      }
      if (diff.isNegative) {
        _countdownTimer?.cancel();
      }
    });
  }

  String _formatDuration(Duration diff) {
    if (diff.isNegative) return 'Live Now';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    final hh = hours.toString().padLeft(2, '0');
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (days > 0) return '${days}d $hh:$mm:$ss';
    return '$hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 600;
        return isDesktop ? _buildDesktopLayout() : _buildMobileLayout();
      },
    );
  }

  Color get _accent => typeBadgeColor ?? const Color(0xFFF59E0B);

  bool get _isGoldenTone =>
      typeBadgeColor == null ||
      _accent == const Color(0xFFF59E0B) ||
      _accent == const Color(0xFFEA580C);

  LinearGradient get _accentGradient => _isGoldenTone
      ? AppGlossyGradients.amber
      : AppGlossyGradients.glossyFromColor(_accent);

  Color get _cardAccentColor =>
      _isGoldenTone ? const Color(0xFFF59E0B) : _accent;

  BoxDecoration _cardDecoration({bool isCompact = false}) {
    return BoxDecoration(
      gradient: AppGlossyGradients.tintedPorcelain(
        _cardAccentColor,
        topAlpha: _isGoldenTone ? 28 : 20,
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 2.0),
      boxShadow: AppGlossyShadows.accentedCard(_cardAccentColor),
    );
  }

  String _formatCoins(int count) {
    return count.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  Widget _buildWaveBackground() {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: WaveBackground(
              primaryColor: _cardAccentColor,
              secondaryColor: _isGoldenTone
                  ? const Color(0xFFFFD524)
                  : Color.lerp(_cardAccentColor, const Color(0xFFF59E0B), 0.45)!,
              accentColor: Color.lerp(_cardAccentColor, Colors.white, 0.45)!,
              intensity: 1.05,
            ),
          ),
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.34, opacity: 0.32),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      decoration: _cardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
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
                            color: AppGlossyColors.navyHeading,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        _buildInfoGrid(rowGap: 7),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  _buildStatusBlock(),
                  const SizedBox(width: 18),
                  Container(width: 1, height: 46, color: AppGlossyColors.divider),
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
        borderRadius: BorderRadius.circular(20),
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
                                      color: AppGlossyColors.navyHeading,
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
                            _buildInfoGrid(rowGap: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppGlossyGradients.porcelainSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.94),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x142C3E78),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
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

  /// Calendar-style Date Tile with edge-to-edge glossy month ribbon and smooth corners
  Widget _buildDateTile({bool isCompact = false}) {
    final width = isCompact ? 54.0 : 60.0;
    const radius = Radius.circular(13);

    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(radius),
        boxShadow: [
          BoxShadow(
            color: _cardAccentColor.withValues(alpha: 0.20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x0F0A1F44),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: isCompact ? 3.5 : 4.5),
                  decoration: BoxDecoration(
                    gradient: _accentGradient,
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
                const Positioned.fill(
                  child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.28),
                ),
              ],
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: isCompact ? 6 : 7),
              color: Colors.white,
              alignment: Alignment.center,
              child: Text(
                day,
                style: TextStyle(
                  fontSize: isCompact ? 19 : 21,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                  height: 1.05,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFF3C7)],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFCD34D), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24F59E0B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.circle, color: Color(0xFFF59E0B), size: 6),
          SizedBox(width: 4),
          Text(
            'UPCOMING',
            style: TextStyle(
              color: Color(0xFFB45309),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  /// Perfectly column-aligned 2x2 grid so left & right items snap vertically.
  Widget _buildInfoGrid({required double rowGap}) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              _buildEntryPill(),
              const SizedBox(width: 16),
              if (prizePoolCoins > 0)
                _buildRewardPill()
              else
                const SizedBox.shrink(),
            ],
          ),
          TableRow(
            children: [
              SizedBox(height: rowGap),
              SizedBox(height: rowGap),
              SizedBox(height: rowGap),
            ],
          ),
          TableRow(
            children: [
              _buildQuestionsItem(),
              const SizedBox(width: 16),
              _buildDurationItem(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntryPill() {
    final isPaid = entryFeeCoins > 0;
    final color = isPaid ? const Color(0xFF1D4ED8) : const Color(0xFF059669);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: isPaid ? Icons.attach_money_rounded : Icons.verified_rounded,
          gradient: isPaid ? AppGlossyGradients.blue : AppGlossyGradients.emerald,
          color: color,
          size: 19,
          iconSize: 11.5,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 5.5),
        Text(
          isPaid ? 'Entry: ${_formatCoins(entryFeeCoins)} Coins' : 'Free Entry',
          style: TextStyle(
            color: color,
            fontSize: 11.2,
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
        const GlossyIconPod(
          icon: Icons.emoji_events_rounded,
          gradient: AppGlossyGradients.amber,
          color: Color(0xFFF59E0B),
          size: 19,
          iconSize: 11.5,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 5.5),
        Text(
          'Win ${_formatCoins(prizePoolCoins)} Coins',
          style: const TextStyle(
            color: color,
            fontSize: 11.2,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsItem() {
    const questionsColor = Color(0xFFE11D48);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossyIconPod(
          icon: Icons.assignment_rounded,
          gradient: AppGlossyGradients.crimson,
          color: questionsColor,
          size: 19,
          iconSize: 11.5,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 5.5),
        Text(
          '$questionsCount Questions',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: questionsColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDurationItem() {
    const durationColor = Color(0xFF0D9488);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: Icons.timer_rounded,
          gradient: AppGlossyGradients.glossyFromColor(durationColor),
          color: durationColor,
          size: 19,
          iconSize: 11.5,
          circle: true,
          showShadow: false,
        ),
        const SizedBox(width: 5.5),
        Text(
          '$durationMinutes Minutes',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: durationColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossyIconPod(
              icon: Icons.radio_button_checked_rounded,
              gradient: _accentGradient,
              color: _cardAccentColor,
              size: 18,
              iconSize: 10.5,
              circle: true,
              showShadow: false,
            ),
            const SizedBox(width: 5.5),
            const Text(
              'Status',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Padding(
          padding: EdgeInsets.only(left: 23.5),
          child: Text(
            'Upcoming',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppGlossyColors.navyHeading,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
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
            GlossyIconPod(
              icon: Icons.hourglass_top_rounded,
              gradient: AppGlossyGradients.blue,
              color: Color(0xFF0677E8),
              size: 18,
              iconSize: 10.5,
              circle: true,
              showShadow: false,
            ),
            SizedBox(width: 5.5),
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
        Padding(
          padding: const EdgeInsets.only(left: 23.5),
          child: Text(
            startsIn,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppGlossyColors.navyHeading,
              letterSpacing: 0.2,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownInline() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: Icons.hourglass_top_rounded,
          gradient: _accentGradient,
          color: _cardAccentColor,
          size: 30,
          iconSize: 15,
          radius: 9,
        ),
        const SizedBox(width: 9),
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
                  color: AppGlossyColors.navyBody,
                ),
              ),
              Text(
                startsIn,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppGlossyColors.navyHeading,
                  letterSpacing: 0.2,
                  fontFeatures: [FontFeature.tabularFigures()],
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
    final fgColor = isNotified ? const Color(0xFF047857) : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: isNotified
          ? AppGlossyDecorations.porcelainCard(
              radius: 12,
              accent: const Color(0xFF10B981),
              borderWidth: 1.4,
              topAlpha: 34,
            )
          : _isGoldenTone
              ? BoxDecoration(
                  gradient: AppGlossyGradients.amber,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.62),
                    width: 1.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x52F57C08),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                )
              : AppGlossyDecorations.glossyButton(
                  color: _cardAccentColor,
                  radius: 12,
                  blur: 8,
                  dy: 3,
                  borderOpacity: 0.62,
                ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggleNotification,
          borderRadius: BorderRadius.circular(12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              children: [
                if (!isNotified)
                  const Positioned.fill(
                    child: GlossySheenOverlay(
                      heightFraction: 0.48,
                      opacity: 0.34,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 14 : 18,
                    vertical: isCompact ? 8 : 11,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
