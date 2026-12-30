import 'dart:async';

import 'package:anime_flow/core/crawler/playback_reference.dart';
import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:flutter_test/flutter_test.dart';

class _Session implements VideoSourceResolverSession {
  Completer<void>? initialization;
  Completer<void>? loading;
  final initialized = Completer<void>();
  final capturesController = StreamController<VideoSourceCapture>.broadcast(sync: true);
  final loads = <VideoSourceResolveRequest>[];
  int disposals = 0;
  int initializations = 0;
  int unloads = 0;

  @override
  Future<void> initialize() async {
    initializations++;
    if (!initialized.isCompleted) initialized.complete();
    await initialization?.future;
  }

  @override
  Stream<VideoSourceCapture> get captures => capturesController.stream;

  @override
  Future<void> load(VideoSourceResolveRequest request) async {
    loads.add(request);
    await loading?.future;
  }

  Future<void> waitForLoads(int count) async {
    while (loads.length < count) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  @override
  Future<VideoSource> materialize(VideoSourceCapture capture) async {
    if (capture.url.trim().isEmpty) {
      throw const VideoSourceNotFoundException();
    }
    return VideoSource(
      url: capture.url,
      offset: capture.offset,
      type: VideoSourceType.online,
    );
  }

  void emit(String url, [int? eventOffset]) {
    capturesController.add(VideoSourceCapture(
      url: url,
      offset: eventOffset ?? loads.last.offset,
    ));
  }

  @override
  Future<void> unload() async {
    unloads++;
  }

  @override
  Future<void> dispose() async {
    try {
      await initialization?.future;
    } catch (_) {}
    try {
      await loading?.future;
    } catch (_) {}
    if (!capturesController.isClosed) {
      await capturesController.close();
    }
    disposals++;
  }
}

VideoSourceResolver _resolver(List<_Session> sessions) {
  return VideoSourceResolver(
    sessionFactory: () {
      final session = _Session();
      sessions.add(session);
      return session;
    },
  );
}

void main() {
  test('success preserves parser parameters, unloads pages and reuses the session', () async {
    final sessions = <_Session>[];
    final resolver = _resolver(sessions);
    addTearDown(resolver.dispose);
    final first = resolver.resolve(const VideoSourceResolveRequest(
      episodeUrl: 'first',
      useLegacyParser: true,
      offset: 42,
    ));
    while (sessions.isEmpty) {
      await Future<void>.delayed(Duration.zero);
    }
    final session = sessions.single;
    await session.waitForLoads(1);
    expect(session.loads.single.useLegacyParser, isTrue);
    expect(session.loads.single.offset, 42);

    final cancelled = VideoSourceCancellation()..cancel();
    await expectLater(
      resolver.resolve(VideoSourceResolveRequest(
        episodeUrl: 'already-cancelled',
        cancellation: cancelled,
      )),
      throwsA(isA<VideoSourceCancelledException>()),
    );
    session.emit('first.m3u8', 42);
    expect((await first).offset, 42);

    final second = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'second'));
    await session.waitForLoads(2);
    session.emit('second.mp4');
    expect((await second).url, 'second.mp4');
    expect(sessions, hasLength(1));
    expect(session.initializations, 1);
    expect(session.unloads, 2);

    await resolver.dispose();
    await resolver.dispose();
    expect(session.disposals, 1);
    await expectLater(
      resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'after-dispose')),
      throwsA(isA<VideoSourceCancelledException>()),
    );
  });

  test('切换到直链和 API 时释放页面会话，返回页面时重新初始化', () async {
    final sessions = <_Session>[];
    var apiCalls = 0;
    final resolver = VideoSourceResolver(
      sessionFactory: () {
        final session = _Session();
        sessions.add(session);
        return session;
      },
      resolvePlayback: (_, __) async {
        apiCalls++;
        return 'https://cdn.example/api.mp4';
      },
    );
    addTearDown(resolver.dispose);

    Future<VideoSource> resolve(String url) =>
        resolver.resolve(VideoSourceResolveRequest(episodeUrl: url));
    for (final direct in [true, false]) {
      final page = resolve('https://example.com/page');
      await Future<void>.delayed(Duration.zero);
      final session = sessions.last;
      expect(session.initializations, 1);
      session.emit('https://cdn.example/page.mp4');
      await page;
      final reference = direct
          ? PlaybackReference.direct('rule', 'https://cdn.example/direct.mp4')
          : PlaybackReference('rule', {'source': '42', 'mediaUrl': 'custom'});
      final result = await resolve(reference.encode());
      expect(result.url, 'https://cdn.example/${direct ? 'direct' : 'api'}.mp4');
      expect(apiCalls, direct ? 0 : 1);
      await Future<void>.delayed(Duration.zero);
      expect(session.disposals, 1);
    }
    expect(sessions, hasLength(2));
  });

  test('损坏的内部播放引用不会启动 WebView', () async {
    final sessions = <_Session>[];
    final resolver = _resolver(sessions);
    addTearDown(resolver.dispose);
    await expectLater(
      resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'animeflow-playback://episode')),
      throwsFormatException,
    );
    expect(sessions, isEmpty);
  });

  test('cancellation completes during initialization; disposal drains it before release', () async {
    final session = _Session()..initialization = Completer<void>();
    final resolver = VideoSourceResolver(sessionFactory: () => session);
    final cancellation = VideoSourceCancellation();
    final pending = resolver.resolve(VideoSourceResolveRequest(
      episodeUrl: 'first',
      cancellation: cancellation,
    ));
    final rejected = expectLater(pending, throwsA(isA<VideoSourceCancelledException>()));
    await session.initialized.future;
    cancellation.cancel();
    await rejected;

    var disposed = false;
    final disposal = resolver.dispose().then((_) => disposed = true);
    await Future<void>.delayed(Duration.zero);
    expect(disposed, isFalse);
    expect(session.disposals, 0);
    session.initialization!.complete();
    await disposal;
    expect(session.loads, isEmpty);
    expect(session.disposals, 1);
  });

  test('newest request supersedes both active and queued requests', () async {
    final old = _Session()..initialization = Completer<void>();
    final current = _Session();
    final sessions = [old, current];
    final resolver = VideoSourceResolver(
      sessionFactory: () => sessions.removeAt(0),
    );
    addTearDown(resolver.dispose);
    final first = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'first'));
    final firstCheck = expectLater(first, throwsA(isA<VideoSourceCancelledException>()));
    await old.initialized.future;
    final second = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'second'));
    final secondCheck = expectLater(second, throwsA(isA<VideoSourceCancelledException>()));
    final third = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'third'));
    await Future.wait([firstCheck, secondCheck]);
    await current.waitForLoads(1);
    expect(current.loads.single.episodeUrl, 'third');
    current.emit('third.mp4');
    expect((await third).url, 'third.mp4');
    old.initialization!.complete();
  });

  test('timeout retires the session and late events cannot affect the next request', () async {
    final old = _Session()..loading = Completer<void>();
    final current = _Session();
    final sessions = [old, current];
    final resolver = VideoSourceResolver(
      sessionFactory: () => sessions.removeAt(0),
    );
    addTearDown(resolver.dispose);
    final first = resolver.resolve(const VideoSourceResolveRequest(
      episodeUrl: 'first',
      timeout: Duration.zero,
    ));
    final rejected = expectLater(first, throwsA(isA<VideoSourceTimeoutException>()));
    await old.waitForLoads(1);
    await rejected;
    final next = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'next'));
    await current.waitForLoads(1);
    old.emit('stale.m3u8');
    current.emit('current.mp4');
    expect((await next).url, 'current.mp4');
    old.loading!.complete();
    await resolver.dispose();
    expect(old.disposals, 1);
    expect(current.disposals, 1);
  });

  test('capture errors reach the caller without unhandled stream failures', () async {
    final session = _Session()..loading = Completer<void>();
    final resolver = VideoSourceResolver(sessionFactory: () => session);
    addTearDown(resolver.dispose);
    final pending = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'first'));
    final rejected = expectLater(pending, throwsFormatException);
    await session.waitForLoads(1);
    session.capturesController.addError(const FormatException('bad source'));
    await rejected;
    session.loading!.complete();
    await resolver.dispose();
    expect(session.disposals, 1);
  });

  test('failed initialization is disposed and the next request can recover', () async {
    final old = _Session()..initialization = Completer<void>();
    final current = _Session();
    final sessions = [old, current];
    final resolver = VideoSourceResolver(
      sessionFactory: () => sessions.removeAt(0),
    );
    addTearDown(resolver.dispose);
    final pending = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'first'));
    final rejected = expectLater(pending, throwsStateError);
    await old.initialized.future;
    old.initialization!.completeError(StateError('native startup failed'));
    await rejected;
    final next = resolver.resolve(const VideoSourceResolveRequest(episodeUrl: 'next'));
    await current.waitForLoads(1);
    current.emit('current.mp4');
    await next;
    await resolver.dispose();
    expect(old.disposals, 1);
    expect(current.disposals, 1);
  });
}
