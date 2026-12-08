import 'dart:typed_data';

/// A rendered video frame backed by a native texture, packed BGRX pixels, or both.
final class VideoTextureFrame {
  VideoTextureFrame({
    required int this.id,
    required this.width,
    required this.height,
    required Future<void> Function() release,
    this.bgrxBytes,
  }) : _releaseNativeFrame = release;

  VideoTextureFrame.pixels({
    required this.width,
    required this.height,
    required Uint8List this.bgrxBytes,
  }) : id = null,
       _releaseNativeFrame = null;

  /// Opaque native texture ID. Null for frames returned as pixels alone.
  final int? id;
  final int width;
  final int height;

  /// Row-major BGRX8888 pixels without row padding, when requested.
  final Uint8List? bgrxBytes;

  final Future<void> Function()? _releaseNativeFrame;
  Future<void>? _release;

  /// Releases the native lease if present. Repeated calls share the completion.
  Future<void> release() {
    final releaseNativeFrame = _releaseNativeFrame;
    return _release ??= releaseNativeFrame == null
        ? Future<void>.value()
        : Future<void>.sync(releaseNativeFrame);
  }
}
