import 'package:anime_flow/features/subject_episodes/application/episode_watch_status_service.dart';
import 'package:anime_flow/features/subject_episodes/application/subject_episodes_queries.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Provider<T> _dependency<T>(String name) => Provider<T>(
      (ref) => throw StateError('$name must be supplied by the app composition root'),
    );

final subjectEpisodesQueriesProvider = _dependency<SubjectEpisodesQueries>(
  'subjectEpisodesQueriesProvider',
);
final episodeWatchStatusActionsProvider =
    _dependency<EpisodeWatchStatusActions>('episodeWatchStatusActionsProvider');
