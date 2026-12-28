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

  String _formatCoins(int count) {
    return count.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.alphaBlend(_accent.withAlpha(42), Colors.white),
                    Color.alphaBlend(_accent.withAlpha(20), Colors.white),
                    Color.alphaBlend(
                      const Color(0xFFFFB4C4).withAlpha(40),
                      Colors.white,
                    ),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: WaveBackground(
              primaryColor: _accent,
              secondaryColor:
                  Color.lerp(_accent, const Color(0xFFFF5D6C), 0.45)!,
              accentColor: const Color(0xFFFFD6DF),
              intensity: 1.35,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _TopRightBlendedBlobPainter(color: _accent),
            ),
          ),
          // Soft bottom-left radial halo glow for depth
          Positioned(
            left: -34,
            bottom: -36,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _accent.withValues(alpha: 0.16),
                      _accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: GlossySheenOverlay(heightFraction: 0.42, opacity: 0.44),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop =
            width == null && constraints.maxWidth >= 600;
        return isDesktop ? _buildDesktopLayout() : _buildMobileLayout();
      },
    );

    if (width != null) {
      return SizedBox(width: width, child: card);
    }
    return card;
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.alphaBlend(_accent.withAlpha(34), Colors.white),
          Color.alphaBlend(_accent.withAlpha(18), Colors.white),
          const Color(0xFFFFF5F7),
        ],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 2.0),
      boxShadow: [
        BoxShadow(
          color: _accent.withValues(alpha: 0.18),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
        const BoxShadow(
          color: Color(0x0D182258),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      decoration: _cardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            _buildBackground(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildLeadingTile(isCompact: false),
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
                        _buildAlignedDetailsTable(rowGap: 7),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  _buildParticipantsDesktop(),
                  if (endsAt != null) ...[
                    const SizedBox(width: 18),
                    Container(
                      width: 1,
                      height: 46,
                      color: AppGlossyColors.divider,
                    ),
                    const SizedBox(width: 18),
                    _LiveEndsInTimer(
                      endsAt: endsAt!,
                      accent: _accent,
                      isDesktop: true,
                    ),
                  ],
                  const SizedBox(width: 20),
                  _buildJoinButton(isCompact: false),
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
      decoration: _cardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            _buildBackground(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Header Row: Smooth Edge-to-Edge LIVE Tile + Title + Meta
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildLeadingTile(isCompact: true),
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
                                color: AppGlossyColors.navyHeading,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            _buildAlignedDetailsTable(rowGap: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2. Glossy Porcelain Bottom Tray: Participants + Ends in + Join Now
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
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
                        Expanded(flex: 10, child: _buildParticipantsInline()),
                        if (endsAt != null) ...[
                          Container(
                            width: 1,
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: AppGlossyColors.divider,
                          ),
                          Expanded(
                            flex: 10,
                            child: _LiveEndsInTimer(
                              endsAt: endsAt!,
                              accent: _accent,
                              isDesktop: false,
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        _buildJoinButton(isCompact: true),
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

  Widget _buildLeadingTile({required bool isCompact}) {
    final size = isCompact ? 54.0 : 60.0;
    const radius = Radius.circular(13);

    if (thumbnail != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(radius),
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.20),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(radius),
          child: thumbnail,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(radius),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.22),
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
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: isCompact ? 3.5 : 4.5),
                  decoration: BoxDecoration(
                    gradient: _accent == const Color(0xFFE11D48)
                        ? AppGlossyGradients.crimson
                        : AppGlossyGradients.glossyFromColor(_accent),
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
                  child: GlossySheenOverlay(heightFraction: 0.50, opacity: 0.28),
                ),
              ],
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
                alignment: Alignment.center,
                child: Icon(
                  thumbnailIcon,
                  color: _accent,
                  size: isCompact ? 22 : 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlignedDetailsTable({required double rowGap}) {
    final isPaid = entryFeeCoins > 0;
    final entryColor =
        isPaid ? const Color(0xFF1D4ED8) : const Color(0xFF059669);
    const questionsColor = Color(0xFFE11D48);
    const durationColor = Color(0xFF0D9488);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlossyIconPod(
                    icon: isPaid
                        ? Icons.attach_money_rounded
                        : Icons.verified_rounded,
                    gradient: isPaid
                        ? AppGlossyGradients.blue
                        : AppGlossyGradients.emerald,
                    color: entryColor,
                    size: 19,
                    iconSize: 11.5,
                    circle: true,
                    showShadow: false,
                  ),
                  const SizedBox(width: 5.5),
                  Text(
                    isPaid
                        ? 'Entry: ${_formatCoins(entryFeeCoins)} Coins'
                        : 'Free Entry',
                    style: TextStyle(
                      color: entryColor,
                      fontSize: 11.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              if (coinsReward > 0)
                Row(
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
                      'Win ${_formatCoins(coinsReward)} Coins',
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 11.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                )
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
              Row(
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
              ),
              const SizedBox(width: 16),
              Row(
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsDesktop() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlossyIconPod(
              icon: Icons.people_alt_rounded,
              gradient: AppGlossyGradients.blue,
              color: Color(0xFF0677E8),
              size: 18,
              iconSize: 10.5,
              circle: true,
              showShadow: false,
            ),
            const SizedBox(width: 5.5),
            const Text(
              'Joined',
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
            participants,
            style: const TextStyle(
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

  Widget _buildParticipantsInline() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlossyIconPod(
          icon: Icons.people_alt_rounded,
          gradient: AppGlossyGradients.blue,
          color: Color(0xFF0677E8),
          size: 28,
          iconSize: 14,
          radius: 9,
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Joined',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppGlossyColors.navyBody,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  participants,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppGlossyColors.navyHeading,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJoinButton({required bool isCompact}) {
    return Container(
      decoration: BoxDecoration(
        gradient: _accent == const Color(0xFFE11D48)
            ? AppGlossyGradients.crimson
            : AppGlossyGradients.glossyFromColor(_accent),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.36),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onJoin,
          borderRadius: BorderRadius.circular(12),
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
                    horizontal: isCompact ? 12 : 18,
                    vertical: isCompact ? 8 : 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: isCompact ? 16 : 18,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Join Now',
                        style: TextStyle(
                          fontSize: isCompact ? 12 : 13.5,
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
    final blobRadius = (w * 0.34).clamp(72.0, 140.0);
    final blobRect = Rect.fromCircle(center: blobCenter, radius: blobRadius);
    final blobPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.24),
          color.withValues(alpha: 0.11),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(blobRect);
    canvas.drawCircle(blobCenter, blobRadius, blobPaint);

    // 2. Organic glossy curved corner ribbon shape
    final organicPath = Path()
      ..moveTo(w * 0.68, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.56)
      ..cubicTo(w * 0.85, h * 0.48, w * 0.74, h * 0.25, w * 0.68, 0)
      ..close();
    final organicPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          color.withValues(alpha: 0.18),
          const Color(0xFFFFD6DF).withValues(alpha: 0.10),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.68, 0, w * 0.32, h * 0.56));
    canvas.drawPath(organicPath, organicPaint);

    // 3. Subtle concentric highlight arc
    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(Offset(w * 0.96, h * 0.06), (w * 0.18).clamp(54.0, 108.0), arcPaint);

    // 4. Subtle dot matrix in top-right corner
    final dotPaint = Paint()..color = color.withValues(alpha: 0.24);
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
  final bool isDesktop;

  const _LiveEndsInTimer({
    required this.endsAt,
    required this.accent,
    this.isDesktop = false,
  });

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
      final m = (d.inMinutes % 60).toString().padLeft(2, '0');
      return '${d.inDays}d ${h}h ${m}m';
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
    final isEnded = _remaining <= Duration.zero;
    final valueColor = isEnded ? const Color(0xFF64748B) : widget.accent;

    if (widget.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlossyIconPod(
                icon: Icons.hourglass_top_rounded,
                gradient: widget.accent == const Color(0xFFE11D48)
                    ? AppGlossyGradients.crimson
                    : AppGlossyGradients.glossyFromColor(widget.accent),
                color: widget.accent,
                size: 18,
                iconSize: 10.5,
                circle: true,
                showShadow: false,
              ),
              const SizedBox(width: 5.5),
              const Text(
                'Live Ends in',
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
              _formatRemaining(_remaining),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: valueColor,
                letterSpacing: 0.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlossyIconPod(
          icon: Icons.hourglass_top_rounded,
          gradient: widget.accent == const Color(0xFFE11D48)
              ? AppGlossyGradients.crimson
              : AppGlossyGradients.glossyFromColor(widget.accent),
          color: widget.accent,
          size: 28,
          iconSize: 14,
          radius: 9,
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Live Ends in',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppGlossyColors.navyBody,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _formatRemaining(_remaining),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: valueColor,
                    letterSpacing: 0.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
