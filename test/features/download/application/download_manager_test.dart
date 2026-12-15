import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:anime_flow/features/download/domain/download_directory_failure.dart';
import 'package:anime_flow/features/download/application/download_http_client.dart';
import 'package:anime_flow/features/download/application/download_manager.dart';
import 'package:anime_flow/features/download/application/download_directory/download_directory_platform.dart';
import 'package:anime_flow/features/download/domain/download_episode.dart';
import 'package:anime_flow/features/download/domain/download_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

var _transientDirectAttempts = 0;
var _transientSegmentAttempts = 0;
var _serverRequests = 0;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Method-channel tests need a binding; download tests use a real loopback server.
  HttpOverrides.global = null;
  late Directory tempDir;
  late HttpServer server;
  late Uri baseUri;
  late void Function(HttpRequest) serveDirectRanges;

  setUp(() async {
    // Unit tests use local desktop paths; mobile checks have explicit overrides.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    tempDir = Directory.systemTemp.createTempSync(
      'anime_flow_download_manager_test_',
    );
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUri = Uri.parse('http://${server.address.host}:${server.port}');
    _transientDirectAttempts = 0;
    _transientSegmentAttempts = 0;
    _serverRequests = 0;
    _serveRequests(server, (request) => serveDirectRanges(request));
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await server.close(force: true);
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('DownloadManager', () {
    test('unwritable folders fail before any media request', () async {
      final platform = _WriteCheckingPlatform()..writable = false;
      final manager = DownloadManager(
        httpClient: DownloadHttpClient(dio: Dio()),
        directoryPlatform: platform,
        baseDirectoryProvider: () async => tempDir.path,
      );
      final episode = _episode(url: 'unwritable');
      final failed = _waitForStatus(manager, DownloadStatus.failed);
      await manager.enqueue(_request(
        episode: episode,
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
      ));
      expect((await failed).errorMessage,
          DownloadDirectoryNotWritableException.errorCode);
      expect(platform.checkedDirectories, hasLength(1));
      expect(_serverRequests, 0);
    });

    test('resume rechecks an existing folder and preserves its partial file',
        () async {
      final directory = Directory(p.join(tempDir.path, 'source_1', 'existing'));
      await directory.create(recursive: true);
      final partial = File(p.join(directory.path, 'video.mp4.tmp'));
      await partial.writeAsString('direct-');
      final episode = _episode(url: 'range')
        ..downloadDirectory = directory.path;
      final platform = _WriteCheckingPlatform()..writable = false;
      final manager = DownloadManager(
        httpClient: DownloadHttpClient(dio: Dio()),
        directoryPlatform: platform,
        baseDirectoryProvider: () async => throw StateError('Use the old root'),
      );
      final request = _request(
        episode: episode,
        episodeUrl: 'range',
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/range.mp4').toString(),
      );
      final failed = _waitForStatus(manager, DownloadStatus.failed);
      await manager.resume(request);
      expect((await failed).errorMessage,
          DownloadDirectoryNotWritableException.errorCode);
      expect(partial.readAsStringSync(), 'direct-');
      expect(episode.downloadDirectory, directory.path);
      expect(_serverRequests, 0);

      platform.writable = true;
      final completed = _waitForCompletion(manager);
      await manager.resume(request);
      await completed;
      expect(platform.checkedDirectories, [directory.path, directory.path]);
      expect(File(episode.localMediaPath).readAsStringSync(), 'direct-body');
      expect(episode.errorMessage, isEmpty);
      expect(directory.listSync().map((file) => p.basename(file.path)),
          ['video.mp4']);
    });

    test('a file occupying the directory yields a storage error and is kept',
        () async {
      final file = File(p.join(tempDir.path, 'not-directory'))
        ..writeAsStringSync('keep');
      final episode = _episode(url: 'not-directory')
        ..downloadDirectory = file.path;
      final manager = _manager(tempDir);
      final failed = _waitForStatus(manager, DownloadStatus.failed);
      await manager.enqueue(_request(
        episode: episode,
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
      ));
      expect((await failed).errorMessage,
          DownloadDirectoryNotWritableException.errorCode);
      expect(file.readAsStringSync(), 'keep');
      expect(_serverRequests, 0);
    });

    for (final wrapped in [false, true]) {
      test('filesystem failures after preflight get a storage error ($wrapped)',
          () async {
        final manager = DownloadManager(
          httpClient: _FilesystemFailingHttpClient(wrapped),
          baseDirectoryProvider: () async => tempDir.path,
        );
        final episode = _episode(url: 'disk-full');
        final failed = _waitForStatus(manager, DownloadStatus.failed);
        await manager.enqueue(_request(
          episode: episode,
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
        ));
        expect((await failed).errorMessage,
            DownloadDirectoryNotWritableException.errorCode);
      });
    }

    test('macOS resumes the old root even when the new setting is inaccessible',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      const channel = MethodChannel('anime_flow/download_directory');
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        expect(call.method, 'restoreAccess');
        return (call.arguments as Map)['path'];
      });
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      final episodeDir = p.join(tempDir.path, 'source_1', 'old-episode');
      await Directory(episodeDir).create(recursive: true);
      await File(p.join(episodeDir, 'video.mp4.tmp')).writeAsString('direct-');
      final episode = _episode(url: 'range')..downloadDirectory = episodeDir;
      final manager = DownloadManager(
        httpClient: DownloadHttpClient(dio: Dio()),
        baseDirectoryProvider: () async => throw StateError('New root denied'),
      );
      final completed = _waitForCompletion(manager);
      await manager.resume(_request(
        episode: episode,
        episodeUrl: 'range',
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/range.mp4').toString(),
      ));
      await completed;
      expect(File(episode.localMediaPath).readAsStringSync(), 'direct-body');
      expect(episode.downloadDirectory, episodeDir);
      expect(calls, ['restoreAccess']);
    });

    test('macOS denied grants fail before creating a download directory',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      const channel = MethodChannel('anime_flow/download_directory');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => null);
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      final episodeDir = p.join(tempDir.path, 'denied');
      final episode = _episode(url: 'denied')..downloadDirectory = episodeDir;
      final manager = _manager(tempDir);
      final failed = _waitForStatus(manager, DownloadStatus.failed);
      await manager.enqueue(_request(
        episode: episode,
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
      ));
      expect((await failed).errorMessage,
          contains('download_directory_access_denied'));
      expect(Directory(episodeDir).existsSync(), isFalse);
    });

    test('iOS resumes an old custom download in its fixed directory', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final oldDirectory = Directory(p.join(tempDir.path, 'old-custom', '1'))
        ..createSync(recursive: true);
      final oldFile = File(p.join(oldDirectory.path, 'video.mp4'))
        ..writeAsStringSync('old-content');
      final episode = _episode(url: 'old-custom')
        ..downloadDirectory = oldDirectory.path
        ..localMediaPath = oldFile.path;
      final root = p.join(tempDir.path, 'app-support', 'downloads');
      final manager = DownloadManager(
        httpClient: DownloadHttpClient(dio: Dio()),
        baseDirectoryProvider: () async => root,
      );
      final completed = _waitForCompletion(manager);
      await manager.resume(_request(
        episode: episode,
        baseUri: baseUri,
        networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
      ));
      await completed;
      expect(p.isWithin(root, episode.downloadDirectory), isTrue);
      expect(File(episode.localMediaPath).readAsStringSync(), 'direct-body');
      expect(oldFile.readAsStringSync(), 'old-content');
    });

    test('downloads direct media to video file', () async {
      final episode = _episode(url: 'direct');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(result.mediaType, 'direct');
      expect(result.progressPercent, 100);
      expect(result.localMediaPath.endsWith('video.mp4'), isTrue);
      expect(File(result.localMediaPath).readAsStringSync(), 'direct-body');
    });

    test('isolates files for different lines of the same episode', () async {
      final first = _episode(url: 'line-one');
      final second = _episode(url: 'line-two')..lineIndex = 1;
      final manager = _manager(tempDir);
      final completed = <DownloadEpisode>[];
      final allCompleted = Completer<void>();
      manager.onProgress = (_, __, episode, ___) {
        if (episode.status == DownloadStatus.completed) {
          completed.add(episode);
          if (completed.length == 2 && !allCompleted.isCompleted) {
            allCompleted.complete();
          }
        }
      };

      await manager.enqueue(
        _request(
          episode: first,
          episodeUrl: 'line-one',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
        ),
      );
      await manager.enqueue(
        _request(
          episode: second,
          episodeUrl: 'line-two',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct.mp4').toString(),
        ),
      );
      await allCompleted.future.timeout(const Duration(seconds: 5));

      expect(completed, hasLength(2));
      expect(first.downloadDirectory, isNot(second.downloadDirectory));
    });

    test('downloads direct media without playlist probing', () async {
      final episode = _episode(url: 'direct-no-probe');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'direct-no-probe',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct-no-probe.mp4').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(File(result.localMediaPath).readAsStringSync(), 'no-probe-body');
    });

    test('retries direct media without referer after client error', () async {
      final episode = _episode(url: 'direct-referer-retry');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'direct-referer-retry',
          baseUri: baseUri,
          networkMediaUrl:
              baseUri.resolve('/direct-referer-retry.mp4').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(File(result.localMediaPath).readAsStringSync(), 'retry-body');
    });

    test('retries transient direct media failures', () async {
      final episode = _episode(url: 'transient-direct');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'transient-direct',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/transient-direct.mp4').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(File(result.localMediaPath).readAsStringSync(), 'retry-body');
      expect(_transientDirectAttempts, 3);
    });

    test('resumes direct media from existing tmp file with Range header',
        () async {
      final episode = _episode(url: 'range');
      final episodeDir = p.join(tempDir.path, 'source_1', '1');
      await Directory(episodeDir).create(recursive: true);
      await File(p.join(episodeDir, 'video.mp4.tmp')).writeAsString('direct-');
      episode.downloadDirectory = episodeDir;
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'range',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/range.mp4').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(File(result.localMediaPath).readAsStringSync(), 'direct-body');
    });

    group('direct byte ranges', () {
      const blockSize = 1024;
      const tag = '"video-v1"';
      final payload = List.generate(3500, (index) => index % 251);
      late DownloadManager manager;
      late DownloadEpisode episode;
      late DownloadRequest request;
      late File temporaryFile;

      setUp(() async {
        final directory = Directory(p.join(tempDir.path, 'source_1', '1'));
        await directory.create(recursive: true);
        temporaryFile = File(p.join(directory.path, 'video.mp4.tmp'));
        manager = _manager(tempDir);
        episode = _episode(url: 'direct-ranges')
          ..downloadDirectory = directory.path;
        request = _request(
          episode: episode,
          episodeUrl: episode.episodeUrl,
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/direct-ranges.mp4').toString(),
        );
      });

      void sendRange(HttpResponse response, int offset, int end,
          {int? total, List<int>? body}) {
        response.statusCode = HttpStatus.partialContent;
        response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $offset-$end/${total ?? payload.length}',
        );
        response.add(body ?? payload.sublist(offset, end + 1));
      }

      test('continues capped 206 responses until the whole file is written',
          () async {
        final ranges = <String?>[];
        final validators = <String?>[];
        final bytesBeforeRequest = <int>[];
        final publishedBeforeRequest = <bool>[];
        serveDirectRanges = (request) {
          final range = request.headers.value(HttpHeaders.rangeHeader);
          ranges.add(range);
          validators.add(request.headers.value(HttpHeaders.ifRangeHeader));
          bytesBeforeRequest.add(episode.totalBytes);
          publishedBeforeRequest.add(
            File(p.join(temporaryFile.parent.path, 'video.mp4')).existsSync(),
          );
          final offset = range == null
              ? 0
              : int.parse(range.substring(6, range.length - 1));
          request.response.headers.set(HttpHeaders.etagHeader, tag);
          sendRange(request.response, offset,
              min(offset + blockSize, payload.length) - 1);
        };

        final done = _waitForCompletion(manager);
        await manager.enqueue(request);
        final result = await done;

        expect(ranges, [null, 'bytes=1024-', 'bytes=2048-', 'bytes=3072-']);
        expect(validators, [null, tag, tag, tag]);
        expect(bytesBeforeRequest, [0, 1024, 2048, 3072]);
        expect(publishedBeforeRequest, everyElement(isFalse));
        expect(await File(result.localMediaPath).readAsBytes(), payload);
        expect(result.totalSizeBytes, payload.length);
        expect(result.progressPercent, 100);
        expect(await temporaryFile.exists(), isFalse);
        expect(await File('${temporaryFile.path}.etag').exists(), isFalse);
      });

      for (final invalid in ['offset', 'total', 'etag', 'short', 'long']) {
        test('fails when a continuation has an invalid $invalid', () async {
          serveDirectRanges = (request) {
            final response = request.response;
            if (request.headers.value(HttpHeaders.rangeHeader) == null) {
              response.headers.set(HttpHeaders.etagHeader, tag);
              sendRange(response, 0, blockSize - 1);
              return;
            }
            response.headers.set(
              HttpHeaders.etagHeader,
              invalid == 'etag' ? '"video-v2"' : tag,
            );
            final bodyLength = switch (invalid) {
              'short' => blockSize - 1,
              'long' => blockSize + 1,
              _ => blockSize,
            };
            sendRange(
              response,
              invalid == 'offset' ? blockSize - 1 : blockSize,
              2 * blockSize - 1,
              total: invalid == 'total' ? payload.length + 1 : payload.length,
              body: payload.sublist(blockSize, blockSize + bodyLength),
            );
          };

          final done = _waitForStatus(manager, DownloadStatus.failed);
          await manager.enqueue(request);
          final result = await done;

          expect(result.localMediaPath, isEmpty);
          expect(result.progressPercent, lessThan(100));
          if (invalid == 'total' || invalid == 'etag') {
            expect(await temporaryFile.exists(), isFalse);
          } else {
            final prefix = await temporaryFile.readAsBytes();
            expect(prefix.length, inInclusiveRange(blockSize, 2 * blockSize));
            expect(prefix, payload.sublist(0, prefix.length));
          }
        });
      }

      test('keeps an existing prefix when the full response is empty',
          () async {
        final prefix = payload.sublist(0, blockSize);
        await temporaryFile.writeAsBytes(prefix);
        serveDirectRanges = (request) => request.response.contentLength = 0;

        final done = _waitForStatus(manager, DownloadStatus.failed);
        await manager.resume(request);
        final result = await done;

        expect(result.localMediaPath, isEmpty);
        expect(result.totalBytes, prefix.length);
        expect(await temporaryFile.readAsBytes(), prefix);
      });

      for (final status in [
        HttpStatus.ok,
        HttpStatus.requestedRangeNotSatisfiable
      ]) {
        test('recovers from HTTP $status on a legacy resume', () async {
          await temporaryFile.writeAsBytes(payload.sublist(0, blockSize));
          final ranges = <String?>[];
          serveDirectRanges = (request) {
            final range = request.headers.value(HttpHeaders.rangeHeader);
            ranges.add(range);
            if (range != null &&
                status == HttpStatus.requestedRangeNotSatisfiable) {
              request.response.statusCode = status;
            } else {
              request.response.add(payload.reversed.toList());
            }
          };

          final done = _waitForCompletion(manager);
          await manager.resume(request);
          final result = await done;

          expect(ranges, [
            'bytes=1024-',
            if (status == HttpStatus.requestedRangeNotSatisfiable) null,
          ]);
          expect(await File(result.localMediaPath).readAsBytes(),
              payload.reversed.toList());
        });
      }

      test('validates a completed temporary file after pausing and resuming',
          () async {
        serveDirectRanges = (request) {
          request.response.headers.set(HttpHeaders.etagHeader, tag);
          sendRange(request.response, 0, payload.length - 1);
        };
        final paused = Completer<void>();
        manager.onProgress = (_, __, current, ___) {
          if (current.status == DownloadStatus.downloading &&
              current.totalBytes == payload.length) {
            manager.pause(request.recordKey, request.episodeUrl);
          } else if (current.status == DownloadStatus.paused) {
            paused.complete();
          }
        };
        await manager.enqueue(request);
        await paused.future.timeout(const Duration(seconds: 10));
        expect(await temporaryFile.readAsBytes(), payload);

        String? range;
        String? ifRange;
        serveDirectRanges = (request) {
          range = request.headers.value(HttpHeaders.rangeHeader);
          ifRange = request.headers.value(HttpHeaders.ifRangeHeader);
          request.response
            ..statusCode = HttpStatus.requestedRangeNotSatisfiable
            ..headers.set(HttpHeaders.etagHeader, tag)
            ..headers.set(
                HttpHeaders.contentRangeHeader, 'bytes */${payload.length}');
        };
        final done = _waitForCompletion(manager);
        await manager.resume(request);
        final result = await done;

        expect(range, 'bytes=${payload.length}-');
        expect(ifRange, tag);
        expect(await File(result.localMediaPath).readAsBytes(), payload);
      });
    });

    test('downloads m3u8 playlist segments and builds local playlist',
        () async {
      final episode = _episode(url: 'm3u8');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'm3u8',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/playlist.m3u8').toString(),
        ),
      );

      final result = await completed;
      final episodeDir = Directory(result.downloadDirectory);

      expect(result.status, DownloadStatus.completed);
      expect(result.mediaType, 'm3u8');
      expect(result.downloadedSegments, 2);
      expect(result.progressPercent, 100);
      expect(File(p.join(episodeDir.path, 'seg_00000.ts')).readAsStringSync(),
          'segment-0');
      expect(File(p.join(episodeDir.path, 'seg_00001.ts')).readAsStringSync(),
          'segment-1');
      expect(File(p.join(episodeDir.path, 'key_0.key')).readAsStringSync(),
          'secret-key');

      final playlist = File(result.localMediaPath).readAsStringSync();
      expect(playlist, contains('seg_00000.ts'));
      expect(playlist, contains('seg_00001.ts'));
      expect(playlist, contains('URI="key_0.key"'));
    });

    test('downloads a captured local m3u8 playlist', () async {
      final playlistPath = p.join(tempDir.path, 'captured.m3u8');
      await File(playlistPath).writeAsString('''
#EXTM3U
#EXT-X-TARGETDURATION:5
#EXT-X-PLAYLIST-TYPE:VOD
#EXT-X-KEY:METHOD=AES-128,URI="${baseUri.resolve('/key.key')}"
#EXTINF:5,
${baseUri.resolve('/seg0.ts')}
#EXTINF:5,
${baseUri.resolve('/seg1.ts')}
#EXT-X-ENDLIST
''');
      final manager = _manager(tempDir);
      final completed = _waitForCompletion(manager);

      await manager.enqueue(
        _request(
          episode: _episode(url: 'local-m3u8'),
          episodeUrl: 'local-m3u8',
          baseUri: baseUri,
          networkMediaUrl: playlistPath,
        ),
      );

      final result = await completed;
      expect(result.status, DownloadStatus.completed);
      expect(result.downloadedSegments, 2);
      expect(
        File(p.join(result.downloadDirectory, 'seg_00001.ts'))
            .readAsStringSync(),
        'segment-1',
      );
    });

    test('retries transient m3u8 segment failures', () async {
      final episode = _episode(url: 'm3u8-retry');
      final manager = _manager(tempDir);

      final completed = _waitForCompletion(manager);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'm3u8-retry',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/playlist-retry.m3u8').toString(),
        ),
      );

      final result = await completed;

      expect(result.status, DownloadStatus.completed);
      expect(_transientSegmentAttempts, 3);
      expect(
        File(p.join(result.downloadDirectory, 'seg_00000.ts'))
            .readAsStringSync(),
        'retry-segment',
      );
    });

    test('rejects live m3u8 playlists', () async {
      final episode = _episode(url: 'live-m3u8');
      final manager = _manager(tempDir);

      final failed = _waitForStatus(manager, DownloadStatus.failed);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'live-m3u8',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/live.m3u8').toString(),
        ),
      );

      final result = await failed;

      expect(result.errorMessage, contains('不支持下载直播流'));
    });

    test('pauses direct media without surfacing control exception', () async {
      final episode = _episode(url: 'slow-direct');
      final manager = _manager(tempDir);

      final paused = _waitForStatus(manager, DownloadStatus.paused);
      await manager.enqueue(
        _request(
          episode: episode,
          episodeUrl: 'slow-direct',
          baseUri: baseUri,
          networkMediaUrl: baseUri.resolve('/slow-direct.mp4').toString(),
        ),
      );
      manager.pause('source_1', 'slow-direct');

      final result = await paused;

      expect(result.status, DownloadStatus.paused);
      expect(result.errorMessage, isEmpty);
    });

    test('deletes episode download directory', () async {
      final episodeDir = p.join(tempDir.path, 'source_1', '1');
      await Directory(episodeDir).create(recursive: true);
      await File(p.join(episodeDir, 'video.mp4')).writeAsString('body');
      final episode = _episode(url: 'delete')..downloadDirectory = episodeDir;
      final manager = _manager(tempDir);

      await manager.deleteEpisodeFiles(episode);

      expect(Directory(episodeDir).existsSync(), isFalse);
    });

    test('deletes downloads created under an old download root', () async {
      final oldRoot = p.join(tempDir.path, 'old-downloads');
      final newRoot = p.join(tempDir.path, 'new-downloads');
      final episodeDir = p.join(oldRoot, 'source_1', '1');
      await Directory(episodeDir).create(recursive: true);
      await File(p.join(episodeDir, 'video.mp4')).writeAsString('body');
      final episode = _episode(url: 'old-root')..downloadDirectory = episodeDir;
      final manager = DownloadManager(
        httpClient: DownloadHttpClient(dio: Dio()),
        baseDirectoryProvider: () async => newRoot,
      );

      await manager.deleteEpisodeFiles(episode);

      expect(Directory(episodeDir).existsSync(), isFalse);
      expect(Directory(oldRoot).existsSync(), isTrue);
    });
  });
}

