import 'dart:io';

import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:anime_flow/features/play/infrastructure/danmaku/downloaded_danmaku_face_model.dart';
import 'package:anime_flow/shared/models/download_info.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  const modelName = 'deepghs-face-detect-v1.4-n_float32.tflite';
  const modelUrl = 'https://github.com/openAnimeFlow/animeFlow-assets'
      '/releases/download/models/$modelName';
  final modelBytes = 'face model test fixture'.codeUnits;
  final unverified = (name: modelName, size: modelBytes.length, digest: null);
  final digest = 'sha256:${sha256.convert(modelBytes)}';
  final verified = (name: modelName, size: modelBytes.length, digest: digest);
  final metadata = {
    'assets': [
      {'name': 'other.tflite'},
      {
        'name': modelName,
        'size': modelBytes.length,
        'digest': digest,
        'browser_download_url': modelUrl,
      },
    ],
  };
  late Directory support;

  setUp(() async {
    support = await Directory.systemTemp.createTemp('animeflow-model-test-');
    addTearDown(() => support.delete(recursive: true));
  });

  test('installs the verified release using the selected route', () async {
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      fetchReleaseJson: () async => metadata,
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route, required onReceiveProgress}) async {
        downloads++;
        expect(route, UpdateDownloadRoute.ghProxy);
        expect(Uri.parse(url).pathSegments, [
          'openAnimeFlow',
          'animeFlow-assets',
          'releases',
          'download',
          'models',
          modelName,
        ]);
        expect(await File(path).exists(), isFalse);
        await File(path).writeAsBytes(modelBytes);
        onReceiveProgress(modelBytes.length, -1);
      },
    );
    final progress = <double>[];

    expect((await store.readInstallations()).installed.singleOrNull, isNull);
    final release = (await store.fetchRelease()).single;
    expect(release.size, modelBytes.length);
    expect(release.sha256Digest, digest);
    await store.download(
        release: release,
        route: DanmakuFaceModelRoute.ghProxy,
        onProgress: progress.add);
    expect(progress, [1.0]);
    final offline = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      fetchReleaseJson: () async => throw StateError('offline'),
      downloadFile: (_, __,
          {required route, required onReceiveProgress}) async {
        fail('Reading the installed model must not start a download');
      },
    );
    expect(
        (await offline.readInstallations()).installed.singleOrNull, verified);
    final model = await support.list(recursive: true).firstWhere(
          (entry) => p.basename(entry.path) == modelName,
        ) as File;
    await File('${model.path}.json').delete();
    expect(
        (await offline.readInstallations()).installed.singleOrNull, unverified);
    await store.download(
      release: release,
      route: DanmakuFaceModelRoute.ghProxy,
      onProgress: progress.add,
    );
    expect(downloads, 1);
    expect(
        (await offline.readInstallations()).installed.singleOrNull, verified);

    await model.writeAsBytes(List.filled(modelBytes.length, 0));
    expect(
        (await offline.readInstallations()).installed.singleOrNull, unverified);
    await store.download(
        release: release,
        route: DanmakuFaceModelRoute.ghProxy,
        onProgress: progress.add);
    expect(downloads, 2);
    await offline.delete(modelName);
    expect((await offline.readInstallations()).installed.singleOrNull, isNull);
    expect(await model.exists(), isFalse);
    expect(await File('${model.path}.json').exists(), isFalse);
    await offline.delete(modelName);
  });

  test('lists multiple release assets and persists the selected model',
      () async {
    const secondName = 'second-model.tflite';
    const secondUrl = 'https://github.com/openAnimeFlow/animeFlow-assets'
        '/releases/download/models/$secondName';
    final store = DownloadedDanmakuFaceModel(
      fetchReleaseJson: () async => {
        'assets': [
          ...metadata['assets']!,
          {
            'name': secondName,
            'size': modelBytes.length,
            'digest': digest,
            'browser_download_url': secondUrl,
          },
        ],
      },
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route, required onReceiveProgress}) async {
        expect([modelUrl, secondUrl], contains(url));
        expect(route, UpdateDownloadRoute.github);
        await File(path).writeAsBytes(modelBytes);
      },
    );
    final releases = await store.fetchRelease();
    expect(releases.map((release) => release.name), [modelName, secondName]);
    for (final release in releases) {
      await store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (_) {},
      );
    }
    final afterDownload = await store.readInstallations();
    expect(afterDownload.activeName, secondName);
    expect(afterDownload.installed.map((model) => model.name),
        [modelName, secondName]);
    await store.select(modelName);
    expect((await store.readInstallations()).activeName, modelName);
    await store.delete(secondName);
    final afterDelete = await store.readInstallations();
    expect(afterDelete.activeName, modelName);
    expect(afterDelete.installed, [verified]);
    await store.delete(modelName);
    expect((await store.readInstallations()).activeName, isNull);
  });
  test('discards corrupt bytes and retries through GitHub', () async {
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      fetchReleaseJson: () async => metadata,
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route, required onReceiveProgress}) async {
        final file = File(path);
        if (downloads++ == 0) {
          expect(route, UpdateDownloadRoute.ghProxy);
          final output = await file.open(mode: FileMode.write);
          await output.truncate(modelBytes.length);
          await output.close();
        } else {
          expect(route, UpdateDownloadRoute.github);
          await file.writeAsBytes(modelBytes);
        }
      },
    );

    final release = (await store.fetchRelease()).single;
    await expectLater(
      store.download(
          release: release,
          route: DanmakuFaceModelRoute.ghProxy,
          onProgress: (_) {}),
      throwsFormatException,
    );
    expect((await store.readInstallations()).installed.singleOrNull, isNull);
    expect(
      await support.list(recursive: true).any((entry) =>
          entry is File || p.basename(entry.path).startsWith('download-')),
      isFalse,
    );
    await store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (_) {});
    expect((await store.readInstallations()).installed.singleOrNull, verified);
  });

  test('skips an asset without a valid SHA-256 digest', () async {
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      fetchReleaseJson: () async => {
        'assets': [
          {
            'name': modelName,
            'size': modelBytes.length,
            'digest': 'invalid',
            'browser_download_url': modelUrl,
          },
        ],
      },
      downloadFile: (_, __,
          {required route, required onReceiveProgress}) async {
        fail('Invalid release metadata must not start a download');
      },
    );
    expect(await store.fetchRelease(), isEmpty);
  });
}
