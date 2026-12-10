import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/core/logger/app_log.dart';
import 'package:anime_flow/core/network/api/github_api.dart';
import 'package:anime_flow/core/network/core/network_exception.dart';
import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:anime_flow/features/play/infrastructure/danmaku/litert_danmaku_face_detector.dart';
import 'package:anime_flow/shared/models/download_info.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

final class DownloadedDanmakuFaceModel implements DanmakuFaceModelStore {
  DownloadedDanmakuFaceModel({
    required this.supportDirectory,
    required this.downloadFile,
  });

  static const _releaseApi = 'https://api.github.com/repos/openAnimeFlow'
      '/animeFlow-assets/releases/tags/models';
  static const _catalogUrl = 'https://raw.githubusercontent.com/openAnimeFlow'
      '/animeFlow-assets/main/models/catalog.json';
  static const _legacyApiVersion = 1;
  static final _sha256Pattern = RegExp(r'^sha256:[a-f0-9]{64}$');
  static final _filePattern =
      RegExp(r'^[^<>:"/\\|?*\x00-\x1f]+\.tflite$', caseSensitive: false);
  static final _reservedFile =
      RegExp(r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])\.', caseSensitive: false);

  final Future<Directory> Function() supportDirectory;
  final _installations = Lock();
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

  Directory _modelObjects(File model) =>
      Directory(p.join(model.parent.path, '.objects', p.basename(model.path)));

  File _modelContent(File model, String digest) =>
      File(p.join(_modelObjects(model).path, '${digest.substring(7)}.tflite'));

  Future<Map<String, DanmakuFaceModelDetails>> _readCatalog(
    RulesMirror mirror,
  ) async {
    Object? catalog;
    try {
      catalog = await GithubApi.fetchFile<Map<String, dynamic>>(
        _catalogUrl,
        mirror: mirror,
      ).timeout(const Duration(seconds: 8));
    } on NetworkException {
      return const {};
    } on FormatException {
      return const {};
    } on TimeoutException {
      return const {};
    }
    if (catalog
        case {'schemaVersion': 1, 'models': final List<Object?> models}) {
      return {
        for (final entry in models)
          if (entry
              case final Map<Object?, Object?> fields &&
                  {'assetName': final String name} when _isModelName(name))
            name: (
              apiVersion: _parseApiVersion(fields['apiVersion']),
              displayName: _localizedStrings(fields['displayName']),
            ),
      };
    }
    return const {};
  }

  static int? _parseApiVersion(Object? value) =>
      value is int && value > 0 ? value : null;

  static Map<String, String> _localizedStrings(Object? value) {
    if (value is! Map) return const {};
    return Map.unmodifiable({
      for (final entry in value.entries)
        if (entry
            case MapEntry(key: final String locale, value: final String text)
            when locale.isNotEmpty && text.trim().isNotEmpty)
          locale: text.trim(),
    });
  }

  Future<bool> _isValid(File file, int size, String digest) async {
    if (!await file.exists() || await file.length() != size) {
      return false;
    }
    return 'sha256:${await sha256.bind(file.openRead()).single}' == digest;
  }

  Future<({File content, DanmakuFaceModelInstallation installation})>
      _readInstallation(File model) async {
    var content = model;
    final metadata = File('${model.path}.json');
    String? verifiedDigest;
    int? apiVersion;
    try {
      final data = await metadata.exists()
          ? jsonDecode(await metadata.readAsString())
          : null;
      if (data
          case final Map<Object?, Object?> fields &&
              {'size': final int size, 'digest': final String digest}
          when size > 0 && _sha256Pattern.hasMatch(digest)) {
        if (fields['contentAddressed'] == true) {
          content = _modelContent(model, digest);
        }
        if (await _isValid(content, size, digest)) {
          verifiedDigest = digest;
          apiVersion = fields.containsKey('apiVersion')
              ? _parseApiVersion(fields['apiVersion'])
              : _legacyApiVersion;
        }
      }
    } on FormatException {
      // Keep the local entry visible so a damaged model can be deleted.
    }
    return (
      content: content,
      installation: (
        name: p.basename(model.path),
        size: await content.exists() ? await content.length() : 0,
        digest: verifiedDigest,
        apiVersion: apiVersion,
      ),
    );
  }

  @override
  Future<DanmakuFaceModels> readInstallations() =>
      _installations.synchronized(_readInstallations);

  Future<DanmakuFaceModels> _readInstallations() async {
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
      (name) async =>
          (await _readInstallation(File(p.join(directory.path, name))))
              .installation,
    ));
    final selection = File(p.join(directory.path, 'selected'));
    final selected =
        await selection.exists() ? await selection.readAsString() : null;
    final compatible = installed.where(canUseDanmakuModelInstallation);
    final active = selected == null
        ? compatible.firstOrNull
        : compatible.where((model) => model.name == selected).firstOrNull;
    return (installed: installed, activeName: active?.name);
  }

  @override
  Future<void> delete(String name) => _installations.synchronized(() async {
        final model = await _modelFile(name);
        try {
          await _modelObjects(model).delete(recursive: true);
        } on PathNotFoundException {
          // Legacy installations use only the two files beside this directory.
        }
        await _deleteFile(model);
        await _deleteFile(File('${model.path}.json'));
      });

  Future<void> _deleteFile(File file) async {
    try {
      await file.delete();
    } on PathNotFoundException {
      // A partial installation may be missing this file.
    }
  }

  @override
  Future<void> select(String name) => _installations.synchronized(() async {
        final model = await _modelFile(name);
        if (!canUseDanmakuModelInstallation(
            (await _readInstallation(model)).installation)) {
          throw StateError('Model is not verified or uses an unsupported API');
        }
        await _saveSelection(model);
      });

  Future<void> _saveSelection(File model) async {
    final next = File(p.join(model.parent.path, 'selected.tmp'));
    await next.writeAsString(p.basename(model.path), flush: true);
    await next.rename(p.join(model.parent.path, 'selected'));
  }

  @override
  Future<List<DanmakuFaceModelRelease>> fetchRelease({
    required DanmakuFaceModelRoute route,
  }) async {
    final mirror = switch (route) {
      DanmakuFaceModelRoute.github => RulesMirror.direct,
      DanmakuFaceModelRoute.ghProxy => RulesMirror.ghProxy,
    };
    final catalog = _readCatalog(mirror);
    final models = <DanmakuFaceModelRelease>[];
    final names = <String>{};
    final release = await GithubApi.fetchFile<Map<String, dynamic>>(
      _releaseApi,
      mirror: mirror,
    );
    if (release case {'assets': final List<dynamic> assets}) {
      final details = await catalog;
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
          models.add((
            name: name,
            size: size,
            sha256Digest: digest,
            downloadUrl: url,
            details: details[name],
          ));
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
    Future<void> Function()? beforeActivate,
  }) async {
    final apiVersion = release.details?.apiVersion;
    if (!supportsDanmakuModelApi(apiVersion)) {
      throw StateError('Unsupported model API version: $apiVersion');
    }
    final model = await _modelFile(release.name);
    final digest = release.sha256Digest;
    if (!_sha256Pattern.hasMatch(digest)) {
      throw const FormatException('Invalid face model checksum');
    }
    final transportRoute = switch (route) {
      DanmakuFaceModelRoute.ghProxy => UpdateDownloadRoute.ghProxy,
      DanmakuFaceModelRoute.github => UpdateDownloadRoute.github,
    };
    await model.parent.create(recursive: true);
    final staging = await model.parent.createTemp('download-');
    try {
      final partial = File(p.join(staging.path, release.name));
      final legacyContentValid = await _isValid(model, release.size, digest);
      final content = legacyContentValid ? model : _modelContent(model, digest);
      if (!legacyContentValid &&
          !await _isValid(content, release.size, digest)) {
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
        if (!await _isValid(partial, release.size, digest)) {
          throw const FormatException(
              'Unexpected face model download checksum');
        }
      }
      // The detector can finish opening the current model while the
      // download runs. Release it before locking the installation commit.
      await beforeActivate?.call();
      await _installations.synchronized(() async {
        if (await partial.exists()) {
          await content.parent.create(recursive: true);
          await partial.rename(content.path);
        } else if (!await content.exists()) {
          throw StateError('Verified model content is no longer available');
        }
        final metadata = File('${partial.path}.json');
        await metadata.writeAsString(
            jsonEncode({
              'size': release.size,
              'digest': digest,
              'apiVersion': apiVersion,
              if (!legacyContentValid) 'contentAddressed': true,
            }),
            flush: true);
        // Only publishing the receipt changes the installed model. An
        // interrupted update leaves the old receipt and its content intact.
        await metadata.rename('${model.path}.json');
        await _removeSupersededContent(model, content);
        await _saveSelection(model);
      });
    } finally {
      await staging.delete(recursive: true);
    }
  }

  Future<void> _removeSupersededContent(File model, File current) async {
    try {
      if (current.path != model.path) await _deleteFile(model);
      final objects = _modelObjects(model);
      if (!await objects.exists()) return;
      await for (final entry in objects.list(followLinks: false)) {
        if (entry is File && entry.path != current.path) {
          await _deleteFile(entry);
        }
      }
    } on FileSystemException catch (error, stackTrace) {
      // The new receipt is already committed. A later update or deletion can
      // remove a file still held open by the OS.
      logWarning('清理旧检测模型失败', error: error, stackTrace: stackTrace);
    }
  }

  Future<LiteRtDanmakuFaceDetector> openDetector() async {
    final content = await _installations.synchronized(() async {
      final directory = await _modelsDirectory();
      final selection = File(p.join(directory.path, 'selected'));
      final name = await selection.exists()
          ? await selection.readAsString()
          : (await _readInstallations()).activeName;
      if (name == null) throw StateError('No face model selected');
      final model = await _modelFile(name);
      final (content: content, installation: installation) =
          await _readInstallation(model);
      if (!canUseDanmakuModelInstallation(installation)) {
        throw StateError('Model is not verified or uses an unsupported API');
      }
      return content;
    });
    return LiteRtDanmakuFaceDetector.open(content.path);
  }
}
