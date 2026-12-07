import 'dart:typed_data';

enum VideoAnalysisPixelFormat { bgrx8888, png }

/// An owned, subtitle-free snapshot from the current playback source.
final class VideoAnalysisFrame {
  const VideoAnalysisFrame({
    required this.bytes,
    required this.format,
    required this.width,
    required this.height,
    required this.position,
  });

  final Uint8List bytes;

  /// Raw pixels use tightly packed rows in top-to-bottom order.
  final VideoAnalysisPixelFormat format;
  final int width;
  final int height;

  /// Estimated media position when the backend does not expose a frame PTS.
  final Duration position;
}

/// Optional capability. Busy or unavailable readers may drop a request.
abstract interface class VideoAnalysisFrameReader {
  Future<VideoAnalysisFrame?> readAnalysisFrame();
}
