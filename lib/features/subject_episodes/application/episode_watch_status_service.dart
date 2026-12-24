import 'package:anime_flow/features/subject_episodes/domain/subject_episodes_repository.dart';

/// Shared business command for updating and caching episode watch status.
abstract interface class EpisodeWatchStatusActions {
  Future<void> updateEpisodeWatched({
    required int subjectId,
    required int episodeId,
    required bool watched,
  });

  Future<void> markAllEpisodesWatched({required int subjectId});
}

class EpisodeWatchStatusService implements EpisodeWatchStatusActions {
  EpisodeWatchStatusService({
    required this.repository,
    required Future<String?> Function() currentSessionId,
  }) : _currentSessionId = currentSessionId;

  final SubjectEpisodesRepository repository;
  final Future<String?> Function() _currentSessionId;

  @override
  Future<void> updateEpisodeWatched({
    required int subjectId,
    required int episodeId,
    required bool watched,
  }) async {
    final sessionId = await _currentSessionId();
    await repository.updateEpisodeWatched(
      subjectId,
      episodeId,
      sessionId: sessionId,
      watched: watched,
    );
  }

  @override
  Future<void> markAllEpisodesWatched({required int subjectId}) async {
    final sessionId = await _currentSessionId();
    await repository.markAllEpisodesWatched(
      subjectId,
      sessionId: sessionId,
    );
  }
}
