import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:design_system/design_system.dart';
import 'package:data_layer/data_layer.dart';

import 'score_card_downloader.dart';
import 'score_card_poster.dart';

/// Glossy porcelain modal showcasing the live 9:16 Rankearn Score Card preview
/// with one-tap `1080 × 1920` HD PNG download.
class ScoreCardPreviewModal extends StatefulWidget {
  final ScoreCardData data;
  final bool isBottomSheet;

  const ScoreCardPreviewModal({
    super.key,
    required this.data,
    this.isBottomSheet = false,
  });

  static Future<void> show({
    required BuildContext context,
    required TestResultModel result,
    UserProfile? profile,
  }) {
    final data = ScoreCardData.fromResult(result: result, profile: profile);
    final isMobile = MediaQuery.sizeOf(context).width < 650;
    if (isMobile) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        enableDrag: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.62),
        builder: (_) => ScoreCardPreviewModal(
          data: data,
          isBottomSheet: true,
        ),
      );
    }
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (_) => ScoreCardPreviewModal(data: data),
    );
  }

  @override
  State<ScoreCardPreviewModal> createState() => _ScoreCardPreviewModalState();
}

class _ScoreCardPreviewModalState extends State<ScoreCardPreviewModal> {
  final GlobalKey _captureKey = GlobalKey();
  bool _isDownloading = false;

  Future<void> _downloadHdPng() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      // Wait for current frame to settle before rasterizing
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final boundary =
          _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Score Card preview not ready yet.');
      }

      // Compute exact scale to export crisp 1080 × 1920 HD PNG regardless of screen size
      final logicalWidth = boundary.size.width;
      final pixelRatio = logicalWidth > 0 ? (1080.0 / logicalWidth) : 3.0;
      final image = await boundary.toImage(
        pixelRatio: pixelRatio.clamp(1.5, 4.0),
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode Score Card PNG.');
      }

      final bytes = byteData.buffer.asUint8List();
      final slug = widget.data.studentName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-|-$'), '');
      final fileName =
          'rankearn-score-card-${slug.isEmpty ? 'student' : slug}.png';

      final saved = await saveScoreCardPng(bytes: bytes, fileName: fileName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              saved ? const Color(0xFF5D11C4) : const Color(0xFFD97706),
          content: Text(
            saved
                ? 'Score Card downloaded (1080 × 1920 HD PNG)!'
                : 'PNG download is currently supported on Web browsers.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text('Could not export Score Card PNG: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenH = mq.size.height;
    final showAsSheet = widget.isBottomSheet || mq.size.width < 650;

    if (showAsSheet) {
      final bottomInset = mq.padding.bottom;
      final maxSheetH = screenH * 0.92;
      final maxPosterH =
          (maxSheetH - 188 - bottomInset).clamp(260.0, 620.0);

      final sheetContent = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetH),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFFAF8FF),
                Color(0xFFF1ECFF),
              ],
            ),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
            border: Border(
              top: BorderSide(color: Colors.white, width: 2.0),
              left: BorderSide(color: Colors.white, width: 1.5),
              right: BorderSide(color: Colors.white, width: 1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x302C1868),
                blurRadius: 28,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: _buildSheetOrDialogBody(
                maxPosterH: maxPosterH,
                showDragHandle: true,
              ),
            ),
          ),
        ),
      );

      // If this widget was opened via showDialog (e.g., hot-reload while open
      // or resized live below 650px), anchor it flush to the bottom edge.
      if (!widget.isBottomSheet) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          alignment: Alignment.bottomCenter,
          elevation: 0,
          child: sheetContent,
        );
      }
      return sheetContent;
    }

    final maxPosterH = (screenH - 180).clamp(320.0, 660.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          decoration: AppGlossyDecorations.porcelainCard(
            radius: 22,
            accent: const Color(0xFF7D22E8),
            borderWidth: 2.0,
            topAlpha: 22,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _buildSheetOrDialogBody(
              maxPosterH: maxPosterH,
              showDragHandle: false,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetOrDialogBody({
    required double maxPosterH,
    required bool showDragHandle,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDragHandle)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 2),
            child: Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        // Header
        Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            showDragHandle ? 8 : 14,
            12,
            10,
          ),
          child: Row(
            children: [
              const GlossyIconPod(
                icon: Icons.badge_rounded,
                gradient: AppGlossyGradients.purple,
                color: Color(0xFF7D22E8),
                size: 36,
                iconSize: 19,
                radius: 11,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Score Card Preview',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppGlossyColors.navyHeading,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      '1080 × 1920 HD portrait • ready to share',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppGlossyColors.navyBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Live 9:16 Preview Poster (exact capture target)
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxPosterH),
              child: AspectRatio(
                aspectRatio: 1080 / 1920,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x334816A2),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: RepaintBoundary(
                      key: _captureKey,
                      child: ScoreCardPoster(data: widget.data),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Footer Controls
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: AppGlossyGradients.porcelainSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white,
                          width: 1.6,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1C2C3E78),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppGlossyColors.navyHeading,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _isDownloading ? null : _downloadHdPng,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 46,
                      decoration: AppGlossyDecorations.glossyButton(
                        color: const Color(0xFF7D22E8),
                        gradient: AppGlossyGradients.primaryCta,
                        radius: 14,
                        blur: 12,
                        dy: 4,
                        borderOpacity: 0.65,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Positioned.fill(
                              child: GlossySheenOverlay(
                                heightFraction: 0.48,
                                opacity: 0.30,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isDownloading)
                                  const SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.download_rounded,
                                    size: 19,
                                    color: Colors.white,
                                  ),
                                const SizedBox(width: 7),
                                Text(
                                  _isDownloading
                                      ? 'Generating HD…'
                                      : 'Download HD PNG',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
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
