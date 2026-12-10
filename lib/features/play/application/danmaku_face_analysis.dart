import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';

final class DanmakuFaceAnalysisResult {
  const DanmakuFaceAnalysisResult({
    required this.width,
    required this.height,
    required this.position,
    required this.faces,
  });

  final int width;
  final int height;
  final Duration position;
  final List<DanmakuFaceBox> faces;
}

/// Owns the detector and sampling cadence for a single playback session.
final class DanmakuFaceAnalysis {
  DanmakuFaceAnalysis({
    required this.createDetector,
    required this.readFrame,
    required this.reportError,
    Stopwatch? clock,
  }) : _clock = (clock ?? Stopwatch())..start();

  static const _activeInterval = Duration(milliseconds: 200);
  static const _stableInterval = Duration(milliseconds: 333);
  static const _stableSamplesRequired = 3;
  static const _stableColorDifference = 8;
  static const _sceneCutColorDifference = 40;
  static const _sampleDeadline = Duration(milliseconds: 400);
  // Allow the next capture and inference to finish at either cadence.
  static const _overlayGrace = Duration(milliseconds: 200);
  final DanmakuFaceDetectorFactory createDetector;
  final Future<VideoAnalysisFrame?> Function() readFrame;
  final void Function(Object, StackTrace) reportError;
  final Stopwatch _clock;
  final _changes = StreamController<DanmakuFaceAnalysisResult?>.broadcast();
  DanmakuFaceAnalysisResult? _latest;
  Uint8List? _previousColors;
  DanmakuFaceDetector? _detector;
  Timer? _cooldown;
  Timer? _overlayExpiry;
  Future<void>? _inFlight;
  Future<void>? _detectorRelease;
  Future<void>? _disposal;
  int _generation = 0;
  int _stableSamples = 0;
  bool _active = false;
  bool _failed = false;
  bool _disposed = false;

  Stream<DanmakuFaceAnalysisResult?> get changes => _changes.stream;
  DanmakuFaceAnalysisResult? get latest => _latest;

  Duration get _sampleInterval => _stableSamples == _stableSamplesRequired
      ? _stableInterval
      : _activeInterval;

  void updatePlayback({required bool active}) {
    if (_disposed || _failed) return;
    if (!active) {
      if (_active) suspend();
      return;
    }
    if (_active) return;
    _active = true;
    _trySample();
  }

  void suspend() {
    _active = false;
    _generation++;
    _previousColors = null;
    _stableSamples = 0;
    _cooldown?.cancel();
    _cooldown = null;
    _publish(null);
  }

  void _trySample() {
    if (!_active ||
        _inFlight != null ||
        _cooldown != null ||
        _detectorRelease != null) {
      return;
    }
    final generation = _generation;
    final started = _clock.elapsed;
    _inFlight = _sample(generation).whenComplete(() {
      _inFlight = null;
      if (!_active) return;
      final delay = generation == _generation
          ? _sampleInterval - (_clock.elapsed - started)
          : Duration.zero;
      if (delay <= Duration.zero) {
        _trySample();
        return;
      }
      _cooldown = Timer(delay, () {
        _cooldown = null;
        _trySample();
      });
    });
  }

  Future<void> _sample(int generation) async {
    bool acceptsResult() => _active && generation == _generation;
    try {
      final detector = _detector ??= await createDetector();
      if (!acceptsResult()) return;
      final sampleStarted = _clock.elapsed;
      final frame = await readFrame();
      if (!acceptsResult()) return;
      if (frame == null || _sampleExpired(sampleStarted)) {
        _stableSamples = 0;
        return;
      }
      final previousColors = _previousColors;
      final colors = _sampleFrameColors(frame);
      _previousColors = colors;
      final colorDifference = previousColors != null && colors != null
          ? _meanColorDifference(previousColors, colors)
          : null;
      if (colorDifference != null &&
          colorDifference >= _sceneCutColorDifference) {
        _stableSamples = 0;
        _publish(null);
      }
      final faces = await detector.detect(frame);
      if (!acceptsResult()) return;
      if (_sampleExpired(sampleStarted)) {
        _stableSamples = 0;
        return;
      }
      final previous = _latest;
      final canSmooth = previous != null &&
          previous.width == frame.width &&
          previous.height == frame.height;
      final (smoothedFaces, facesStable) =
          _smooth(faces, canSmooth ? previous.faces : const []);
      final isStable = colorDifference != null &&
          colorDifference <= _stableColorDifference &&
          (previous == null || canSmooth) &&
          facesStable;
      _stableSamples =
          isStable ? math.min(_stableSamples + 1, _stableSamplesRequired) : 0;
      _publish(faces.isEmpty
          ? null
          : DanmakuFaceAnalysisResult(
              width: frame.width,
              height: frame.height,
              position: frame.position,
              faces: List.unmodifiable(smoothedFaces),
            ));
    } catch (error, stackTrace) {
      if (!acceptsResult()) return;
      // A failed detector should stop sampling for this session. Playback can
      // continue, and the next session can attempt initialization again.
      _failed = true;
      suspend();
      reportError(error, stackTrace);
    }
  }

