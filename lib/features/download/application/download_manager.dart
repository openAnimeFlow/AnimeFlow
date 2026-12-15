import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/features/download/domain/download_repository.dart';
import 'package:anime_flow/features/download/domain/download_directory_failure.dart';
import 'package:crypto/crypto.dart';
import 'package:anime_flow/features/download/application/download_http_client.dart';
import 'package:anime_flow/features/download/application/download_directory/download_directory_factory.dart';
import 'package:anime_flow/features/download/application/download_directory/download_directory_platform.dart';
import 'package:anime_flow/features/download/application/download_directory/restore_download_directory_access.dart';
import 'package:anime_flow/features/download/application/m3u8_parser.dart';
import 'package:anime_flow/features/download/domain/download_episode.dart';
import 'package:anime_flow/features/download/domain/download_status.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DownloadRequest {
  const DownloadRequest({
    required this.recordKey,
    required this.subjectId,
    required this.sourceName,
    required this.episodeUrl,
    required this.networkMediaUrl,
    required this.httpHeaders,
    required this.episode,
    this.adBlockerEnabled = false,
  });

  final String recordKey;
  final int subjectId;
  final String sourceName;
  final String episodeUrl;
  final String networkMediaUrl;
  final Map<String, String> httpHeaders;
  final bool adBlockerEnabled;
  final DownloadEpisode episode;
}

typedef DownloadProgressCallback = void Function(
  String recordKey,
  String episodeUrl,
  DownloadEpisode episode,
  double speed,
);

abstract interface class IDownloadManager {
  DownloadProgressCallback? onProgress;

  int get maxParallelEpisodes;
  set maxParallelEpisodes(int value);

  int get maxParallelSegments;
  set maxParallelSegments(int value);

  bool isDownloading(String recordKey, String episodeUrl);

  double getSpeed(String recordKey, String episodeUrl);

  Future<void> enqueue(DownloadRequest request);

  Future<void> enqueuePriority(DownloadRequest request);

  Future<void> resume(DownloadRequest request);

  void pause(String recordKey, String episodeUrl);

  Future<void> cancel(String recordKey, String episodeUrl);

  String? getLocalMediaPath(DownloadEpisode? episode);

  Future<void> deleteEpisodeFiles(DownloadEpisode? episode);
}

class DownloadManager implements IDownloadManager {
  DownloadManager({
    DownloadHttpClient? httpClient,
    IDownloadRepository? repository,
    DownloadDirectoryPlatform? directoryPlatform,
    Future<String> Function()? baseDirectoryProvider,
    this.maxParallelEpisodes = 2,
    this.maxParallelSegments = 3,
  })  : _httpClient = httpClient ?? DownloadHttpClient(),
        _repository = repository,
        _directoryPlatform =
            directoryPlatform ?? DownloadDirectoryPlatformFactory.create(),
        _baseDirectoryProvider =
            baseDirectoryProvider ?? _defaultBaseDirectoryProvider;

  final DownloadHttpClient _httpClient;
  final IDownloadRepository? _repository;
  final DownloadDirectoryPlatform _directoryPlatform;
  final Future<String> Function() _baseDirectoryProvider;

  @override
  DownloadProgressCallback? onProgress;

  @override
  int maxParallelEpisodes;

  @override
  int maxParallelSegments;

  final _activeTasks = <String, _DownloadTask>{};
  final _queue = <_DownloadTask>[];
  final _speedTrackers = <String, _SpeedTracker>{};
  var _runningCount = 0;

  @override
  bool isDownloading(String recordKey, String episodeUrl) {
    return _activeTasks.containsKey(_taskKey(recordKey, episodeUrl));
  }

  @override
  double getSpeed(String recordKey, String episodeUrl) {
    return _speedTrackers[_taskKey(recordKey, episodeUrl)]?.currentSpeed ?? 0;
  }

  @override
  Future<void> enqueue(DownloadRequest request) async {
    final key = _taskKey(request.recordKey, request.episodeUrl);
    if (_activeTasks.containsKey(key)) {
      return;
    }

    final task = _DownloadTask(request: request);
    _activeTasks[key] = task;

    if (_runningCount < maxParallelEpisodes) {
      _startTask(task);
      return;
    }

    request.episode.status = DownloadStatus.pending;
    await _persistAndNotify(request, speed: 0);
    _queue.add(task);
  }

