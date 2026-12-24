import 'dart:convert';

import 'package:anime_flow/core/cache/json_response_cache.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/network/api/flow_api.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/features/subject_episodes/domain/subject_episodes_repository.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subject_episodes_repository.g.dart';

/// 按会话保存剧集分页，避免不同账号的观看状态相互覆盖。
@Riverpod(keepAlive: true)
class HiveSubjectEpisodesRepository extends _$HiveSubjectEpisodesRepository
    implements SubjectEpisodesRepository {
  final _generations = <String, int>{};
  Future<void> _cacheReady = Future.value();
  int _revision = 0;

  @override
  void build() {}

  String _prefix(int subjectId, String? sessionId) => '${jsonEncode([sessionId, subjectId])}:';

  @override
  Future<SubjectEpisodesCachedPage?> readPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
  }) async {
    final key = '${_prefix(subjectId, sessionId)}$limit:$offset';
    while (true) {
      final ready = _cacheReady;
      await ready;
      // 等待期间若又排入缓存写入，继续等待最新一次，避免读到中间状态。
      if (!identical(ready, _cacheReady)) continue;
      final cached = JsonResponseCache.read(
        Storage.subjectEpisodesCache,
        key,
        fromJson: EpisodesItem.fromJson,
      );
      return cached == null
          ? null
          : SubjectEpisodesCachedPage(cached.data, isFresh: cached.isFresh);
    }
  }

  /// 监听指定账号与番剧分页缓存的写入，供所有页面同步观看状态。
  @override
  Stream<EpisodesItem> watchPageUpdates(
    int subjectId, {
    required String? sessionId,
  }) async* {
    final prefix = _prefix(subjectId, sessionId);
    await for (final event in Storage.subjectEpisodesCache.watch()) {
      final key = event.key;
      if (key is! String || !key.startsWith(prefix)) continue;
      final cached = _readCachedPage(
        event.value,
        failureMessage: '读取剧集分页更新失败',
      );
      if (cached != null) yield cached.page;
    }
  }

  ({Map<String, dynamic> raw, EpisodesItem page})? _readCachedPage(
    String? raw, {
    required String failureMessage,
  }) {
    if (raw == null) return null;
    try {
      final cached = jsonDecode(raw) as Map<String, dynamic>;
      final page = EpisodesItem.fromJson(cached['data'] as Map<String, dynamic>);
      return (raw: cached, page: page);
    } catch (error, stackTrace) {
      LiggLogger().e(
        failureMessage,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<EpisodesItem> getPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
    required SubjectEpisodesCancellation cancellation,
    bool forceRefresh = false,
    bool fallbackToCache = true,
  }) async {
    final cancelToken = CancelToken();
    void cancel() {
      if (!cancelToken.isCancelled) cancelToken.cancel();
    }

    cancellation.addListener(cancel);
    if (cancellation.isCancelled) cancel();
    try {
      return await _getPage(
        subjectId,
        sessionId: sessionId,
        limit: limit,
        offset: offset,
        cancelToken: cancelToken,
        forceRefresh: forceRefresh,
        fallbackToCache: fallbackToCache,
      );
    } catch (_) {
      if (cancellation.isCancelled) throw cancellation.cancelError;
      rethrow;
    } finally {
      cancellation.removeListener(cancel);
    }
  }

  Future<EpisodesItem> _getPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
    required CancelToken cancelToken,
    required bool forceRefresh,
    required bool fallbackToCache,
  }) async {
    final prefix = _prefix(subjectId, sessionId);
    while (true) {
      final ready = _cacheReady;
      await ready;
      // 观看状态写入会排入新的缓存任务；必须等它完成后再读取或请求。
      if (!identical(ready, _cacheReady)) continue;
      if (cancelToken.isCancelled) throw cancelToken.cancelError!;
      final revision = _revision;
      var generation = _generations[prefix] ?? 0;
      bool isCurrent() => revision == _revision && generation == (_generations[prefix] ?? 0);
      if (!forceRefresh) {
        final cached = JsonResponseCache.read(
          Storage.subjectEpisodesCache,
          '$prefix$limit:$offset',
          fromJson: EpisodesItem.fromJson,
        );
        // 过期页仍可立即展示，由首页后台刷新统一切换分页版本。
        if (cached != null) return cached.data;
      }
      try {
        final result = await JsonResponseCache.get(
          Storage.subjectEpisodesCache,
          '$prefix$limit:$offset',
          load: () async {
            final page = await FlowApi.getSubjectEpisodesByIdService(
              subjectId,
              limit,
              offset,
              cancelToken: cancelToken,
            );
            if (cancelToken.isCancelled) throw cancelToken.cancelError!;
            // 首页刷新成功后才清理旧页，避免页边界变化后混入旧分页。
            if (offset == 0 && isCurrent()) {
              generation = await _invalidatePages(prefix);
            }
            return page;
          },
          fromJson: EpisodesItem.fromJson,
          toJson: (page) => page.toJson(),
          cancelToken: cancelToken,
          forceRefresh: forceRefresh,
          fallbackToCache: fallbackToCache,
          shouldCache: isCurrent,
        );
        if (cancelToken.isCancelled) throw cancelToken.cancelError!;
        if (isCurrent()) return result;
      } catch (_) {
        if (cancelToken.isCancelled) throw cancelToken.cancelError!;
        if (isCurrent()) rethrow;
      }
      // 观看状态修改或缓存失效后，重新读取，避免旧响应写回页面。
    }
  }

  @override
  Future<void> clearCache() {
    _revision++;
    _cacheReady = _cacheReady
        .then((_) => JsonResponseCache.clear(Storage.subjectEpisodesCache))
        .catchError((Object error, StackTrace stackTrace) {
      LiggLogger().e(
        '清理剧集缓存失败',
        error: error,
        stackTrace: stackTrace,
      );
    });
    return _cacheReady;
  }

  Future<int> _invalidatePages(String prefix) {
    final generation = (_generations[prefix] ?? 0) + 1;
    _generations[prefix] = generation;
    _cacheReady = _cacheReady.then((_) async {
      final box = Storage.subjectEpisodesCache;
      await box
          .deleteAll(box.keys.whereType<String>().where((key) => key.startsWith(prefix)).toList());
    }).catchError((Object error, StackTrace stackTrace) {
      LiggLogger().e(
        '清理条目剧集缓存失败',
        error: error,
        stackTrace: stackTrace,
      );
    });
    return _cacheReady.then((_) => generation);
  }

  @override
  Future<void> updateEpisodeWatched(
    int subjectId,
    int episodeId, {
    required String? sessionId,
    required bool watched,
  }) async {
    await FlowApi.updateEpisodeWatchedService(episodeId, watched: watched);
    await cacheWatched(subjectId, sessionId: sessionId, episodeId: episodeId, watched: watched);
  }

  @override
  Future<void> markAllEpisodesWatched(
    int subjectId, {
    required String? sessionId,
  }) async {
    await FlowApi.markAllEpisodesWatchedService(subjectId);
    await cacheWatched(subjectId, sessionId: sessionId, watched: true);
  }

  /// 同步所有已缓存页的观看状态，保留原过期时间，避免延长旧资料的有效期。
  Future<void> cacheWatched(
    int subjectId, {
    required String? sessionId,
    int? episodeId,
    required bool watched,
  }) {
    final prefix = _prefix(subjectId, sessionId);
    _generations[prefix] = (_generations[prefix] ?? 0) + 1;
    JsonResponseCache.markUpdated(Storage.subjectEpisodesCache);
    _cacheReady = _cacheReady.then((_) async {
      final box = Storage.subjectEpisodesCache;
      final updates = <String, String>{};
      for (final entry in box.toMap().entries) {
        if (entry.key is! String || !(entry.key as String).startsWith(prefix)) {
          continue;
        }
        final decoded = _readCachedPage(
          entry.value,
          failureMessage: '更新剧集分页缓存失败',
        );
        if (decoded == null) continue;
        try {
          final cached = decoded.raw;
          cached['data'] = decoded.page
              .copyWith(
                  data: decoded.page.data
                      .map((episode) => episodeId == null || episode.id == episodeId
                          ? episode.copyWith(watched: watched)
                          : episode)
                      .toList())
              .toJson();
          updates[entry.key as String] = jsonEncode(cached);
        } catch (error, stackTrace) {
          LiggLogger().e(
            '更新剧集分页缓存失败',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
      await box.putAll(updates);
    }).catchError((Object error, StackTrace stackTrace) {
      LiggLogger().e(
        '更新剧集缓存失败',
        error: error,
        stackTrace: stackTrace,
      );
    });
    return _cacheReady;
  }
}
