import 'dart:async';
import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';
import '../display/wave_background.dart';

/// LiveTestCard for the "Live Now" section in the Live Tests Tab,
/// styled to match [UpcomingLiveTestCard].
class LiveTestCard extends StatelessWidget {
  final String title;
  final String subject;
  final int questionsCount;
  final int durationMinutes;
  final String participants;
  final int entryFeeCoins;
  final int coinsReward;
  final Widget? thumbnail;
  final Color? thumbnailBgColor;
  final IconData thumbnailIcon;
  final String? thumbnailBadgeText;
  final DateTime? endsAt;
  final double? width;
  final VoidCallback? onJoin;

  const LiveTestCard({
    super.key,
    required this.title,
    required this.subject,
    required this.questionsCount,
    required this.durationMinutes,
    required this.participants,
    this.entryFeeCoins = 0,
    required this.coinsReward,
    this.thumbnail,
    this.thumbnailBgColor,
    this.thumbnailIcon = Icons.sensors_rounded,
    this.thumbnailBadgeText,
    this.endsAt,
    this.width,
    this.onJoin,
  });

  Color get _accent => thumbnailBgColor ?? const Color(0xFFE11D48);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        gradient: AppGlossyGradients.tintedPorcelain(_accent, topAlpha: 20),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: AppGlossyShadows.accentedCard(_accent),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: WaveBackground(
                primaryColor: _accent,
                secondaryColor:
                    Color.lerp(_accent, const Color(0xFFF43F5E), 0.35)!,
                accentColor: Color.lerp(_accent, Colors.white, 0.45)!,
                intensity: 1.05,
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _TopRightBlendedBlobPainter(color: _accent),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Header Row: Tile + Title + LIVE Pill + Meta
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildLeadingTile(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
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
                            const SizedBox(height: 6),
                            _buildAlignedDetailsTable(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2. Bottom Strip: Participants + Join Now CTA
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(flex: 11, child: _buildParticipantsInline()),
                        if (endsAt != null) ...[
                          Container(
                            width: 1,
                            height: 26,
                            margin: const EdgeInsets.only(left: 12, right: 10),
                            color: const Color(0xFFE2E8F0),
                          ),
                          Expanded(
                            flex: 9,
                            child: _LiveEndsInTimer(
                              endsAt: endsAt!,
                              accent: _accent,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 26,
                            margin: const EdgeInsets.only(left: 6, right: 10),
                            color: const Color(0xFFE2E8F0),
                          ),
                        ] else
                          const SizedBox(width: 10),
                        _buildJoinButton(),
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

  Widget _buildLeadingTile() {
    if (thumbnail != null) {
      return Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accent.withValues(alpha: 0.22), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: thumbnail,
      );
    }

    return Container(
      width: 54,
      height: 54,
      decoration: AppGlossyDecorations.porcelainCard(
        radius: 14,
        accent: _accent,
        borderWidth: 1.4,
        topAlpha: 18,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppGlossyGradients.glossyFromColor(_accent),
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LivePulseDot(),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned.fill(
                child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.30),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: Icon(thumbnailIcon, color: _accent, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlignedDetailsTable() {
    final entryColor = entryFeeCoins > 0
        ? const Color(0xFF1D4ED8)
        : const Color(0xFF059669);

    const dotWidget = Padding(
      padding: EdgeInsets.symmetric(horizontal: 7),
      child: Text(
        '•',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFFCBD5E1),
        ),
      ),
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      entryFeeCoins > 0
                          ? Icons.monetization_on_rounded
                          : Icons.verified_rounded,
                      size: 13,
                      color: entryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entryFeeCoins > 0
                          ? 'Entry: $entryFeeCoins Coins'
                          : 'Free Entry',
                      style: TextStyle(
                        color: entryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
              if (coinsReward > 0)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: dotWidget,
                )
              else
                const SizedBox.shrink(),
              if (coinsReward > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        size: 13,
                        color: Color(0xFFB45309),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Win $coinsReward Coins',
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
          TableRow(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.assignment_outlined,
                    size: 13,
                    color: Color(0xFFE11D48),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$questionsCount Questions',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE11D48),
                    ),
                  ),
                ],
              ),
              dotWidget,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 13,
                    color: Color(0xFF0D9488),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$durationMinutes Minutes',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D9488),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsInline() {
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
            Icons.people_alt_rounded,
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
                'Participants',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                '$participants Joined',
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

  Widget _buildJoinButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onJoin,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: AppGlossyDecorations.glossyButton(
            color: _accent,
            radius: 12,
            blur: 8,
            dy: 3,
            borderOpacity: 0.62,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: const Stack(
              children: [
                Positioned.fill(
                  child: GlossySheenOverlay(
                    heightFraction: 0.48,
                    opacity: 0.34,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded,
                          size: 16, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        'Join Now',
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
        ),
      ),
    );
  }
}

class _LivePulseDot extends StatefulWidget {
  const _LivePulseDot();

  @override
  State<_LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<_LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          width: 11,
          height: 11,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(11, 11),
                painter: _LiveDotWavePainter(progress: _controller.value),
              ),
              Container(
                width: 4.5,
                height: 4.5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LiveDotWavePainter extends CustomPainter {
  final double progress;

  _LiveDotWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (final offset in [0.0, 0.5]) {
      final t = (progress + offset) % 1.0;
      final radius = 2.0 + (maxRadius - 2.0) * t;
      final opacity = (1.0 - t).clamp(0.0, 1.0) * 0.85;
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveDotWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _TopRightBlendedBlobPainter extends CustomPainter {
  final Color color;

  const _TopRightBlendedBlobPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft radial blended blob at top-right corner
    final blobCenter = Offset(w * 0.92, h * 0.14);
    final blobRadius = (w * 0.30).clamp(64.0, 120.0);
    final blobRect = Rect.fromCircle(center: blobCenter, radius: blobRadius);
    final blobPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.16),
          color.withValues(alpha: 0.07),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(blobRect);
    canvas.drawCircle(blobCenter, blobRadius, blobPaint);

    // 2. Organic curved corner blob shape
    final organicPath = Path()
      ..moveTo(w * 0.72, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.48)
      ..cubicTo(w * 0.86, h * 0.42, w * 0.76, h * 0.22, w * 0.72, 0)
      ..close();
    final organicPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          color.withValues(alpha: 0.11),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.72, 0, w * 0.28, h * 0.48));
    canvas.drawPath(organicPath, organicPaint);

    // 3. Subtle dot matrix + accent dots in top-right corner
    final dotPaint = Paint()..color = color.withValues(alpha: 0.18);
    const cols = 4;
    const rows = 3;
    const spacing = 9.0;
    final startX = w - 16 - (cols - 1) * spacing;
    const startY = 14.0;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawCircle(
          Offset(startX + c * spacing, startY + r * spacing),
          1.4,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TopRightBlendedBlobPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LiveEndsInTimer extends StatefulWidget {
  final DateTime endsAt;
  final Color accent;

  const _LiveEndsInTimer({required this.endsAt, required this.accent});

  @override
  State<_LiveEndsInTimer> createState() => _LiveEndsInTimerState();
}

class _LiveEndsInTimerState extends State<_LiveEndsInTimer> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _syncRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(_syncRemaining);
    });
  }

  @override
  void didUpdateWidget(covariant _LiveEndsInTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) {
      _syncRemaining();
    }
  }

  void _syncRemaining() {
    final diff = widget.endsAt.difference(DateTime.now());
    _remaining = diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatRemaining(Duration d) {
    if (d <= Duration.zero) return 'Ended';
    if (d.inDays > 0) {
      final h = d.inHours % 24;
      return '${d.inDays}d ${h}h';
    }
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:$m:$s';
    }
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: widget.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.timer_outlined,
            size: 14,
            color: widget.accent,
          ),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ends in',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                _formatRemaining(_remaining),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: _remaining <= Duration.zero
                      ? const Color(0xFF64748B)
                      : widget.accent,
                  letterSpacing: -0.2,
                  fontFeatures: const [FontFeature.tabularFigures()],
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
}