  bool _sampleExpired(Duration started) =>
      _clock.elapsed - started > _sampleDeadline;

  void _publish(DanmakuFaceAnalysisResult? value) {
    if (identical(_latest, value) || _changes.isClosed) return;
    _overlayExpiry?.cancel();
    _overlayExpiry = value == null
        ? null
        : Timer(_sampleInterval + _overlayGrace, () {
            _stableSamples = 0;
            _publish(null);
          });
    _latest = value;
    _changes.add(value);
  }

  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> releaseDetector() {
    suspend();
    return _detectorRelease ??= _releaseDetector().whenComplete(() {
      _detectorRelease = null;
      _trySample();
    });
  }

  Future<void> _releaseDetector() async {
    await _inFlight;
    final detector = _detector;
    _detector = null;
    try {
      await detector?.dispose();
    } finally {
      _failed = false;
    }
  }

  Future<void> _dispose() async {
    _disposed = true;
    final release = releaseDetector();
    unawaited(_changes.close());
    await release;
  }
}

// Compare a sparse, normalized grid so a sampled cut can clear the old boxes
// before inference finishes, even when both scenes contain the same faces.
Uint8List? _sampleFrameColors(VideoAnalysisFrame frame) {
  if (frame.width <= 0 ||
      frame.height <= 0 ||
      frame.bytes.length != frame.width * frame.height * 4) {
    return null;
  }
  const columns = 8;
  const rows = 6;
  final colors = Uint8List(columns * rows * 3);
  var output = 0;
  for (var row = 0; row < rows; row++) {
    final y = (2 * row + 1) * frame.height ~/ (2 * rows);
    for (var column = 0; column < columns; column++) {
      final x = (2 * column + 1) * frame.width ~/ (2 * columns);
      final input = (y * frame.width + x) * 4;
      colors[output++] = frame.bytes[input];
      colors[output++] = frame.bytes[input + 1];
      colors[output++] = frame.bytes[input + 2];
    }
  }
  return colors;
}

double _meanColorDifference(Uint8List previous, Uint8List current) {
  var difference = 0;
  for (var i = 0; i < current.length; i++) {
    difference += (current[i] - previous[i]).abs();
  }
  return difference / current.length;
}

(List<DanmakuFaceBox>, bool) _smooth(
  List<DanmakuFaceBox> current,
  List<DanmakuFaceBox> previous,
) {
  const stableFaceOverlap = 0.8;
  final unmatched = previous.toList();
  final smoothed = <DanmakuFaceBox>[];
  var stable = current.length == previous.length;
  for (final face in current) {
    final (box, overlap) = _matchAndSmooth(face, unmatched);
    smoothed.add(box);
    stable = stable && overlap >= stableFaceOverlap;
  }
  return (smoothed, stable);
}

(DanmakuFaceBox, double) _matchAndSmooth(
  DanmakuFaceBox face,
  List<DanmakuFaceBox> unmatched,
) {
  DanmakuFaceBox? best;
  var bestOverlap = 0.5;
  for (final candidate in unmatched) {
    final overlap = _intersectionOverUnion(face, candidate);
    if (overlap > bestOverlap) {
      best = candidate;
      bestOverlap = overlap;
    }
  }
  if (best == null) return (face, 0);
  unmatched.remove(best);
  double blend(double previous, double next) => previous * 0.2 + next * 0.8;
  return (
    DanmakuFaceBox(
        blend(best.left, face.left),
        blend(best.top, face.top),
        blend(best.right, face.right),
        blend(best.bottom, face.bottom),
        face.score),
    bestOverlap
  );
}

double _intersectionOverUnion(DanmakuFaceBox a, DanmakuFaceBox b) {
  final width =
      math.max(0, math.min(a.right, b.right) - math.max(a.left, b.left));
  final height =
      math.max(0, math.min(a.bottom, b.bottom) - math.max(a.top, b.top));
  final intersection = width * height;
  if (intersection == 0) return 0;
  final areaA = (a.right - a.left) * (a.bottom - a.top);
  final areaB = (b.right - b.left) * (b.bottom - b.top);
  return intersection / (areaA + areaB - intersection);
}
