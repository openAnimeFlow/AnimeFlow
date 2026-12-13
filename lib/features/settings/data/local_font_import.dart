import 'dart:io';

import 'package:anime_flow/features/settings/domain/font_file_size.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/core/settings/storage_key.dart';
import 'package:anime_flow/features/settings/domain/font_import_repository.dart';
import 'package:anime_flow/shared/models/font_item.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFontImport implements FontImportRepository {
  static const extensions = ['ttf', 'otf', 'ttc'];

  @override
  Future<String?> pickAndImport(String dialogTitle) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
      type: Platform.isAndroid ? FileType.any : FileType.custom,
      allowedExtensions: Platform.isAndroid ? null : extensions,
    );
    if (picked == null) return null;
    final path = picked.path;
    if (path == null) throw const FileSystemException();

    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(root.path, 'animeflow_fonts'));
    await directory.create(recursive: true);
    final (font, bytes) = await compute(readFont, (path, picked.name));
    final target = File(p.join(directory.path, font.id));
    final created = !await target.exists();
    if (created) {
      final temp = File('${target.path}.tmp');
      try {
        await temp.writeAsBytes(bytes);
        await temp.rename(target.path);
      } finally {
        if (await temp.exists()) await temp.delete();
      }
    }
    try {
      final settings = Storage.setting;
      Map entries(String key) {
        final value = settings.get(key);
        return value is Map ? Map.of(value) : {};
      }

      await settings.putAll({
        SettingKey.downloadedFonts: entries(SettingKey.downloadedFonts)
          ..[font.id] = target.path,
        SettingKey.downloadedFontsMeta: entries(SettingKey.downloadedFontsMeta)
          ..[font.id] = font.toJson(),
      });
      return font.id;
    } catch (_) {
      if (created) await target.delete();
      rethrow;
    }
  }

  static Future<(FontItem, Uint8List)> readFont((String, String) source) async {
    final (path, name) = source;
    final extension = p.extension(name).toLowerCase();
    if (extension.isEmpty || !extensions.contains(extension.substring(1))) {
      throw const FormatException();
    }
    final file = File(path);
    FontFileSize.check(await file.length());
    final bytes = await FontFileSize.read(file.openRead());
    validate(ByteData.sublistView(bytes), collection: extension == '.ttc');
    final id = LocalFontId.fromDigest(sha256.convert(bytes).toString());
    return (
      FontItem(
        id: id,
        family: id,
        name: p.basename(name),
        author: '',
        size: bytes.length,
        preview: '',
        font: '',
      ),
      bytes
    );
  }

  // FontLoader may silently fall back for invalid data. Check the first
  // face and table bounds before registering a file in the library.
  static void validate(ByteData data, {required bool collection}) {
    final length = data.lengthInBytes;
    void check(bool valid) {
      if (!valid) throw const FormatException();
    }

    var offset = 0;
    if (collection) {
      check(length >= 16 && data.getUint32(0) == 0x74746366); // ttcf
      final count = data.getUint32(8);
      check(count > 0 && 12 + count * 4 <= length);
      offset = data.getUint32(12);
    }
    check(offset + 12 <= length);
    final signature = data.getUint32(offset);
    check(const {0x00010000, 0x4f54544f, 0x74727565}.contains(signature));
    final tables = data.getUint16(offset + 4);
    check(offset + 12 + tables * 16 <= length);
    final requiredTags = {'head', 'cmap', 'maxp', 'name'};
    for (var i = 0; i < tables; i++) {
      final entry = offset + 12 + i * 16;
      final start = data.getUint32(entry + 8);
      final size = data.getUint32(entry + 12);
      check(start + size <= length);
      if (size > 0) {
        requiredTags.remove(String.fromCharCodes(
            data.buffer.asUint8List(data.offsetInBytes + entry, 4)));
      }
    }
    check(requiredTags.isEmpty);
  }
}
