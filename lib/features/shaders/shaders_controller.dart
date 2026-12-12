import 'dart:io';
import 'dart:typed_data';

import 'package:anime_flow/core/logger/logger.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle, AssetManifest;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shaders_controller.g.dart';

@Riverpod(keepAlive: true)
Future<Directory> shadersDirectory(Ref ref) async {
  final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final assets = assetManifest.listAssets();
  final directory = await getApplicationSupportDirectory();
  final shadersDirectory =
      Directory(path.join(directory.path, 'anime_shaders'));

  if (!await shadersDirectory.exists()) {
    await shadersDirectory.create(recursive: true);
    LiggLogger()
        .i('ShaderManager: Create GLSL Shader: ${shadersDirectory.path}');
  }

  final shaderFiles = assets.where((String asset) =>
      asset.startsWith('assets/shaders/media_kit/common/') &&
      asset.endsWith('.glsl'));

  int copiedFilesCount = 0;

  for (var filePath in shaderFiles) {
    final fileName = filePath.split('/').last;
    final targetFile = File(path.join(shadersDirectory.path, fileName));
    try {
      final data = await rootBundle.load(filePath);
      final bytes = Uint8List.sublistView(data);
      if (await targetFile.exists()) {
        final localHash = await sha256.bind(targetFile.openRead()).single;
        if (localHash == sha256.convert(bytes)) {
          LiggLogger()
              .i('ShaderManager: GLSL Shader exists, skip: ${targetFile.path}');
          continue;
        }
      }

      await targetFile.writeAsBytes(bytes);
      copiedFilesCount++;
      LiggLogger().i('ShaderManager: Copy: ${targetFile.path}');
    } catch (e) {
      LiggLogger().e('ShaderManager: Copy: ($filePath)', error: e);
    }
  }

  LiggLogger().i(
      'ShaderManager: $copiedFilesCount GLSL files copied to ${shadersDirectory.path}');
  return shadersDirectory;
}
