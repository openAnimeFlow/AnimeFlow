import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/features/play/application/playback_coordinator.dart';
import 'package:anime_flow/features/play/domain/player/playback_source.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:anime_flow/features/play/infrastructure/danmaku/onnx_danmaku_face_detector.dart';
import 'package:anime_flow/features/play/infrastructure/player/media_kit/media_kit_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  const video = String.fromEnvironment('FACE_PROBE_VIDEO');
  const model = String.fromEnvironment('FACE_PROBE_MODEL');
  const hardwareDecoder =
      bool.fromEnvironment('FACE_PROBE_HARDWARE', defaultValue: true);
  const sampleTimes = String.fromEnvironment('FACE_PROBE_TIMES_MS',
      defaultValue: '500,2500,4500');
  if (video.isEmpty || model.isEmpty) {
    throw ArgumentError('Provide FACE_PROBE_VIDEO and FACE_PROBE_MODEL');
  }

  final engine = MediaKitEngine(
    adBlocker: false,
    hardwareDecoder: hardwareDecoder,
    loadShadersDirectory: () async => Directory.current,
  );
  final playback = PlaybackCoordinator(
    engineFactory: (_, {required adBlocker, required hardwareDecoder}) =>
        engine,
    adBlocker: false,
    hardwareDecoder: hardwareDecoder,
    reportError: (message, error, _) => stderr.writeln('$message: $error'),
  );
  final targets = sampleTimes.split(',').map(int.parse).toList();

  runApp(Directionality(
      textDirection: TextDirection.ltr,
      child: engine.buildVideoSurface(fit: BoxFit.contain)));
  OnnxDanmakuFaceDetector? detector;
  var status = 0;
  try {
    await playback.initialize();
    await playback
        .createPlayer(PlaybackSource.localFile(File(video).absolute.path));
    await playback.setVolume(0);
    await playback.open();
    detector = await OnnxDanmakuFaceDetector.open(File(model).absolute.path);
    for (final target in targets) {
      await playback.seek(Duration(milliseconds: target));
      final sample = await _sample(playback, target);
      final detection = Stopwatch()..start();
      final faces = await detector.detect(sample.frame);
      stdout.writeln('FACE_PROBE ${jsonEncode({
            'target_ms': target,
            'position_ms': sample.frame.position.inMilliseconds,
            'width': sample.frame.width,
            'height': sample.frame.height,
            'format': sample.frame.format.name,
            'capture_ms': sample.captureMs,
            'detection_ms': detection.elapsedMilliseconds,
            'faces': [
              for (final face in faces)
                [face.left, face.top, face.right, face.bottom, face.score],
            ],
          })}');
    }
    await playback.seek(Duration(milliseconds: targets.first));
    await playback.play();
    final playingSample = await _sample(playback, targets.first + 120);
    final diagnostics = await playback.readDiagnostics();
    stdout.writeln('FACE_PROBE_BACKEND ${jsonEncode({
          'hardware_requested': hardwareDecoder,
          'hardware_decoder': diagnostics?.hardwareDecoder,
        })}');
    final pendingCapture = playback.readAnalysisFrame();
    final seek = Stopwatch()..start();
    await playback.seek(Duration(milliseconds: targets.last));
    seek.stop();
    if (await pendingCapture != null) {
      throw StateError(
          'A frame submitted before the seek escaped invalidation');
    }
    final playingFaces = await detector.detect(playingSample.frame);
    stdout.writeln('FACE_PROBE_PLAYING ${jsonEncode({
          'position_ms': playingSample.frame.position.inMilliseconds,
          'format': playingSample.frame.format.name,
          'capture_ms': playingSample.captureMs,
          'seek_ms': seek.elapsedMilliseconds,
          'faces': playingFaces.length,
        })}');
  } catch (error, stackTrace) {
    stderr.writeln('FACE_PROBE failed: $error\n$stackTrace');
    status = 1;
  } finally {
    await detector?.dispose();
    await playback.dispose();
    await stdout.flush();
    await stderr.flush();
  }
  exit(status);
}

Future<({VideoAnalysisFrame frame, int captureMs})> _sample(
    PlaybackCoordinator playback, int targetMs) async {
  final deadline = Stopwatch()..start();
  Duration? lastPosition;
  while (deadline.elapsed < const Duration(seconds: 5)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final capture = Stopwatch()..start();
    final frame = await playback.readAnalysisFrame();
    lastPosition = frame?.position ?? lastPosition;
    if (frame != null &&
        (frame.position.inMilliseconds - targetMs).abs() < 200) {
      return (frame: frame, captureMs: capture.elapsedMilliseconds);
    }
  }
  throw StateError(
      'No video frame near $targetMs ms (last frame: $lastPosition)');
}
