import 'dart:math' as math;
import 'dart:typed_data';
import 'package:data_layer/data_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('AvatarCompressor (<= 20 KB guarantee)', () {
    test('compresses high-resolution noisy image strictly under 20 KB', () async {
      // Create a 1200x1200 high-entropy noisy image (worst-case for compression)
      final source = img.Image(width: 1200, height: 1200, numChannels: 3);
      final rng = math.Random(42);
      for (int y = 0; y < source.height; y++) {
        for (int x = 0; x < source.width; x++) {
          source.setPixelRgb(
            x,
            y,
            rng.nextInt(256),
            rng.nextInt(256),
            rng.nextInt(256),
          );
        }
      }
      final rawPng = Uint8List.fromList(img.encodePng(source));
      expect(rawPng.length, greaterThan(500 * 1024)); // > 500 KB input

      final compressed = await AvatarCompressor.compressToMaxBytes(rawPng);
      expect(compressed.length, greaterThan(0));
      expect(compressed.length, lessThanOrEqualTo(20 * 1024)); // <= 20 KB

      final decoded = img.decodeJpg(compressed);
      expect(decoded, isNotNull);
    });

    test('throws FormatException on invalid image bytes', () {
      expect(
        () => AvatarCompressor.compressSync(Uint8List.fromList([1, 2, 3, 4])),
        throwsFormatException,
      );
    });
  });
}
