import 'dart:async';

import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/playback_source.dart';
import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:anime_flow/features/play/infrastructure/player/video_player/video_player_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VideoPlayerPlatform previousPlatform;
  late _FakeVideoPlatform platform;
  late VideoPlayerEngine engine;
  final source =
      PlaybackSource.network(uri: Uri.parse('https://example.com/video.mp4'));

  Future<void> openSource() async {
    await engine.createPlayer(source);
    await engine.open();
  }

  setUp(() async {
    previousPlatform = VideoPlayerPlatform.instance;
    platform = _FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    engine = VideoPlayerEngine();
    await engine.initialize();
  });
  tearDown(() async {
    await engine.dispose();
    VideoPlayerPlatform.instance = previousPlatform;
    debugDefaultTargetPlatformOverride = null;
  });

  test('Android opts in before prepare and switches FSR, efficiency and off',
      () async {
    await openSource();
    expect(platform.created.single.videoPlayerOptions?.videoEffects?.effect,
        VideoEffectType.none);
    await engine.setUpscalePreset(UpscalePreset.lowPower);
    expect(platform.effects.last, VideoEffectType.shaderBundle);
    await engine.setUpscalePreset(UpscalePreset.efficiency);
    expect(platform.effects.last, VideoEffectType.shaderBundle);
    await engine.setUpscalePreset(UpscalePreset.off);
    expect(platform.effects.last, VideoEffectType.none);
  });

  test('preset selected before opening survives controller replacement',
      () async {
    await engine.setUpscalePreset(UpscalePreset.efficiency);
    await openSource();
    await openSource();
    expect(
        platform.created.map((c) => c.videoPlayerOptions?.videoEffects?.effect),
        everyElement(VideoEffectType.shaderBundle));
    expect(platform.disposed, [1]);
  });

  test('stop releases the controller before a replacement is opened', () async {
    await openSource();
    await engine.stop();
    await engine.stop();
    await engine.setVolume(42);
    await engine.setRate(1.25);
    expect(platform.disposed, [1]);
    expect(platform.created, hasLength(1));

    await expectLater(engine.open(), throwsStateError);
    expect(platform.created, hasLength(1));
    await engine.createPlayer(source);
    expect(platform.created, hasLength(2));
    await engine.open(autoPlay: true);
    expect(platform.created, hasLength(2));
    expect(platform.volumes.last, (2, 0.42));
    expect(platform.rates.last, (2, 1.25));
  });

  test('a missing frame reply cannot block model release or replacement',
      () async {
    await openSource();
    final detector = _UnusedDetector();
    final analysis = DanmakuFaceAnalysis(
      createDetector: () async => detector,
      readFrame: engine.readAnalysisFrame,
      reportError: (error, _) => fail('$error'),
    );
    addTearDown(analysis.dispose);
    analysis.updatePlayback(active: true);
    await platform.firstFrameRequest.future;

    await analysis.releaseDetector().timeout(const Duration(seconds: 2));
    expect(detector.disposed, isTrue);
    expect(await engine.readAnalysisFrame(), isNull);
    expect(platform.frameRequests.keys, [1]);

    await openSource();
    final frame = engine.readAnalysisFrame();
    // A reply from the old controller must not free the new controller's slot.
    platform.frameRequests[1]!.completeError(StateError('late platform reply'));
    await Future<void>.delayed(Duration.zero);
    expect(await engine.readAnalysisFrame(), isNull);
    platform.frameRequests[2]!.complete(VideoPlayerFrame(
      width: 1,
      height: 1,
      bgrxBytes: Uint8List(4),
      position: const Duration(seconds: 1),
    ));
    expect((await frame)?.position, const Duration(seconds: 1));
  });

  test(
      'rejected update does not persist the failed preset into the next episode',
      () async {
    await openSource();
    platform.rejectEffect = true;
    await expectLater(
        engine.setUpscalePreset(UpscalePreset.efficiency), throwsStateError);
    await openSource();
    expect(platform.created.last.videoPlayerOptions?.videoEffects?.effect,
        VideoEffectType.none);
  });

  test('quality is unavailable and cannot change an active efficiency preset',
      () async {
    await engine.setUpscalePreset(UpscalePreset.efficiency);
    expect(engine.capabilities.supportsUpscalePreset(UpscalePreset.quality),
        isFalse);
    await expectLater(
        engine.setUpscalePreset(UpscalePreset.quality), throwsUnsupportedError);
    await openSource();
    expect(platform.created.single.videoPlayerOptions?.videoEffects?.effect,
        VideoEffectType.shaderBundle);
  });

  for (final target in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    test('$target opts in and supplies Metal shaders across player replacement',
        () async {
      await engine.dispose();
      debugDefaultTargetPlatformOverride = target;
      engine = VideoPlayerEngine();
      await engine.initialize();
      expect(engine.capabilities.supportsUpscalePreset(UpscalePreset.lowPower),
          isTrue);
      expect(
          engine.capabilities.supportsUpscalePreset(UpscalePreset.efficiency),
          isTrue);
      await engine.setUpscalePreset(UpscalePreset.lowPower);
      await openSource();
      await openSource();
      for (final creation in platform.created) {
        final effect = creation.videoPlayerOptions!.videoEffects!;
        expect(effect.effect, VideoEffectType.shaderBundle);
        expect(effect.shaderBundle!.encoded, contains('videoFragment'));
        expect(effect.shaderBundle!.encoded, contains('fsr_easu.metal'));
        expect(
            effect.shaderBundle!.encoded, isNot(contains('#version 300 es')));
      }
      await engine.setUpscalePreset(UpscalePreset.lightweight);
      expect(platform.effects.last, VideoEffectType.shaderBundle);
      await engine.setUpscalePreset(UpscalePreset.efficiency);
      expect(platform.effects.last, VideoEffectType.shaderBundle);
      await engine.setUpscalePreset(UpscalePreset.off);
      expect(platform.effects.last, VideoEffectType.none);
    });
  }

  test('Windows retains normal playback without exposing native effects',
      () async {
    await engine.dispose();
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    engine = VideoPlayerEngine();
    await engine.initialize();
    expect(engine.capabilities.supportsUpscalePreset(UpscalePreset.efficiency),
        isFalse);
    await openSource();
    expect(platform.created.single.videoPlayerOptions?.videoEffects, isNull);
    await expectLater(engine.setUpscalePreset(UpscalePreset.efficiency),
        throwsUnsupportedError);
  });

  testWidgets(
      'sends physical output dimensions to the platform across preset and layout changes',
      (tester) async {
    await openSource();
    Widget view(double width) => MediaQuery(
          data: const MediaQueryData(devicePixelRatio: 3),
          child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                  child: SizedBox(
                      width: width,
                      height: 300,
                      child: engine.videoSurface
                          .buildVideoSurface(fit: BoxFit.contain)))),
        );
    await tester.pumpWidget(view(320));
    await tester.pump();
    expect(platform.configurations.last.outputWidth, 960);
    expect(platform.configurations.last.outputHeight, 540);
    await tester
        .runAsync(() => engine.setUpscalePreset(UpscalePreset.efficiency));
    expect(platform.configurations.last.outputWidth, 960);
    expect(platform.configurations.last.outputHeight, 540);
    await tester.pumpWidget(view(400));
    // The layout update queues behind the preset changes run outside fake async.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(platform.configurations.last.outputWidth, 1200);
    expect(platform.configurations.last.outputHeight, 675);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(engine.dispose);
    debugDefaultTargetPlatformOverride = null;
  });
}

