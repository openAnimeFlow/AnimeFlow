import 'dart:typed_data';

sealed class VideoOutputFrame {
  const VideoOutputFrame({required this.width, required this.height});

  final int width;
  final int height;
}

/// Owned, row-major BGRX8888 pixels without row padding.
final class VideoPixelFrame extends VideoOutputFrame {
  const VideoPixelFrame({
    required super.width,
    required super.height,
    required this.bgrxBytes,
  });

  final Uint8List bgrxBytes;
}

/// A native video texture lease. Release it after the consumer finishes.
final class VideoTextureFrame extends VideoOutputFrame {
  VideoTextureFrame({
    required this.id,
    required super.width,
    required super.height,
    required Future<void> Function() release,
  }) : _releaseNativeFrame = release;

  /// Opaque native texture ID.
  final int id;
  final Future<void> Function() _releaseNativeFrame;
  Future<void>? _release;

  /// Repeated calls share the completion.
  Future<void> release() => _release ??= Future<void>.sync(_releaseNativeFrame);
}