  @override
  Future<void> enqueuePriority(DownloadRequest request) async {
    final key = _taskKey(request.recordKey, request.episodeUrl);
    _queue.removeWhere((item) => _requestKey(item.request) == key);
    final previous = _activeTasks.remove(key);
    previous?.cancel();
    if (previous != null && !previous.started) {
      previous.complete();
    }

    final task = _DownloadTask(request: request);
    _activeTasks[key] = task;
    _queue.insert(0, task);
    _processQueue();
  }

  @override
  Future<void> resume(DownloadRequest request) async {
    await cancel(request.recordKey, request.episodeUrl);
    await enqueue(request);
  }

  @override
  void pause(String recordKey, String episodeUrl) {
    final key = _taskKey(recordKey, episodeUrl);
    final task = _activeTasks[key];
    if (task == null) {
      return;
    }
    task.pause();
    if (!task.started) {
      _queue.remove(task);
      _activeTasks.remove(key);
      task.complete();
    }
  }

  @override
  Future<void> cancel(String recordKey, String episodeUrl) async {
    final key = _taskKey(recordKey, episodeUrl);
    _queue.removeWhere((task) => _requestKey(task.request) == key);
    final task = _activeTasks.remove(key);
    if (task == null) return;
    task.cancel();
    if (!task.started) {
      task.complete();
    }
    await task.done;
    _speedTrackers.remove(key);
  }

  @override
  String? getLocalMediaPath(DownloadEpisode? episode) {
    if (episode == null || episode.status != DownloadStatus.completed) {
      return null;
    }
    if (episode.localMediaPath.isEmpty) {
      return null;
    }
    return File(episode.localMediaPath).existsSync()
        ? episode.localMediaPath
        : null;
  }

  @override
  Future<void> deleteEpisodeFiles(DownloadEpisode? episode) async {
    if (episode == null) {
      return;
    }
    final downloadDirectory = episode.downloadDirectory.trim();
    if (downloadDirectory.isEmpty ||
        !_isSafeEpisodeDirectory(downloadDirectory, episode)) {
      return;
    }
    final accessible =
        await _directoryPlatform.restoreAccess(downloadDirectory);
    final directory = Directory(accessible);
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  void _startTask(_DownloadTask task) {
    task.started = true;
    unawaited(_runTask(task));
    _runningCount++;
  }

  Future<void> _runTask(_DownloadTask task) async {
    final request = task.request;
    final key = _requestKey(request);
    final speedTracker = _SpeedTracker();
    _speedTrackers[key] = speedTracker;

    try {
      final episode = request.episode;
      episode
        ..status = DownloadStatus.downloading
        ..networkMediaUrl = request.networkMediaUrl
        ..errorMessage = '';
      episode.downloadDirectory = await _prepareEpisodeDirectory(request);
      await _persistAndNotify(request, speed: speedTracker.currentSpeed);

      final playlistContent = await _fetchPlaylistOrNull(request, task);
      if (playlistContent == null) {
        await _downloadDirect(request, task, speedTracker);
      } else {
        await _downloadM3u8(request, task, playlistContent, speedTracker);
      }
      task.throwIfStopped();
      episode
        ..status = DownloadStatus.completed
        ..completedAt = DateTime.now();
      await _persistAndNotify(request, speed: 0);
    } on _DownloadPaused {
      request.episode.status = DownloadStatus.paused;
      await _persistAndNotify(request, speed: 0);
    } on _DownloadCancelled {
      // Canceled tasks are removed from the active map without changing
      // persisted state. Explicit delete/cancel UI can decide what to show.
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel && task.isStopped) {
        if (task.isPaused) {
          request.episode.status = DownloadStatus.paused;
          await _persistAndNotify(request, speed: 0);
        }
        return;
      }
      request.episode
        ..status = DownloadStatus.failed
        ..errorMessage = error.error is FileSystemException
            ? const DownloadDirectoryNotWritableException().code
            : error.toString();
      await _persistAndNotify(request, speed: 0);
    } catch (error) {
      request.episode
        ..status = DownloadStatus.failed
        ..errorMessage = error is FileSystemException
            ? const DownloadDirectoryNotWritableException().code
            : error.toString();
      await _persistAndNotify(request, speed: 0);
    } finally {
      if (request.episode.status == DownloadStatus.failed &&
          request.episode.mediaType == 'direct') {
        task.cancelToken.cancel('direct download failed');
      }
      if (identical(_activeTasks[key], task)) {
        _activeTasks.remove(key);
      }
      if (identical(_speedTrackers[key], speedTracker)) {
        _speedTrackers.remove(key);
      }
      _runningCount = _runningCount > 0 ? _runningCount - 1 : 0;
      _processQueue();
      task.complete();
    }
  }

