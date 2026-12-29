import 'dart:async';

import 'package:anime_flow/features/download/domain/download_repository.dart';
import 'package:anime_flow/features/download/domain/download_danmaku.dart';
import 'package:anime_flow/features/download/domain/download_directory_failure.dart';
import 'package:anime_flow/features/download/application/download_directory/download_directory_factory.dart';
import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/core/crawler/cookie_manager.dart';
import 'package:anime_flow/core/logger/app_log.dart';
import 'package:anime_flow/app/localization/locale_provider.dart';
import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/features/download/application/download_danmaku_service.dart';
import 'package:anime_flow/features/download/infrastructure/download_foreground_service.dart';
import 'package:anime_flow/features/download/application/download_manager.dart';
import 'package:anime_flow/features/download/application/video_source_resolver_pool.dart';
import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:anime_flow/shared/providers/video_source_provider_factory.dart';
import 'package:anime_flow/features/download/domain/download_episode.dart';
import 'package:anime_flow/features/download/domain/download_record.dart';
import 'package:anime_flow/features/download/domain/download_status.dart';
import 'package:anime_flow/core/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'download_provider.g.dart';

class DownloadState {
  const DownloadState({
    this.records = const [],
    this.currentSpeed = 0,
    this.totalTasks = 0,
    this.completedTasks = 0,
  });

  final List<DownloadRecord> records;
  final double currentSpeed;
  final int totalTasks;
  final int completedTasks;

  DownloadState copyWith({
    List<DownloadRecord>? records,
    double? currentSpeed,
    int? totalTasks,
    int? completedTasks,
  }) {
    return DownloadState(
      records: records ?? this.records,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
    );
  }
}

class StartDownloadParams {
  const StartDownloadParams({
    required this.subjectId,
    required this.subjectName,
    required this.subjectCover,
    required this.sourceName,
    required this.sourceBaseUrl,
    required this.lineIndex,
    required this.episodeUrl,
    required this.episodeTitle,
    required this.bangumiEpisodeId,
    required this.episodeSort,
    required this.episodeIndex,
    this.useLegacyParser = false,
    this.networkMediaUrl = '',
    this.downloadDanmaku,
  });

  final int subjectId;
  final String subjectName;
  final String subjectCover;
  final String sourceName;
  final String sourceBaseUrl;
  final int lineIndex;
  final String episodeUrl;
  final String episodeTitle;
  final int bangumiEpisodeId;
  final double episodeSort;
  final int episodeIndex;
  final bool useLegacyParser;

  /// Optional pre-resolved M3U8/MP4 URL. When empty, the controller resolves
  /// [episodeUrl] with an independent WebView resolver from the pool.
  final String networkMediaUrl;
  final bool? downloadDanmaku;

  String get recordKey => DownloadRecord.buildKey(
        sourceName: sourceName,
        subjectId: subjectId,
      );
}

@Riverpod(keepAlive: true)
IDownloadRepository downloadRepository(Ref ref) {
  throw UnimplementedError('DownloadRepository must be provided at startup.');
}

@Riverpod(keepAlive: true)
IDownloadManager downloadManager(Ref ref) {
  return DownloadManager(
    repository: ref.watch(downloadRepositoryProvider),
    baseDirectoryProvider: getConfiguredDownloadDirectory,
    maxParallelEpisodes: AppSettings.downloadMaxParallelEpisodes,
    maxParallelSegments: AppSettings.downloadMaxParallelSegments,
  );
}

Future<String> getConfiguredDownloadDirectory() async {
  final platform = DownloadDirectoryPlatformFactory.create();
  if (!platform.supportsSelection) {
    return DownloadManager.getDefaultDownloadDirectory();
  }
  final configured = AppSettings.downloadDirectory;
  if (configured.isNotEmpty) return platform.restoreAccess(configured);
  return DownloadManager.getDefaultDownloadDirectory();
}

@Riverpod(keepAlive: true)
IDownloadDanmakuService downloadDanmakuService(Ref ref) {
  return DownloadDanmakuService();
}

@Riverpod(keepAlive: true)
IVideoSourceResolverPool videoSourceResolverPool(Ref ref) {
  // 下载任务可能跨页面继续执行，但空闲时不应保留原生 WebView。
  final pool = VideoSourceResolverPool(
    providerFactory: ref.watch(videoSourceProviderFactoryProvider),
    retainWorkers: false,
  );
  ref.onDispose(() => unawaited(pool.dispose()));
  return pool;
}