class _FakeVideoPlatform extends VideoPlayerPlatform {
  final created = <VideoCreationOptions>[];
  final effects = <VideoEffectType>[];
  final configurations = <VideoEffectConfiguration>[];
  final disposed = <int>[];
  final volumes = <(int, double)>[];
  final rates = <(int, double)>[];
  final firstFrameRequest = Completer<void>();
  final frameRequests = <int, Completer<VideoPlayerFrame?>>{};
  bool rejectEffect = false;

  @override
  Future<void> init() async {}
  @override
  Future<int> createWithOptions(VideoCreationOptions options) async {
    created.add(options);
    return created.length;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(minutes: 1),
        size: const Size(640, 360),
      ));
  @override
  Future<void> setVideoEffectConfiguration(
      int playerId, VideoEffectConfiguration configuration) async {
    if (rejectEffect) throw StateError('effect rejected');
    effects.add(configuration.effect);
    configurations.add(configuration);
  }

  @override
  Widget buildView(int playerId) => const SizedBox.expand();

  @override
  Future<void> dispose(int playerId) async {
    disposed.add(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {
    volumes.add((playerId, volume));
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {
    rates.add((playerId, speed));
  }

  @override
  Future<VideoPlayerFrame?> readVideoFrame(int playerId,
      {required double scale}) {
    expect(frameRequests, isNot(contains(playerId)));
    final reply = frameRequests[playerId] = Completer<VideoPlayerFrame?>();
    if (!firstFrameRequest.isCompleted) firstFrameRequest.complete();
    return reply.future;
  }

  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
}

class _UnusedDetector implements DanmakuFaceDetector {
  bool disposed = false;

  @override
  Future<List<DanmakuFaceBox>> detect(VideoAnalysisFrame frame) async =>
      fail('A timed-out frame must not reach the detector');

  @override
  Future<void> dispose() async => disposed = true;
}
