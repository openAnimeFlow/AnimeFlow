import 'dart:async';
import 'dart:typed_data';

import 'package:anime_flow/features/play/domain/player/video_analysis_texture.dart';
import 'package:anime_flow/features/play/domain/player/playback_diagnostics.dart';
import 'package:anime_flow/features/play/domain/player/playback_source.dart';
import 'package:anime_flow/features/play/domain/player/player_capabilities.dart';
import 'package:anime_flow/features/play/domain/player/player_engine.dart';
import 'package:anime_flow/features/play/domain/player/player_event.dart';
import 'package:anime_flow/features/play/domain/player/player_kernel.dart';
import 'package:anime_flow/features/play/domain/player/player_snapshot.dart';
import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:anime_flow/features/play/serial_operation_queue.dart';

typedef PlaybackDiagnosticsMedia = ({
  int revision,
  bool isReady,
});

typedef _AnalysisSampling = ({int seekRevision, bool isSeeking});

/// 播放器基础协调层。
class PlaybackCoordinator {
  PlaybackCoordinator({
    required this.engineFactory,
    required this.adBlocker,
    required bool hardwareDecoder,
    this.reportError,
  }) : _hardwareDecoder = hardwareDecoder;

  final PlayerEngineFactory engineFactory;
  final bool adBlocker;
  bool _hardwareDecoder;
  final void Function(String message, Object error, StackTrace stackTrace)? reportError;
  final StreamController<PlayerEvent> _events = StreamController<PlayerEvent>.broadcast();
  final _diagnosticsChanges = StreamController<PlaybackDiagnosticsMedia>.broadcast();
  PlaybackDiagnosticsMedia _diagnosticsMedia = (revision: 0, isReady: false);
  StreamSubscription<PlayerEvent>? _engineSubscription;
  PlayerEngine? _engine;
  _AnalysisSampling _analysisSampling = (seekRevision: 0, isSeeking: false);
  late final _operations = SerialOperationQueue(ensureReady: _ensureReady);
  Future<void>? _disposal;
  Future<void>? _initialization;

  PlayerEngine get engine =>
      _engine ?? (throw StateError('PlaybackCoordinator has no active engine'));

  PlayerKernel get kernel => engine.kernel;
  Stream<PlayerEvent> get events => _events.stream;
  PlaybackDiagnosticsMedia get diagnosticsMedia => _diagnosticsMedia;
  Stream<PlaybackDiagnosticsMedia> get diagnosticsChanges => _diagnosticsChanges.stream;
  PlayerCapabilities get capabilities => engine.capabilities;

  Future<void> initialize({PlayerKernel kernel = PlayerKernel.mediaKit}) {
    if (_disposal != null) {
      return Future<void>.error(StateError('PlaybackCoordinator is disposed'));
    }
    return _initialization ??= (() async {
      final engine = engineFactory(kernel,
          adBlocker: adBlocker, hardwareDecoder: _hardwareDecoder);
      _engine = engine;
      await engine.initialize();
      if (_disposal != null) return;
      _subscribeToEngine(engine);
    })();
  }

  Future<void> createPlayer(PlaybackSource source) => _run(() {
        _setDiagnosticsMediaOpen(false);
        return engine.createPlayer(source);
      });

  Future<void> open({Duration? startPosition, bool autoPlay = false}) =>
      _run(() async {
        _setDiagnosticsMediaOpen(false);
        await engine.open(startPosition: startPosition, autoPlay: autoPlay);
        if (_disposal == null) _setDiagnosticsMediaOpen(true);
      });

  Future<void> play() => _run(() => engine.play());
  Future<void> pause() => _run(() => engine.pause());
  Future<void> stop() => _run(() {
        _setDiagnosticsMediaOpen(false);
        return engine.stop();
      });
  Future<void> seek(Duration position) async {
    if (_disposal != null) return;
    final seeking = (
      seekRevision: _analysisSampling.seekRevision + 1,
      isSeeking: true,
    );
    _analysisSampling = seeking;
    try {
      await _run(() => engine.seek(position));
    } finally {
      // The queue is FIFO. Only the newest seek can reopen sampling.
      if (_analysisSampling == seeking) {
        _analysisSampling =
            (seekRevision: seeking.seekRevision, isSeeking: false);
      }
    }
  }

