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

typedef PlaybackDiagnosticsMedia = ({
  int revision,
  bool isReady,
});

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
  bool _disposed = false;
  int _analysisRevision = 0;
  int _pendingSeeks = 0;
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
    if (_disposed) {
      return Future<void>.error(StateError('PlaybackCoordinator is disposed'));
    }
    return _initialization ??= (() async {
      final engine = engineFactory(kernel,
          adBlocker: adBlocker, hardwareDecoder: _hardwareDecoder);
      _engine = engine;
      await engine.initialize();
      if (_disposed) return;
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
        if (!_disposed) _setDiagnosticsMediaOpen(true);
      });

  Future<void> play() => _run(() => engine.play());
  Future<void> pause() => _run(() => engine.pause());
  Future<void> stop() => _run(() {
        _setDiagnosticsMediaOpen(false);
        return engine.stop();
      });
  Future<void> seek(Duration position) async {
    _analysisRevision++;
    _pendingSeeks++;
    try {
      await _run(() => engine.seek(position));
    } finally {
      _pendingSeeks--;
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
    final revision = _analysisRevision;
    if (_disposed ||
        !media.isReady ||
        _pendingSeeks != 0 ||
        current is! VideoAnalysisFrameReader) {
      return null;
    }
    try {
      final frame =
          await (current as VideoAnalysisFrameReader).readAnalysisFrame();
      if (_disposed ||
          media != _diagnosticsMedia ||
          revision != _analysisRevision ||
          !identical(current, _engine)) {
        return null;
      }
      return frame;
    } catch (error, stackTrace) {
      if (!_disposed &&
          media == _diagnosticsMedia &&
          revision == _analysisRevision) {
        reportError?.call('读取视频分析帧失败', error, stackTrace);
      }
      return null;
    }
  }

  Future<void> setUpscalePreset(UpscalePreset preset) => _run(() {
        if (!capabilities.supportsUpscalePreset(preset)) {
          throw UnsupportedError('当前播放器内核不支持此超分档位');
        }
        return engine.setUpscalePreset(preset);
      });

  /// 只在 UI 需要时读取，不向播放操作队列添加周期性任务。
  Future<double?> readCacheSpeed() async {
    final engine = _engine;
    if (_disposed || engine == null) return null;
    final speed = await engine.readCacheSpeed();
    return !_disposed && identical(engine, _engine) ? speed : null;
  }

  Future<PlaybackDiagnostics?> readDiagnostics() async {
    final engine = _engine;
    final media = _diagnosticsMedia;
    if (_disposed || !media.isReady || engine is! PlaybackDiagnosticsReader) {
      return null;
    }
    try {
      final diagnostics =
          await (engine as PlaybackDiagnosticsReader).readDiagnostics();
      return !_disposed && media == _diagnosticsMedia ? diagnostics : null;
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
      if (!_disposed) rethrow;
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
          if (_disposed) return false;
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
        if (!_disposed && source != null && snapshot.wasPlaying) {
          try {
            await engine.play();
          } catch (error, stackTrace) {
            if (!_disposed) _events.add(PlayerError(error, stackTrace));
          }
        }
        return !_disposed && next != null;
      }) ??
      false;

  Future<void> _cleanup(Future<void> Function()? action) async {
    try {
      await action?.call();
    } catch (error, stackTrace) {
      reportError?.call('清理播放器资源失败', error, stackTrace);
    }
  }

  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> _dispose() async {
    _disposed = true;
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
      if (_disposed || engine != _engine || _events.isClosed) return;
      _events.add(event);
    });
  }

  void _ensureReady() {
    if (_engineSubscription == null || _disposed) {
      throw StateError('PlaybackCoordinator is not initialized');
    }
  }
}
