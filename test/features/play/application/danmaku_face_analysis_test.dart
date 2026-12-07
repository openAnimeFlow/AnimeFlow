import 'dart:async';
import 'dart:typed_data';

import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

const _face = DanmakuFaceBox(0.2, 0.2, 0.4, 0.4, 0.8);

VideoAnalysisFrame _frame(Duration position) => VideoAnalysisFrame(
      bytes: Uint8List(0),
      format: VideoAnalysisPixelFormat.png,
      width: 1920,
      height: 1080,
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

      analysis.updatePlayback(active: false, position: position);
      async.flushMicrotasks();
      expect(creations, 0);
      analysis.updatePlayback(active: true, position: position);
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 600));
      expect(detector.requests, hasLength(1));

      analysis.suspend();
      position = const Duration(seconds: 5);
      analysis.updatePlayback(active: true, position: position);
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
      analysis.updatePlayback(active: false, position: position);
      async.elapse(const Duration(seconds: 1));
      expect(results.last, isNull);
      expect(detector.requests, hasLength(2));
      unawaited(analysis.dispose());
      async.flushMicrotasks();
      expect(detector.disposals, 1);
    });
  });

  test('clears an expired overlay and rejects an already outdated result', () {
    fakeAsync((async) {
      final detector = _Detector();
      var position = Duration.zero;
      final analysis = DanmakuFaceAnalysis(
        createDetector: () async => detector,
        readFrame: () async => _frame(position),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true, position: position);
      async.flushMicrotasks();
      detector.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);

      position = const Duration(milliseconds: 200);
      analysis.updatePlayback(active: true, position: position);
      async.elapse(const Duration(milliseconds: 200));
      expect(detector.requests, hasLength(2));
      position = const Duration(milliseconds: 601);
      analysis.updatePlayback(active: true, position: position);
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
          format: VideoAnalysisPixelFormat.bgrx8888,
          width: 1,
          height: 1,
          position: position,
        ),
        reportError: (error, _) => fail('$error'),
      );
      analysis.updatePlayback(active: true, position: position);
      async.flushMicrotasks();
      detector.requests.single.complete([_face]);
      async.flushMicrotasks();
      expect(analysis.latest?.faces, [_face]);

      pixel = 255;
      position = const Duration(milliseconds: 200);
      analysis.updatePlayback(active: true, position: position);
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
      analysis.updatePlayback(active: true, position: Duration.zero);
      unawaited(analysis.dispose());
      loading.complete(detector);
      async.flushMicrotasks();
      expect(detector.disposals, 1);
      expect(detector.requests, isEmpty);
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
      analysis.updatePlayback(active: true, position: Duration.zero);
      async.elapse(const Duration(seconds: 1));
      analysis.updatePlayback(active: true, position: Duration.zero);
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