DownloadManager _manager(Directory tempDir) {
  return DownloadManager(
    httpClient: DownloadHttpClient(dio: Dio()),
    baseDirectoryProvider: () async => tempDir.path,
    maxParallelEpisodes: 1,
    maxParallelSegments: 2,
  );
}

DownloadRequest _request({
  required DownloadEpisode episode,
  required Uri baseUri,
  required String networkMediaUrl,
  String episodeUrl = 'direct',
}) {
  return DownloadRequest(
    recordKey: 'source_1',
    subjectId: 1,
    sourceName: 'source',
    episodeUrl: episodeUrl,
    networkMediaUrl: networkMediaUrl,
    httpHeaders: {'referer': baseUri.toString()},
    episode: episode,
  );
}

DownloadEpisode _episode({required String url}) {
  return DownloadEpisode(
    episodeUrl: url,
    bangumiEpisodeId: 10,
    episodeSort: 1,
    episodeIndex: 1,
    episodeTitle: 'Episode 1',
    lineIndex: 0,
    sourceName: 'source',
    status: DownloadStatus.pending,
  );
}

Future<DownloadEpisode> _waitForCompletion(DownloadManager manager) {
  final completer = Completer<DownloadEpisode>();
  manager.onProgress = (recordKey, episodeUrl, episode, speed) {
    if (completer.isCompleted) {
      return;
    }
    if (episode.status == DownloadStatus.completed) {
      completer.complete(episode);
    } else if (episode.status == DownloadStatus.failed) {
      completer.completeError(episode.errorMessage);
    }
  };
  return completer.future.timeout(const Duration(seconds: 10));
}

