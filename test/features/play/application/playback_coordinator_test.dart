import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'dart:typed_data';
import 'package:anime_flow/features/play/domain/player/video_fit.dart';
import 'dart:async';

import 'package:anime_flow/features/play/application/playback_coordinator.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_texture.dart';
import 'package:anime_flow/features/play/domain/player/playback_diagnostics.dart';
import 'package:anime_flow/features/play/domain/player/player_capabilities.dart';
import 'package:anime_flow/features/play/domain/player/player_engine.dart';
import 'package:anime_flow/features/play/domain/player/player_event.dart';
import 'package:anime_flow/features/play/domain/player/player_kernel.dart';
import 'package:anime_flow/features/play/domain/player/player_snapshot.dart';
import 'package:anime_flow/features/play/domain/player/playback_source.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pending analysis does not block seek and its old frame is discarded',
      () async {
    final capture = Completer<VideoAnalysisFrame>();
    final seekStarted = Completer<void>();
    final finishSeek = Completer<void>();
    final frame = VideoAnalysisFrame(
      bytes: Uint8List(0),
      format: VideoAnalysisPixelFormat.png,
      width: 1,
      height: 1,
      position: Duration.zero,
    );
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.analysisFrame = () => capture.future;
      engine.beforeOperation = (operation) async {
        if (operation == 'seek') {
          seekStarted.complete();
          await finishSeek.future;
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    addTearDown(coordinator.dispose);
    expect(await coordinator.readAnalysisFrame(), isNull);
    await coordinator.createPlayer(_snapshot().source!);
    await coordinator.open();
    final oldRead = coordinator.readAnalysisFrame();

    final seeking = coordinator.seek(const Duration(seconds: 10));
    try {
      await seekStarted.future.timeout(const Duration(seconds: 2));
      capture.complete(frame);
      expect(await oldRead, isNull);
      expect(await coordinator.readAnalysisFrame(), isNull);
    } finally {
      if (!capture.isCompleted) capture.complete(frame);
      finishSeek.complete();
      await seeking;
    }
    expect(await coordinator.readAnalysisFrame(), same(frame));
  });

  test('releases stale GPU textures and waits for the newest queued seek',
      () async {
    final engine = _FakeGpuTextureEngine();
    final finishLatestSeek = Completer<void>();
    var seekCount = 0;
    engine.beforeOperation = (operation) async {
      if (operation == 'seek' && ++seekCount == 2) {
        await finishLatestSeek.future;
      }
    };
    final coordinator = PlaybackCoordinator(
      engineFactory: (_, {required adBlocker, required hardwareDecoder}) =>
          engine,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize(kernel: PlayerKernel.fvp);
    expect(await coordinator.requestGpuAnalysisTexture(scale: 0.5), isNull);
    expect(engine.requestedScale, isNull);
    await coordinator.createPlayer(_snapshot().source!);
    await coordinator.open();

    var releases = 0;
    VideoAnalysisTexture buildTexture(int id) => VideoAnalysisTexture(
          kernel: PlayerKernel.fvp,
          id: id,
          width: 480,
          height: 270,
          release: () async {
            releases++;
          },
        );

    final stale = coordinator.requestGpuAnalysisTexture(scale: 0.25);
    expect(engine.requestedScale, 0.25);
    final firstSeek = coordinator.seek(const Duration(seconds: 10));
    final latestSeek = coordinator.seek(const Duration(seconds: 20));
    try {
      await firstSeek.timeout(const Duration(seconds: 2));
      engine.capture.complete(buildTexture(1));
      expect(await stale, isNull);
      expect(releases, 1);
      expect(await coordinator.requestGpuAnalysisTexture(scale: 0.5), isNull);
      expect(engine.requestedScale, 0.25);
    } finally {
      finishLatestSeek.complete();
      if (!engine.capture.isCompleted) engine.capture.complete(buildTexture(1));
      await latestSeek;
    }

    final freshTexture = buildTexture(2);
    engine.capture = Completer<VideoAnalysisTexture>()
      ..complete(freshTexture);
    final fresh = await coordinator.requestGpuAnalysisTexture(scale: 0.5);
    expect(engine.requestedScale, 0.5);
    expect(fresh, same(freshTexture));
    expect(releases, 1);
    await fresh!.release();
    expect(releases, 2);
  });

  test('GPU texture sampling is optional for an open engine', () async {
    final coordinator = PlaybackCoordinator(
      engineFactory: _FakeEngineFactory().create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    await coordinator.createPlayer(_snapshot().source!);
    await coordinator.open();
    expect(await coordinator.requestGpuAnalysisTexture(scale: 0.5), isNull);
  });

  test('discards diagnostics from replaced media on the same engine', () async {
    final pending = Completer<PlaybackDiagnostics>();
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.diagnostics = () => pending.future;
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    addTearDown(coordinator.dispose);
    final readyMedia = coordinator.diagnosticsChanges
        .where((media) => media.isReady)
        .take(2)
        .toList();
    final source = _snapshot().source!;

    expect(coordinator.diagnosticsMedia.isReady, isFalse);
    expect(await coordinator.readDiagnostics(), isNull);
    await coordinator.createPlayer(source);
    await coordinator.open();
    final oldMedia = coordinator.diagnosticsMedia;
    expect(oldMedia.isReady, isTrue);
    final oldRead = coordinator.readDiagnostics();

    await coordinator.createPlayer(source);
    expect(coordinator.diagnosticsMedia.isReady, isFalse);
    expect(await coordinator.readDiagnostics(), isNull);
    await coordinator.open();
    final currentMedia = coordinator.diagnosticsMedia;
    expect(currentMedia.isReady, isTrue);
    expect(currentMedia.revision, greaterThan(oldMedia.revision));
    expect(await readyMedia, [oldMedia, currentMedia]);
    const current = PlaybackDiagnostics(width: 1920, height: 1080);
    factory.created.single.diagnostics = () async => current;
    pending.complete(const PlaybackDiagnostics(width: 720, height: 480));

    expect(await oldRead, isNull);
    expect(await coordinator.readDiagnostics(), same(current));
    await coordinator.stop();
    expect(coordinator.diagnosticsMedia.isReady, isFalse);
    expect(await coordinator.readDiagnostics(), isNull);
  });

  test('opening media does not create another player', () async {
    final operations = <String>[];
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async => operations.add(operation);
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    addTearDown(coordinator.dispose);
    operations.clear();

    await coordinator.createPlayer(_snapshot().source!);
    expect(operations, ['createPlayer']);
    await coordinator.open();
    expect(operations, ['createPlayer', 'open']);
  });

  test('configures upscaling before opening the replacement engine', () async {
    final operations = <String>[];
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.capabilities = const PlayerCapabilities(
        supportedUpscalePresets: {UpscalePreset.efficiency},
      );
      engine.beforeOperation = (operation) async => operations.add(operation);
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    addTearDown(coordinator.dispose);
    expect(
        await coordinator.switchKernel(PlayerKernel.fvp, _snapshot(),
            upscalePreset: UpscalePreset.efficiency),
        isTrue);
    expect(operations, containsAllInOrder(['upscale', 'createPlayer', 'open']));
    expect(factory.created.last.upscalePreset, UpscalePreset.efficiency);
    await expectLater(coordinator.setUpscalePreset(UpscalePreset.quality),
        throwsUnsupportedError);
    expect(factory.created.last.upscalePreset, UpscalePreset.efficiency);
    await coordinator.setUpscalePreset(UpscalePreset.off);
    expect(factory.created.last.upscalePreset, UpscalePreset.off);
  });

  test(
      'failed upscale initialization rolls back switching and resumes the old engine',
      () async {
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.capabilities = const PlayerCapabilities(
        supportedUpscalePresets: {UpscalePreset.quality},
      );
      if (engine.kernel == PlayerKernel.fvp) {
        engine.beforeOperation = (operation) async {
          if (operation == 'upscale') {
            throw StateError('shader compilation failed');
          }
        };
      }
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    addTearDown(coordinator.dispose);
    await coordinator.setUpscalePreset(UpscalePreset.quality);
    expect(
        await coordinator.switchKernel(PlayerKernel.fvp, _snapshot(),
            upscalePreset: UpscalePreset.quality),
        isFalse);
    expect(coordinator.engine, same(factory.created.first));
    expect(factory.created.first.upscalePreset, UpscalePreset.quality);
    expect(factory.created.first.disposeCount, 0);
    expect(factory.created.first.playCount, 1);
    expect(factory.created.last.disposeCount, 1);
    expect(factory.created.last.openedSource, isNull);
  });

  test(
      'screenshot returns bytes while disposal drains active work and cancels queued commands',
      () async {
    final started = Completer<void>();
    final gate = Completer<void>();
    final bytes = Uint8List.fromList([1, 2, 3]);
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.screenshotBytes = bytes;
      engine.beforeOperation = (operation) async {
        if (operation == 'screenshot') {
          started.complete();
          await gate.future;
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    final screenshot = coordinator.screenshot();
    await started.future;
    final disposal = coordinator.dispose();
    expect(coordinator.dispose(), same(disposal));
    expect(factory.created.single.disposeCount, 0);
    final cancelled = coordinator.screenshot();
    gate.complete();
    expect(await screenshot, same(bytes));
    expect(await cancelled, isNull);
    await disposal;
    expect(coordinator.dispose(), same(disposal));
    expect(factory.created.single.disposeCount, 1);
  });

  test('concurrent initialization shares one engine and one operation',
      () async {
    final started = Completer<void>();
    final gate = Completer<void>();
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (operation == 'initialize') {
          started.complete();
          await gate.future;
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    final first = coordinator.initialize();
    await started.future;
    final second = coordinator.initialize();
    expect(second, same(first));
    expect(factory.created, hasLength(1));
    gate.complete();
    await Future.wait([first, second]);
    expect(factory.created.single._events.hasListener, isTrue);
  });

  test('disposal waits for initialization without subscribing afterwards',
      () async {
    final started = Completer<void>();
    final gate = Completer<void>();
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (operation == 'initialize') {
          started.complete();
          await gate.future;
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    final initializing = coordinator.initialize();
    await started.future;
    final engine = factory.created.single;
    final eventsDone = coordinator.events.drain<void>();
    final disposing = coordinator.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(engine.disposeCount, 0);
    expect(engine._events.hasListener, isFalse);
    gate.complete();
    await Future.wait([initializing, disposing, eventsDone]);
    expect(engine.disposeCount, 1);
    expect(engine._events.hasListener, isFalse);
    await expectLater(coordinator.initialize(), throwsStateError);
    expect(factory.created, hasLength(1));
  });

  test('disposal releases a failed initialization and closes events', () async {
    final factory = _FakeEngineFactory(failKernel: PlayerKernel.mediaKit);
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await expectLater(coordinator.initialize(), throwsStateError);
    expect(factory.created.single.disposeCount, 0);
    final eventsDone = coordinator.events.drain<void>();
    await coordinator.dispose();
    await eventsDone;
    expect(factory.created.single.disposeCount, 1);
  });

  test(
      'disposal before initialization closes events without creating an engine',
      () async {
    final factory = _FakeEngineFactory();
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    final eventsDone = coordinator.events.drain<void>();
    await coordinator.dispose();
    await eventsDone;
    await expectLater(coordinator.initialize(), throwsStateError);
    expect(factory.created, isEmpty);
  });

  test('old engine cleanup failure keeps the committed engine playable',
      () async {
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (engine.kernel == PlayerKernel.mediaKit && operation == 'dispose') {
          throw StateError('old engine disposal failed');
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    expect(
        await coordinator.switchKernel(PlayerKernel.fvp, _snapshot()), isTrue);
    expect(coordinator.kernel, PlayerKernel.fvp);
    expect(factory.created.first.playCount, 0);
    expect(factory.created.first.disposeCount, 1);
    expect(factory.created.last.disposeCount, 0);
    expect(factory.created.last.playCount, 1);
  });

  test('playback failure after committing reports an error without rollback',
      () async {
    var failPlay = true;
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (engine.kernel == PlayerKernel.fvp &&
            operation == 'play' &&
            failPlay) {
          failPlay = false;
          throw StateError('new engine playback failed');
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    final errors = <PlayerError>[];
    final subscription = coordinator.events.listen((event) {
      if (event is PlayerError) errors.add(event);
    });
    addTearDown(subscription.cancel);
    expect(
        await coordinator.switchKernel(PlayerKernel.fvp, _snapshot()), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(coordinator.kernel, PlayerKernel.fvp);
    expect(factory.created.first.playCount, 0);
    expect(factory.created.first.disposeCount, 1);
    expect(factory.created.last.disposeCount, 0);
    expect(errors, hasLength(1));
    await coordinator.play();
    expect(factory.created.last.playCount, 2);
  });

  test('failed candidate cleanup does not prevent restoring the current engine',
      () async {
    final factory = _FakeEngineFactory(
      failKernel: PlayerKernel.fvp,
      configure: (engine) {
        engine.beforeOperation = (operation) async {
          if (engine.kernel == PlayerKernel.fvp && operation == 'dispose') {
            throw StateError('candidate disposal failed');
          }
        };
      },
    );
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    expect(
        await coordinator.switchKernel(PlayerKernel.fvp, _snapshot()), isFalse);
    expect(coordinator.kernel, PlayerKernel.mediaKit);
    expect(factory.created.first.disposeCount, 0);
    expect(factory.created.first.playCount, 1);
    expect(factory.created.last.disposeCount, 1);
  });

  test('engine disposal failure still closes events', () async {
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (operation == 'dispose') throw StateError('native disposal failed');
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    await coordinator.initialize();
    final eventsDone = coordinator.events.drain<void>();
    await coordinator.dispose();
    await eventsDone;
    expect(factory.created.single.disposeCount, 1);
  });

  for (final fails in [false, true]) {
    test(
        'kernel switch forwards pause and resumed playback events (failure: $fails)',
        () async {
      final factory = _FakeEngineFactory(
        failKernel: fails ? PlayerKernel.fvp : null,
        configure: (engine) => engine.emitPlayingChanges = true,
      );
      final coordinator = PlaybackCoordinator(
        engineFactory: factory.create,
        adBlocker: false,
        hardwareDecoder: true,
      );
      addTearDown(coordinator.dispose);
      final playing = <bool>[];
      final subscription = coordinator.events.listen((event) {
        if (event is PlayerPlayingChanged) playing.add(event.playing);
      });
      addTearDown(subscription.cancel);
      await coordinator.initialize();
      await coordinator.play();
      await Future<void>.delayed(Duration.zero);
      expect(playing, [true]);
      expect(await coordinator.switchKernel(PlayerKernel.fvp, _snapshot()),
          !fails);
      await Future<void>.delayed(Duration.zero);
      expect(playing, [true, false, true]);
      await coordinator.stop();
      await Future<void>.delayed(Duration.zero);
      expect(playing.last, isFalse);
    });
  }

  for (final stage in ['initialize', 'createPlayer', 'open', 'dispose']) {
    test('disposal during switch $stage releases both engines without resuming',
        () async {
      final started = Completer<void>();
      final gate = Completer<void>();
      final factory = _FakeEngineFactory(configure: (engine) {
        engine.beforeOperation = (operation) async {
          final target =
              stage == 'dispose' ? PlayerKernel.mediaKit : PlayerKernel.fvp;
          if (engine.kernel == target && operation == stage) {
            started.complete();
            await gate.future;
          }
        };
      });
      final coordinator = PlaybackCoordinator(
        engineFactory: factory.create,
        adBlocker: false,
        hardwareDecoder: true,
      );
      await coordinator.initialize();
      final switching = coordinator.switchKernel(PlayerKernel.fvp, _snapshot());
      await started.future;
      final queuedPlay = coordinator.play();
      var disposed = false;
      final disposal = coordinator.dispose().then((_) => disposed = true);
      await Future<void>.delayed(Duration.zero);
      expect(disposed, isFalse);
      gate.complete();
      expect(await switching, isFalse);
      await disposal;
      await queuedPlay;
      await coordinator.dispose();
      for (final engine in factory.created) {
        expect(engine.disposeCount, 1);
        expect(engine.playCount, 0);
      }
    });
  }

  test('an episode opened during switching runs on the new engine', () async {
    final started = Completer<void>();
    final gate = Completer<void>();
    final factory = _FakeEngineFactory(configure: (engine) {
      engine.beforeOperation = (operation) async {
        if (engine.kernel == PlayerKernel.fvp &&
            operation == 'open' &&
            !started.isCompleted) {
          started.complete();
          await gate.future;
        }
      };
    });
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    final switching = coordinator.switchKernel(PlayerKernel.fvp, _snapshot());
    await started.future;
    final source =
        PlaybackSource.network(uri: Uri.parse('https://example.com/next'));
    final creating = coordinator.createPlayer(source);
    final opening = coordinator.open();
    final playing = coordinator.play();
    expect(factory.created.first.openedSource, isNull);
    gate.complete();
    expect(await switching, isTrue);
    await creating;
    await opening;
    await playing;
    expect(factory.created.last.openedSource, same(source));
    expect(factory.created.first.openedSource, isNull);
    expect(factory.created.first.playCount, 0);
  });

  test('switches kernel before a video source is available', () async {
    final factory = _FakeEngineFactory();
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);
    await coordinator.initialize();
    final switched = await coordinator.switchKernel(
        PlayerKernel.fvp,
        const PlayerSnapshot(
            source: null,
            position: Duration.zero,
            volume: 65,
            rate: 1.25,
            wasPlaying: false,
            fit: VideoFit.contain));
    expect(switched, isTrue);
    expect(coordinator.kernel, PlayerKernel.fvp);
    expect(factory.created.first.pauseCount, 0);
    expect(factory.created.first.disposeCount, 1);
    expect(factory.created.last.openedPosition, isNull);
    expect(factory.created.last.playCount, 0);
    expect(factory.created.last.volume, 65);
    expect(factory.created.last.rate, 1.25);
  });

  test('switches kernel and restores the playback snapshot', () async {
    final factory = _FakeEngineFactory();
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);

    await coordinator.initialize();
    final source =
        PlaybackSource.network(uri: Uri.parse('https://example.com/a'));
    final snapshot = PlayerSnapshot(
      source: source,
      position: const Duration(seconds: 42),
      volume: 65,
      rate: 1.25,
      wasPlaying: true,
      fit: VideoFit.contain,
    );

    final switched = await coordinator.switchKernel(PlayerKernel.fvp, snapshot);
    final oldEngine = factory.created.first;
    final newEngine = factory.created.last;

    expect(switched, isTrue);
    expect(coordinator.kernel, PlayerKernel.fvp);
    expect(oldEngine.pauseCount, 1);
    expect(oldEngine.disposeCount, 1);
    expect(newEngine.openedPosition, const Duration(seconds: 42));
    expect(newEngine.volume, 65);
    expect(newEngine.rate, 1.25);
    expect(newEngine.playCount, 1);
  });

  test('keeps the current engine and resumes it when switching fails',
      () async {
    final factory = _FakeEngineFactory(failKernel: PlayerKernel.fvp);
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);

    await coordinator.initialize();
    final current = factory.created.single;
    final switched = await coordinator.switchKernel(
      PlayerKernel.fvp,
      PlayerSnapshot(
        source: PlaybackSource.network(uri: Uri.parse('https://example.com/a')),
        position: Duration.zero,
        volume: 100,
        rate: 1,
        wasPlaying: true,
        fit: VideoFit.contain,
      ),
    );

    expect(switched, isFalse);
    expect(coordinator.kernel, current.kernel);
    expect(current.playCount, 1);
    await coordinator.pause();
    expect(current.pauseCount, 2);
    expect(factory.created.last.disposeCount, 1);
  });

  test('forwards engine events through the coordinator', () async {
    final factory = _FakeEngineFactory();
    final coordinator = PlaybackCoordinator(
      engineFactory: factory.create,
      adBlocker: false,
      hardwareDecoder: true,
    );
    addTearDown(coordinator.dispose);

    await coordinator.initialize();
    final eventFuture = coordinator.events.first;
    factory.created.first.emit(const PlayerCompleted());

    expect(await eventFuture, isA<PlayerCompleted>());
  });
}

PlayerSnapshot _snapshot() => PlayerSnapshot(
      source:
          PlaybackSource.network(uri: Uri.parse('https://example.com/current')),
      position: const Duration(seconds: 42),
      volume: 100,
      rate: 1,
      wasPlaying: true,
      fit: VideoFit.contain,
    );

class _FakeEngineFactory {
  _FakeEngineFactory({this.failKernel, this.configure});

  final PlayerKernel? failKernel;
  final void Function(_FakePlayerEngine)? configure;
  final created = <_FakePlayerEngine>[];

  PlayerEngine create(PlayerKernel kernel,
      {required bool adBlocker, required bool hardwareDecoder}) {
    final engine = _FakePlayerEngine(
      kernel,
      shouldFail: kernel == failKernel,
    );
    configure?.call(engine);
    created.add(engine);
    return engine;
  }
}

class _FakePlayerEngine
    implements
        PlayerEngine,
        PlaybackDiagnosticsReader,
        VideoAnalysisFrameReader {
  _FakePlayerEngine(this.kernel, {required this.shouldFail});

  @override
  final PlayerKernel kernel;
  final bool shouldFail;
  final _events = StreamController<PlayerEvent>.broadcast();
  int pauseCount = 0;
  int playCount = 0;
  int disposeCount = 0;
  bool emitPlayingChanges = false;
  Duration? openedPosition;
  PlaybackSource? openedSource;
  PlaybackSource? _pendingSource;
  Future<void> Function(String operation)? beforeOperation;
  double? volume;
  double? rate;
  Uint8List? screenshotBytes;
  Future<PlaybackDiagnostics?> Function()? diagnostics;
  Future<VideoAnalysisFrame?> Function()? analysisFrame;

  @override
  Future<PlaybackDiagnostics?> readDiagnostics() async => diagnostics?.call();

  @override
  Future<VideoAnalysisFrame?> readAnalysisFrame() async =>
      analysisFrame?.call();

  @override
  var capabilities = const PlayerCapabilities();
  UpscalePreset upscalePreset = UpscalePreset.off;

  @override
  Stream<PlayerEvent> get events => _events.stream;

  @override
  Future<void> initialize() async {
    await beforeOperation?.call('initialize');
    if (shouldFail) throw StateError('initialize failed');
  }

  @override
  Future<void> createPlayer(PlaybackSource source) async {
    await beforeOperation?.call('createPlayer');
    _pendingSource = source;
  }

  @override
  Future<void> open({Duration? startPosition, bool autoPlay = false}) async {
    await beforeOperation?.call('open');
    if (shouldFail) throw StateError('open failed');
    openedSource = _pendingSource!;
    _pendingSource = null;
    openedPosition = startPosition;
  }

  @override
  Future<void> play() async {
    playCount++;
    await beforeOperation?.call('play');
    if (emitPlayingChanges) emit(const PlayerPlayingChanged(true));
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    if (emitPlayingChanges) emit(const PlayerPlayingChanged(false));
  }

  @override
  Future<void> stop() async {
    if (emitPlayingChanges) emit(const PlayerPlayingChanged(false));
  }

  @override
  Future<void> seek(Duration position) async => beforeOperation?.call('seek');

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> setRate(double rate) async => this.rate = rate;

  @override
  Future<Uint8List?> screenshot() async {
    await beforeOperation?.call('screenshot');
    return screenshotBytes;
  }

  @override
  Future<void> setUpscalePreset(UpscalePreset preset) async {
    await beforeOperation?.call('upscale');
    upscalePreset = preset;
  }

  @override
  Future<double?> readCacheSpeed() async => null;

  @override
  Future<void> dispose() async {
    disposeCount++;
    try {
      await beforeOperation?.call('dispose');
    } finally {
      await _events.close();
    }
  }

  void emit(PlayerEvent event) => _events.add(event);
}

class _FakeGpuTextureEngine extends _FakePlayerEngine
    implements VideoAnalysisTextureReader {
  _FakeGpuTextureEngine() : super(PlayerKernel.fvp, shouldFail: false);

  var capture = Completer<VideoAnalysisTexture>();
  double? requestedScale;

  @override
  Future<VideoAnalysisTexture?> requestGpuAnalysisTexture({
    required double scale,
    bool readPixels = false,
  }) {
    requestedScale = scale;
    return capture.future;
  }
}
