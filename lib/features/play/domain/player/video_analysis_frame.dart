import 'dart:typed_data';

/// An owned frame from the current playback source.
final class VideoAnalysisFrame {
  const VideoAnalysisFrame({
    required this.bytes,
    required this.width,
    required this.height,
    required this.position,
  });

  /// Packed BGRX8888 pixels in top-to-bottom row order.
  final Uint8List bytes;
  final int width;
  final int height;

  /// Estimated media position when the backend does not expose a frame PTS.
  final Duration position;
}

/// Optional capability. Busy or unavailable readers may drop a request.
abstract interface class VideoAnalysisFrameReader {
  Future<VideoAnalysisFrame?> readAnalysisFrame();
}
