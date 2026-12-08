import 'dart:typed_data';

/// A leased native GPU video texture with optional packed BGRX pixels.
final class VideoTextureFrame {
  VideoTextureFrame({
    required this.id,
    required this.width,
    required this.height,
    required Future<void> Function() release,
    this.bgrxBytes,
  }) : _releaseNativeFrame = release;

  /// Opaque ID understood by the platform backend that created this frame.
  final int id;
  final int width;
  final int height;
  final Uint8List? bgrxBytes;

  final Future<void> Function() _releaseNativeFrame;
  Future<void>? _release;

  /// Releases the native lease. Repeated calls share the same completion.
  Future<void> release() => _release ??= Future<void>.sync(_releaseNativeFrame);
}