  Future<void> setVolume(double volume) => _run(() => engine.setVolume(volume));
  Future<void> setRate(double rate) => _run(() => engine.setRate(rate));
  Future<Uint8List?> screenshot() =>
      _run<Uint8List?>(() => engine.screenshot());

  /// Samples independently of playback commands and discards stale snapshots.
  Future<VideoAnalysisFrame?> readAnalysisFrame() async {
    final current = _engine;
    final media = _diagnosticsMedia;
    final sampling = _analysisSampling;
    if (_disposal != null ||
        !media.isReady ||
        sampling.isSeeking ||
        current == null ||
        current is! VideoAnalysisFrameReader) {
      return null;
    }
    try {
      final frame =
          await (current as VideoAnalysisFrameReader).readAnalysisFrame();
      if (!_isCurrentAnalysisSource(current, media, sampling)) {
        return null;
      }
      return frame;
    } catch (error, stackTrace) {
      if (_isCurrentAnalysisSource(current, media, sampling)) {
        reportError?.call('读取视频分析帧失败', error, stackTrace);
      }
      return null;
    }
  }

  /// Requests a texture from the active engine and releases stale results.
  Future<VideoAnalysisTexture?> requestGpuAnalysisTexture({
    required double scale,
    bool readPixels = false,
  }) async {
    final current = _engine;
    final media = _diagnosticsMedia;
    final sampling = _analysisSampling;
    if (_disposal != null ||
        !media.isReady ||
        sampling.isSeeking ||
        current == null ||
        current is! VideoAnalysisTextureReader) {
      return null;
    }

    try {
      final texture = await (current as VideoAnalysisTextureReader)
          .requestGpuAnalysisTexture(scale: scale, readPixels: readPixels);
      if (_isCurrentAnalysisSource(current, media, sampling)) return texture;
      await texture?.release();
    } catch (error, stackTrace) {
      if (_isCurrentAnalysisSource(current, media, sampling)) {
        reportError?.call('读取 GPU 视频分析纹理失败', error, stackTrace);
      }
    }
    return null;
  }

  bool _isCurrentAnalysisSource(
    PlayerEngine engine,
    PlaybackDiagnosticsMedia media,
    _AnalysisSampling sampling,
  ) =>
      _disposal == null &&
      media == _diagnosticsMedia &&
      sampling == _analysisSampling &&
      identical(engine, _engine);

  Future<void> setUpscalePreset(UpscalePreset preset) => _run(() {
        if (!capabilities.supportsUpscalePreset(preset)) {
          throw UnsupportedError('当前播放器内核不支持此超分档位');
        }
        return engine.setUpscalePreset(preset);
      });

  /// 只在 UI 需要时读取，不向播放操作队列添加周期性任务。
  Future<double?> readCacheSpeed() async {
    final engine = _engine;
    if (_disposal != null || engine == null) return null;
    final speed = await engine.readCacheSpeed();
    return _disposal == null && identical(engine, _engine) ? speed : null;
  }

  Future<PlaybackDiagnostics?> readDiagnostics() async {
    final engine = _engine;
    final media = _diagnosticsMedia;
    if (_disposal != null ||
        !media.isReady ||
        engine is! PlaybackDiagnosticsReader) {
      return null;
    }
    try {
      final diagnostics =
          await (engine as PlaybackDiagnosticsReader).readDiagnostics();
      return _disposal == null && media == _diagnosticsMedia
          ? diagnostics
          : null;
    } catch (_) {
      // 诊断数据可能在内核切换或媒体释放期间不可读。
      return null;
    }
  }

