import 'dart:async';
import 'dart:typed_data';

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

typedef PlaybackMediaState = ({
  int revision,
  bool isReady,
});

typedef _AnalysisSampling = ({int seekRevision, bool isSeeking});

/// 串行执行播放命令并管理内核生命周期。只读采样独立执行，丢弃过期结果。
class PlaybackCoordinator {
  PlaybackCoordinator({
    required this.engineFactory,
    required this.adBlocker,
    required bool hardwareDecoder,
    this.reportError,
  }) : _hardwareDecoder = hardwareDecoder;

  final PlayerEngineFactory engineFactory;
  final bool adBlocker;
  final void Function(String message, Object error, StackTrace stackTrace)? reportError;
  bool _hardwareDecoder;

  late final _operations = SerialOperationQueue(ensureReady: _ensureReady);
  Future<void>? _initialization;
  Future<void>? _disposal;
  PlayerEngine? _engine;
  StreamSubscription<PlayerEvent>? _engineSubscription;
  final _events = StreamController<PlayerEvent>.broadcast();

  final _mediaChanges = StreamController<PlaybackMediaState>.broadcast();
  PlaybackMediaState _mediaState = (revision: 0, isReady: false);
  _AnalysisSampling _analysisSampling = (seekRevision: 0, isSeeking: false);

  // 播放请求独立于内核回报，临时挂起不会取消尚未起播的请求。
  bool _playRequested = false;
  bool _suspended = false;

  PlayerEngine get _activeEngine =>
      _engine ?? (throw StateError('PlaybackCoordinator has no active engine'));

  PlayerKernel get kernel => _activeEngine.kernel;

  bool get isSuspended => _suspended;

  bool get isSeeking => _analysisSampling.isSeeking;

  bool get supportsVideoFrameReadback => _engine is VideoAnalysisFrameReader;

  PlayerSurface get videoSurface => (_activeEngine as PlayerSurfaceSource).videoSurface;

  Stream<PlayerEvent> get events => _events.stream;

  PlaybackMediaState get mediaState => _mediaState;

  Stream<PlaybackMediaState> get mediaChanges => _mediaChanges.stream;

  PlayerCapabilities get capabilities => _engine?.capabilities ?? const PlayerCapabilities();

  Future<void> initialize({PlayerKernel kernel = PlayerKernel.mediaKit}) {
    if (_disposal != null) {
      return Future<void>.error(StateError('PlaybackCoordinator is disposed'));
    }
    return _initialization ??= _initialize(kernel);
  }

  Future<void> _initialize(PlayerKernel kernel) async {
    final engine = engineFactory(kernel, adBlocker: adBlocker, hardwareDecoder: _hardwareDecoder);
    _engine = engine;
    await engine.initialize();
    if (_disposal == null) _subscribeToEngine(engine);
  }

  Future<void> createPlayer(PlaybackSource source) => _run(() {
        _setMediaOpen(false);
        return _activeEngine.createPlayer(source);
      });

  Future<void> open({Duration? startPosition, bool autoPlay = false}) => _run(() async {
        _setMediaOpen(false);
        await _activeEngine.open(startPosition: startPosition);
        if (_disposal != null) return;
        _setMediaOpen(true);
        if (autoPlay) await _requestPlay();
      });

  Future<void> setSuspended(bool suspended) async {
    if (_suspended == suspended) return;
    // 同步拦截排队中的播放命令，实际操作仍按队列顺序执行。
    _suspended = suspended;
    if (!_playRequested) return;
    await _runSuspensionChange(() async {
      if (!_playRequested) return;
      if (suspended) {
        await _activeEngine.pause();
      } else if (!_suspended) {
        await _requestPlay();
      }
    });
  }

  // 路由与内核事件回调不会等待命令完成，失败时通过播放事件通知会话。
  Future<void> _runSuspensionChange(Future<void> Function() command) async {
    try {
      await _run(command);
    } catch (error, stackTrace) {
      if (_disposal == null) _events.add(PlayerError(error, stackTrace));
    }
  }

  Future<void> _requestPlay() async {
    _playRequested = true;
    if (_suspended) return;
    try {
      await _activeEngine.play();
    } catch (_) {
      _playRequested = false;
      rethrow;
    }
  }

  Future<void> play() => _run(_requestPlay);

  Future<void> pause() => _run(() {
        _playRequested = false;
        return _activeEngine.pause();
      });

  Future<void> stop() => _run(() {
        _setMediaOpen(false);
        return _activeEngine.stop();
      });

  Future<void> seek(Duration position) async {
    if (_disposal != null) return;
    final seeking = (
      seekRevision: _analysisSampling.seekRevision + 1,
      isSeeking: true,
    );
    _analysisSampling = seeking;
    try {
      await _run(() => _activeEngine.seek(position));
    } finally {
      // 连续拖动时，只有最后一次 seek 完成后才能恢复采样。
      if (_analysisSampling == seeking) {
        _analysisSampling = (seekRevision: seeking.seekRevision, isSeeking: false);
      }
    }
  }

  Future<void> setVolume(double volume) => _run(() => _activeEngine.setVolume(volume));

  Future<void> setRate(double rate) => _run(() => _activeEngine.setRate(rate));

  Future<Uint8List?> screenshot() => _run<Uint8List?>(() => _activeEngine.screenshot());

  Future<void> setUpscalePreset(UpscalePreset preset) => _run(() {
        if (!capabilities.supportsUpscalePreset(preset)) {
          throw UnsupportedError('当前播放器内核不支持此超分档位');
        }
        return _activeEngine.setUpscalePreset(preset);
      });