Future<DownloadEpisode> _waitForStatus(
  DownloadManager manager,
  int status,
) {
  final completer = Completer<DownloadEpisode>();
  manager.onProgress = (recordKey, episodeUrl, episode, speed) {
    if (completer.isCompleted) {
      return;
    }
    if (episode.status == status) {
      completer.complete(episode);
    } else if (episode.status == DownloadStatus.failed) {
      completer.completeError(episode.errorMessage);
    }
  };
  return completer.future.timeout(const Duration(seconds: 10));
}

void _serveRequests(
    HttpServer server, void Function(HttpRequest) serveDirectRanges) {
  server.listen((request) async {
    _serverRequests++;
    switch (request.uri.path) {
      case '/direct.mp4':
        request.response.write('direct-body');
      case '/direct-ranges.mp4':
        serveDirectRanges(request);
      case '/direct-no-probe.mp4':
        if (request.headers.value(HttpHeaders.acceptHeader) != '*/*') {
          request.response.statusCode = HttpStatus.badRequest;
        } else {
          request.response.write('no-probe-body');
        }
      case '/direct-referer-retry.mp4':
        if (request.headers.value(HttpHeaders.refererHeader) != null) {
          request.response.statusCode = HttpStatus.badRequest;
        } else {
          request.response.write('retry-body');
        }
      case '/transient-direct.mp4':
        _transientDirectAttempts++;
        if (_transientDirectAttempts < 3) {
          request.response.statusCode = HttpStatus.serviceUnavailable;
        } else {
          request.response.write('retry-body');
        }
      case '/range.mp4':
        final full = utf8.encode('direct-body');
        final range = request.headers.value(HttpHeaders.rangeHeader);
        if (range == 'bytes=7-') {
          request.response.statusCode = HttpStatus.partialContent;
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes 7-10/11',
          );
          request.response.add(full.sublist(7));
        } else {
          request.response.add(full);
        }
      case '/slow-direct.mp4':
        request.response.headers.contentLength = 1024 * 64;
        for (var i = 0; i < 64; i++) {
          request.response.add(List<int>.filled(1024, i));
          await request.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      case '/playlist.m3u8':
        request.response.write('''
#EXTM3U
#EXT-X-TARGETDURATION:5
#EXT-X-PLAYLIST-TYPE:VOD
#EXT-X-KEY:METHOD=AES-128,URI="key.key"
#EXTINF:5,
seg0.ts
#EXTINF:5,
seg1.ts
#EXT-X-ENDLIST
''');
      case '/playlist-retry.m3u8':
        request.response.write('''
#EXTM3U
#EXT-X-TARGETDURATION:5
#EXT-X-PLAYLIST-TYPE:VOD
#EXTINF:5,
retry-seg.ts
#EXT-X-ENDLIST
''');
      case '/live.m3u8':
        request.response.write('''
#EXTM3U
#EXT-X-TARGETDURATION:5
#EXT-X-PLAYLIST-TYPE:EVENT
#EXTINF:5,
seg0.ts
''');
      case '/key.key':
        request.response.write('secret-key');
      case '/seg0.ts':
        request.response.write('segment-0');
      case '/seg1.ts':
        request.response.write('segment-1');
      case '/retry-seg.ts':
        _transientSegmentAttempts++;
        if (_transientSegmentAttempts < 3) {
          request.response.statusCode = HttpStatus.serviceUnavailable;
        } else {
          request.response.write('retry-segment');
        }
      default:
        request.response.statusCode = HttpStatus.notFound;
    }
    await request.response.close();
  });
}

class _WriteCheckingPlatform extends DownloadDirectoryPlatform {
  bool writable = true;
  final checkedDirectories = <String>[];

  @override
  bool get supportsSelection => true;

  @override
  Future<bool> requestAccess() => throw StateError('No background dialog');

  @override
  Future<String?> selectDirectory({required String dialogTitle}) =>
      throw StateError('No background picker');

  @override
  Future<void> verifyWritable(String directory) async {
    checkedDirectories.add(directory);
    if (!writable) throw const DownloadDirectoryNotWritableException();
    await super.verifyWritable(directory);
  }
}

class _FilesystemFailingHttpClient extends DownloadHttpClient {
  _FilesystemFailingHttpClient(this.wrapped) : super(dio: Dio());

  final bool wrapped;

  @override
  Future<Response<ResponseBody>> getStream(
    String url, {
    required Map<String, String> headers,
    CancelToken? cancelToken,
  }) async {
    const error = FileSystemException('Storage became unavailable');
    if (wrapped) {
      throw DioException(
          requestOptions: RequestOptions(path: url), error: error);
    }
    throw error;
  }
}