  Future<void> _downloadM3u8(
    DownloadRequest request,
    _DownloadTask task,
    String playlistContent,
    _SpeedTracker speedTracker,
  ) async {
    var mediaContent = playlistContent;
    var mediaUrl = request.networkMediaUrl;

    if (M3u8Parser.detectType(playlistContent) == M3u8Type.master) {
      final master = M3u8Parser.parseMasterPlaylist(
        playlistContent,
        request.networkMediaUrl,
      );
      final variant = master.bestVariant;
      if (master.audioUriFor(variant) != null) {
        throw StateError('暂不支持下载独立音频轨的 HLS 播放列表');
      }
      mediaUrl = variant.uri;
      mediaContent = await _fetchPlaylistText(mediaUrl, request, task);
    }

    final playlist = M3u8Parser.parseMediaPlaylist(mediaContent, mediaUrl);
    final resolvedSegments = await M3u8Parser.resolveNestedSegments(
      playlist.segments,
      (url) => _fetchPlaylistText(url, request, task),
    );
    if (!playlist.isVod || resolvedSegments.isEmpty) {
      throw StateError('不支持下载直播流或空 M3U8 播放列表');
    }

    final episode = request.episode;
    final episodeDir = episode.downloadDirectory;
    episode
      ..mediaType = 'm3u8'
      ..totalSegments = resolvedSegments.length
      ..downloadedSegments = 0
      ..progressPercent = 0;
    await _persistAndNotify(request, speed: speedTracker.currentSpeed);

    final keyUriToLocal = await _downloadKeys(
      resolvedSegments,
      episodeDir,
      request,
      task,
    );
    final initializationToLocal = await _downloadInitializations(
      resolvedSegments,
      episodeDir,
      request,
      task,
    );

    var existingBytes = 0;
    final pendingIndices = <int>[];
    for (var i = 0; i < resolvedSegments.length; i++) {
      final segmentPath = _segmentPath(episodeDir, i);
      final segmentFile = File(segmentPath);
      if (await segmentFile.exists() && await segmentFile.length() > 0) {
        episode.downloadedSegments++;
        existingBytes += await segmentFile.length();
      } else {
        pendingIndices.add(i);
      }
    }

    episode
      ..totalBytes = existingBytes
      ..totalSizeBytes = 0
      ..progressPercent = episode.totalSegments == 0
          ? 0
          : episode.downloadedSegments / episode.totalSegments * 100;
    await _persistAndNotify(request, speed: speedTracker.currentSpeed);

    var sessionBytes = 0;
    final semaphore = _Semaphore(maxParallelSegments);
    final failures = <Object>[];

    await Future.wait(
      pendingIndices.map((index) async {
        await semaphore.acquire();
        try {
          task.throwIfStopped();
          final bytes = await _downloadSegmentWithRetry(
            resolvedSegments[index].uri,
            _segmentPath(episodeDir, index),
            request,
            task,
            byteRangeLength: resolvedSegments[index].byteRangeLength,
            byteRangeStart: resolvedSegments[index].byteRangeStart,
          );
          sessionBytes += bytes;
          episode
            ..downloadedSegments = episode.downloadedSegments + 1
            ..totalBytes = existingBytes + sessionBytes
            ..progressPercent =
                episode.downloadedSegments / episode.totalSegments * 100;
          speedTracker.update(sessionBytes);
          await _persistAndNotify(request, speed: speedTracker.currentSpeed);
        } catch (error) {
          failures.add(error);
        } finally {
          semaphore.release();
        }
      }),
    );

    task.throwIfStopped();
    if (failures.isNotEmpty) {
      throw StateError('${failures.length} 个分片下载失败');
    }

    final localPlaylistPath = p.join(episodeDir, 'playlist.m3u8');
    await File(localPlaylistPath).writeAsString(
      M3u8Parser.buildLocalM3u8(
        resolvedSegments,
        targetDuration: playlist.targetDuration,
        keyUriToLocal: keyUriToLocal,
        initializationToLocal: initializationToLocal,
      ),
    );

    episode
      ..progressPercent = 100
      ..localMediaPath = localPlaylistPath;
  }

