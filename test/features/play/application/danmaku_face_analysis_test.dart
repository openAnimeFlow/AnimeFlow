import 'dart:async';
import 'dart:typed_data';

import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

const _face = DanmakuFaceBox(0.2, 0.2, 0.4, 0.4, 0.8);

VideoAnalysisFrame _frame(Duration position, {int pixel = 0}) =>
    VideoAnalysisFrame(
      bytes: Uint8List.fromList([pixel, pixel, pixel, 0]),
      width: 1,
      height: 1,
      position: position,
    );

void main() {
  test('drops busy samples and rejects detections from before suspension', () {
    fakeAsync((async) {
      final detector = _Detector();
      var position = Duration.zero;
      var creations = 0;
      final results = <DanmakuFaceAnalysisResult?>[];
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async {
          creations++;
          return detector;
        },
        readFrame: () async => _frame(position),
        reportError: (error, _) => fail('$error'),
      );
      analysis.changes.listen(results.add);

      analysis.updatePlayback(active: false);
      async.flushMicrotasks();
      expect(creations, 0);
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 600));
      expect(detector.requests, hasLength(1));

      analysis.suspend();
      position = const Duration(seconds: 5);
      analysis.updatePlayback(active: true);
      expect(detector.requests, hasLength(1));
      detector.requests[0].complete([_face]);
      async.flushMicrotasks();
      expect(results, isEmpty);
      expect(detector.requests, hasLength(2));
      expect(creations, 1);

      detector.requests[1].complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.position, position);
      expect(analysis.latest?.faces, [_face]);
      analysis.updatePlayback(active: false);
      async.elapse(const Duration(seconds: 1));
      expect(results.last, isNull);
      expect(detector.requests, hasLength(2));
      unawaited(analysis.dispose());
      async.flushMicrotasks();
      expect(detector.disposals, 1);
    });
  });

  test('resumes sampling after an inference from before a seek fails', () {
    fakeAsync((async) {
      final detector = _Detector();
      var position = Duration.zero;
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(position),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();

      analysis.suspend();
      position = const Duration(seconds: 5);
      analysis.updatePlayback(active: true);
      detector.requests.single.completeError(StateError('stale frame'));
      async.flushMicrotasks();

      expect(detector.requests, hasLength(2));
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.position, position);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
    });
  });

  test('holds face boxes between samples at 4x playback', () {
    fakeAsync((async) {
      final detector = _Detector();
      final results = <DanmakuFaceAnalysisResult?>[];
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(async.elapsed * 4),
        reportError: (error, _) => fail('$error'),
        clock: async.getClock(DateTime(2026)).stopwatch(),
      );
      analysis.changes.listen(results.add);
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 120));
      detector.requests.single.complete([_face]);
      async.flushMicrotasks();

      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(2));
      expect(analysis.latest?.position, Duration.zero);
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();

      expect(results.map((result) => result?.position), [
        Duration.zero,
        const Duration(milliseconds: 800),
      ]);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
    });
  });

  test('slows on stable frames, holds the mask at 4x, and speeds up on a cut',
      () {
    fakeAsync((async) {
      final detector = _Detector();
      var pixel = 0;
      final results = <DanmakuFaceAnalysisResult?>[];
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(async.elapsed * 4, pixel: pixel),
        reportError: (error, _) => fail('$error'),
        clock: async.getClock(DateTime(2026)).stopwatch(),
      );
      analysis.changes.listen(results.add);
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      for (var count = 1; count <= 4; count++) {
        expect(detector.requests, hasLength(count));
        detector.requests.last.complete([_face]);
        async.flushMicrotasks();
        if (count < 4) async.elapse(const Duration(milliseconds: 200));
      }

      async.elapse(const Duration(milliseconds: 332));
      expect(detector.requests, hasLength(4));
      async.elapse(const Duration(milliseconds: 1));
      expect(detector.requests, hasLength(5));
      async.elapse(const Duration(milliseconds: 150));
      expect(analysis.latest?.position, const Duration(milliseconds: 2400));
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
      expect(results, hasLength(5));
      expect(results, everyElement(isNotNull));

      pixel = 255;
      async.elapse(const Duration(milliseconds: 183));
      expect(detector.requests, hasLength(6));
      expect(analysis.latest, isNull);
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(7));
      unawaited(analysis.dispose());
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
    });
  });

  test('restores fast sampling when faces move on a stable background', () {
    fakeAsync((async) {
      final detector = _Detector();
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(async.elapsed),
        reportError: (error, _) => fail('$error'),
        clock: async.getClock(DateTime(2026)).stopwatch(),
      );
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      for (var count = 1; count <= 4; count++) {
        detector.requests.last.complete([_face]);
        async.flushMicrotasks();
        if (count < 4) async.elapse(const Duration(milliseconds: 200));
      }

      async.elapse(const Duration(milliseconds: 333));
      expect(detector.requests, hasLength(5));
      detector.requests.last.complete(
        const [DanmakuFaceBox(0.25, 0.2, 0.45, 0.4, 0.8)],
      );
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(6));
      expect(analysis.latest, isNotNull);
      unawaited(analysis.dispose());
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
    });
  });

  test('clears an expired overlay and rejects a late inference', () {
    fakeAsync((async) {
      final detector = _Detector();
      var position = Duration.zero;
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(position),
        reportError: (error, _) => fail('$error'),
        clock: async.getClock(DateTime(2026)).stopwatch(),
      );
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      detector.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);

      position = const Duration(milliseconds: 200);
      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(2));
      async.elapse(const Duration(milliseconds: 401));
      expect(analysis.latest, isNull);
      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest, isNull);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
    });
  });

  test('clears the previous scene as soon as a sampled cut is detected', () {
    fakeAsync((async) {
      final detector = _Detector();
      var position = Duration.zero;
      var pixel = 0;
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => VideoAnalysisFrame(
          bytes: Uint8List.fromList([pixel, pixel, pixel, 0]),
          width: 1,
          height: 1,
          position: position,
        ),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      detector.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);

      pixel = 255;
      position = const Duration(milliseconds: 200);
      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(2));
      expect(analysis.latest, isNull);

      detector.requests.last.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.position, position);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
    });
  });

  test('releases a detector that finishes loading after the session closes',
      () {
    fakeAsync((async) {
      final loading = Completer<DanmakuFaceDetector>();
      final detector = _Detector();
      final analysis = DanmakuFaceAnalysis(
        createDetector: () => loading.future,
        readFrame: () async => _frame(Duration.zero),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true);
      unawaited(analysis.dispose());
      loading.complete(detector);
      async.flushMicrotasks();
      expect(detector.disposals, 1);
      expect(detector.requests, isEmpty);
    });
  });

  test(
      'model release drains inference and a later install creates a new detector',
      () {
    fakeAsync((async) {
      final first = _Detector();
      final replacement = _Detector();
      var loads = 0;
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => loads++ == 0 ? first : replacement,
        readFrame: () async => _frame(Duration.zero),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      first.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);
      async.elapse(const Duration(milliseconds: 200));
      expect(first.requests, hasLength(2));

      var released = false;
      unawaited(analysis.releaseDetector().then((_) => released = true));
      async.flushMicrotasks();
      expect(analysis.latest, isNull);
      expect(released, isFalse);
      first.requests.last.complete([_face]);
      async.flushMicrotasks();
      expect(released, isTrue);
      expect(first.disposals, 1);
      expect(analysis.latest, isNull);

      analysis.updatePlayback(active: true);
      async.flushMicrotasks();
      expect(loads, 2);
      replacement.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
      expect(replacement.disposals, 1);
    });
  });

  test('reports detector initialization failure once without retrying', () {
    fakeAsync((async) {
      final errors = <Object>[];
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => throw StateError('missing model'),
        readFrame: () async => _frame(Duration.zero),
        reportError: (error, _) => errors.add(error),
      );
      analysis.updatePlayback(active: true);
      async.elapse(const Duration(seconds: 1));
      analysis.updatePlayback(active: true);
      async.elapse(const Duration(seconds: 1));
      expect(errors, hasLength(1));
      expect(analysis.latest, isNull);
      unawaited(analysis.dispose());
      async.flushMicrotasks();
    });
  });
}

final class _Detector implements DanmakuFaceDetector {
  final requests = <Completer<List<DanmakuFaceBox>>>[];
  int disposals = 0;

  @override
  Future<List<DanmakuFaceBox>> detect(VideoAnalysisFrame frame) {
    final request = Completer<List<DanmakuFaceBox>>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<void> dispose() async => disposals++;
}
