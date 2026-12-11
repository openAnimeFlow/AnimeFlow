import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anime_flow/core/network/core/dio_factory.dart';
import 'package:anime_flow/features/play/application/danmaku_face_model_manager.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:anime_flow/features/play/infrastructure/danmaku/downloaded_danmaku_face_model.dart';
import 'package:anime_flow/shared/models/download_info.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  const modelName = 'deepghs-face-detect-v1.4-n_float32.tflite';
  const modelUrl = 'https://github.com/openAnimeFlow/animeFlow-assets'
      '/releases/download/models/$modelName';
  const catalogUrl = 'https://raw.githubusercontent.com/openAnimeFlow'
      '/animeFlow-assets/main/models/catalog.json';
  const proxy = 'https://gh-proxy.org/';
  final modelBytes = 'face model test fixture'.codeUnits;
  final unverified = (
    name: modelName,
    size: modelBytes.length,
    digest: null,
    apiVersion: null
  );
  final digest = 'sha256:${sha256.convert(modelBytes)}';
  final verified =
      (name: modelName, size: modelBytes.length, digest: digest, apiVersion: 1);
  late Directory support;
  late _ModelMetadataAdapter adapter;
  late Map<String, Object?> modelEntry;
  late String catalogBody;

  Directory modelsDirectory() => Directory(Platform.isMacOS
      ? p.join(support.path, 'AnimeFlow', 'models')
      : p.join(support.path, 'models'));

  File receipt() => File(p.join(modelsDirectory().path, '$modelName.json'));

  File content(String digest) => File(p.join(
        modelsDirectory().path,
        '.objects',
        modelName,
        '${digest.substring(7)}.tflite',
      ));

  setUp(() async {
    support = await Directory.systemTemp.createTemp('animeflow-model-test-');
    addTearDown(() => support.delete(recursive: true));
    modelEntry = {
      'assetName': modelName,
      'apiVersion': 1,
      'size': modelBytes.length,
      'digest': digest,
      'downloadUrl': modelUrl,
    };
    catalogBody = jsonEncode({
      'schemaVersion': 1,
      'models': [modelEntry],
    });
    adapter = _ModelMetadataAdapter((url) {
      if (url == catalogUrl || url == '$proxy$catalogUrl') {
        return ResponseBody.fromString(catalogBody, 200);
      }
      fail('Unexpected metadata request: $url');
    });
    final dio = DioFactory.rulesRepoDio;
    dio.interceptors.clear();
    dio.httpClientAdapter = adapter;
    addTearDown(DioFactory.reset);
  });

  test('reads every release from the catalog through the selected route',
      () async {
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, __,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        fail('Reading the catalog must not download a model');
      },
    );

    final github =
        await store.fetchRelease(route: DanmakuFaceModelRoute.github);
    final proxyRelease =
        await store.fetchRelease(route: DanmakuFaceModelRoute.ghProxy);

    expect(github.single.name, modelName);
    expect(proxyRelease.single.name, modelName);
    expect(
        adapter.requests,
        unorderedEquals([
          catalogUrl,
          '$proxy$catalogUrl',
        ]));
  });

  test('installs the verified release using the selected route', () async {
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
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
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
    expect(release.size, modelBytes.length);
    expect(release.sha256Digest, digest);
    expect(release.details?.apiVersion, 1);
    await store.download(
        release: release,
        route: DanmakuFaceModelRoute.ghProxy,
        onProgress: progress.add);
    expect(progress, [1.0]);
    final offline = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, __,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        fail('Reading the installed model must not start a download');
      },
    );
    expect(
        (await offline.readInstallations()).installed.singleOrNull, verified);
    final model = content(digest);
    final saved =
        jsonDecode(await receipt().readAsString()) as Map<String, dynamic>;
    expect(saved.remove('apiVersion'), 1);
    await receipt().writeAsString(jsonEncode(saved));
    expect((await offline.readInstallations()).installed.single, verified);
    await receipt().delete();
    expect((await offline.readInstallations()).installed, isEmpty);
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
    expect(adapter.requests, unorderedEquals([catalogUrl]));
    expect((await offline.readInstallations()).installed.singleOrNull, isNull);
    expect(await model.exists(), isFalse);
    expect(await receipt().exists(), isFalse);
    await offline.delete(modelName);
  });

  test(
      'keeps a legacy installation usable if a same-name update is interrupted',
      () async {
    final directory = await modelsDirectory().create(recursive: true);
    final legacy = File(p.join(directory.path, modelName));
    await legacy.writeAsBytes(modelBytes);
    await receipt().writeAsString(jsonEncode({
      'size': modelBytes.length,
      'digest': digest,
    }));

    final newBytes = 'updated model'.codeUnits;
    final newDigest = 'sha256:${sha256.convert(newBytes)}';
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        downloads++;
        await File(path).writeAsBytes(newBytes);
        // Force receipt staging to fail after the verified content is moved.
        await Directory('$path.json').create();
      },
    );
    final release = (
      name: modelName,
      size: newBytes.length,
      sha256Digest: newDigest,
      downloadUrl: modelUrl,
      details: (
        apiVersion: 1,
        displayName: const <String, String>{},
      ),
    );

    await store.select(modelName);
    await expectLater(
      store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (_) {},
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await content(newDigest).readAsBytes(), newBytes);
    expect(await legacy.readAsBytes(), modelBytes);
    final interrupted = await store.readInstallations();
    expect(interrupted.installed.single, verified);
    expect(interrupted.activeName, modelName);

    await store.download(
      release: release,
      route: DanmakuFaceModelRoute.github,
      onProgress: (_) {},
    );
    final installed = await store.readInstallations();
    expect(downloads, 1);
    expect(installed.activeName, modelName);
    expect(installed.installed.single.digest, newDigest);
    expect(await legacy.exists(), isFalse);
  });

  test('lists multiple release assets and persists the selected model',
      () async {
    const secondName = 'second-model.tflite';
    const secondUrl = 'https://github.com/openAnimeFlow/animeFlow-assets'
        '/releases/download/models/$secondName';
    catalogBody = jsonEncode({
      'schemaVersion': 1,
      'models': [
        modelEntry,
        {
          'assetName': secondName,
          'apiVersion': 1,
          'displayName': {'en': 'Character detection', 'zh': '人物检测', 'fr': ''},
          'size': modelBytes.length,
          'digest': digest,
          'downloadUrl': secondUrl,
        },
        {
          'assetName': 'catalog-only.tflite',
          'displayName': {'en': 'Unreleased'},
        },
        {
          'assetName': 'outside.tflite',
          'size': modelBytes.length,
          'digest': digest,
          'downloadUrl': 'https://example.com/wrong.tflite',
        },
      ],
    });
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        expect([modelUrl, secondUrl], contains(url));
        expect(route, UpdateDownloadRoute.github);
        await File(path).writeAsBytes(modelBytes);
      },
    );
    final releases =
        await store.fetchRelease(route: DanmakuFaceModelRoute.github);
    expect(releases.map((release) => release.name), [modelName, secondName]);
    expect(releases.first.details?.displayName, isEmpty);
    expect(releases.last.details?.displayName,
        {'en': 'Character detection', 'zh': '人物检测'});
    expect(releases.last.size, modelBytes.length);
    expect(releases.last.downloadUrl, secondUrl);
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
    final manager = DanmakuFaceModelManager(store);
    final changes = <String>[];
    manager.registerDetector(() async => changes.add('release detector'));
    void onActivating() => changes.add('change active model');
    await manager.delete(secondName, onActivating: onActivating);
    expect(changes, isEmpty);
    final afterDelete = await store.readInstallations();
    expect(afterDelete.activeName, modelName);
    expect(afterDelete.installed, [verified]);
    await manager.delete(modelName, onActivating: onActivating);
    expect(changes, ['change active model', 'release detector']);
    expect((await store.readInstallations()).activeName, isNull);
  });

  test('keeps the detector active until a downloaded update is verified',
      () async {
    final nextBytes = 'updated model'.codeUnits;
    final nextDigest = 'sha256:${sha256.convert(nextBytes)}';
    final events = <String>[];
    var corruptUpdate = true;
    late final DownloadedDanmakuFaceModel store;
    store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        if (url == modelUrl) {
          await File(path).writeAsBytes(modelBytes);
          return;
        }
        events.add('download');
        final models = await store.readInstallations();
        expect(models.installed.single, verified);
        expect(models.activeName, modelName);
        await File(path).writeAsBytes(corruptUpdate ? modelBytes : nextBytes);
      },
    );
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
    await store.download(
      release: release,
      route: DanmakuFaceModelRoute.github,
      onProgress: (_) {},
    );
    final update = (
      name: release.name,
      size: nextBytes.length,
      sha256Digest: nextDigest,
      downloadUrl: '$modelUrl?update',
      details: release.details,
    );
    final manager = DanmakuFaceModelManager(store);
    manager.registerDetector(() async {
      events.add('release detector');
      expect((await store.readInstallations()).installed.single, verified);
    });
    Future<void> installUpdate() => manager.download(
          release: update,
          route: DanmakuFaceModelRoute.github,
          onProgress: (_) {},
          onActivating: () => events.add('activate'),
        );

    await expectLater(installUpdate(), throwsFormatException);
    expect(events, ['download']);
    corruptUpdate = false;
    await installUpdate().timeout(const Duration(seconds: 5));
    expect(events, ['download', 'download', 'activate', 'release detector']);
    expect(
        (await store.readInstallations()).installed.single.digest, nextDigest);
  });

  test('lists the current installation and an unsupported update separately',
      () {
    final entry = listDanmakuFaceModels(
      (installed: [verified], activeName: modelName),
      [
        (
          name: modelName,
          size: 123,
          sha256Digest: 'new digest',
          downloadUrl: modelUrl,
          details: (
            apiVersion: danmakuModelApiVersion + 1,
            displayName: const <String, String>{},
          ),
        ),
      ],
    ).single;
    expect(entry.isActive, isTrue);
    expect(entry.canUseInstallation, isTrue);
    expect(entry.installation, verified);
    expect(entry.availableDownload?.size, 123);
    expect(entry.canDownload, isFalse);
  });

  test('a downloading release keeps its catalog position', () {
    const secondName = 'second-model.tflite';
    final releases = [
      (
        name: modelName,
        size: modelBytes.length,
        sha256Digest: digest,
        downloadUrl: modelUrl,
        details: (apiVersion: 1, displayName: const <String, String>{}),
      ),
      (
        name: secondName,
        size: modelBytes.length,
        sha256Digest: digest,
        downloadUrl: modelUrl,
        details: (apiVersion: 1, displayName: const <String, String>{}),
      ),
    ];
    // The page appends the release being downloaded, which repeats an entry
    // already present in the catalog response.
    final entries = listDanmakuFaceModels(
      (installed: const <DanmakuFaceModelInstallation>[], activeName: null),
      [...releases, releases.first],
    );

    expect(entries.map((entry) => entry.name), [modelName, secondName]);
  });
  test('discards corrupt bytes and retries through GitHub', () async {
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (url, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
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

    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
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

  test('reports an unusable catalog instead of an empty release list',
      () async {
    for (final body in [
      'null',
      '{',
      jsonEncode({'models': []})
    ]) {
      catalogBody = body;
      final store = DownloadedDanmakuFaceModel(
        supportDirectory: () async => support,
        downloadFile: (_, __,
            {required route,
            required onReceiveProgress,
            CancelToken? cancelToken}) async {
          fail('A broken catalog must not start a download');
        },
      );
      await expectLater(
        store.fetchRelease(route: DanmakuFaceModelRoute.github),
        throwsFormatException,
      );
    }
  });

  test('skips a catalog entry without a valid SHA-256 digest', () async {
    catalogBody = jsonEncode({
      'schemaVersion': 1,
      'models': [
        {...modelEntry, 'digest': 'invalid'},
        {...modelEntry, 'assetName': 'wrong-name.tflite'},
        {...modelEntry, 'downloadUrl': 'https://example.com/$modelName'},
        {...modelEntry, 'size': 0},
      ],
    });
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, __,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        fail('Invalid release metadata must not start a download');
      },
    );
    expect(
        await store.fetchRelease(route: DanmakuFaceModelRoute.github), isEmpty);
  });

  test('blocks downloads that require a newer or unknown API', () async {
    for (final version in [danmakuModelApiVersion + 1, null]) {
      final entry = {...modelEntry};
      if (version == null) {
        entry.remove('apiVersion');
      } else {
        entry['apiVersion'] = version;
      }
      catalogBody = jsonEncode({
        'schemaVersion': 1,
        'models': [entry],
      });
      final store = DownloadedDanmakuFaceModel(
        supportDirectory: () async => support,
        downloadFile: (_, __,
            {required route,
            required onReceiveProgress,
            CancelToken? cancelToken}) async {
          fail('An unsupported model must not start a download');
        },
      );
      final release =
          (await store.fetchRelease(route: DanmakuFaceModelRoute.github))
              .single;
      expect(release.details?.apiVersion, version);
      await expectLater(
        store.download(
          release: release,
          route: DanmakuFaceModelRoute.github,
          onProgress: (_) {},
        ),
        throwsStateError,
      );
    }
    expect(await support.list().isEmpty, isTrue);
  });

  test('an installed model requiring a newer API cannot be selected or opened',
      () async {
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, path,
              {required route,
              required onReceiveProgress,
              CancelToken? cancelToken}) =>
          File(path).writeAsBytes(modelBytes),
    );
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
    await store.download(
      release: release,
      route: DanmakuFaceModelRoute.github,
      onProgress: (_) {},
    );
    const newerVersion = danmakuModelApiVersion + 1;
    final saved = jsonDecode(await receipt().readAsString()) as Map;
    await receipt()
        .writeAsString(jsonEncode({...saved, 'apiVersion': newerVersion}));
    final models = await store.readInstallations();
    expect(models.installed.single.apiVersion, newerVersion);
    expect(models.activeName, isNull);
    await expectLater(store.select(modelName), throwsStateError);
    await expectLater(
      store.openDetector(),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        contains('unsupported API'),
      )),
    );
    await store.delete(modelName);
    expect((await store.readInstallations()).installed, isEmpty);
  });

  test('cancelling a download discards the transfer and keeps the model list',
      () async {
    CancelToken? transportToken;
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, path,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        transportToken = cancelToken;
        final half = modelBytes.length ~/ 2;
        onReceiveProgress(half, modelBytes.length);
        await File(path).writeAsBytes(modelBytes.sublist(0, half));
      },
    );
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
    final cancellation = DanmakuFaceModelDownloadCancellation();
    final progress = <double>[];

    await expectLater(
      store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (value) {
          progress.add(value);
          cancellation.cancel();
        },
        cancellation: cancellation,
      ),
      throwsA(isA<DanmakuFaceModelDownloadCancelled>()),
    );

    expect(progress, [modelBytes.length ~/ 2 / modelBytes.length]);
    expect(transportToken?.isCancelled, isTrue);
    expect((await store.readInstallations()).installed, isEmpty);
    expect(
      await support
          .list(recursive: true)
          .any((entry) => p.basename(entry.path).startsWith('download-')),
      isFalse,
    );
  });

  test('maps a transport cancellation to the domain cancellation', () async {
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, __,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.cancel,
        );
      },
    );
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;

    await expectLater(
      store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (_) {},
      ),
      throwsA(isA<DanmakuFaceModelDownloadCancelled>()),
    );
    expect((await store.readInstallations()).installed, isEmpty);
  });

  test('a download cancelled before it starts transfers nothing', () async {
    var downloads = 0;
    final store = DownloadedDanmakuFaceModel(
      supportDirectory: () async => support,
      downloadFile: (_, __,
          {required route,
          required onReceiveProgress,
          CancelToken? cancelToken}) async {
        downloads++;
      },
    );
    final release =
        (await store.fetchRelease(route: DanmakuFaceModelRoute.github)).single;
    final cancellation = DanmakuFaceModelDownloadCancellation()..cancel();

    await expectLater(
      store.download(
        release: release,
        route: DanmakuFaceModelRoute.github,
        onProgress: (_) {},
        cancellation: cancellation,
      ),
      throwsA(isA<DanmakuFaceModelDownloadCancelled>()),
    );
    expect(downloads, 0);
    expect((await store.readInstallations()).installed, isEmpty);
  });
}

final class _ModelMetadataAdapter implements HttpClientAdapter {
  _ModelMetadataAdapter(this.respond);

  final ResponseBody Function(String url) respond;
  final requests = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final url = options.uri.toString();
    requests.add(url);
    return respond(url);
  }

  @override
  void close({bool force = false}) {}
}