  Future<void> _downloadDirect(
    DownloadRequest request,
    _DownloadTask task,
    _SpeedTracker speedTracker,
  ) async {
    final episode = request.episode;
    final filePath = p.join(episode.downloadDirectory, 'video.mp4');
    final tmpFile = File('$filePath.tmp');
    final validator = _DirectFileValidator(tmpFile, request.networkMediaUrl);
    var received = await tmpFile.exists() ? await tmpFile.length() : 0;
    String? strongETag;

    Future<void> discardPrefix() async {
      await tmpFile.delete();
      received = 0;
      strongETag = null;
      episode
        ..totalBytes = 0
        ..totalSizeBytes = 0
        ..progressPercent = 0;
      await validator.clear();
    }

    episode
      ..mediaType = 'direct'
      ..totalSegments = 1
      ..downloadedSegments = 0;
    if (received > 0 && await validator.file.exists()) {
      strongETag = await validator.read();
      if (strongETag == null) await discardPrefix();
    }
    episode.totalBytes = received;
    if (received == 0) {
      episode
        ..totalSizeBytes = 0
        ..progressPercent = 0;
    }
    await _persistAndNotify(request, speed: speedTracker.currentSpeed);

    int? totalSize;
    var sessionBytes = 0;
    var streamAttempts = 0;
    while (true) {
      task.throwIfStopped();
      final headers = _directDownloadHeaders(request.httpHeaders);
      if (received > 0) {
        headers[HttpHeaders.rangeHeader] = 'bytes=$received-';
        if (strongETag != null) {
          headers[HttpHeaders.ifRangeHeader] = strongETag!;
        }
      }

      final Response<ResponseBody> response;
      try {
        response = await _getDirectStreamWithRetry(request, task, headers);
      } on DioException catch (error) {
        task.throwIfStopped();
        final rejected = error.response;
        if (rejected?.statusCode != HttpStatus.requestedRangeNotSatisfiable ||
            received == 0) {
          rethrow;
        }
        final range =
            rejected!.headers[HttpHeaders.contentRangeHeader]?.singleOrNull;
        final tag = rejected.headers[HttpHeaders.etagHeader]?.singleOrNull;
        // File length alone cannot verify that the cached bytes are current.
        if (totalSize == null &&
            strongETag != null &&
            tag == strongETag &&
            range?.trim().toLowerCase() == 'bytes */$received') {
          break;
        }
        await discardPrefix();
        if (totalSize != null) rethrow;
        continue;
      }
      task.throwIfStopped();

      final encodings = response.headers[HttpHeaders.contentEncodingHeader];
      final encoded = (encodings ?? const <String>[])
          .expand((value) => value.split(','))
          .map((value) => value.trim().toLowerCase())
          .any((value) => value.isNotEmpty && value != 'identity');
      // dart:io automatically decodes gzip, so its wire offsets cannot be
      // used to append to the decoded bytes on disk.
      if (encoded &&
          (response.statusCode != HttpStatus.ok ||
              encodings?.singleOrNull != 'gzip')) {
        throw const HttpException('服务器返回了不支持的视频内容编码');
      }
      final contentLength = int.tryParse(
        response.headers.value(HttpHeaders.contentLengthHeader) ?? '',
      );
      final tag = response.headers[HttpHeaders.etagHeader]?.singleOrNull;
      final int? expectedEnd;
      final int? responseTotal;
      int offset;
      if (response.statusCode == HttpStatus.partialContent) {
        offset = received;
        final range = _readPartialRange(response.headers, offset);
        if ((totalSize != null && totalSize != range.total) ||
            (strongETag != null && strongETag != tag)) {
          await discardPrefix();
          throw const HttpException('续传响应与已缓存的视频不一致');
        }
        expectedEnd = range.end + 1;
        responseTotal = range.total;
        if (contentLength != null && contentLength != expectedEnd - offset) {
          throw const HttpException('视频分段长度与声明的字节范围不符');
        }
        totalSize = responseTotal;
      } else if (response.statusCode == HttpStatus.ok) {
        // Delay replacing the old prefix until the full response delivers data.
        offset = 0;
        responseTotal = encoded ? null : contentLength;
        expectedEnd = responseTotal;
      } else {
        throw HttpException('服务器返回了意外的下载状态码 ${response.statusCode}');
      }

      RandomAccessFile? output;
      var streamComplete = false;
      try {
        await for (final chunk in response.data!.stream) {
          task.throwIfStopped();
          if (chunk.isEmpty) continue;
          if (expectedEnd != null && chunk.length > expectedEnd - offset) {
            throw const FormatException('视频响应超过声明的字节范围');
          }
          if (output == null) {
            output = await tmpFile.open(
              mode: offset == 0 ? FileMode.write : FileMode.append,
            );
            if (offset == 0) {
              received = 0;
              totalSize = responseTotal;
              await validator.clear();
              // Only a response starting at zero can validate the prefix.
              strongETag = !encoded && tag != null && _strongETag.hasMatch(tag)
                  ? tag
                  : null;
              if (strongETag != null) await validator.save(strongETag!);
            }
          }
          await output.writeFrom(chunk);
          offset += chunk.length;
          received = offset;
          sessionBytes += chunk.length;
          episode
            ..totalBytes = received
            ..totalSizeBytes = responseTotal ?? 0
            ..progressPercent =
                responseTotal != null ? received / responseTotal * 100 : 0;
          speedTracker.update(sessionBytes);
          await _persistAndNotify(request, speed: speedTracker.currentSpeed);
        }
        task.throwIfStopped();
        if (output == null || (expectedEnd != null && offset != expectedEnd)) {
          throw const FormatException('视频响应结束时未收到声明的全部字节');
        }
        streamComplete = true;
      } catch (error) {
        task.throwIfStopped();
        if (error is! DioException &&
            error is! SocketException &&
            error is! HttpException) {
          rethrow;
        }
        if (streamAttempts >= 2) rethrow;
      } finally {
        await output?.close();
        if (encoded && output != null && !streamComplete) {
          await discardPrefix();
        }
      }
      if (!streamComplete) {
        await Future<void>.delayed(
          Duration(seconds: [1, 3][streamAttempts++]),
        );
        continue;
      }
      if (totalSize == null || received == totalSize) break;
    }

    task.throwIfStopped();
    await tmpFile.rename(filePath);
    try {
      await validator.clear();
    } on FileSystemException {
      // A validator without a temporary file is ignored on the next download.
    }

    episode
      ..downloadedSegments = 1
      ..totalBytes = received
      ..totalSizeBytes = received
      ..progressPercent = 100
      ..localMediaPath = filePath;
  }

