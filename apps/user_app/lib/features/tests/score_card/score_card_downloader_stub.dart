import 'dart:typed_data';

Future<bool> saveScoreCardPngImpl({
  required Uint8List bytes,
  required String fileName,
}) async {
  // On non-web platforms, return false so UI can inform the user cleanly.
  return false;
}
