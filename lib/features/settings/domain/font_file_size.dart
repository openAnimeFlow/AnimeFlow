import 'dart:typed_data';

class FontTooLarge implements Exception {
  const FontTooLarge();
}

abstract final class FontFileSize {
  static const maxMiB = 64;
  static const maxBytes = maxMiB * 1024 * 1024;

  static void check(int bytes) {
    if (bytes > maxBytes) throw const FontTooLarge();
  }

  static Future<Uint8List> read(Stream<List<int>> chunks) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in chunks) {
      check(bytes.length + chunk.length);
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }
}