  Future<Response<ResponseBody>> _getDirectStreamWithRetry(
    DownloadRequest request,
    _DownloadTask task,
    Map<String, String> headers,
  ) async {
    const maxRetries = 3;
    Future<Response<ResponseBody>> getStream(Map<String, String> headers) =>
        _httpClient.getStream(
          request.networkMediaUrl,
          headers: headers,
          cancelToken: task.cancelToken,
        );

    for (var attempt = 0; attempt < maxRetries; attempt++) {
      task.throwIfStopped();
      try {
        return await getStream(headers);
      } on DioException catch (caughtError) {
        var error = caughtError;
        if (_shouldRetryWithoutReferer(error, headers)) {
          try {
            return await getStream(_withoutReferer(headers));
          } on DioException catch (refererError) {
            error = refererError;
          }
        }
        task.throwIfStopped();
        if (!_shouldRetryDirect(error) || attempt == maxRetries - 1) {
          throw error;
        }
        await Future<void>.delayed(Duration(seconds: [1, 3][attempt]));
      }
    }
    throw StateError('直链下载失败');
  }

  bool _shouldRetryDirect(DioException error) {
    final status = error.response?.statusCode;
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        status == HttpStatus.requestTimeout ||
        status == HttpStatus.tooManyRequests ||
        (status != null && status >= 500);
  }

  Future<Map<String, String>> _downloadKeys(
    List<M3u8Segment> segments,
    String episodeDir,
    DownloadRequest request,
    _DownloadTask task,
  ) async {
    final keys = M3u8Parser.extractUniqueKeys(
      M3u8MediaPlaylist(
        segments: segments,
        targetDuration: 0,
        isVod: true,
      ),
    );
    final keyUriToLocal = <String, String>{};

    for (var i = 0; i < keys.length; i++) {
      task.throwIfStopped();
      final fileName = 'key_$i.key';
      await _httpClient.download(
        keys[i].uri,
        p.join(episodeDir, fileName),
        headers: request.httpHeaders,
        cancelToken: task.cancelToken,
      );
      keyUriToLocal[keys[i].uri] = fileName;
    }

    return keyUriToLocal;
  }

