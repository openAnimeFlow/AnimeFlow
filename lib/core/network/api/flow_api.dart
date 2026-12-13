import 'package:anime_flow/shared/models/flow/collection_update_result.dart';
import 'dart:typed_data';

import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/core/crawler/item/bgm_user_statistics_item.dart';
import 'package:anime_flow/core/network/api_path.dart';
import 'package:anime_flow/core/network/clients/flow_client.dart';
import 'package:anime_flow/core/network/sse/json_sse_parser.dart';
import 'package:anime_flow/core/network/sse/sse_connection_status.dart';
import 'package:anime_flow/shared/models/enums/sort_type.dart';
import 'package:anime_flow/shared/models/enums/collection_sort.dart';
import 'package:anime_flow/shared/models/bangumi/actor_item.dart';
import 'package:anime_flow/shared/models/bangumi/calendar_item.dart';
import 'package:anime_flow/shared/models/bangumi/character_comments_item.dart';
import 'package:anime_flow/shared/models/bangumi/character_detail_item.dart';
import 'package:anime_flow/shared/models/bangumi/character_subjects_item.dart';
import 'package:anime_flow/shared/models/player/bangumi/episode_comments_item.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';
import 'package:anime_flow/shared/models/bangumi/hot_item.dart';
import 'package:anime_flow/shared/models/bangumi/producers_item.dart';
import 'package:anime_flow/shared/models/bangumi/related_subjects_item.dart';
import 'package:anime_flow/shared/models/bangumi/subject_comments_item.dart';
import 'package:anime_flow/shared/models/bangumi/subject_item.dart';
import 'package:anime_flow/shared/models/bangumi/subject_recommendation.dart';
import 'package:anime_flow/shared/models/bangumi/subjects_info_item.dart';
import 'package:anime_flow/shared/models/bangumi/user_collections_item.dart';
import 'package:anime_flow/shared/models/bangumi/user_info_item.dart';
import 'package:anime_flow/core/auth/models/captcha_item.dart';
import 'package:anime_flow/shared/models/player/danmaku/danmaku_episode_response.dart';
import 'package:anime_flow/shared/models/player/danmaku/danmaku_module.dart';
import 'package:anime_flow/shared/models/player/danmaku/danmaku_search_response.dart';
import 'package:anime_flow/shared/models/flow/background_image_item.dart';
import 'package:anime_flow/shared/models/flow/bgm_collection_sync_status_item.dart';
import 'package:anime_flow/shared/models/flow/collection_conflict_item.dart';
import 'package:anime_flow/shared/models/flow/bangumi_bind_item.dart';
import 'package:anime_flow/core/auth/models/flow_token.dart';
import 'package:anime_flow/shared/models/flow/flow_users.dart';
import 'package:anime_flow/shared/models/flow/online_count.dart';
import 'package:anime_flow/shared/models/flow/watching_subject.dart';
import 'package:anime_flow/shared/models/github_release.dart';
import 'package:anime_flow/shared/models/player/play/play_history_event_type.dart';
import 'package:anime_flow/shared/models/player/play/play_history_item.dart';
import 'package:anime_flow/shared/models/search/search_suggestions_item.dart';
import 'package:anime_flow/core/auth/repository/flow_token_storage.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/utils/system_util.dart';
import 'package:anime_flow/core/utils/utils.dart';
import 'package:dio/dio.dart';

class FlowApi {
  static final FlowClient _client = FlowClient.instance;

  static Future<ResponseBody> openCollectionSyncEvents(
          CancelToken cancelToken) =>
      _client.openEventStream(
          AnimeFlowApi.bangumiCollectionSyncEvents, cancelToken);

  /// 更新当前客户端在线状态。允许匿名请求，登录 token 会由 FlowClient 自动附带。
  static Future<void> presenceHeartbeat({
    required String visitorId,
    required String presenceId,
    required String clientType,
    String? appVersion,
    int? subjectId,
    int? episodeId,
    int? positionSeconds,
    String status = 'online',
  }) async {
    await _client.put(
      '${AnimeFlowApi.presence}/$presenceId',
      data: {
        'visitorId': visitorId,
        'clientType': clientType,
        if (appVersion != null && appVersion.isNotEmpty)
          'appVersion': appVersion,
        'status': status,
        if (subjectId != null) 'subjectId': subjectId,
        if (episodeId != null) 'episodeId': episodeId,
        if (positionSeconds != null) 'positionSeconds': positionSeconds,
      },
    );
  }

  /// 主动移除当前客户端在线状态；服务端 TTL 仍是最终离线判定。
  static Future<void> presenceOffline({required String presenceId}) async {
    await _client.delete(
      '${AnimeFlowApi.presence}/$presenceId',
    );
  }

