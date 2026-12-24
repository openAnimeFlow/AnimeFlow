import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';

class SubjectEpisodesCachedPage {
  const SubjectEpisodesCachedPage(this.data, {required this.isFresh});

  final EpisodesItem data;
  final bool isFresh;
}

/// Allows UI workflows to cancel an in-flight page request without leaking Dio.
class SubjectEpisodesCancellation {
  bool _isCancelled = false;
  final _listeners = <void Function()>{};

  bool get isCancelled => _isCancelled;

  StateError get cancelError => StateError('剧集请求已取消');

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    final listeners = List<void Function()>.of(_listeners);
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }
}

abstract interface class SubjectEpisodesRepository {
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

  Future<void> clearCache();

  Future<void> updateEpisodeWatched(
    int subjectId,
    int episodeId, {
    required String? sessionId,
    required bool watched,
  });

  Future<void> markAllEpisodesWatched(
    int subjectId, {
    required String? sessionId,
  });
}