  Future<Map<M3u8Initialization, String>> _downloadInitializations(
    List<M3u8Segment> segments,
    String episodeDir,
    DownloadRequest request,
    _DownloadTask task,
  ) async {
    final result = <M3u8Initialization, String>{};
    for (final initialization in {
      for (final segment in segments)
        if (segment.initialization != null) segment.initialization!,
    }) {
      task.throwIfStopped();
      final fileName = 'init_${result.length.toString().padLeft(3, '0')}.mp4';
      await _downloadRanged(
        initialization.uri,
        p.join(episodeDir, fileName),
        request,
        task,
        byteRangeLength: initialization.byteRangeLength,
        byteRangeStart: initialization.byteRangeStart,
      );
      result[initialization] = fileName;
    }
    return result;
  }

  Future<void> _downloadRanged(
    String url,
    String path,
    DownloadRequest request,
    _DownloadTask task, {
    int? byteRangeLength,
    int? byteRangeStart,
  }) async {
    final headers = <String, String>{...request.httpHeaders};
    if (byteRangeLength != null) {
      final start = byteRangeStart ?? 0;
      headers['Range'] = 'bytes=$start-${start + byteRangeLength - 1}';
    }
    final response = await _httpClient.download(
      url,
      path,
      headers: headers,
      cancelToken: task.cancelToken,
    );
    if (byteRangeLength != null &&
        response.statusCode != HttpStatus.partialContent) {
      throw StateError('Server ignored byte range for $url');
    }
  }