  static Stream<OnlineCount> getPresenceOnlineCount(CancelToken cancelToken,
      {void Function(SseConnectionStatus status)? onStatus}) async* {
    var hasReceivedEvent = false;
    var initialRetryCount = 0;
    while (!cancelToken.isCancelled) {
      onStatus?.call(hasReceivedEvent
          ? SseConnectionStatus.reconnecting
          : SseConnectionStatus.connecting);
      try {
        final response = await _client.openEventStream(
          AnimeFlowApi.presenceOnlineCount,
          cancelToken,
          requireFlowToken: false,
        );
        var receivedEventFromConnection = false;
        await for (final data in decodeJsonSseEvents(response.stream)) {
          if (data is Map) {
            final count = OnlineCount.fromJson(Map<String, dynamic>.from(data));
            receivedEventFromConnection = true;
            hasReceivedEvent = true;
            initialRetryCount = 0;
            onStatus?.call(SseConnectionStatus.connected);
            yield count;
          }
        }
        if (cancelToken.isCancelled) return;
        if (!receivedEventFromConnection && !hasReceivedEvent) {
          throw StateError(
            'Presence online count SSE closed before its first event',
          );
        }
        onStatus?.call(SseConnectionStatus.reconnecting);
        await Future<void>.delayed(const Duration(seconds: 2));
      } catch (error, stackTrace) {
        if (cancelToken.isCancelled) return;
        if (_isRateLimited(error) ||
            (!hasReceivedEvent && ++initialRetryCount >= 3)) {
          onStatus?.call(SseConnectionStatus.error);
          Error.throwWithStackTrace(error, stackTrace);
        }
        onStatus?.call(SseConnectionStatus.reconnecting);
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  static Stream<OnlineCount> getSubjectPresenceOnlineCount(
      int subjectId, String? presenceId, CancelToken cancelToken) async* {
    var hasReceivedEvent = false;
    var initialRetryCount = 0;
    final path = AnimeFlowApi.presenceSubjectOnlineCount
        .replaceFirst('{subjectId}', subjectId.toString());

    while (!cancelToken.isCancelled) {
      try {
        final response = await _client.openEventStream(
          path,
          cancelToken,
          requireFlowToken: false,
          queryParameters: {
            if (presenceId != null && presenceId.isNotEmpty)
              'presenceId': presenceId,
          },
        );
        var receivedEventFromConnection = false;
        await for (final data in decodeJsonSseEvents(response.stream)) {
          if (data is! Map) continue;
          receivedEventFromConnection = true;
          hasReceivedEvent = true;
          initialRetryCount = 0;
          yield OnlineCount.fromJson(Map<String, dynamic>.from(data));
        }
        if (!receivedEventFromConnection && !hasReceivedEvent) {
          throw StateError(
            'Subject online count SSE closed before its first event',
          );
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      } catch (error, stackTrace) {
        if (cancelToken.isCancelled) return;
        if (_isRateLimited(error) ||
            (!hasReceivedEvent && ++initialRetryCount >= 3)) {
          Error.throwWithStackTrace(error, stackTrace);
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  static Stream<List<WatchingSubject>> getWatchingSubjects(
      CancelToken cancelToken,
      {void Function(SseConnectionStatus status)? onStatus}) async* {
    var hasReceivedEvent = false;
    var initialRetryCount = 0;
    while (!cancelToken.isCancelled) {
      onStatus?.call(hasReceivedEvent
          ? SseConnectionStatus.reconnecting
          : SseConnectionStatus.connecting);
      try {
        final response = await _client.openEventStream(
          AnimeFlowApi.presenceWatchingSubjects,
          cancelToken,
          requireFlowToken: false,
        );
        var receivedEventFromConnection = false;
        await for (final data in decodeJsonSseEvents(response.stream)) {
          if (data is! List) continue;
          final subjects = data
              .whereType<Map>()
              .map((item) => WatchingSubject.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList(growable: false);
          receivedEventFromConnection = true;
          hasReceivedEvent = true;
          initialRetryCount = 0;
          onStatus?.call(SseConnectionStatus.connected);
          yield subjects;
        }
        if (cancelToken.isCancelled) return;
        if (!receivedEventFromConnection && !hasReceivedEvent) {
          throw StateError(
            'Watching subjects SSE closed before its first event',
          );
        }
        onStatus?.call(SseConnectionStatus.reconnecting);
        await Future<void>.delayed(const Duration(seconds: 2));
      } catch (error, stackTrace) {
        if (cancelToken.isCancelled) return;
        if (_isRateLimited(error) ||
            (!hasReceivedEvent && ++initialRetryCount >= 3)) {
          onStatus?.call(SseConnectionStatus.error);
          Error.throwWithStackTrace(error, stackTrace);
        }
        onStatus?.call(SseConnectionStatus.reconnecting);
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  static bool _isRateLimited(Object error) {
    return error is DioException && error.response?.statusCode == 429;
  }

  /// 获取 AnimeFlow 发布版本列表。
  static Future<List<GithubRelease>> getReleases({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.releases,
      queryParameters: {'page': page},
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null) return const [];
    if (data is! List) {
      throw const FormatException('AnimeFlow releases response must be a list');
    }

    return data
        .whereType<Map>()
        .map((item) => GithubRelease.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  /// 获取 AnimeFlow 最新发布版本。
  static Future<GithubRelease> getLatestRelease({
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.latestRelease,
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data is! Map) {
      throw const FormatException(
        'AnimeFlow latest release response must be an object',
      );
    }
    return GithubRelease.fromJson(Map<String, dynamic>.from(data));
  }

  //回调api
  static Future<Map<String, dynamic>> callbackService(
    String code,
    String state,
  ) async {
    final response = await _client.get(
      AnimeFlowApi.callback,
      queryParameters: {'code': code, 'state': state},
      signRequest: false,
    );
    return response.data;
  }

  //获取session
  static Future<Map<String, dynamic>> getSessionService({
    bool bindMode = false,
  }) async {
    final deviceName = SystemUtil.getDevice().toUpperCase();
    final response = await _client.get(
      AnimeFlowApi.session,
      queryParameters: {
        'platform': deviceName,
        if (bindMode) 'bindMode': 'true',
      },
    );
    return response.data;
  }

  /// 桌面端绑定模式：轮询 OAuth 授权码
  static Future<String?> pollBindCodeService({required String state}) async {
    const maxDuration = Duration(seconds: 60);
    const pollInterval = Duration(seconds: 2);
    final startTime = DateTime.now();

    while (DateTime.now().difference(startTime) < maxDuration) {
      try {
        final response = await _client.get(
          AnimeFlowApi.oauthBindCode,
          queryParameters: {'sessionId': state},
        );

        if (response.code == 200) {
          final code = response.data;
          if (code is String && code.isNotEmpty) {
            return code;
          }
        }
      } catch (_) {
        // 忽略错误，继续轮询
      }

      await Future.delayed(pollInterval);
    }

    return null;
  }

  /// 通过 Bangumi 条目和章节 ID 获取弹弹play与本站合并弹幕。
  static Future<List<Danmaku>> getDanmaku({
    required int subjectId,
    required int episodeId,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.danmaku,
      queryParameters: {
        'subjectId': subjectId,
        'episodeId': episodeId,
        'withRelated': 'true'
      },
      options: Options(headers: {'X-Api-Version': '2'}),
    );
    final comments = response.data['comments'];
    if (comments is! List) return [];
    return comments.map((comment) => Danmaku.fromJson(comment)).toList();
  }

  /// 获取弹幕
  static Future<List<Danmaku>> getDanDanmaku(int bangumiID, int episode) async {
    List<Danmaku> danmakus = [];
    if (bangumiID == 0) {
      return danmakus;
    }
    // 这里猜测了弹弹Play的分集命名规则，例如上面的番剧ID为1758，第一集弹幕库ID大概率为17580001，
    // 但是此命名规则并没有体现在官方API文档里，保险的做法是请求 Api.dandanInfo（kazumi）
    final episodeID =
        int.parse('$bangumiID${episode.toString().padLeft(4, '0')}');
    return getDanDanmakuByEpisodeID(episodeID);
  }

  /// 通过episodeID获取弹幕
  static Future<List<Danmaku>> getDanDanmakuByEpisodeID(int episodeID) async {
    final path = '${AnimeFlowApi.getDanmaku}/$episodeID';
    final danmakus = <Danmaku>[];
    final response = await _client.get(
      path,
      queryParameters: {'withRelated': 'true'},
    );
    final comments = response.data['comments'];
    if (comments is! List) {
      return danmakus;
    }
    for (final comment in comments) {
      danmakus.add(Danmaku.fromJson(comment));
    }
    return danmakus;
  }

  /// 使用 AnimeFlow 的新版弹弹Play剧集搜索接口搜索番剧。
  static Future<DanmakuSearchResponse> searchDanmakuEpisodes(
    String title,
  ) async {
    final response = await _client.get(
      AnimeFlowApi.dandanPlayEpisodesSearch,
      queryParameters: {
        'anime': title,
        'v2': true,
      },
    );
    return DanmakuSearchResponse.fromJson(response.data);
  }

  static Future<int?> getDanDanBangumiIDByBgmBangumiID(int bgmBangumiID) async {
    final path = '${AnimeFlowApi.animeDetailByBgmId}/$bgmBangumiID';
    final response = await _client.get(path);
    try {
      return DanmakuEpisodeResponse.fromJson(response.data).bangumiId;
    } catch (e) {
      LiggLogger().e('获取番剧ID 为空：$e');
      return null;
    }
  }

  /// 通过番剧ID获取番剧元素
  static Future<DanmakuEpisodeResponse> getDanDanEpisodesByDanDanBangumiID(
    int bangumiID,
  ) async {
    final path = '${AnimeFlowApi.animeDetail}/$bangumiID';
    final response = await _client.get(path);
    return DanmakuEpisodeResponse.fromJson(response.data);
  }

  /// 发送弹幕
  static Future<AnimeFlowResponse> sendDanmaku({
    required int subjectId,
    required int episodeId,
    required String message,
    required double time,
    required int type,
    required int color,
  }) async {
    final colorValue = color & 0xffffff;
    return _client.post(
      AnimeFlowApi.danmaku,
      data: {
        'subjectId': subjectId,
        'episodeId': episodeId,
        'comment': message,
        'time': time,
        'type': type,
        'color': colorValue,
      },
      options: Options(
        headers: {
          'X-Api-Version': '2',
        },
      ),
      requireFlowToken: true,
    );
  }

  ///每日放送
  static Future<Calendar> calendarService(
      {int? year, int? month, CancelToken? cancelToken}) async {
    return await _client.get(
      AnimeFlowApi.calendar,
      cancelToken: cancelToken,
      queryParameters: {
        'useImageCdn': false,
        if (year != null) 'year': year,
        if (month != null) 'month': month,
      },
    ).then((value) => Calendar.fromJson(value.data));
  }

  /// 获取热门
  static Future<HotItem> getHotService(int limit, int offset,
      {CancelToken? cancelToken}) async {
    return await _client.get(AnimeFlowApi.hot,
        cancelToken: cancelToken,
        queryParameters: {
          'type': 2,
          'limit': limit,
          'offset': offset,
          'useImageCdn': false
        }).then((value) => HotItem.fromJson(value.data));
  }

  ///根据id获取条目（已登录时携带 Flow Token，服务端换取 Bangumi token 返回 interest）
  static Future<SubjectsInfoItem> getSubjectByIdService(int id,
      {CancelToken? cancelToken}) async {
    final response = await _client.get('${AnimeFlowApi.subjects}/$id',
        queryParameters: {'useImageCdn': false}, cancelToken: cancelToken);
    return SubjectsInfoItem.fromJson(response.data);
  }

  /// 获取壁纸墙
  static Future<Map<String, dynamic>> getSubjectWallpapersService({
    required SortType sort,
    String? keyword,
    required int page,
    required int pageSize,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.subjectWallpapers,
      queryParameters: {
        'sort': sort.value,
        'page': page,
        'pageSize': pageSize,
        if (keyword != null) 'keyword': keyword,
      },
      cancelToken: cancelToken,
    );
    return Map<String, dynamic>.from(response.data);
  }

  static Future<Map<String, dynamic>> getFavoriteWallpapersService({
    required int page,
    required int pageSize,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      '${AnimeFlowApi.subjectWallpapers}/favorites',
      queryParameters: {'page': page, 'pageSize': pageSize},
      requireFlowToken: true,
      cancelToken: cancelToken,
    );
    return Map<String, dynamic>.from(response.data);
  }

  static Future<void> setWallpaperFavorite(int subjectId, bool favorite) async {
    final path = '${AnimeFlowApi.subjectWallpapers}/favorites/$subjectId';
    if (favorite) {
      await _client.put(path, requireFlowToken: true);
    } else {
      await _client.delete(path, requireFlowToken: true);
    }
  }

  /// 壁纸详情页的更多壁纸，固定获取第一页的 10 个番剧。
  static Future<Map<String, dynamic>> getRecommendedWallpapersService(
    int subjectId, {
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      '${AnimeFlowApi.subjectWallpapers}/recommend',
      queryParameters: {
        'subjectId': subjectId,
        'page': 1,
        'pageSize': 10,
      },
      cancelToken: cancelToken,
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// 获取条目预览图
  static Future<List<String>> getSubjectStillsService(int subjectId,
      {CancelToken? cancelToken}) async {
    final path = AnimeFlowApi.subjectStills
        .replaceFirst('{subjectId}', subjectId.toString());
    final response = await _client.get(path, cancelToken: cancelToken);
    final data = response.data;
    if (data is! List) return const [];
    return data.whereType<String>().where((url) => url.isNotEmpty).toList();
  }

  ///获取条目章节
  static Future<EpisodesItem> getSubjectEpisodesByIdService(
      int id, int limit, int offset,
      {CancelToken? cancelToken}) async {
    try {
      return await _client.get(
          AnimeFlowApi.episodes.replaceFirst('{subjectId}', id.toString()),
          cancelToken: cancelToken,
          queryParameters: {
            'limit': limit,
            'offset': offset
          }).then((value) => EpisodesItem.fromJson(value.data));
    } catch (e) {
      throw Exception('Failed to fetch episodes: $e');
    }
  }

  ///排行
  static Future<SubjectItem> rankService({
    int? type = 2,
    required SortType sort,
    int? cat,
    int? year,
    int? month,
    List<String>? tags,
    required int page,
  }) async {
    final queryParameters = <String, dynamic>{
      'type': type,
      'sort': sort.value,
      'page': page,
      'useImageCdn': false
    };
    if (cat != null) queryParameters['cat'] = cat;
    if (year != null) queryParameters['year'] = year;
    if (month != null) queryParameters['month'] = month;
    if (tags != null) queryParameters['tags'] = tags;

    return _client
        .get(
          AnimeFlowApi.subjects,
          queryParameters: queryParameters,
        )
        .then((response) => (SubjectItem.fromJson(response.data)));
  }

  ///剧集评论
  static Future<List<EpisodeComment>> episodeCommentsService({
    required int episodeId,
  }) async {
    final response = await _client.get(
        AnimeFlowApi.episodeComments
            .replaceFirst('{episodeId}', episodeId.toString()),
        queryParameters: {'useImageCdn': false});
    return (response.data as List)
        .map((item) => EpisodeComment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  ///条目搜索
  static Future<SubjectItem> searchSubjectService(String keyword,
      {required int limit,
      required int offset,
      String? rank,
      List<String>? tags}) async {
    final data = <String, dynamic>{
      'keyword': keyword,
    };

    final filter = <String, dynamic>{
      'type': [2],
    };

    if (tags != null) filter['tags'] = tags;

    data['filter'] = filter;

    if (rank != null) data['rank'] = rank;

    final response = await _client.post(
      AnimeFlowApi.bangumiSearch,
      queryParameters: {'limit': limit, 'offset': offset, 'useImageCdn': false},
      data: data,
    );

    return SubjectItem.fromJson(response.data);
  }

  /// 搜索建议
  static Future<SearchSuggestionsItem> searchSuggestionsService(
    String keyword, {
    int limit = 20,
    int type = 2,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.bangumiSearchSuggestions,
      queryParameters: {
        'keyword': keyword,
        'limit': limit,
        'type': type,
      },
    );
    return SearchSuggestionsItem.fromJson(response.data);
  }

  ///角色列表
  static Future<CharactersItem> charactersService(int subjectId,
      {required int limit,
      required int offset,
      int? type,
      CancelToken? cancelToken}) async {
    final queryParameters = <String, dynamic>{
      'limit': limit,
      'offset': offset,
    };
    if (type != null) {
      queryParameters['type'] = type;
    }
    return _client
        .get(
          AnimeFlowApi.characters
              .replaceFirst('{subjectId}', subjectId.toString()),
          cancelToken: cancelToken,
          queryParameters: queryParameters,
        )
        .then((response) => (CharactersItem.fromJson(response.data)));
  }

  ///获取条目制作人
  static Future<ProducersItem> getProducersService(int subjectId,
      {required int limit,
      required int offset,
      CancelToken? cancelToken}) async {
    final response = await _client.get(
      AnimeFlowApi.staffs.replaceFirst('{subjectId}', subjectId.toString()),
      cancelToken: cancelToken,
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return ProducersItem.fromJson(response.data);
  }

  ///获取条目评论
  static Future<SubjectCommentItem> getSubjectCommentsByIdService({
    required int limit,
    required int offset,
    required int subjectId,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.subjectComments
          .replaceFirst('{subjectId}', subjectId.toString()),
      cancelToken: cancelToken,
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    try {
      return SubjectCommentItem.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch comments: $e');
    }
  }

  ///角色信息
  static Future<CharacterDetailItem> characterInfoService(int characterId,
      {CancelToken? cancelToken}) async {
    final response = await _client.get(
        AnimeFlowApi.character
            .replaceFirst('{characterId}', characterId.toString()),
        queryParameters: {'useImageCdn': false},
        cancelToken: cancelToken);
    return CharacterDetailItem.fromJson(response.data);
  }

  ///角色出演作品
  static Future<CharacterCastsItem> characterWorksService(int characterId,
      {required int limit,
      required int offset,
      int subjectType = 2,
      CancelToken? cancelToken}) async {
    final response = await _client.get(
        AnimeFlowApi.characterCasts
            .replaceFirst('{characterId}', characterId.toString()),
        cancelToken: cancelToken,
        queryParameters: {
          'useImageCdn': false,
          'subjectType': subjectType,
          'limit': limit,
          'offset': offset,
        });
    return CharacterCastsItem.fromJson(response.data);
  }

  ///角色吐槽
  static Future<List<CharacterCommentItem>> characterCommentsService(
      int characterId) async {
    final response = await _client.get(
        AnimeFlowApi.characterComments
            .replaceFirst('{characterId}', characterId.toString()),
        queryParameters: {'useImageCdn': false});
    final list =
        (response.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list
        .map((item) =>
            CharacterCommentItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  ///相关条目
  static Future<SubjectRelationItem> relatedSubjectsService(int subjectId,
      {required int limit,
      required int offset,
      int? type = 2,
      CancelToken? cancelToken}) async {
    return _client.get(
      AnimeFlowApi.relations.replaceFirst('{subjectId}', subjectId.toString()),
      cancelToken: cancelToken,
      queryParameters: {
        'type': type,
        'limit': limit,
        'offset': offset,
      },
    ).then((response) => (SubjectRelationItem.fromJson(response.data)));
  }

  /// 获取番剧推荐
  static Future<List<SubjectRecommendation>> getBangumiRecommendationService(
      int subjectId) async {
    final response = await _client.get(
      AnimeFlowApi.bangumiRecommendation
          .replaceFirst('{subjectId}', subjectId.toString()),
      options: Options(headers: {'X-Api-Version': '2'}),
    );
    return SubjectRecommendation.fromList(response.data as List);
  }

  /// 查询用户信息
  static Future<UserInfoItem> queryUserInfoService(String username) async {
    return await _client
        .get(AnimeFlowApi.userInfo.replaceFirst('{username}', username))
        .then((value) => (UserInfoItem.fromJson(value.data)));
  }

  ///获取bgm用户统计数据
  static Future<BgmUserStatisticsItem> getBgmUserStatisticsService(
      String username) async {
    final response = await _client.get(
      AnimeFlowApi.userStatistics.replaceFirst('{username}', username),
      options: Options(
        headers: {Constants.userAgentName: Utils.getRandomUA()},
      ),
    );
    return BgmUserStatisticsItem.fromJson(response.data);
  }

  ///查询用户收藏
  static Future<UserCollectionsItem> queryUserCollectionService(String username,
      {int subjectType = 2,
      required int type,
      required int limit,
      required int offset,
      CancelToken? cancelToken}) async {
    final response = await _client.get(
      AnimeFlowApi.userCollections.replaceFirst('{username}', username),
      cancelToken: cancelToken,
      queryParameters: {
        'subjectType': subjectType,
        'type': type,
        'limit': limit,
        'offset': offset,
      },
    );
    try {
      return UserCollectionsItem.fromJson(response.data);
    } catch (e) {
      LiggLogger().e(e);
      throw Exception('Failed to fetch user collections: $e');
    }
  }

  static Future<CaptchaItem> generateCaptchaService({String? captchaId}) async {
    final response = await _client.post(
      AnimeFlowApi.captcha,
      queryParameters: captchaId == null || captchaId.isEmpty
          ? null
          : {'captchaId': captchaId},
    );
    return CaptchaItem.fromJson(Map<String, dynamic>.from(response.data));
  }

  static Future<void> sendEmailCodeService({
    required String email,
    required String captchaId,
    required String captcha,
  }) async {
    await _client.post(
      AnimeFlowApi.sendEmail,
      queryParameters: {
        'email': email,
        'captchaId': captchaId,
        'captcha': captcha,
      },
    );
  }

  static Future<void> registerService({
    required String email,
    required String password,
    required String emailCaptcha,
  }) async {
    await _client.post(
      AnimeFlowApi.register,
      data: {
        'email': email,
        'password': password,
        'emailCaptcha': emailCaptcha,
      },
    );
  }

  /// 登录
  static Future<FlowToken> emailLoginService({
    required String email,
    required String password,
    required String platform,
  }) async {
    final response = await _client.post(AnimeFlowApi.emailLogin, data: {
      'email': email,
      'password': password,
      'platform': platform,
    });
    return FlowToken.fromJson(response.data as Map<String, dynamic>);
  }

  /// 忘记密码：通过邮箱验证码重置登录密码
  static Future<void> forgotPasswordService({
    required String email,
    required String password,
    required String emailCaptcha,
  }) async {
    await _client.post(
      AnimeFlowApi.forgotPassword,
      data: {
        'email': email,
        'password': password,
        'emailCaptcha': emailCaptcha,
      },
    );
  }

  /// 登出当前会话，销毁服务端 token（无本地 token 时跳过）
  static Future<void> logoutService({FlowToken? sessionToken}) async {
    final token = sessionToken ?? await FlowTokenStorage.instance.getToken();
    if (token == null) {
      return;
    }
    await _client.post(
      AnimeFlowApi.logout,
      skipFlowTokenRefresh: true,
      includeFlowToken: false,
      options: Options(headers: {
        Constants.authorization: '${token.tokenType} ${token.accessToken}',
      }),
    );
  }

  /// 获取当前用户信息
  static Future<FlowUsers> getUserInfoService(
      {required String token, required String tokenType}) async {
    return await _client
        .get(
          AnimeFlowApi.flowUsers,
          options: Options(
            headers: {
              Constants.authorization: '$tokenType $token',
            },
          ),
          includeFlowToken: false,
        )
        .then((value) =>
            FlowUsers.fromJson((value.data) as Map<String, dynamic>));
  }

  /// 获取背景图列表
  static Future<List<BackgroundImageItem>> getBackgroundListService() async {
    final response = await _client.get(AnimeFlowApi.backgroundList);
    return (response.data as List)
        .map((e) => BackgroundImageItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 上传当前登录用户的头像（支持 JPEG / PNG / WebP / GIF，最大 2MB）
  static Future<FlowUsers> uploadAvatarService(
    Uint8List imageBytes, {
    String filename = 'avatar.png',
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(imageBytes, filename: filename),
    });
    final response = await _client.post(
      AnimeFlowApi.flowUserAvatar,
      data: formData,
      requireFlowToken: true,
    );
    return FlowUsers.fromJson(response.data as Map<String, dynamic>);
  }

  /// 更新当前用户资料（昵称、背景）
  static Future<FlowUsers> updateUserInfoService({
    String? nickname,
    String? avatar,
    int? backgroundId,
  }) async {
    final data = <String, dynamic>{};
    if (nickname != null) data['nickname'] = nickname;
    if (avatar != null) data['avatar'] = avatar;
    if (backgroundId != null) data['backgroundId'] = backgroundId;

    final response = await _client.put(
      AnimeFlowApi.flowUsers,
      data: data,
      requireFlowToken: true,
    );
    return FlowUsers.fromJson(response.data as Map<String, dynamic>);
  }

  /// 修改密码。
  static Future<void> changePasswordService({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _client.put(
      AnimeFlowApi.changePassword,
      data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
      requireFlowToken: true,
    );
  }

  /// 查询当前账号的 Bangumi 绑定状态
  static Future<BangumiBindItem> getBangumiBindService() async {
    final response = await _client.get(
      AnimeFlowApi.bangumiBind,
      requireFlowToken: true,
    );
    return BangumiBindItem.fromJson(response.data as Map<String, dynamic>);
  }

  /// Bangumi 第三方授权登录
  static Future<FlowToken> bangumiLoginService({
    required String code,
    required String platform,
  }) async {
    final response = await _client.post(
      AnimeFlowApi.bangumiLogin,
      data: {
        'code': code,
        'platform': platform,
      },
    );
    return FlowToken.fromJson(response.data as Map<String, dynamic>);
  }

  /// 绑定 Bangumi 账号
  static Future<BangumiBindItem> bindBangumiService({
    required String code,
  }) async {
    final response = await _client.post(
      AnimeFlowApi.bangumiBindPost,
      data: {'code': code},
      requireFlowToken: true,
    );
    return BangumiBindItem.fromJson(response.data as Map<String, dynamic>);
  }

  /// 解绑当前账号绑定的 Bangumi 账号
  static Future<BangumiBindItem> unbindBangumiService() async {
    final response = await _client.post(
      AnimeFlowApi.bangumiUnbind,
      requireFlowToken: true,
    );
    return BangumiBindItem.fromJson(response.data as Map<String, dynamic>);
  }

  /// 提交 Bangumi 收藏同步任务
  static Future<BgmCollectionSyncStatusItem> triggerBgmCollectionSyncService({
    int subjectType = 2,
    String? requestId,
  }) async {
    final response = await _client.post(
      AnimeFlowApi.bangumiCollectionSync,
      queryParameters: {
        'subjectType': subjectType,
        if (requestId != null) 'requestId': requestId,
      },
      requireFlowToken: true,
    );
    return BgmCollectionSyncStatusItem.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  static Future<List<CollectionConflictItem>> getCollectionConflictsService({
    required int taskId,
    int offset = 0,
    int limit = 20,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.bangumiCollectionSyncConflicts
          .replaceFirst('{taskId}', taskId.toString()),
      queryParameters: {'offset': offset, 'limit': limit},
      requireFlowToken: true,
    );
    final data = response.data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => CollectionConflictItem.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList(growable: false);
  }

  static Future<BgmCollectionSyncStatusItem> resolveCollectionConflictsService({
    required int taskId,
    required List<Map<String, dynamic>> items,
    String? requestId,
  }) async {
    final response = await _client.post(
      AnimeFlowApi.bangumiCollectionSyncConflicts
          .replaceFirst('{taskId}', taskId.toString()),
      data: {'requestId': requestId, 'items': items},
      requireFlowToken: true,
    );
    return BgmCollectionSyncStatusItem.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// 查询 Bangumi 收藏同步状态
  static Future<BgmCollectionSyncStatusItem>
      getBgmCollectionSyncStatusService() async {
    final response = await _client.get(
      AnimeFlowApi.bangumiCollectionSync,
      requireFlowToken: true,
    );
    return BgmCollectionSyncStatusItem.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  /// 绑定邮箱并设置登录密码
  static Future<FlowUsers> bindEmailService({
    required String email,
    required String password,
    required String emailCaptcha,
  }) async {
    final response = await _client.post(
      AnimeFlowApi.bindEmail,
      data: {
        'email': email,
        'password': password,
        'emailCaptcha': emailCaptcha,
      },
      requireFlowToken: true,
    );
    return FlowUsers.fromJson(response.data as Map<String, dynamic>);
  }

  /// 获取当前用户收藏列表
  static Future<UserCollectionsItem> myCollectionsService({
    int subjectType = 2,
    required int type,
    required int limit,
    required int offset,
    String? keyword,
    CollectionSort sort = CollectionSort.defaultSort,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.flowUserCollections,
      queryParameters: {
        'subjectType': subjectType,
        'type': type,
        'limit': limit,
        'offset': offset,
        if (keyword != null) 'keyword': keyword,
        if (sort != CollectionSort.defaultSort) 'sort': sort.apiValue,
      },
      requireFlowToken: true,
    );
    try {
      return UserCollectionsItem.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      LiggLogger().e(e);
      throw Exception('Failed to fetch user collections: $e');
    }
  }

  /// 保存本地收藏；返回独立的 Bangumi 同步状态。
  static Future<CollectionUpdateResult> updateCollectionService(
    int subjectId, {
    int? type,
    bool? isPrivate,
    bool? progress,
    int? rate,
    String? comment,
    List<String>? tags,
    int? subjectType,
  }) async {
    final data = <String, dynamic>{};
    if (type != null) data['type'] = type;
    if (rate != null) data['rate'] = rate;
    if (isPrivate != null) data['private'] = isPrivate;
    if (progress != null) data['progress'] = progress;
    if (comment != null) data['comment'] = comment;
    if (tags != null) data['tags'] = tags;
    if (subjectType != null) data['subjectType'] = subjectType;

    final response = await _client.put(
      '${AnimeFlowApi.flowUserCollections}/$subjectId',
      data: data,
      requireFlowToken: true,
    );
    return CollectionUpdateResult.fromResponse(response.data);
  }

  /// 只取消 AnimeFlow 本地收藏；服务端保留取消标记。
  static Future<void> cancelCollectionService(int subjectId) async {
    await _client.delete(
      '${AnimeFlowApi.flowUserCollections}/$subjectId',
      requireFlowToken: true,
    );
  }

  /// 更新剧集观看状态
  static Future<void> updateEpisodeWatchedService(int episodeId,
      {required bool watched}) async {
    await _client.put(
      AnimeFlowApi.episodeWatched
          .replaceFirst('{episodeId}', episodeId.toString()),
      data: {'watched': watched},
      requireFlowToken: true,
    );
  }

  /// 标记番剧的全部剧集为已看。
  static Future<void> markAllEpisodesWatchedService(int subjectId) async {
    await _client.put(
      AnimeFlowApi.markAllEpisodesWatched
          .replaceFirst('{subjectId}', subjectId.toString()),
      requireFlowToken: true,
    );
  }

  /// 获取当前用户的播放记录。
  static Future<List<PlayHistoryItem>> getPlayHistoryService({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _client.get(
      AnimeFlowApi.playHistory,
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
      requireFlowToken: true,
    );

    final data = response.data;
    if (data is! List) {
      return const [];
    }
    final result = <PlayHistoryItem>[];
    for (final item in data.whereType<Map>()) {
      try {
        result.add(PlayHistoryItem.fromJson(
          Map<String, dynamic>.from(item),
        ));
      } catch (e) {
        LiggLogger().w('解析播放记录失败: $e');
      }
    }
    return result;
  }

  /// 保存当前用户的播放记录。
  static Future<void> savePlayHistoryService({
    PlayHistoryEventType eventType = PlayHistoryEventType.defaults,
    required int subjectId,
    required int episodeId,
    required int episodeSort,
    required String subjectName,
    required String cover,
    required List<String> alias,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    await _client.put(
      AnimeFlowApi.playHistory,
      data: {
        'eventType': eventType.value,
        'subjectId': subjectId,
        'episodeId': episodeId,
        'episodeSort': episodeSort,
        'subjectName': subjectName,
        'cover': cover,
        'alias': alias,
        'positionSeconds': positionSeconds,
        'durationSeconds': durationSeconds,
      },
      requireFlowToken: true,
    );
  }

  /// 清除当前用户指定番剧的播放进度。
  static Future<void> clearPlayHistoryProgressService(int subjectId) async {
    await _client.delete(
      AnimeFlowApi.subjectPlayHistoryProgress
          .replaceFirst('{subjectId}', subjectId.toString()),
      requireFlowToken: true,
    );
  }
}
