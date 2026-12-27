import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:data_layer/data_layer.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Interactive glossy circular profile-photo adjuster (drag, pinch/zoom, rotate, reset).
///
/// Opens as a centered porcelain [Dialog] on desktop (`>= 650px`) and as a
/// flush-bottom modal sheet on mobile (`< 650px`). Returns an [AvatarCropSpec]
/// matching the preview 1:1 when the user taps **Save Photo**, or `null` if cancelled.
class AvatarAdjustModal extends StatefulWidget {
  final Uint8List imageBytes;
  final bool isBottomSheet;

  const AvatarAdjustModal({
    super.key,
    required this.imageBytes,
    this.isBottomSheet = false,
  });

  static Future<AvatarCropSpec?> show({
    required BuildContext context,
    required Uint8List imageBytes,
  }) {
    final isMobile = MediaQuery.sizeOf(context).width < 650;
    if (isMobile) {
      return showModalBottomSheet<AvatarCropSpec>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x8A0F172A),
        builder: (_) => SafeArea(
          top: false,
          child: AvatarAdjustModal(
            imageBytes: imageBytes,
            isBottomSheet: true,
          ),
        ),
      );
    }

    return showDialog<AvatarCropSpec>(
      context: context,
      barrierColor: const Color(0x8A0F172A),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AvatarAdjustModal(imageBytes: imageBytes),
        ),
      ),
    );
  }

  @override
  State<AvatarAdjustModal> createState() => _AvatarAdjustModalState();
}

class _AvatarAdjustModalState extends State<AvatarAdjustModal> {
  static const double _minZoom = 1.0;
  static const double _maxZoom = 3.5;

  double? _imgW;
  double? _imgH;
  bool _decodeFailed = false;

  double _zoom = 1.0;
  Offset _pan = Offset.zero;
  int _quarterTurns = 0;

  double _scaleStartZoom = 1.0;
  bool _isInteracting = false;
  double _lastFrameSize = 260.0;

  @override
  void initState() {
    super.initState();
    _decodeDimensions();
  }

  Future<void> _decodeDimensions() async {
    try {
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(widget.imageBytes, completer.complete);
      final decoded = await completer.future;
      final w = decoded.width.toDouble();
      final h = decoded.height.toDouble();
      decoded.dispose();
      if (!mounted) return;
      if (w <= 0 || h <= 0) {
        setState(() => _decodeFailed = true);
        return;
      }
      setState(() {
        _imgW = w;
        _imgH = h;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _decodeFailed = true);
    }
  }

  Offset _clampPan(Offset rawPan, double zoom, int quarterTurns, double frameSize) {
    final imgW = _imgW;
    final imgH = _imgH;
    if (imgW == null || imgH == null || frameSize <= 0) return Offset.zero;

    final isOdd = quarterTurns.isOdd;
    final effW = isOdd ? imgH : imgW;
    final effH = isOdd ? imgW : imgH;
    final baseScale = math.max(frameSize / effW, frameSize / effH);
    final rotW = effW * baseScale * zoom;
    final rotH = effH * baseScale * zoom;

    final maxX = math.max(0.0, (rotW - frameSize) / 2.0);
    final maxY = math.max(0.0, (rotH - frameSize) / 2.0);
    return Offset(
      rawPan.dx.clamp(-maxX, maxX),
      rawPan.dy.clamp(-maxY, maxY),
    );
  }

  void _setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(_minZoom, _maxZoom);
    final ratio = _zoom > 0 ? (clamped / _zoom) : 1.0;
    setState(() {
      _zoom = clamped;
      _pan = _clampPan(_pan * ratio, clamped, _quarterTurns, _lastFrameSize);
    });
  }

  void _rotateClockwise() {
    final nextTurns = (_quarterTurns + 1) % 4;
    setState(() {
      _quarterTurns = nextTurns;
      // Rotate existing pan vector 90° CW so the subject stays centered.
      final rotatedPan = Offset(-_pan.dy, _pan.dx);
      _pan = _clampPan(rotatedPan, _zoom, nextTurns, _lastFrameSize);
    });
  }

