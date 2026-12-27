import 'dart:typed_data';

import 'score_card_downloader_stub.dart'
    if (dart.library.js_interop) 'score_card_downloader_web.dart' as impl;

/// Saves the rendered `1080 × 1920` HD Score Card PNG bytes using the
/// platform's native download flow (instant browser download on Web).
Future<bool> saveScoreCardPng({
  required Uint8List bytes,
  required String fileName,
}) {
  return impl.saveScoreCardPngImpl(bytes: bytes, fileName: fileName);
}
