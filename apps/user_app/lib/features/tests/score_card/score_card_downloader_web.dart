import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('downloadScoreCardPng')
external JSBoolean _downloadScoreCardPng(JSString base64Data, JSString fileName);

Future<bool> saveScoreCardPngImpl({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    final base64Data = base64Encode(bytes);
    final ok = _downloadScoreCardPng(base64Data.toJS, fileName.toJS);
    return ok.toDart;
  } catch (_) {
    return false;
  }
}
