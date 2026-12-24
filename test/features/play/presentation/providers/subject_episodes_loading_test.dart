import 'package:anime_flow/features/auth/auth_api.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/shared/navigation/args/play_route_extra.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/core/auth/models/flow_token.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/subject_episodes/subject_episodes_providers_api.dart';
import 'package:anime_flow/features/subject_episodes/composition/subject_episodes_providers.dart';
import 'package:anime_flow/features/subject_episodes/data/repositories/subject_episodes_repository.dart';
import 'package:anime_flow/features/subject_episodes/domain/subject_episodes_repository.dart';
import 'package:anime_flow/features/user/application/user_collection_provider.dart';
import 'package:anime_flow/shared/models/bangumi/user_collections_item.dart';
import 'package:anime_flow/shared/models/flow/collection_update_result.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

class _GuestToken extends CurrentFlowToken {
  @override
  Future<FlowToken?> build() async => null;
}

class _Request {
  _Request(this.offset);
  final int offset;
  final result = Completer<EpisodesItem>();
}

class _Episodes extends SubjectEpisodes {
  final requests = <_Request>[];
  final firstRequest = Completer<void>();

  @override
  Future<EpisodesItem> fetchPage(int subjectId, {required int offset}) {
    final request = _Request(offset);
    requests.add(request);
    if (!firstRequest.isCompleted) firstRequest.complete();
    return request.result.future;
  }
}

class _Repository extends HiveSubjectEpisodesRepository {
  final updates = <({int episodeId, bool watched})>[];

  @override
  Future<void> updateEpisodeWatched(
    int subjectId,
    int episodeId, {
    required String? sessionId,
    required bool watched,
  }) async {
    updates.add((episodeId: episodeId, watched: watched));
  }
}

EpisodesItem _page(List<int> ids, int total) => EpisodesItem(
      total: total,
      data: ids
          .map((id) => EpisodeData.fromJson({
                'id': id,
                'subjectID': 1,
                'sort': id,
                'name': 'Episode $id',
                'type': 0,
                'disc': 0,
                'name_cn': '',
                'duration': '',
                'airdate': '',
                'comment': 0,
                'desc': '',
              }))
          .toList(),
    );

Future<void> _flush() => Future<void>.delayed(Duration.zero);

