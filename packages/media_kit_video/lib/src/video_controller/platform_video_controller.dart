/// This file is a part of media_kit (https://github.com/media-kit/media-kit).
///
/// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
/// All rights reserved.
/// Use of this source code is governed by MIT license that can be found in the LICENSE file.
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:media_kit/media_kit.dart';

import 'package:media_kit_video/src/video_controller/video_controller.dart';
import 'package:media_kit_video/src/video_controller/video_texture_frame.dart';

/// {@template platform_video_controller}
///
/// PlatformVideoController
/// -----------------------
///
/// This class provides the interface for platform specific [VideoController] implementations.
/// The platform specific implementations are expected to implement the methods accordingly.
///
/// The subclasses are then used in composition with the [VideoController] class, based on the platform the application is running on.
///
/// {@endtemplate}
abstract class PlatformVideoController {
  /// The [Player] instance associated with this instance.
  final Player player;

  /// User defined configuration for [VideoController].
  final VideoControllerConfiguration configuration;

  /// Texture ID of the video output, registered with Flutter engine by the native implementation.
  final ValueNotifier<int?> id = ValueNotifier<int?>(null);

  /// [Rect] of the video output, received from the native implementation.
  final ValueNotifier<Rect?> rect = ValueNotifier<Rect?>(null);

  /// {@macro platform_video_controller}
  PlatformVideoController(
    this.player,
    this.configuration,
  );

  /// Sets the required size of the video output.
  /// This may yield substantial performance improvements if a small [width] & [height] is specified.
  ///
  /// Remember:
  /// * “Premature optimization is the root of all evil”
  /// * “With great power comes great responsibility”
  Future<void> setSize({
    int? width,
    int? height,
  });

  Future<VideoTextureFrame?> requestVideoTexture({
    required double scale,
    required Duration timeout,
  }) async => null;

  Future<VideoPixelFrame?> readVideoFrame({
    required double scale,
    required Duration timeout,
  }) async => null;

  @protected
  Future<T?> requestPlatformVideoFrame<T extends VideoOutputFrame>({
    required MethodChannel channel,
    required bool Function(int) isActive,
    required double scale,
    required Duration timeout,
  }) {
    final readPixels = T == VideoPixelFrame;
    final elapsed = Stopwatch()..start();
    return player.handle.then<T?>((handle) async {
      final remaining = timeout - elapsed.elapsed;
      if (remaining <= Duration.zero || !isActive(handle)) return null;

      final Map<String, Object?>? frame;
      try {
        frame = await channel.invokeMapMethod<String, Object?>(
          'VideoOutputManager.RequestVideoTexture',
          {
            'handle': handle.toString(),
            'scale': scale,
            'readPixels': readPixels,
            'timeoutMs': (remaining.inMilliseconds + 1).clamp(1, 0x7fffffff),
          },
        );
      } on MissingPluginException {
        return null;
      }
      if (frame == null) return null;

      final id = frame['id'];
      final width = frame['width'];
      final height = frame['height'];
      final pixels = frame['pixels'];
      Future<void> release() => channel.invokeMethod<void>(
        'VideoOutputManager.ReleaseVideoTexture',
        id,
      );
      if (width is! int ||
          height is! int ||
          width <= 0 ||
          height <= 0 ||
          elapsed.elapsed >= timeout ||
          !isActive(handle)) {
        // The Dart timeout does not cancel the native reply. Release late leases.
        if (id is int) await release();
        return null;
      }
      if (readPixels) {
        if (id is int) await release();
        if (pixels is! Uint8List || pixels.length != width * height * 4) {
          return null;
        }
        return VideoPixelFrame(
          width: width,
          height: height,
          bgrxBytes: pixels,
        ) as T;
      }
      if (id is! int) return null;
      final texture = VideoTextureFrame(
        id: id,
        width: width,
        height: height,
        release: release,
      );
      return texture as T;
    }).timeout(timeout, onTimeout: () => null);
  }