  void _setDiagnosticsMediaOpen(bool open) {
    _diagnosticsMedia = (
      revision: _diagnosticsMedia.revision + 1,
      isReady: open,
    );
    _diagnosticsChanges.add(_diagnosticsMedia);
  }

  Future<T?> _run<T>(Future<T> Function() command) async {
    try {
      return await _operations.run(command);
    } catch (_) {
      // 页面退出后，静默取消尚未执行的控制命令。
      if (_disposal == null) rethrow;
      return null;
    }
  }

  /// 切换内核并恢复快照；提交前失败时保留原内核，提交后由新内核承接异常。
  Future<bool> switchKernel(PlayerKernel target, PlayerSnapshot snapshot,
          {bool force = false,
          UpscalePreset upscalePreset = UpscalePreset.off,
          bool? hardwareDecoder}) async =>
      await _run(() async {
        final current = engine;
        if (!force && target == current.kernel) return true;

        final source = snapshot.source;
        PlayerEngine? next;
        try {
          if (source != null) await current.pause();
          _ensureReady();
          next = engineFactory(target,
              adBlocker: adBlocker,
              hardwareDecoder: hardwareDecoder ?? _hardwareDecoder);
          await next.initialize();
          _ensureReady();
          // 创建底层实例前保存设置，供原生内核初始化时应用。
          await next.setUpscalePreset(
            next.capabilities.supportsUpscalePreset(upscalePreset)
                ? upscalePreset
                : UpscalePreset.off,
          );
          _ensureReady();
          await next.setVolume(snapshot.volume);
          _ensureReady();
          await next.setRate(snapshot.rate);
          _ensureReady();
          if (source != null) {
            await next.createPlayer(source);
            _ensureReady();
            await next.open(startPosition: snapshot.position);
            _ensureReady();
          }
        } catch (error, stackTrace) {
          await _cleanup(next?.dispose);
          if (_disposal != null) return false;
          reportError?.call('准备播放器内核失败', error, stackTrace);
          next = null;
        }

        if (next != null) {
          // 提交后只清理旧内核；准备失败时继续保留原内核。
          final previousSubscription = _engineSubscription;
          _engine = next;
          _setDiagnosticsMediaOpen(source != null);
          _hardwareDecoder = hardwareDecoder ?? _hardwareDecoder;
          _subscribeToEngine(next);
          await _cleanup(previousSubscription?.cancel);
          await _cleanup(current.dispose);
        }
        if (_disposal == null && source != null && snapshot.wasPlaying) {
          try {
            await engine.play();
          } catch (error, stackTrace) {
            if (_disposal == null) _events.add(PlayerError(error, stackTrace));
          }
        }
        return _disposal == null && next != null;
      }) ??
      false;

  Future<void> _cleanup(Future<void> Function()? action) async {
    try {
      await action?.call();
    } catch (error, stackTrace) {
      reportError?.call('清理播放器资源失败', error, stackTrace);
    }
  }

  Future<void> dispose() {
    final pending = _disposal;
    if (pending != null) return pending;

    final completion = Completer<void>();
    final future = completion.future;
    _disposal = future;
    completion.complete(_dispose());
    return future;
  }

  Future<void> _dispose() async {
    // 初始化异常由调用方处理，清理仍等待初始化和已提交的原生操作完成。
    if (_engineSubscription == null) {
      await _initialization?.catchError((Object _) {});
    }
    await _operations.drained;
    await _cleanup(_engineSubscription?.cancel);
    await _cleanup(_engine?.dispose);
    _engine = null;
    await _cleanup(_events.close);
    await _cleanup(_diagnosticsChanges.close);
  }

  void _subscribeToEngine(PlayerEngine engine) {
    _engineSubscription = engine.events.listen((event) {
      if (_disposal != null || engine != _engine || _events.isClosed) return;
      _events.add(event);
    });
  }

  void _ensureReady() {
    if (_engineSubscription == null || _disposal != null) {
      throw StateError('PlaybackCoordinator is not initialized');
    }
  }
}
