import 'dart:typed_data';

import 'player_kernel.dart';

/// A lease on a rendered video texture used for analysis.
final class VideoAnalysisTexture {
  VideoAnalysisTexture({
    required this.kernel,
    required this.id,
    required this.width,
    required this.height,
    required Future<void> Function() release,
    this.bgrxBytes,
  }) : _releaseNativeTexture = release;

  final PlayerKernel kernel;

  /// Opaque identifier for the native consumer of [kernel]'s textures.
  final int id;
  final int width;
  final int height;
  final Uint8List? bgrxBytes;
  final Future<void> Function() _releaseNativeTexture;
  Future<void>? _release;

  Future<void> release() =>
      _release ??= Future<void>.sync(_releaseNativeTexture);
}

/// Optional capability provided by a playback engine for texture sampling.
abstract interface class VideoAnalysisTextureReader {
  /// Requests a GPU render texture scaled by [scale] in (0, 1].
  /// Availability depends on the engine's active rendering configuration.
  /// If [readPixels] is set, a successful result includes packed BGRX pixels.
  /// Returns null if the reader is busy or the frame is unavailable.
  /// The caller owns a successful result and must release it after use.
  Future<VideoAnalysisTexture?> requestGpuAnalysisTexture({
    required double scale,
    bool readPixels = false,
  });
}
