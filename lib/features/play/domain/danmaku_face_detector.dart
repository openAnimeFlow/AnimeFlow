import 'player/video_analysis_frame.dart';

/// Face coordinates normalized to the analysis frame, before video layout.
final class DanmakuFaceBox {
  const DanmakuFaceBox(
      this.left, this.top, this.right, this.bottom, this.score);

  final double left;
  final double top;
  final double right;
  final double bottom;
  final double score;
}

abstract interface class DanmakuFaceDetector {
  Future<List<DanmakuFaceBox>> detect(VideoAnalysisFrame frame);
  Future<void> dispose();
}

typedef DanmakuFaceDetectorFactory = Future<DanmakuFaceDetector> Function();
