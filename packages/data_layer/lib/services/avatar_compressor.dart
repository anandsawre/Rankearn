import 'dart:typed_data';
import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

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
  }) {
    return compute(
      _compressSync,
      _CompressRequest(rawBytes: rawBytes, maxBytes: maxBytes),
    );
  }

  /// Synchronous compression entry point (also useful in unit tests).
  static Uint8List compressSync(
    Uint8List rawBytes, {
    int maxBytes = defaultMaxBytes,
  }) {
    return _compressSync(_CompressRequest(rawBytes: rawBytes, maxBytes: maxBytes));
  }
}

class _CompressRequest {
  final Uint8List rawBytes;
  final int maxBytes;
  const _CompressRequest({required this.rawBytes, required this.maxBytes});
}

Uint8List _compressSync(_CompressRequest req) {
  final decoded = img.decodeImage(req.rawBytes);
  if (decoded == null) {
    throw const FormatException('Unsupported or corrupted image file.');
  }

  // Normalize EXIF orientation so mobile camera photos stay upright.
  final oriented = img.bakeOrientation(decoded);

  // Flatten any alpha channel onto a white canvas for clean JPEG encoding.
  final img.Image rgbBase;
  if (oriented.hasAlpha) {
    final bg = img.Image(width: oriented.width, height: oriented.height, numChannels: 3);
    img.fill(bg, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(bg, oriented);
    rgbBase = bg;
  } else {
    rgbBase = oriented;
  }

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
