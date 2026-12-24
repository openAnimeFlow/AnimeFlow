import 'package:anime_flow/features/subject_episodes/domain/subject_episodes_repository.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';

/// Application-facing page operations used by presentation state.
abstract interface class SubjectEpisodesQueries {
  Stream<EpisodesItem> watchPageUpdates(
    int subjectId, {
    required String? sessionId,
  });

  Future<SubjectEpisodesCachedPage?> readPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
  });

  Future<EpisodesItem> getPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
    required SubjectEpisodesCancellation cancellation,
    bool forceRefresh = false,
    bool fallbackToCache = true,
  });
}

class SubjectEpisodesUseCases implements SubjectEpisodesQueries {
  const SubjectEpisodesUseCases(this.repository);

  final SubjectEpisodesRepository repository;

  @override
  Stream<EpisodesItem> watchPageUpdates(
    int subjectId, {
    required String? sessionId,
  }) =>
      repository.watchPageUpdates(subjectId, sessionId: sessionId);

  @override
  Future<SubjectEpisodesCachedPage?> readPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
  }) =>
      repository.readPage(
        subjectId,
        sessionId: sessionId,
        limit: limit,
        offset: offset,
      );

  @override
  Future<EpisodesItem> getPage(
    int subjectId, {
    required String? sessionId,
    required int limit,
    required int offset,
    required SubjectEpisodesCancellation cancellation,
    bool forceRefresh = false,
    bool fallbackToCache = true,
  }) =>
      repository.getPage(
        subjectId,
        sessionId: sessionId,
        limit: limit,
        offset: offset,
        cancellation: cancellation,
        forceRefresh: forceRefresh,
        fallbackToCache: fallbackToCache,
      );
}