@Dependencies([Episodes])
void main() {
  late Directory directory;
  late ProviderContainer container;
  late _Episodes notifier;
  late _Repository repository;
  final provider = subjectEpisodesProvider(1);
  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('subject_episodes_test_');
    Hive.init(directory.path);
    Storage.subjectEpisodesCache = await Hive.openBox<String>('episodes');
    Storage.userDataCache = await Hive.openBox<String>('user_data');
  });
  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  setUp(() async {
    await Storage.subjectEpisodesCache.clear();
    notifier = _Episodes();
    repository = _Repository();
    container = ProviderContainer(retry: (_, error) => null, overrides: [
      currentFlowTokenProvider.overrideWith(_GuestToken.new),
      hiveSubjectEpisodesRepositoryProvider.overrideWith(() => repository),
      ...subjectEpisodesFeatureOverrides,
      provider.overrideWith(() => notifier),
      collectionTypeUpdateProvider.overrideWithValue((_, __) async =>
          const CollectionUpdateResult(remoteSyncStatus: CollectionRemoteSyncStatus.pending)),
      collectionCancelProvider.overrideWithValue((_) async {}),
    ]);
    container.listen(provider, (_, next) {});
    // Loading now awaits the session and cache lookup before requesting a page.
    await notifier.firstRequest.future;
  });
  tearDown(() => container.dispose());

  test('a collection type save preserves loaded episodes and their cache', () async {
    notifier.requests.single.result.complete(_page([1], 1));
    final before = await container.read(provider.future);
    await Storage.subjectEpisodesCache.put('cached page', 'cached');
    final collection = UserCollectionData.fromJson({
      'id': 1,
      'type': 2,
      'rating': <String, dynamic>{},
      'images': <String, dynamic>{},
      'interest': {'type': 3},
    });
    final collections = container.read(userCollectionsProvider.notifier);

    await collections.updateCollectionType(collection, 2);
    await container.pump();

    expect(container.read(provider).requireValue, same(before));
    expect(notifier.requests.map((request) => request.offset), [0]);
    expect(Storage.subjectEpisodesCache.get('cached page'), 'cached');

    await collections.updateCollectionType(collection, 0);
    final refreshed = container.read(provider.future);
    await repository.readPage(
      1,
      sessionId: null,
      limit: 100,
      offset: 0,
    );
    await _flush();

    expect(Storage.subjectEpisodesCache.isEmpty, isTrue);
    expect(notifier.requests.map((request) => request.offset), [0, 0]);
    notifier.requests.last.result.complete(_page([1], 1));
    await refreshed;
  });

  test('target loading waits for initialization and shares concurrent pages', () async {
    final target = notifier.loadUntilEpisodeId(3);
    final more = notifier.loadMore();
    expect(notifier.loadMore(), same(more));
    notifier.requests[0].result.complete(_page([1], 3));
    await _flush();
    expect(notifier.requests.map((r) => r.offset), [0, 1]);
    notifier.requests[1].result.complete(_page([2, 3], 3));
    await target;
    expect(await more, isTrue);
    expect(container.read(provider).requireValue.hasMore, isFalse);
  });

  test('page failure stops target loading and explicit retry can succeed', () async {
    notifier.requests[0].result.complete(_page([1], 2));
    await container.read(provider.future);
    final target = notifier.loadUntilEpisodeId(2);
    final error = StateError('network failed');
    final failed = expectLater(target, throwsA(same(error)));
    await _flush();
    notifier.requests[1].result.completeError(error);
    await failed;
    final state = container.read(provider).requireValue;
    expect(state.episodes.data, hasLength(1));
    expect(state.isLoadingMore, isFalse);
    expect(state.loadMoreError, same(error));
    expect(notifier.requests, hasLength(2));
    final retry = notifier.loadMore();
    await _flush();
    expect(notifier.requests.last.offset, 1);
    notifier.requests.last.result.complete(_page([2], 2));
    expect(await retry, isTrue);
    expect(container.read(provider).requireValue.loadMoreError, isNull);
  });

  for (final ids in [
    <int>[],
    [1]
  ]) {
    test('non-progress page $ids terminates even with an incorrect total', () async {
      notifier.requests[0].result.complete(_page([1], 20));
      await container.read(provider.future);
      final target = notifier.loadUntilEpisodeId(20);
      final failed = expectLater(target, throwsStateError);
      await _flush();
      notifier.requests[1].result.complete(_page(ids, 20));
      await failed;
      expect(container.read(provider).requireValue.hasMore, isFalse);
      expect(await notifier.loadMore(), isFalse);
      expect(notifier.requests, hasLength(2));
    });
  }

  test('merge preserves watched edits and uses raw page offset after deduplication', () async {
    notifier.requests[0].result.complete(_page([1], 4));
    await container.read(provider.future);
    final more = notifier.loadMore();
    await _flush();
    await notifier.updateEpisodeWatched(episodeId: 1, watched: true);
    notifier.requests[1].result.complete(_page([1, 2], 4));
    await more;
    expect(container.read(provider).requireValue.episodes.data.first.watched, isTrue);
    expect(repository.updates, [(episodeId: 1, watched: true)]);
    final next = notifier.loadMore();
    await _flush();
    expect(notifier.requests.last.offset, 3);
    notifier.requests.last.result.complete(_page([3], 4));
    await next;
    expect(container.read(provider).requireValue.hasMore, isFalse);
  });

  test('watched cache writes refresh active data and later cache reads', () async {
    notifier.requests[0].result.complete(_page([1], 1));
    await container.read(provider.future);
    final cacheKey = '${jsonEncode([null, 1])}:100:0';
    await Storage.subjectEpisodesCache.put(
      cacheKey,
      jsonEncode({
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
        'data': _page([1], 1).toJson(),
      }),
    );

    await repository.cacheWatched(
      1,
      sessionId: null,
      episodeId: 1,
      watched: true,
    );
    await _flush();

    expect(container.read(provider).requireValue.episodes.data.single.watched, isTrue);
    final cached = await repository.readPage(
      1,
      sessionId: null,
      limit: 100,
      offset: 0,
    );
    expect(cached?.data.data.single.watched, isTrue);
  });

  test('cache reads wait for the latest queued watched update', () async {
    final repository = HiveSubjectEpisodesRepository();
    final cacheKey = '${jsonEncode([null, 1])}:100:0';
    await Storage.subjectEpisodesCache.put(
      cacheKey,
      jsonEncode({
        'cachedAt': DateTime.now().millisecondsSinceEpoch,
        'data': _page([1], 1).toJson(),
      }),
    );

    final firstWrite = repository.cacheWatched(
      1,
      sessionId: null,
      episodeId: 1,
      watched: true,
    );
    final cachedRead = repository.readPage(
      1,
      sessionId: null,
      limit: 100,
      offset: 0,
    );
    final pageRead = repository.getPage(
      1,
      sessionId: null,
      limit: 100,
      offset: 0,
      cancellation: SubjectEpisodesCancellation(),
    );
    final latestWrite = repository.cacheWatched(
      1,
      sessionId: null,
      episodeId: 1,
      watched: false,
    );

    expect((await cachedRead)?.data.data.single.watched, isFalse);
    expect((await pageRead).data.single.watched, isFalse);
    await Future.wait([firstWrite, latestWrite]);
  });

  test('initial errors reach target caller without requesting more pages', () async {
    final target = notifier.loadUntilEpisodeId(2);
    final failed = expectLater(target, throwsA(isA<Exception>()));
    notifier.requests[0].result.completeError(Exception('initial failure'));
    await failed;
    expect(notifier.requests, hasLength(1));
  });

  test('refresh prevents stale page responses from overwriting fresh data', () async {
    notifier.requests[0].result.complete(_page([1], 3));
    await container.read(provider.future);
    final old = notifier.loadMore();
    await _flush();
    final oldRequest = notifier.requests[1];
    final retry = notifier.retry();
    await _flush();
    expect(notifier.requests.last.offset, 0);
    notifier.requests.last.result.complete(_page([9], 1));
    await retry;
    oldRequest.result.complete(_page([2, 3], 3));
    expect(await old, isFalse);
    expect(container.read(provider).requireValue.episodes.data.single.id, 9);
  });

  test('completion after disposal does not publish page state', () async {
    notifier.requests[0].result.complete(_page([1], 2));
    await container.read(provider.future);
    final more = notifier.loadMore();
    await _flush();
    container.dispose();
    notifier.requests[1].result.complete(_page([2], 2));
    expect(await more, isFalse);
  });

  test('player initialization can select an episode beyond the first page', () async {
    final source = _Episodes();
    final player = ProviderContainer(overrides: [
      currentFlowTokenProvider.overrideWith(_GuestToken.new),
      ...subjectEpisodesFeatureOverrides,
      provider.overrideWith(() => source),
      playExtraProvider.overrideWithValue(const PlayRouteExtra(
        playExtra: PlayExtra(
          subjectId: 1,
          subjectName: 'Subject',
          subjectCover: '',
          subjectAliases: [],
        ),
        continueEpisodeId: 2,
      )),
    ]);
    addTearDown(player.dispose);
    player.listen(episodesProvider, (_, next) {});
    final selected = player.read(episodesProvider.future);
    await source.firstRequest.future;
    source.requests[0].result.complete(_page([1], 2));
    await _flush();
    source.requests[1].result.complete(_page([2], 2));
    expect((await selected).episodeId, 2);
  });
}