  void _resetAdjustments() {
    setState(() {
      _zoom = 1.0;
      _pan = Offset.zero;
      _quarterTurns = 0;
    });
  }

  void _save() {
    final safeFrame = _lastFrameSize > 0 ? _lastFrameSize : 260.0;
    final spec = AvatarCropSpec(
      zoom: _zoom,
      panNormX: _pan.dx / safeFrame,
      panNormY: _pan.dy / safeFrame,
      quarterTurns: _quarterTurns,
    );
    Navigator.of(context).pop(spec);
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = widget.isBottomSheet
        ? const BorderRadius.vertical(top: Radius.circular(28))
        : BorderRadius.circular(26);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF7FAFF), Color(0xFFEFF4FF)],
        ),
        borderRadius: borderRadius,
        border: Border.all(color: Colors.white, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            20,
            widget.isBottomSheet ? 10 : 18,
            20,
            widget.isBottomSheet ? 20 : 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isBottomSheet) ...[
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Header
              Row(
                children: [
                  const GlossyIconPod(
                    icon: Icons.crop_rounded,
                    gradient: AppGlossyGradients.purple,
                    color: Color(0xFF7C3AED),
                    size: 40,
                    iconSize: 20,
                    radius: 12,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Adjust Profile Photo',
                          style: TextStyle(
                            color: Color(0xFF0A1F44),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Drag to reposition, pinch or slide to zoom',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Circular Crop Preview Stage
              LayoutBuilder(
                builder: (context, constraints) {
                  final frameSize = constraints.maxWidth.clamp(210.0, 276.0);
                  _lastFrameSize = frameSize;
                  return Center(child: _buildCropStage(frameSize));
                },
              ),
              const SizedBox(height: 16),

              // Controls: Zoom Slider + Rotate + Reset
              if (!_decodeFailed && _imgW != null) ...[
                _buildZoomControlCard(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildUtilityButton(
                        icon: Icons.rotate_right_rounded,
                        label: 'Rotate 90°',
                        accent: const Color(0xFF2563EB),
                        bgColors: const [Color(0xFFF0F7FF), Color(0xFFDBEAFE)],
                        onTap: _rotateClockwise,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildUtilityButton(
                        icon: Icons.restart_alt_rounded,
                        label: 'Reset',
                        accent: const Color(0xFF475569),
                        bgColors: const [Color(0xFFFFFFFF), Color(0xFFEEF2F7)],
                        onTap: _resetAdjustments,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // Primary Actions: Cancel & Save Photo
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: _buildCancelButton(),
                  ),
                  if (!_decodeFailed && _imgW != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 6,
                      child: _buildSaveButton(),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCropStage(double frameSize) {
    if (_decodeFailed) {
      return Container(
        width: frameSize,
        height: frameSize,
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
        ),
        padding: const EdgeInsets.all(20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_rounded, color: Color(0xFFDC2626), size: 42),
            SizedBox(height: 10),
            Text(
              'Could not load this image.\nPlease choose a PNG or JPG file.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final imgW = _imgW;
    final imgH = _imgH;
    if (imgW == null || imgH == null) {
      return Container(
        width: frameSize,
        height: frameSize,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.center,
        child: const CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2.8,
        ),
      );
    }

    final isOdd = _quarterTurns.isOdd;
    final effW = isOdd ? imgH : imgW;
    final effH = isOdd ? imgW : imgH;
    final baseScale = math.max(frameSize / effW, frameSize / effH);
    final totalScale = baseScale * _zoom;
    final dispW = imgW * totalScale;
    final dispH = imgH * totalScale;

    return Container(
      width: frameSize,
      height: frameSize,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E0F172A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) {
            _scaleStartZoom = _zoom;
            setState(() => _isInteracting = true);
          },
          onScaleUpdate: (details) {
            double nextZoom = _zoom;
            if ((details.scale - 1.0).abs() > 0.001) {
              nextZoom = (_scaleStartZoom * details.scale).clamp(_minZoom, _maxZoom);
            }
            final ratio = _zoom > 0 ? (nextZoom / _zoom) : 1.0;
            final nextPan = _clampPan(
              (_pan * ratio) + details.focalPointDelta,
              nextZoom,
              _quarterTurns,
              frameSize,
            );
            setState(() {
              _zoom = nextZoom;
              _pan = nextPan;
            });
          },
          onScaleEnd: (_) {
            setState(() => _isInteracting = false);
          },
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: frameSize / 2 + _pan.dx - dispW / 2,
                top: frameSize / 2 + _pan.dy - dispH / 2,
                width: dispW,
                height: dispH,
                child: Transform.rotate(
                  angle: _quarterTurns * (math.pi / 2),
                  child: Image.memory(
                    widget.imageBytes,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),

              // Circular aperture dim mask + crisp white ring + drag guides
              IgnorePointer(
                child: CustomPaint(
                  size: Size(frameSize, frameSize),
                  painter: _CircularCropMaskPainter(
                    showGuides: _isInteracting,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZoomControlCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE5F8), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x121E293B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildZoomStepButton(
            icon: Icons.remove_rounded,
            onTap: _zoom > _minZoom ? () => _setZoom(_zoom - 0.15) : null,
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 5,
                activeTrackColor: const Color(0xFF7C3AED),
                inactiveTrackColor: const Color(0xFFE2E8F0),
                thumbColor: const Color(0xFF6D28D9),
                overlayColor: const Color(0x267C3AED),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              ),
              child: Slider(
                value: _zoom,
                min: _minZoom,
                max: _maxZoom,
                onChanged: _setZoom,
                onChangeStart: (_) => setState(() => _isInteracting = true),
                onChangeEnd: (_) => setState(() => _isInteracting = false),
              ),
            ),
          ),
          _buildZoomStepButton(
            icon: Icons.add_rounded,
            onTap: _zoom < _maxZoom ? () => _setZoom(_zoom + 0.15) : null,
          ),
          const SizedBox(width: 8),
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD8B4FE)),
            ),
            child: Text(
              '${_zoom.toStringAsFixed(1)}×',
              style: const TextStyle(
                color: Color(0xFF6D28D9),
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomStepButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFEDE9FE) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? const Color(0xFF6D28D9) : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }

  Widget _buildUtilityButton({
    required IconData icon,
    required String label,
    required Color accent,
    required List<Color> bgColors,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: bgColors,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accent, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEFF4FC)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: () => Navigator.of(context).pop(null),
          borderRadius: BorderRadius.circular(15),
          child: const Center(
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    final radius = BorderRadius.circular(15);
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF047857)],
        ),
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.62),
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x45059669),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: _save,
          borderRadius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 20,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.38),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 7),
                    Text(
                      'Save Photo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularCropMaskPainter extends CustomPainter {
  final bool showGuides;

  const _CircularCropMaskPainter({required this.showGuides});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 2;

    // Dim area outside the circle with even-odd cutout.
    final maskPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(
      maskPath,
      Paint()..color = const Color(0x990F172A),
    );

    // Subtle rule-of-thirds guides while dragging/zooming.
    if (showGuides) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      );
      final guidePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 1.0;

      final thirdW = size.width / 3;
      final thirdH = size.height / 3;
      canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), guidePaint);
      canvas.drawLine(
        Offset(thirdW * 2, 0),
        Offset(thirdW * 2, size.height),
        guidePaint,
      );
      canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), guidePaint);
      canvas.drawLine(
        Offset(0, thirdH * 2),
        Offset(size.width, thirdH * 2),
        guidePaint,
      );
      canvas.restore();
    }

    // Crisp glowing white ring around the circular crop boundary.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = Colors.white.withValues(alpha: 0.94),
    );
  }

  @override
  bool shouldRepaint(covariant _CircularCropMaskPainter oldDelegate) =>
      oldDelegate.showGuides != showGuides;
}
