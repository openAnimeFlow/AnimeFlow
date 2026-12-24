import 'package:anime_flow/features/play/domain/play_session_actions.dart';
import 'package:anime_flow/features/play/domain/episodes_data.dart';
import 'package:anime_flow/features/play/application/episode_selection.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/subject_episodes/subject_episodes_providers_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
export '../../domain/episodes_data.dart';
part 'episodes_provider.g.dart';

@Riverpod(dependencies: [playExtra])
class Episodes extends _$Episodes implements EpisodeActions {
  final selection = PlayEpisodeSelection();
  EpisodesData? get _currentData => state.asData?.value;

  @override
  Future<EpisodesData> build() async {
    final extra = ref.watch(playExtraProvider);
    final subjectId = extra.playExtra.subjectId;
    final requestedEpisodeId = extra.continueEpisodeId;
    if (extra.isOfflineMode) {
      return selection.offlineEpisodes(
          subjectId: subjectId,
          requestedEpisodeId: requestedEpisodeId,
          offlineEpisodeUrl: extra.offlineEpisodeUrl,
          availableEpisodes: [
            for (final episode in extra.offlineEpisodes)
              if (episode.localMediaPath.trim().isNotEmpty) episode,
          ]);
    }
    selection.request(subjectId, requestedEpisodeId);
    if (requestedEpisodeId != null) {
      await ref
          .read(subjectEpisodesProvider(subjectId).notifier)
          .loadUntilEpisodeId(requestedEpisodeId);
    }
    final subjectEpisodesAsync = ref.watch(subjectEpisodesProvider(subjectId));
    final subjectEpisodes = switch (subjectEpisodesAsync) {
      AsyncData(:final value) => value,
      AsyncError(:final error, :final stackTrace) =>
        Error.throwWithStackTrace(error, stackTrace),
      _ => await ref.watch(subjectEpisodesProvider(subjectId).future),
    };
    return selection.onlineEpisodes(
        subjectId, subjectEpisodes, requestedEpisodeId, _currentData);
  }

  /// 请求更新观看状态，并在成功后同步当前剧集列表。
  ///
  /// 统一更新服务端与当前账号的分页缓存，Hive 更新会通知其他已打开的
  /// 剧集列表；当前播放列表同时立即应用结果，离线快照也能响应。
  @override
  Future<void> updateEpisodeWatched(int episodeId,
      {bool watched = true}) async {
    if (!ref.mounted) return;
    final current = _currentData;
    if (current == null || current.subjectId <= 0) return;
    final subjectId = current.subjectId;
    await ref.read(episodeWatchStatusActionsProvider).updateEpisodeWatched(
          subjectId: subjectId,
          episodeId: episodeId,
          watched: watched,
        );
    if (!ref.mounted) return;
    final latest = _currentData;
    if (latest == null || latest.subjectId != subjectId) return;

    final episodes = latest.episodes;
    if (episodes == null) return;
    final index = episodes.data.indexWhere((episode) => episode.id == episodeId);
    if (index < 0 || episodes.data[index].watched == watched) return;
    final updatedEpisodes = [...episodes.data];
    updatedEpisodes[index] = updatedEpisodes[index].copyWith(watched: watched);
    state = AsyncData(
      latest.copyWith(
        episodes: episodes.copyWith(data: updatedEpisodes),
      ),
    );
  }

  @override
  bool hasNextEpisode() => selection.hasNextEpisode(_currentData,
      offline: ref.read(playExtraProvider).isOfflineMode);

  void selectEpisode(int episodeId) {
    final next = selection.selectEpisode(_currentData, episodeId);
    if (!identical(next, _currentData)) state = AsyncData(next);
  }

  @override
  void switchToNextEpisode() {
    final next = selection.nextEpisode(_currentData,
        offline: ref.read(playExtraProvider).isOfflineMode);
    if (next != null) state = AsyncData(next);
  }
}
