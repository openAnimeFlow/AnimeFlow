import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:anime_flow/features/play/serial_operation_queue.dart';
import 'package:anime_flow/features/play/domain/player/playback_source.dart';
import 'package:anime_flow/features/play/domain/player/playback_diagnostics.dart';
import 'package:anime_flow/features/play/domain/player/player_capabilities.dart';
import 'package:anime_flow/features/play/domain/player/player_engine.dart';
import 'package:anime_flow/features/play/domain/player/player_event.dart';
import 'package:anime_flow/features/play/domain/player/player_kernel.dart';
import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:anime_flow/features/play/domain/player/video_validation_exception.dart';
import 'package:anime_flow/features/play/infrastructure/player/player_video_surface.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'video_player_upscale_shaders.dart';

class VideoPlayerEngine
    implements
        PlayerEngine,
        PlayerSurfaceSource,
        PlaybackDiagnosticsReader,
        VideoAnalysisFrameReader {
  static const _analysisFrameMaxDimension = 640;

  /// Android/iOS 默认启用 GPU 管线，超分效果由 [setUpscalePreset] 控制。
  VideoPlayerEngine()
      : _videoEffects =
            _supportsVideoEffects ? const VideoEffectConfiguration() : null;

  static bool get _supportsVideoEffects =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  VideoEffectConfiguration? _videoEffects;
  VideoPlayerController? _pendingAnalysisFrameController;
  VideoPlayerController? _pendingSurfaceController;
  Size? _pendingOutputSize;
  bool _outputSizeScheduled = false;
  late final _events = StreamController<PlayerEvent>.broadcast(onListen: () {
    _lastValue = null;
    _onChanged();
  });
  final _controller = ValueNotifier<VideoPlayerController?>(null);
  late final _operations = SerialOperationQueue(ensureReady: _ensureReady);
  bool _initialized = false;
  bool _disposed = false;
  bool _canOpen = false;
  bool _completed = false;
  String? _lastError;
  VideoPlayerValue? _lastValue;
  double _volume = 1;
  double _rate = 1;

  @override
  PlayerKernel get kernel => PlayerKernel.videoPlayer;
  @override
  PlayerCapabilities get capabilities => PlayerCapabilities(
        supportedUpscalePresets: {
          if (_supportsVideoEffects) UpscalePreset.efficiency,
          if (defaultTargetPlatform == TargetPlatform.android)
            UpscalePreset.lowPower,
        },
      );
  @override
  Stream<PlayerEvent> get events => _events.stream;

  @override
  Future<void> initialize() async {
    if (_disposed) throw StateError('VideoPlayerEngine is disposed');
    _initialized = true;
  }

  @override
  late final PlayerVideoSurface videoSurface = PlayerVideoSurface(
    ({required BoxFit fit}) => ColoredBox(
      color: Colors.black,
      child: ValueListenableBuilder<VideoPlayerController?>(
        valueListenable: _controller,
        builder: (context, controller, _) {
          if (controller == null) return const SizedBox.expand();
          return ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (!value.isInitialized || value.size.isEmpty) {
                return const SizedBox.expand();
              }
              return LayoutBuilder(builder: (context, constraints) {
                if (_videoEffects != null &&
                    constraints.hasBoundedWidth &&
                    constraints.hasBoundedHeight &&
                    !constraints.biggest.isEmpty) {
                  final fitted =
                      applyBoxFit(fit, value.size, constraints.biggest);
                  final ratio = MediaQuery.devicePixelRatioOf(context);
                  // Include the full scaled image for cover/fitWidth; clipping happens in Flutter.
                  final size = Size(
                    (value.size.width *
                            fitted.destination.width /
                            fitted.source.width *
                            ratio)
                        .roundToDouble(),
                    (value.size.height *
                            fitted.destination.height /
                            fitted.source.height *
                            ratio)
                        .roundToDouble(),
                  );
                  _scheduleOutputSize(controller, size);
                }
                return SizedBox.expand(
                    child: FittedBox(
                  fit: fit,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: value.size.width,
                    height: value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ));
              });
            },
          );
        },
      ),
    ),
  );

  void _scheduleOutputSize(VideoPlayerController controller, Size size) {
    if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) return;
    if (_videoEffects?.outputWidth == size.width &&
        _videoEffects?.outputHeight == size.height) {
      return;
    }
    _pendingSurfaceController = controller;
    _pendingOutputSize = size;
    if (_outputSizeScheduled) return;
    _outputSizeScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _outputSizeScheduled = false;
      final target = _pendingSurfaceController;
      final output = _pendingOutputSize;
      if (_disposed || target != _controller.value || output == null) return;
      unawaited(_operations.run(() async {
        final effects = _videoEffects;
        if (target != _controller.value || effects == null) return;
        final configuration = VideoEffectConfiguration(
          effect: effects.effect,
          shaderBundle: effects.shaderBundle,
          outputWidth: output.width.toInt(),
          outputHeight: output.height.toInt(),
        );
        if (configuration == effects) return;
        await _applyVideoEffects(configuration);
      }).catchError((Object error) {
        if (!_disposed) _emit(PlayerError(error));
      }));
    });
  }

  @override
  Future<void> createPlayer(PlaybackSource source) => _operations.run(() async {
        await _stop();
        _ensureReady();
        final headers = <String, String>{
          ...source.headers,
          if (source.referer != null) 'Referer': source.referer!,
          if (source.userAgent != null) 'User-Agent': source.userAgent!,
        };
        final options = VideoPlayerOptions(
          preventsDisplaySleepDuringVideoPlayback: false,
          // ExoPlayer 保留近期播放过的媒体数据，供向后跳转时复用。
          // 不支持控制回退缓冲的平台会忽略此选项。
          backBufferDurationMs: 60 * 1000,
          videoEffects: _videoEffects,
        );
        final controller = source is LocalFilePlaybackSource
            ? VideoPlayerController.file(File(source.path),
                videoPlayerOptions: options)
            : VideoPlayerController.networkUrl(source.uri,
                httpHeaders: headers, videoPlayerOptions: options);
        _controller.value = controller;
        controller.addListener(_onChanged);
        try {
          // video_player 在 initialize 中一起创建平台播放器并准备媒体。
          final initialization = controller.initialize();
          if (source is LocalFilePlaybackSource) {
            await initialization.timeout(VideoValidationException.timeout,
                onTimeout: () =>
                    throw const VideoValidationException.timedOut());
            if (controller.value.size.isEmpty) {
              throw const VideoValidationException.noVideo();
            }
          } else {
            await initialization;
          }
          _ensureReady();
          await controller.setVolume(_volume);
          await controller.setPlaybackSpeed(_rate);
          _canOpen = true;
        } catch (_) {
          await _stop();
          rethrow;
        }
      });

  @override
  Future<void> open({Duration? startPosition, bool autoPlay = false}) =>
      _operations.run(() async {
        final controller = _controller.value;
        if (controller == null || !_canOpen) {
          throw StateError('VideoPlayerEngine has no prepared media');
        }
        _canOpen = false;
        try {
          if (startPosition != null && startPosition > Duration.zero) {
            await controller.seekTo(startPosition);
          }
          if (autoPlay) await controller.play();
        } catch (_) {
          await _stop();
          rethrow;
        }
      });

  @override
  Future<void> play() => _operations.run(() async => _controller.value?.play());
  @override
  Future<void> pause() =>
      _operations.run(() async => _controller.value?.pause());
  @override
  Future<void> stop() => _operations.run(_stop);

  Future<void> _stop() async {
    if (_controller.value == null) return;
    await _release();
    _resetState();
  }

  @override
  Future<void> seek(Duration position) => _operations.run(() async {
        _completed = false;
        await _controller.value?.seekTo(position);
      });
  @override
  Future<void> setVolume(double volume) => _operations.run(() async {
        _volume = (volume / 100).clamp(0.0, 1.0);
        await _controller.value?.setVolume(_volume);
        _emit(PlayerVolumeChanged(_volume * 100));
      });
  @override
  Future<void> setRate(double rate) => _operations.run(() async {
        _rate = rate;
        await _controller.value?.setPlaybackSpeed(rate);
        _emit(PlayerRateChanged(rate));
      });
  @override
  Future<Uint8List?> screenshot() async => null;

  @override
  Future<VideoAnalysisFrame?> readAnalysisFrame() async {
    final controller = _controller.value;
    if (_disposed ||
        controller == null ||
        identical(_pendingAnalysisFrameController, controller) ||
        !controller.value.isInitialized ||
        controller.value.isBuffering ||
        controller.value.size.isEmpty) {
      return null;
    }
    // Android samples the effect output; AVFoundation samples the source buffer.
    final effects = Platform.isAndroid ? _videoEffects : null;
    final width =
        effects?.outputWidth?.toDouble() ?? controller.value.size.width;
    final height =
        effects?.outputHeight?.toDouble() ?? controller.value.size.height;
    _pendingAnalysisFrameController = controller;
    final pending = controller.readVideoFrame(
      scale: math.min(
        1.0,
        _analysisFrameMaxDimension / math.max(width, height),
      ),
    );
    final frame = await pending.whenComplete(() {
      // A timeout only ends the Dart wait. Keep the native slot occupied
      // until its reply arrives or playback replaces the controller.
      if (identical(_pendingAnalysisFrameController, controller)) {
        _pendingAnalysisFrameController = null;
      }
    }).timeout(const Duration(milliseconds: 300), onTimeout: () => null);
    if (frame == null ||
        _disposed ||
        !identical(controller, _controller.value) ||
        controller.value.isBuffering) {
      return null;
    }
    return VideoAnalysisFrame(
      bytes: frame.bgrxBytes,
      width: frame.width,
      height: frame.height,
      position: frame.position,
    );
  }

  @override
  Future<void> setUpscalePreset(UpscalePreset preset) =>
      _operations.run(() async {
        if (!capabilities.supportsUpscalePreset(preset)) {
          throw UnsupportedError(
              'Video Player does not support this upscale preset');
        }
        if (!_supportsVideoEffects) return;
        final bundle = preset.isEnabled
            ? await VideoPlayerUpscaleShaders.load(preset)
            : null;
        await _applyVideoEffects(VideoEffectConfiguration(
          effect: bundle == null
              ? VideoEffectType.none
              : VideoEffectType.shaderBundle,
          shaderBundle: bundle,
          outputWidth: _videoEffects?.outputWidth,
          outputHeight: _videoEffects?.outputHeight,
        ));
      });

  Future<void> _applyVideoEffects(
      VideoEffectConfiguration configuration) async {
    await _controller.value?.setVideoEffectConfiguration(configuration);
    _ensureReady();
    _videoEffects = configuration;
  }

  @override
  Future<PlaybackDiagnostics?> readDiagnostics() async {
    if (_disposed) return null;
    final controller = _controller.value;
    if (controller == null || !controller.value.isInitialized) return null;

    Future<List<T>> readTracks<T>(
      bool Function() supportsTracks,
      Future<List<T>> Function() getTracks,
    ) async {
      try {
        if (supportsTracks()) return await getTracks();
      } catch (_) {
        // 平台可能在媒体释放或切换期间无法返回轨道列表。
      }
      return <T>[];
    }

    final (videoTracks, audioTracks) = await (
      readTracks(
        controller.isVideoTrackSupportAvailable,
        controller.getVideoTracks,
      ),
      readTracks(
        controller.isAudioTrackSupportAvailable,
        controller.getAudioTracks,
      ),
    ).wait;
    if (_disposed || !identical(controller, _controller.value)) return null;

    final size = controller.value.size;
    final hasSize = size.isFinite && size.width >= 1 && size.height >= 1;
    final selectedVideo = videoTracks.where((track) => track.isSelected);
    // 自适应播放可能同时标记多个候选轨道。只采用能唯一识别的轨道。
    final video = selectedVideo.singleOrNull ??
        selectedVideo.where((track) {
          return hasSize &&
              track.width == size.width.round() &&
              track.height == size.height.round();
        }).singleOrNull ??
        videoTracks.singleOrNull;
    final audio = audioTracks.where((track) => track.isSelected).singleOrNull ??
        audioTracks.singleOrNull;

    int? positiveInt(int? value) => value != null && value > 0 ? value : null;
    String? codecName(String? value) {
      final name = value?.trim();
      return name == null || name.isEmpty ? null : name;
    }

    final fps = video?.frameRate;
    // AVFoundation 的 HLS variant 码率包含整条变体流。
    final videoBitrate = video?.id.startsWith('variant_') == true
        ? null
        : positiveInt(video?.bitrate);
    return PlaybackDiagnostics(
      width: hasSize ? size.width.round() : positiveInt(video?.width),
      height: hasSize ? size.height.round() : positiveInt(video?.height),
      framesPerSecond: fps != null && fps.isFinite && fps > 0 ? fps : null,
      videoCodec: codecName(video?.codec),
      videoBitsPerSecond: videoBitrate?.toDouble(),
      audioCodec: codecName(audio?.codec),
      audioBitsPerSecond: positiveInt(audio?.bitrate)?.toDouble(),
      audioSampleRateHz: positiveInt(audio?.sampleRate),
      audioChannels: positiveInt(audio?.channelCount),
    );
  }

  void _onChanged() {
    final value = _controller.value?.value;
    if (value == null || _disposed) return;
    final previous = _lastValue;
    _lastValue = value;
    if (previous == null || previous.isPlaying != value.isPlaying) {
      _emit(PlayerPlayingChanged(value.isPlaying));
    }
    if (previous == null || previous.position != value.position) {
      _emit(PlayerPositionChanged(value.position));
    }
    if (previous == null || previous.duration != value.duration) {
      _emit(PlayerDurationChanged(value.duration));
    }
    var buffered = Duration.zero;
    for (final range in value.buffered) {
      if (range.start <= value.position && range.end > buffered) {
        buffered = range.end;
      }
    }
    _emit(PlayerBufferedChanged(buffered));
    if (previous == null || previous.isBuffering != value.isBuffering) {
      _emit(PlayerBufferingChanged(value.isBuffering));
    }
    if (value.isCompleted && !_completed) {
      _completed = true;
      _emit(const PlayerCompleted());
    } else if (!value.isCompleted) {
      _completed = false;
    }
    if (value.hasError && value.errorDescription != _lastError) {
      _lastError = value.errorDescription;
      _emit(PlayerError(
          StateError(value.errorDescription ?? 'Video playback failed')));
    }
  }

  void _resetState() {
    _completed = false;
    _lastError = null;
    _lastValue = null;
    _emit(const PlayerPlayingChanged(false));
    _emit(const PlayerPositionChanged(Duration.zero));
    _emit(const PlayerBufferedChanged(Duration.zero));
    _emit(const PlayerDurationChanged(Duration.zero));
    _emit(const PlayerBufferingChanged(false));
  }

  Future<void> _release() async {
    final controller = _controller.value;
    if (controller == null) return;
    controller.removeListener(_onChanged);
    _canOpen = false;
    _pendingSurfaceController = null;
    _pendingOutputSize = null;
    _controller.value = null;
    await controller.dispose();
  }

  void _ensureReady() {
    if (!_initialized || _disposed) {
      throw StateError('VideoPlayerEngine is not initialized');
    }
  }

  void _emit(PlayerEvent event) {
    if (!_disposed && !_events.isClosed) _events.add(event);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _operations.drained;
    await _release();
    _controller.dispose();
    await _events.close();
  }
}
