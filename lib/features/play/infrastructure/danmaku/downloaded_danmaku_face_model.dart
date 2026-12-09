import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/core/network/core/dio_factory.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:anime_flow/features/play/infrastructure/danmaku/litert_danmaku_face_detector.dart';
import 'package:anime_flow/shared/models/download_info.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

final class DownloadedDanmakuFaceModel implements DanmakuFaceModelStore {
  const DownloadedDanmakuFaceModel({
    required this.supportDirectory,
    required this.downloadFile,
    this.fetchReleaseJson = _fetchReleaseJson,
  });

  static const _releaseApi = 'https://api.github.com/repos/openAnimeFlow'
      '/animeFlow-assets/releases/tags/models';
  static final _sha256Pattern = RegExp(r'^sha256:[a-f0-9]{64}$');
  static final _filePattern = RegExp(r'^[^<>:"/\\|?*\x00-\x1f]+\.tflite$', caseSensitive: false);
  static final _reservedFile = RegExp(r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])\.', caseSensitive: false);

  final Future<Map<String, dynamic>?> Function() fetchReleaseJson;
  final Future<Directory> Function() supportDirectory;
  final Future<void> Function(
    String url,
    String path, {
    required UpdateDownloadRoute route,
    required void Function(int received, int total) onReceiveProgress,
  }) downloadFile;

  static bool _isModelName(String name) =>
      _filePattern.hasMatch(name) && !_reservedFile.hasMatch(name);

  Future<Directory> _modelsDirectory() async {
    final support = await supportDirectory();
    return Directory(Platform.isMacOS
        ? p.join(support.path, 'AnimeFlow', 'models')
        : p.join(support.path, 'models'));
  }

  Future<File> _modelFile(String name) async {
    if (!_isModelName(name)) throw ArgumentError.value(name, 'name');
    return File(p.join((await _modelsDirectory()).path, name));
  }

  static Future<Map<String, dynamic>?> _fetchReleaseJson() async =>
      (await DioFactory.appUpdateDio.get<Map<String, dynamic>>(_releaseApi))
          .data;

  Future<bool> _isValid(File file, int size, String digest) async {
    if (!await file.exists() || await file.length() != size) {
      return false;
    }
    return 'sha256:${await sha256.bind(file.openRead()).single}' == digest;
  }

  Future<DanmakuFaceModelInstallation> _readInstallation(File model) async {
    final name = p.basename(model.path);
    final metadata = File('${model.path}.json');
    final actualSize = await model.exists() ? await model.length() : 0;
    String? verifiedDigest;
    try {
      final data = await metadata.exists()
          ? jsonDecode(await metadata.readAsString())
          : null;
      if (data case {'size': final int size, 'digest': final String digest}
          when size > 0 && _sha256Pattern.hasMatch(digest)) {
        if (await _isValid(model, size, digest)) verifiedDigest = digest;
      }
    } on FormatException {
      // Keep the local entry visible so a damaged model can be deleted.
    }
    return (name: name, size: actualSize, digest: verifiedDigest);
  }

  @override
  Future<DanmakuFaceModels> readInstallations() async {
    final directory = await _modelsDirectory();
    if (!await directory.exists()) {
      return (installed: <DanmakuFaceModelInstallation>[], activeName: null);
    }
    final names = <String>{};
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is! File) continue;
      final basename = p.basename(entry.path);
      final name = basename.endsWith('.json')
          ? basename.substring(0, basename.length - 5)
          : basename;
      if (_isModelName(name)) names.add(name);
    }
    final installed = await Future.wait((names.toList()..sort()).map(
      (name) => _readInstallation(File(p.join(directory.path, name))),
    ));
    final selection = File(p.join(directory.path, 'selected'));
    final selected =
        await selection.exists() ? await selection.readAsString() : null;
    final verified = installed.where((model) => model.digest != null);
    final active = selected == null
        ? verified.firstOrNull
        : verified.where((model) => model.name == selected).firstOrNull;
    return (installed: installed, activeName: active?.name);
  }

  @override
  Future<void> delete(String name) async {
    final model = await _modelFile(name);
    for (final file in [model, File('${model.path}.json')]) {
      try {
        await file.delete();
      } on PathNotFoundException {
        // A partial installation may have only one of the two files.
      }
    }
  }

  @override
  Future<void> select(String name) async {
    final model = await _modelFile(name);
    if ((await _readInstallation(model)).digest == null) {
      throw StateError('Model is not verified');
    }
    await _saveSelection(model);
  }

  Future<void> _saveSelection(File model) async {
    final next = File(p.join(model.parent.path, 'selected.tmp'));
    await next.writeAsString(p.basename(model.path), flush: true);
    await next.rename(p.join(model.parent.path, 'selected'));
  }

  @override
  Future<List<DanmakuFaceModelRelease>> fetchRelease() async {
    final models = <DanmakuFaceModelRelease>[];
    final names = <String>{};
    if (await fetchReleaseJson() case {'assets': final List<dynamic> assets}) {
      for (final asset in assets) {
        if (asset
            case {
              'name': final String name,
              'size': final int size,
              'digest': final String digest,
              'browser_download_url': final String url,
            }
            when _isModelName(name) &&
                size > 0 &&
                _sha256Pattern.hasMatch(digest)) {
          final uri = Uri.tryParse(url);
          if (uri == null ||
              uri.scheme != 'https' ||
              uri.host != 'github.com' ||
              uri.userInfo.isNotEmpty ||
              uri.pathSegments.lastOrNull != name ||
              uri.pathSegments.take(5).join('/').toLowerCase() !=
                  'openanimeflow/animeflow-assets/releases/download/models' ||
              uri.pathSegments.length != 6 ||
              !names.add(name.toLowerCase())) {
            continue;
          }
          models.add(
              (name: name, size: size, sha256Digest: digest, downloadUrl: url));
        }
      }
      return models;
    }
    throw const FormatException('Missing face model release metadata');
  }

  @override
  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
    required void Function(double progress) onProgress,
  }) async {
    final model = await _modelFile(release.name);
    final transportRoute = switch (route) {
      DanmakuFaceModelRoute.ghProxy => UpdateDownloadRoute.ghProxy,
      DanmakuFaceModelRoute.github => UpdateDownloadRoute.github,
    };
    await model.parent.create(recursive: true);
    final staging = await model.parent.createTemp('download-');
    try {
      final partial = File(p.join(staging.path, release.name));
      final alreadyPresent =
          await _isValid(model, release.size, release.sha256Digest);
      if (!alreadyPresent) {
        await downloadFile(
          release.downloadUrl,
          partial.path,
          route: transportRoute,
          onReceiveProgress: (received, total) {
            if (received > release.size || total > release.size) {
              throw const FormatException(
                  'Unexpected face model download size');
            }
            onProgress(received / release.size);
          },
        );
        if (!await _isValid(partial, release.size, release.sha256Digest)) {
          throw const FormatException(
              'Unexpected face model download checksum');
        }
      }
      final metadata = File('${partial.path}.json');
      await metadata.writeAsString(
          jsonEncode({
            'size': release.size,
            'digest': release.sha256Digest,
          }),
          flush: true);
      if (!alreadyPresent) await partial.rename(model.path);
      await metadata.rename('${model.path}.json');
      await _saveSelection(model);
    } finally {
      await staging.delete(recursive: true);
    }
  }

  Future<LiteRtDanmakuFaceDetector> openDetector() async {
    final directory = await _modelsDirectory();
    final selection = File(p.join(directory.path, 'selected'));
    final name = await selection.exists()
        ? await selection.readAsString()
        : (await readInstallations()).activeName;
    if (name == null) throw StateError('No face model selected');
    return LiteRtDanmakuFaceDetector.open((await _modelFile(name)).path);
  }
}
