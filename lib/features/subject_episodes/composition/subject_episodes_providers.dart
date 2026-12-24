import 'dart:async';

import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/subject_episodes/application/episode_watch_status_service.dart';
import 'package:anime_flow/features/subject_episodes/application/subject_episodes_queries.dart';
import 'package:anime_flow/features/subject_episodes/data/repositories/subject_episodes_repository.dart';
import 'package:anime_flow/features/subject_episodes/domain/subject_episodes_repository.dart';
import 'package:anime_flow/features/subject_episodes/presentation/providers/subject_episodes_dependencies.dart';
import 'package:anime_flow/features/user/user_events.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _subjectEpisodesRepositoryProvider =
    Provider<SubjectEpisodesRepository>(
  (ref) {
    final repository = ref.watch(hiveSubjectEpisodesRepositoryProvider.notifier);
    ref.listen(
      collectionRevisionProvider.select(
        (change) => change.episodeProgressRevision,
      ),
      (_, __) {
        unawaited(repository.clearCache());
      },
    );
    return repository;
  },
);

final subjectEpisodesFeatureOverrides = [
  subjectEpisodesQueriesProvider.overrideWith(
    (ref) => SubjectEpisodesUseCases(
      ref.watch(_subjectEpisodesRepositoryProvider),
    ),
  ),
  episodeWatchStatusActionsProvider.overrideWith(
    (ref) => EpisodeWatchStatusService(
      repository: ref.watch(_subjectEpisodesRepositoryProvider),
      currentSessionId: () async =>
          (await ref.read(currentFlowTokenProvider.future))?.sessionId,
    ),
  ),
];
