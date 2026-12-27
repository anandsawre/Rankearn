import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

/// Normalized circular/square crop specification matching the interactive preview.
///
/// - [zoom]: `>= 1.0`, where `1.0` means the photo fills the square crop frame (`cover`).
/// - [panNormX], [panNormY]: pan offset in crop-frame-width units (`panPx / frameSize`).
///   Positive X moves the image right (showing more of the left side).
/// - [quarterTurns]: clockwise 90° rotations (`0..3`).
class AvatarCropSpec {
  final double zoom;
  final double panNormX;
  final double panNormY;
  final int quarterTurns;

  const AvatarCropSpec({
    this.zoom = 1.0,
    this.panNormX = 0.0,
    this.panNormY = 0.0,
    this.quarterTurns = 0,
  });
}

/// Pure-Dart image compressor that guarantees output JPEG size <= [maxBytes]
/// (default: 20 KB = 20,480 bytes) regardless of input file size.
class AvatarCompressor {
  AvatarCompressor._();

  static const int defaultMaxBytes = 20 * 1024; // 20 KB

  /// Compresses [rawBytes] asynchronously on a background isolate (or main thread on web)
  /// to a JPEG strictly `<= maxBytes`.
  static Future<Uint8List> compressToMaxBytes(
    Uint8List rawBytes, {
    int maxBytes = defaultMaxBytes,
    AvatarCropSpec? crop,
  }) {
    return compute(
      _compressSync,
      _CompressRequest(rawBytes: rawBytes, maxBytes: maxBytes, crop: crop),
    );
  }

  /// Synchronous compression entry point (also useful in unit tests).
  static Uint8List compressSync(
    Uint8List rawBytes, {
    int maxBytes = defaultMaxBytes,
    AvatarCropSpec? crop,
  }) {
    return _compressSync(
      _CompressRequest(rawBytes: rawBytes, maxBytes: maxBytes, crop: crop),
    );
  }
}

class _CompressRequest {
  final Uint8List rawBytes;
  final int maxBytes;
  final AvatarCropSpec? crop;
  const _CompressRequest({
    required this.rawBytes,
    required this.maxBytes,
    this.crop,
  });
}

Uint8List _compressSync(_CompressRequest req) {
  final decoded = img.decodeImage(req.rawBytes);
  if (decoded == null) {
    throw const FormatException('Unsupported or corrupted image file.');
  }

  // Normalize EXIF orientation so mobile camera photos stay upright.
  final oriented = img.bakeOrientation(decoded);

  // Flatten any alpha channel onto a white canvas for clean JPEG encoding.
  img.Image working;
  if (oriented.hasAlpha) {
    final bg = img.Image(width: oriented.width, height: oriented.height, numChannels: 3);
    img.fill(bg, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(bg, oriented);
    working = bg;
  } else {
    working = oriented;
  }

  // Apply user-chosen rotation & square crop matching the preview frame 1:1.
  final crop = req.crop;
  if (crop != null) {
    final turns = ((crop.quarterTurns % 4) + 4) % 4;
    if (turns != 0) {
      working = img.copyRotate(working, angle: turns * 90);
    }

    final w = working.width;
    final h = working.height;
    final minSide = math.min(w, h).toDouble();
    final safeZoom = crop.zoom.clamp(1.0, 5.0);
    final cropSideF = (minSide / safeZoom).clamp(1.0, minSide);
    final centerX = (w / 2.0) - (crop.panNormX * cropSideF);
    final centerY = (h / 2.0) - (crop.panNormY * cropSideF);

    final left = (centerX - cropSideF / 2.0)
        .round()
        .clamp(0, math.max(0, w - cropSideF.round()))
        .toInt();
    final top = (centerY - cropSideF / 2.0)
        .round()
        .clamp(0, math.max(0, h - cropSideF.round()))
        .toInt();
    final side = cropSideF
        .round()
        .clamp(1, math.min(w - left, h - top))
        .toInt();

    working = img.copyCrop(
      working,
      x: left,
      y: top,
      width: side,
      height: side,
    );
  }

  final rgbBase = working;

  // Iteratively step down dimensions and JPEG quality until <= maxBytes (20 KB).
  const targetDimensions = [256, 200, 160, 128, 96, 64, 48];
  const targetQualities = [85, 72, 60, 48, 36, 25, 16, 10];

  Uint8List? best;
  for (final maxDim in targetDimensions) {
    final img.Image resized;
    if (rgbBase.width > maxDim || rgbBase.height > maxDim) {
      resized = rgbBase.width >= rgbBase.height
          ? img.copyResize(rgbBase, width: maxDim, interpolation: img.Interpolation.average)
          : img.copyResize(rgbBase, height: maxDim, interpolation: img.Interpolation.average);
    } else {
      resized = rgbBase;
    }

    for (final q in targetQualities) {
      final encoded = Uint8List.fromList(img.encodeJpg(resized, quality: q));
      if (best == null || encoded.length < best.length) {
        best = encoded;
      }
      if (encoded.length <= req.maxBytes) {
        return encoded;
      }
    }
  }

  throw StateError(
    'Could not compress image under ${req.maxBytes} bytes (smallest: ${best?.length ?? 0} bytes).',
  );
}