  Future<int> _downloadSegmentWithRetry(
    String url,
    String savePath,
    DownloadRequest request,
    _DownloadTask task, {
    int maxRetries = 3,
    int? byteRangeLength,
    int? byteRangeStart,
  }) async {
    final tmpPath = '$savePath.tmp';
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        task.throwIfStopped();
        await _downloadRanged(
          url,
          tmpPath,
          request,
          task,
          byteRangeLength: byteRangeLength,
          byteRangeStart: byteRangeStart,
        );
        final tmpFile = File(tmpPath);
        if (await File(savePath).exists()) {
          await File(savePath).delete();
        }
        await tmpFile.rename(savePath);
        return await File(savePath).length();
      } catch (error) {
        if (await File(tmpPath).exists()) {
          await File(tmpPath).delete();
        }
        task.throwIfStopped();
        if (attempt == maxRetries - 1) {
          rethrow;
        }
        await Future<void>.delayed(Duration(seconds: [1, 3, 9][attempt]));
      }
    }

    throw StateError('分片下载失败');
  }

  Future<String?> _fetchPlaylistOrNull(
    DownloadRequest request,
    _DownloadTask task,
  ) async {
    if (!_looksLikeM3u8Url(request.networkMediaUrl)) {
      return null;
    }

    try {
      final content = await _fetchPlaylistText(
        request.networkMediaUrl,
        request,
        task,
      );
      return content.trimLeft().startsWith('#EXTM3U') ? content : null;
    } on DioException {
      rethrow;
    } on _DownloadPaused {
      rethrow;
    } on _DownloadCancelled {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  Future<String> _fetchPlaylistText(
    String url,
    DownloadRequest request,
    _DownloadTask task,
  ) async {
    if (p.isAbsolute(url)) {
      task.throwIfStopped();
      final file = File(url);
      if (await file.length() > 2 * 1024 * 1024) {
        throw StateError('playlist file too large');
      }
      final content = await file.readAsString();
      task.throwIfStopped();
      return content;
    }
    final fetchToken = CancelToken();
    final content = await _httpClient.getPlain(
      url,
      headers: request.httpHeaders,
      cancelToken: fetchToken,
      onReceiveProgress: (received, _) {
        if (task.isStopped) {
          fetchToken.cancel('download stopped');
        }
        if (received > 2 * 1024 * 1024) {
          fetchToken.cancel('playlist response too large');
        }
      },
    );
    task.throwIfStopped();
    return content;
  }

  Map<String, String> _directDownloadHeaders(Map<String, String> headers) {
    return {
      ...headers,
      'accept': headers['accept'] ?? headers['Accept'] ?? '*/*',
    }
      ..removeWhere(
          (key, _) => _directManagedHeaders.contains(key.toLowerCase()))
      ..[HttpHeaders.acceptEncodingHeader] = 'identity';
  }

  bool _shouldRetryWithoutReferer(
    DioException error,
    Map<String, String> headers,
  ) {
    final status = error.response?.statusCode;
    if (status != HttpStatus.badRequest && status != HttpStatus.forbidden) {
      return false;
    }
    return headers.keys.any((key) => key.toLowerCase() == 'referer');
  }

  Map<String, String> _withoutReferer(Map<String, String> headers) {
    return Map<String, String>.fromEntries(
      headers.entries.where((entry) {
        final key = entry.key.toLowerCase();
        return key != 'referer' && key != 'origin';
      }),
    );
  }

  bool _looksLikeM3u8Url(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return url.toLowerCase().contains('.m3u8');
    }
    final path = uri.path.toLowerCase();
    if (path.endsWith('.m3u8')) {
      return true;
    }
    return uri.query.toLowerCase().contains('m3u8');
  }

  Future<String> _prepareEpisodeDirectory(DownloadRequest request) async {
    final existing = request.episode.downloadDirectory.trim();
    final platform = _directoryPlatform;
    // An older episode keeps its original grant even after settings change.
    final baseDirectory = existing.isNotEmpty && platform.supportsSelection
        ? ''
        : await _baseDirectoryProvider();
    final reuseExisting = existing.isNotEmpty &&
        (platform.supportsSelection || p.isWithin(baseDirectory, existing));
    final recordedDirectory = reuseExisting
        ? existing
        : p.join(
            baseDirectory,
            '${_safeDirectoryName(request.sourceName)}_${request.subjectId}',
            '${request.episode.lineIndex}_${request.episode.episodeIndex}_${_episodeHash(request.episodeUrl)}',
          );
    final directory =
        await platform.requireWritableDirectory(recordedDirectory);
    if (reuseExisting && !p.equals(existing, directory)) {
      final roots = {existing: directory};
      request.episode
        ..localMediaPath =
            remapDownloadPath(request.episode.localMediaPath, roots)
        ..localDanmakuPath =
            remapDownloadPath(request.episode.localDanmakuPath, roots);
    }
    return directory;
  }

  bool _isSafeEpisodeDirectory(String path, DownloadEpisode episode) {
    final directoryName = p.basename(path);
    final currentName =
        '${episode.lineIndex}_${episode.episodeIndex}_${_episodeHash(episode.episodeUrl)}';
    if (!p.isAbsolute(path)) {
      return false;
    }
    if (directoryName != currentName &&
        directoryName != episode.episodeIndex.toString()) {
      return false;
    }
    final normalized = p.normalize(path);
    // The directory may belong to an older download root after the user
    // changes the setting. Validate its shape instead of comparing it with
    // the current root, while still rejecting roots and high-level paths.
    final episodeParent = p.dirname(normalized);
    final subjectDirectory = p.dirname(episodeParent);
    return p.basename(episodeParent).startsWith(
              '${_safeDirectoryName(episode.sourceName)}_',
            ) &&
        p.basename(subjectDirectory).isNotEmpty &&
        p.dirname(subjectDirectory) != subjectDirectory;
  }

  Future<void> _persistAndNotify(
    DownloadRequest request, {
    required double speed,
  }) async {
    await _repository?.updateEpisode(
      request.recordKey,
      request.episodeUrl,
      request.episode,
    );
    onProgress?.call(
      request.recordKey,
      request.episodeUrl,
      request.episode,
      speed,
    );
  }

  void _processQueue() {
    while (_runningCount < maxParallelEpisodes && _queue.isNotEmpty) {
      final task = _queue.removeAt(0);
      final key = _requestKey(task.request);
      if (!identical(_activeTasks[key], task) || task.isStopped) {
        _activeTasks.remove(key);
        continue;
      }
      _startTask(task);
    }
  }

  static Future<String> _defaultBaseDirectoryProvider() async {
    final directory = await getApplicationSupportDirectory();
    return p.join(directory.path, 'downloads');
  }

  static Future<String> getDefaultDownloadDirectory() {
    return _defaultBaseDirectoryProvider();
  }

  static String _taskKey(String recordKey, String episodeUrl) {
    return '$recordKey::$episodeUrl';
  }

  static String _requestKey(DownloadRequest request) {
    return _taskKey(request.recordKey, request.episodeUrl);
  }

  static String _episodeHash(String episodeUrl) =>
      sha1.convert(episodeUrl.codeUnits).toString().substring(0, 12);

  static String _safeDirectoryName(String value) =>
      value.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');

  static String _segmentPath(String episodeDir, int index) {
    return p.join(episodeDir, 'seg_${index.toString().padLeft(5, '0')}.ts');
  }
}