  Future<double?> readCacheSpeed() =>
      _readSample<PlaybackCacheSpeedReader, double>((reader) => reader.readCacheSpeed());

  Future<PlaybackDiagnostics?> readDiagnostics() async {
    if (!_mediaState.isReady) return null;
    return _readSample<PlaybackDiagnosticsReader, PlaybackDiagnostics>(
      (reader) => reader.readDiagnostics(),
    );
  }

  Future<VideoAnalysisFrame?> readAnalysisFrame() async {
    if (!_mediaState.isReady || isSeeking) return null;
    return _readSample<VideoAnalysisFrameReader, VideoAnalysisFrame>(
      (reader) => reader.readAnalysisFrame(),
      sampling: _analysisSampling,
    );
  }

  // 更换内核或媒体都会更新媒体版本。只有视频帧还需要校验 seek 版本。
  Future<T?> _readSample<R extends Object, T>(
    Future<T?> Function(R) read, {
    _AnalysisSampling? sampling,
  }) async {
    final Object? engine = _engine;
    if (_disposal != null || engine is! R) return null;
    final media = _mediaState;
    bool isCurrent() =>
        _disposal == null &&
        media == _mediaState &&
        (sampling == null || sampling == _analysisSampling);
    try {
      final result = await read(engine);
      return isCurrent() ? result : null;
    } catch (error, stackTrace) {
      if (sampling != null && isCurrent()) {
        reportError?.call('读取视频分析帧失败', error, stackTrace);
      }
      return null;
    }
  }

  void _setMediaOpen(bool open) {
    if (!open) _playRequested = false;
    _mediaState = (
      revision: _mediaState.revision + 1,
      isReady: open,
    );
    _mediaChanges.add(_mediaState);
  }

  Future<T?> _run<T>(Future<T> Function() command) async {
    try {
      if (_engineSubscription == null) await _initialization;
      return await _operations.run(command);
    } catch (_) {
      // 页面退出后，静默取消尚未执行的控制命令。
      if (_disposal == null) rethrow;
      return null;
    }
  }

  /// 准备失败时保留原内核。提交之后的清理或播放错误不再触发回滚。
  Future<bool> switchKernel(
    PlayerKernel target,
    PlayerSnapshot snapshot, {
    bool force = false,
    UpscalePreset upscalePreset = UpscalePreset.off,
    bool? hardwareDecoder,
  }) async =>
      await _run(() async {
        final current = _activeEngine;
        if (!force && target == current.kernel) return true;

        final decoder = hardwareDecoder ?? _hardwareDecoder;
        final hasSource = snapshot.source != null;
        PlayerEngine? next;
        try {
          if (hasSource) await current.pause();
          _ensureReady();
          next = engineFactory(target, adBlocker: adBlocker, hardwareDecoder: decoder);
          await _prepareEngine(next, snapshot, upscalePreset);
          _ensureReady();
        } catch (error, stackTrace) {
          await _cleanup(next?.dispose);
          if (_disposal != null) return false;
          reportError?.call('准备播放器内核失败', error, stackTrace);
          next = null;
        }

        if (next != null) {
          final previousSubscription = _engineSubscription;
          _engine = next;
          _hardwareDecoder = decoder;
          _subscribeToEngine(next);
          _setMediaOpen(hasSource);
          await _cleanup(previousSubscription?.cancel);
          await _cleanup(current.dispose);
        }
        if (_disposal == null && hasSource && snapshot.wasPlaying) {
          try {
            await _requestPlay();
          } catch (error, stackTrace) {
            if (_disposal == null) _events.add(PlayerError(error, stackTrace));
          }
        }
        return _disposal == null && next != null;
      }) ??
      false;

  Future<void> _prepareEngine(
    PlayerEngine next,
    PlayerSnapshot snapshot,
    UpscalePreset preset,
  ) async {
    await next.initialize();
    _ensureReady();
    // 创建底层实例前保存设置，供原生内核初始化时应用。
    await next.setUpscalePreset(
      next.capabilities.supportsUpscalePreset(preset) ? preset : UpscalePreset.off,
    );
    _ensureReady();
    await next.setVolume(snapshot.volume);
    _ensureReady();
    await next.setRate(snapshot.rate);
    final source = snapshot.source;
    if (source == null) return;
    _ensureReady();
    await next.createPlayer(source);
    _ensureReady();
    await next.open(startPosition: snapshot.position);
  }

  Future<void> _cleanup(Future<void> Function()? action) async {
    try {
      await action?.call();
    } catch (error, stackTrace) {
      reportError?.call('清理播放器资源失败', error, stackTrace);
    }
  }

  Future<void> dispose() => _disposal ??= _dispose();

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
    await _cleanup(_mediaChanges.close);
  }

  void _subscribeToEngine(PlayerEngine engine) {
    _engineSubscription = engine.events.listen((event) {
      if (_disposal != null || engine != _engine || _events.isClosed) return;
      if (event is PlayerCompleted || event is PlayerError) {
        _playRequested = false;
      } else if (event is PlayerPlayingChanged && event.playing && _suspended) {
        // 内核可能在暂停命令之后才真正起播。
        unawaited(_runSuspensionChange(() async {
          if (_suspended && engine == _engine) await engine.pause();
        }));
      }
      _events.add(event);
    });
  }

  void _ensureReady() {
    if (_engineSubscription == null || _disposal != null) {
      throw StateError('PlaybackCoordinator is not initialized');
    }
  }
}