/// 下载资源弹窗内的交互解析，与弹窗生命周期绑定。
@Riverpod(keepAlive: false)
IVideoSourceResolverPool downloadResourceResolverPool(Ref ref) {
  final pool = VideoSourceResolverPool(
    providerFactory: ref.watch(videoSourceProviderFactoryProvider),
  );
  ref.onDispose(() => unawaited(pool.dispose()));
  return pool;
}

@Riverpod(keepAlive: true)
class DownloadController extends _$DownloadController {
  final _downloadDanmakuByTask = <String, bool>{};
  final _runningDanmakuTasks = <String>{};

  @override
  DownloadState build() {
    final manager = ref.watch(downloadManagerProvider);
    final resolverPool = ref.watch(videoSourceResolverPoolProvider);
    manager.onProgress = (recordKey, episodeUrl, episode, speed) {
      if (episode.status == DownloadStatus.completed) {
        unawaited(_downloadDanmakuIfNeeded(recordKey, episodeUrl, episode));
      }
      _refresh(speed: speed);
      unawaited(_syncForegroundService());
    };
    DownloadForegroundService.onPauseAll = () {
      unawaited(pauseAll());
    };
    ref.onDispose(() {
      manager.onProgress = null;
      DownloadForegroundService.onPauseAll = null;
      resolverPool.cancelAll();
    });
    unawaited(_resetIncompleteDownloads());
    return _buildState(
      ref.watch(downloadRepositoryProvider).getAllRecords(),
      speed: 0,
    );
  }

  Future<void> startDownload(StartDownloadParams params) async {
    final repository = ref.read(downloadRepositoryProvider);
    final record = repository.getRecord(params.recordKey) ??
        DownloadRecord(
          subjectId: params.subjectId,
          subjectName: params.subjectName,
          subjectCover: params.subjectCover,
          sourceName: params.sourceName,
          sourceBaseUrl: params.sourceBaseUrl,
          episodes: {},
          createdAt: DateTime.now(),
        );

    if (record.subjectCover.trim().isEmpty && params.subjectCover.trim().isNotEmpty) {
      record.subjectCover = params.subjectCover;
    }

    final normalizedEpisodeUrl = _resolveEpisodeUrl(
      params.sourceBaseUrl,
      params.episodeUrl,
    );
    final taskKey = _taskKey(params.recordKey, normalizedEpisodeUrl);
    _downloadDanmakuByTask[taskKey] = params.downloadDanmaku ?? _downloadDanmakuEnabled;
    final existing = record.episodes[normalizedEpisodeUrl];
    final episode = existing ??
        DownloadEpisode(
          episodeUrl: normalizedEpisodeUrl,
          bangumiEpisodeId: params.bangumiEpisodeId,
          episodeSort: params.episodeSort,
          episodeIndex: params.episodeIndex,
          episodeTitle: params.episodeTitle,
          lineIndex: params.lineIndex,
          sourceName: params.sourceName,
          status: DownloadStatus.resolving,
        );

    episode
      ..status = DownloadStatus.resolving
      ..errorMessage = '';
    record.episodes = Map<String, DownloadEpisode>.from(record.episodes)
      ..[normalizedEpisodeUrl] = episode;
    await repository.putRecord(record);
    _refresh();

    try {
      final mediaUrl = params.networkMediaUrl.trim().isNotEmpty
          ? params.networkMediaUrl.trim()
          : await _resolveNetworkMediaUrl(
              normalizedEpisodeUrl,
              useLegacyParser: params.useLegacyParser,
            );
      if (_isEpisodePaused(params.recordKey, normalizedEpisodeUrl)) {
        _refresh(speed: 0);
        return;
      }

      episode.networkMediaUrl = mediaUrl;
      await repository.updateEpisode(
        params.recordKey,
        normalizedEpisodeUrl,
        episode,
      );
      if (_isEpisodePaused(params.recordKey, normalizedEpisodeUrl)) {
        _refresh(speed: 0);
        return;
      }

      await ref.read(downloadManagerProvider).enqueue(
            DownloadRequest(
              recordKey: params.recordKey,
              subjectId: params.subjectId,
              sourceName: params.sourceName,
              episodeUrl: normalizedEpisodeUrl,
              networkMediaUrl: mediaUrl,
              httpHeaders: await _buildHeaders(
                params.sourceBaseUrl,
                normalizedEpisodeUrl,
                params.sourceName,
              ),
              episode: episode,
            ),
          );
      _refresh();
    } catch (error) {
      if (error is VideoSourceCancelledException) {
        episode.status = DownloadStatus.paused;
      } else {
        episode
          ..status = DownloadStatus.failed
          ..errorMessage = error.toString();
      }
      await repository.updateEpisode(
        params.recordKey,
        normalizedEpisodeUrl,
        episode,
      );
      _refresh();
    }
  }