const _directManagedHeaders = {
  HttpHeaders.rangeHeader,
  HttpHeaders.ifRangeHeader,
  HttpHeaders.acceptEncodingHeader,
};
final _contentRange =
    RegExp(r'^bytes (\d+)-(\d+)/(\d+)$', caseSensitive: false);
final _strongETag = RegExp(r'^"[\x21\x23-\x7e\x80-\xff]*"$');

({int end, int total}) _readPartialRange(Headers headers, int offset) {
  final value = headers[HttpHeaders.contentRangeHeader]?.singleOrNull;
  final match = _contentRange.firstMatch(value?.trim() ?? '');
  final start = int.tryParse(match?.group(1) ?? '');
  final end = int.tryParse(match?.group(2) ?? '');
  final total = int.tryParse(match?.group(3) ?? '');
  if (start != offset ||
      end == null ||
      end < offset ||
      total == null ||
      end >= total) {
    throw const HttpException('服务器返回了不一致的视频字节范围');
  }
  return (end: end, total: total);
}

class _DirectFileValidator {
  _DirectFileValidator(File temporaryFile, String url)
      : file = File('${temporaryFile.path}.etag'),
        resource = sha256.convert(utf8.encode(url)).toString();

  final File file;
  final String resource;

  Future<String?> read() async {
    final lines = await file.readAsLines(encoding: latin1);
    if (lines.length == 2 &&
        lines.first == resource &&
        _strongETag.hasMatch(lines.last)) {
      return lines.last;
    }
    return null;
  }

  Future<void> save(String tag) async {
    await file.writeAsString('$resource\n$tag', encoding: latin1, flush: true);
  }

  Future<void> clear() async {
    if (await file.exists()) await file.delete();
  }
}

class _DownloadTask {
  _DownloadTask({required this.request});

  final DownloadRequest request;
  final CancelToken cancelToken = CancelToken();
  var isPaused = false;
  var isCancelled = false;
  var started = false;
  final _doneCompleter = Completer<void>();

  Future<void> get done => _doneCompleter.future;

  bool get isStopped => isPaused || isCancelled || cancelToken.isCancelled;

  void pause() {
    isPaused = true;
    cancelToken.cancel('paused');
  }

  void cancel() {
    isCancelled = true;
    cancelToken.cancel('cancelled');
  }

  void complete() {
    if (!_doneCompleter.isCompleted) {
      _doneCompleter.complete();
    }
  }

  void throwIfStopped() {
    if (isPaused) {
      throw const _DownloadPaused();
    }
    if (isCancelled || cancelToken.isCancelled) {
      throw const _DownloadCancelled();
    }
  }
}

class _SpeedTracker {
  var _lastBytes = 0;
  var _lastTime = DateTime.now();
  var currentSpeed = 0.0;

  void update(int totalBytes) {
    final now = DateTime.now();
    final elapsed = now.difference(_lastTime).inMilliseconds;
    if (elapsed < 500) {
      return;
    }

    currentSpeed = (totalBytes - _lastBytes) / (elapsed / 1000);
    _lastBytes = totalBytes;
    _lastTime = now;
  }
}

class _Semaphore {
  _Semaphore(this.maxCount);

  final int maxCount;
  var _currentCount = 0;
  final _waitQueue = <Completer<void>>[];

  Future<void> acquire() {
    if (_currentCount < maxCount) {
      _currentCount++;
      return Future<void>.value();
    }

    final completer = Completer<void>();
    _waitQueue.add(completer);
    return completer.future;
  }

  void release() {
    if (_waitQueue.isNotEmpty) {
      _waitQueue.removeAt(0).complete();
      return;
    }
    _currentCount--;
  }
}

class _DownloadPaused implements Exception {
  const _DownloadPaused();
}

class _DownloadCancelled implements Exception {
  const _DownloadCancelled();
}