  /// A [Future] that completes when the first video frame has been rendered.
  Future<void> get waitUntilFirstFrameRendered =>
      waitUntilFirstFrameRenderedCompleter.future;

  /// [Completer] used to signal the decoding & rendering of the first video frame.
  /// Use [waitUntilFirstFrameRendered] to wait for the first frame to be rendered.
  @protected
  final waitUntilFirstFrameRenderedCompleter = Completer<void>();

  void dispose() {
    id.dispose();
    rect.dispose();
  }
}

/// {@template video_controller_configuration}
///
/// VideoControllerConfiguration
/// ----------------------------
/// Configurable options for customizing the [VideoController] behavior.
///
/// {@endtemplate}
class VideoControllerConfiguration {
  /// Sets the [`--vo`](https://mpv.io/manual/stable/#options-vo) property on native backend.
  ///
  /// Default: Platform specific.
  /// * Windows, GNU/Linux, macOS & iOS: `libmpv`
  /// * Android: `gpu`
  final String? vo;

  /// Sets the [`--hwdec`](https://mpv.io/manual/stable/#options-hwdec) property on native backend.
  ///
  /// Default: Platform specific.
  /// * Windows, GNU/Linux, macOS & iOS: `auto`
  /// * Android: `auto-safe`
  final String? hwdec;

  /// The scale for the video output.
  /// This may be used for performance reasons. Specifying this option will cause [width] & [height] to be ignored.
  ///
  /// Default: `1.0`
  final double scale;

  /// The fixed width for the video output.
  /// This may be used for performance reasons.
  ///
  /// Default: `null`
  final int? width;

  /// The fixed height for the video output.
  /// This may be used for performance reasons.
  ///
  /// Default: `null`
  final int? height;

  /// Whether to enable hardware acceleration.
  ///
  /// DO NOT DISABLE THIS OPTION MEANINGLESSLY.
  /// THE BATTERY WILL DRAIN, THE DEVICE MAY HEAT UP & CPU USAGE WILL BE HIGH.
  ///
  /// Default: `true`
  final bool enableHardwareAcceleration;

  /// Whether to use Flutter's `SurfaceProducer` API on Android.
  ///
  /// This option only has effect on Android. If disabled, the Android
  /// implementation uses the `SurfaceTexture` code path instead. The
  /// `SurfaceTexture` code path is only effective with Android's Skia backend.
  ///
  /// Default: `true`
  final bool enableAndroidSurfaceProducer;

  /// Whether to attach `android.view.Surface` after video parameters are known.
  ///
  /// Default:
  /// * [vo] == gpu : `true`
  /// * [vo] != gpu : `false`
  final bool? androidAttachSurfaceAfterVideoParameters;

  /// {@macro video_controller_configuration}
  const VideoControllerConfiguration({
    this.vo,
    this.hwdec,
    this.width,
    this.height,
    this.scale = 1.0,
    this.enableHardwareAcceleration = true,
    this.enableAndroidSurfaceProducer = true,
    this.androidAttachSurfaceAfterVideoParameters,
  });

  /// Returns a copy of this class with the given fields replaced by the new values.
  VideoControllerConfiguration copyWith({
    String? vo,
    String? hwdec,
    double? scale,
    int? width,
    int? height,
    bool? enableHardwareAcceleration,
    bool? enableAndroidSurfaceProducer,
    bool? androidAttachSurfaceAfterVideoParameters,
  }) =>
      VideoControllerConfiguration(
        vo: vo ?? this.vo,
        hwdec: hwdec ?? this.hwdec,
        scale: scale ?? this.scale,
        width: width ?? this.width,
        height: height ?? this.height,
        enableHardwareAcceleration:
            enableHardwareAcceleration ?? this.enableHardwareAcceleration,
        enableAndroidSurfaceProducer:
            enableAndroidSurfaceProducer ?? this.enableAndroidSurfaceProducer,
        androidAttachSurfaceAfterVideoParameters:
            androidAttachSurfaceAfterVideoParameters ??
                this.androidAttachSurfaceAfterVideoParameters,
      );
}