  Future<void> pauseAll() async {
    final repository = ref.read(downloadRepositoryProvider);
    final activeEpisodes = [
      for (final record in repository.getAllRecords())
        for (final episode in record.episodes.values)
          if (DownloadStatus.isActive(episode.status)) (record.key, episode.episodeUrl),
    ];
    for (final (recordKey, episodeUrl) in activeEpisodes) {
      await pause(recordKey, episodeUrl);
    }
  }

  Future<void> pause(String recordKey, String episodeUrl) async {
    ref.read(downloadManagerProvider).pause(recordKey, episodeUrl);
    final repository = ref.read(downloadRepositoryProvider);
    final episode = repository.getEpisodeByRecordKey(recordKey, episodeUrl);
    if (episode == null || episode.status == DownloadStatus.completed) {
      _refresh(speed: 0);
      return;
    }
    episode.status = DownloadStatus.paused;
    await repository.updateEpisode(recordKey, episodeUrl, episode);
    _refresh(speed: 0);
  }

  void cancel(String recordKey, String episodeUrl) {
    unawaited(ref.read(downloadManagerProvider).cancel(recordKey, episodeUrl));
    _refresh();
  }

  Future<void> deleteEpisode(String recordKey, String episodeUrl) async {
    final manager = ref.read(downloadManagerProvider);
    final repository = ref.read(downloadRepositoryProvider);
    final record = repository.getRecord(recordKey);
    final episode = record?.episodes[episodeUrl];
    await manager.cancel(recordKey, episodeUrl);
    await manager.deleteEpisodeFiles(episode);
    await repository.deleteEpisode(
      recordKey,
      episodeUrl,
    );
    _refresh(speed: 0);
  }

  Future<void> resume(StartDownloadParams params) async {
    // 暂停会立即更新 UI，但原任务可能仍在释放文件/网络资源。
    // 等待退出后再入队，避免被同 key 的旧任务拦截或覆盖状态。
    await ref.read(downloadManagerProvider).cancel(
          params.recordKey,
          _resolveEpisodeUrl(params.sourceBaseUrl, params.episodeUrl),
        );
    await startDownload(params);
  }

  Future<void> downloadDanmaku(String recordKey, String episodeUrl) async {
    final episode =
        ref.read(downloadRepositoryProvider).getEpisodeByRecordKey(recordKey, episodeUrl);
    if (episode == null || episode.status != DownloadStatus.completed) {
      return;
    }
    await _downloadDanmakuIfNeeded(
      recordKey,
      episodeUrl,
      episode,
      force: true,
    );
  }

  Future<void> _downloadDanmakuIfNeeded(
    String recordKey,
    String episodeUrl,
    DownloadEpisode episode, {
    bool force = false,
  }) async {
    final taskKey = _taskKey(recordKey, episodeUrl);
    final shouldDownload = force || (_downloadDanmakuByTask[taskKey] ?? _downloadDanmakuEnabled);
    if (!shouldDownload || (episode.danmakuDownloaded && !force)) {
      _downloadDanmakuByTask.remove(taskKey);
      return;
    }
    if (_runningDanmakuTasks.contains(taskKey)) {
      return;
    }

    final repository = ref.read(downloadRepositoryProvider);
    _runningDanmakuTasks.add(taskKey);
    try {
      final result = await ref.read(downloadDanmakuServiceProvider).download(
            subjectId: repository.getRecord(recordKey)?.subjectId ?? 0,
            episode: episode,
          );
      episode.errorMessage = '';
      if (result != null) {
        episode
          ..danDanBangumiID = result.danDanBangumiId
          ..danmakuDownloaded = result.hasDanmaku
          ..localDanmakuPath = result.localPath;
      } else {
        episode
          ..danmakuDownloaded = false
          ..localDanmakuPath = '';
      }
    } on DownloadDirectoryException catch (error) {
      // Keep completed video and any existing danmaku usable after a failed write.
      episode.errorMessage = error.code;
    } catch (_) {
      episode
        ..danmakuDownloaded = false
        ..localDanmakuPath = ''
        ..errorMessage = '';
    } finally {
      try {
        await repository.persistEpisodeMetadata(recordKey, episodeUrl, episode);
      } catch (error, stackTrace) {
        logError('保存下载弹幕信息失败', error: error, stackTrace: stackTrace);
      } finally {
        _runningDanmakuTasks.remove(taskKey);
        _downloadDanmakuByTask.remove(taskKey);
        if (ref.mounted) _refresh(speed: 0);
      }
    }
  }

