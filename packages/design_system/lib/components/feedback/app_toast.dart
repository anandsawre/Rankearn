import 'package:flutter/material.dart';
import '../../tokens/glossy_theme.dart';

enum AppToastType { success, error, warning, info }

/// Reusable full-width glossy porcelain toast attached cleanly under [AppHeader].
///
/// Uses a [ClipRect] at the header's bottom edge (`topInset + 60.0`) so the
/// banner visibly slides down *out of* the header and retracts smoothly back
/// *into* it without ever covering the header bar.
class AppToast {
  AppToast._();

  static const double _defaultHeaderHeight = 60.0;
  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(milliseconds: 3600),
    IconData? icon,
    double headerHeight = _defaultHeaderHeight,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismiss();

    final config = switch (type) {
      AppToastType.success => (
        accent: const Color(0xFF10B981),
        gradient: AppGlossyGradients.emerald,
        icon: icon ?? Icons.check_rounded,
      ),
      AppToastType.error => (
        accent: const Color(0xFFE11D48),
        gradient: AppGlossyGradients.crimson,
        icon: icon ?? Icons.close_rounded,
      ),
      AppToastType.warning => (
        accent: const Color(0xFFF59E0B),
        gradient: AppGlossyGradients.amber,
        icon: icon ?? Icons.warning_amber_rounded,
      ),
      AppToastType.info => (
        accent: const Color(0xFF0677E8),
        gradient: AppGlossyGradients.blue,
        icon: icon ?? Icons.info_outline_rounded,
      ),
    };

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _HeaderAttachedToastOverlay(
        message: message,
        accent: config.accent,
        gradient: config.gradient,
        icon: config.icon,
        duration: duration,
        headerHeight: headerHeight,
        onDismissed: () {
          if (identical(_activeEntry, entry)) {
            entry.remove();
            _activeEntry = null;
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    final entry = _activeEntry;
    if (entry != null) {
      _activeEntry = null;
      if (entry.mounted) entry.remove();
    }
  }

  static void success(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3600),
  }) =>
      show(context, message, type: AppToastType.success, duration: duration);

  static void error(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 4500),
  }) =>
      show(context, message, type: AppToastType.error, duration: duration);

  static void warning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 4000),
  }) =>
      show(context, message, type: AppToastType.warning, duration: duration);

  static void info(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3600),
  }) =>
      show(context, message, type: AppToastType.info, duration: duration);
}

class _HeaderAttachedToastOverlay extends StatefulWidget {
  final String message;
  final Color accent;
  final LinearGradient gradient;
  final IconData icon;
  final Duration duration;
  final double headerHeight;
  final VoidCallback onDismissed;

  const _HeaderAttachedToastOverlay({
    required this.message,
    required this.accent,
    required this.gradient,
    required this.icon,
    required this.duration,
    required this.headerHeight,
    required this.onDismissed,
  });

  @override
  State<_HeaderAttachedToastOverlay> createState() =>
      _HeaderAttachedToastOverlayState();
}

class _HeaderAttachedToastOverlayState
    extends State<_HeaderAttachedToastOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _progressController;
  late final Animation<Offset> _slide;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 320),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed) {
          _triggerDismiss();
        }
      });

    _controller.forward().whenComplete(() {
      if (mounted && !_isDismissing) {
        _progressController.reverse();
      }
    });
  }

  Future<void> _triggerDismiss() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _progressController.stop();
    await _controller.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topInset + widget.headerHeight,
      left: 0,
      right: 0,
      child: ClipRect(
        child: SlideTransition(
          position: _slide,
          child: GestureDetector(
            onTap: _triggerDismiss,
            onVerticalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) < -100) {
                _triggerDismiss();
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        widget.accent.withAlpha(32),
                        Colors.white,
                      ),
                      Color.alphaBlend(
                        widget.accent.withAlpha(18),
                        Colors.white,
                      ),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.accent.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                    const BoxShadow(
                      color: Color(0x140A1F44),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: GlossySheenOverlay(
                            heightFraction: 0.46,
                            opacity: 0.36,
                          ),
                        ),
                      ),
                      // Animated bottom countdown track + shrinking glossy bar
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 3,
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: widget.accent.withValues(alpha: 0.14),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, _) => Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor:
                                      _progressController.value.clamp(0.0, 1.0),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: widget.gradient,
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GlossyIconPod(
                              icon: widget.icon,
                              gradient: widget.gradient,
                              color: widget.accent,
                              size: 26,
                              iconSize: 14.5,
                              circle: true,
                              showShadow: false,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                widget.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.2,
                                  fontWeight: FontWeight.w800,
                                  color: AppGlossyColors.navyHeading,
                                  letterSpacing: -0.1,
                                  height: 1.22,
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
          ),
        ),
      ),
    );
  }
}