  Future<String> _resolveNetworkMediaUrl(
    String episodeUrl, {
    required bool useLegacyParser,
  }) async {
    final source = await ref.read(videoSourceResolverPoolProvider).resolve(
          VideoSourceResolveRequest(
            episodeUrl: episodeUrl,
            useLegacyParser: useLegacyParser,
          ),
        );
    return source.url;
  }

  Future<Map<String, String>> _buildHeaders(
    String sourceBaseUrl,
    String episodeUrl,
    String sourceName,
  ) async {
    final cookie = await _cookieHeaderFor(episodeUrl, sourceName);
    return {
      'referer': '${sourceBaseUrl.replaceAll(RegExp(r'/+$'), '')}/',
      'accept-language': Utils.getRandomAcceptedLanguage(),
      'connection': 'keep-alive',
      Constants.userAgentName: Utils.getRandomUA(),
      if (cookie.isNotEmpty) 'Cookie': cookie,
    };
  }

  Future<String> _cookieHeaderFor(String url, String name) async {
    if (!CookieManager.instance.hasCookies(name)) {
      return '';
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return '';
    }
    try {
      final cookies = await CookieManager.instance.getJar(name).loadForRequest(uri);
      return cookies.map((cookie) => '${cookie.name}=${cookie.value}').join(
            '; ',
          );
    } catch (_) {
      return '';
    }
  }

  void _refresh({double? speed}) {
    final currentSpeed = speed ?? state.currentSpeed;
    state = _buildState(
      ref.read(downloadRepositoryProvider).getAllRecords(),
      speed: currentSpeed,
    );
  }

  Future<void> _syncForegroundService() {
    final episodes = state.records.expand((record) => record.episodes.values);
    final activeTasks = episodes.where((episode) {
      return DownloadStatus.isActive(episode.status);
    }).length;
    String languageTag;
    try {
      languageTag = ref.read(localeProvider).toLanguageTag();
    } catch (_) {
      languageTag = 'zh-Hans';
    }
    return DownloadForegroundService.sync(
      activeTasks: activeTasks,
      completedTasks: state.completedTasks,
      totalTasks: state.totalTasks,
      speed: state.currentSpeed,
      languageTag: languageTag,
    );
  }

  Future<void> _resetIncompleteDownloads() async {
    final repository = ref.read(downloadRepositoryProvider);
    var changed = false;
    final records = repository.getAllRecords();
    for (final record in records) {
      var recordChanged = false;
      final episodes = Map<String, DownloadEpisode>.from(record.episodes);
      for (final entry in episodes.entries) {
        final episode = entry.value;
        if (DownloadStatus.isActive(episode.status)) {
          episode.status = DownloadStatus.paused;
          recordChanged = true;
          changed = true;
        }
      }
      if (recordChanged) {
        record.episodes = episodes;
        await repository.putRecord(record);
      }
    }
    if (changed) {
      _refresh(speed: 0);
    }
  }

  DownloadState _buildState(
    List<DownloadRecord> records, {
    double? speed,
  }) {
    final episodes = records.expand((record) => record.episodes.values);
    final totalTasks = episodes.length;
    final completedTasks =
        episodes.where((episode) => episode.status == DownloadStatus.completed).length;
    return DownloadState(
      records: records,
      currentSpeed: speed ?? 0,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
    );
  }

  String _resolveEpisodeUrl(String baseUrl, String episodeUrl) {
    final uri = Uri.tryParse(episodeUrl);
    if (uri != null && uri.hasScheme) {
      return episodeUrl;
    }
    return Uri.parse(baseUrl).resolve(episodeUrl).toString();
  }

  bool get _downloadDanmakuEnabled => AppSettings.downloadDanmaku;

  static String _taskKey(String recordKey, String episodeUrl) {
    return '$recordKey::$episodeUrl';
  }

  bool _isEpisodePaused(String recordKey, String episodeUrl) {
    return ref
            .read(downloadRepositoryProvider)
            .getEpisodeByRecordKey(recordKey, episodeUrl)
            ?.status ==
        DownloadStatus.paused;
  }
}

extension on IDownloadRepository {
  DownloadEpisode? getEpisodeByRecordKey(String recordKey, String episodeUrl) {
    final record = getRecord(recordKey);
    return record?.episodes[episodeUrl];
  }
}
