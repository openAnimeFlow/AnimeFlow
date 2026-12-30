import 'dart:async';

import 'package:anime_flow/core/crawler/playback_reference.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';

/// 超时从实际开始解析时计算，排队等待时间不计入其中。
class VideoSourceResolveRequest {
  const VideoSourceResolveRequest({
    required this.episodeUrl,
    this.useLegacyParser = false,
    this.offset = 0,
    this.timeout = const Duration(seconds: 30),
    this.cancellation,
  });

  final String episodeUrl;
  final bool useLegacyParser;
  final int offset;
  final Duration timeout;
  final VideoSourceCancellation? cancellation;

  VideoSourceResolveRequest withCancellation(VideoSourceCancellation value) =>
      VideoSourceResolveRequest(
        episodeUrl: episodeUrl,
        useLegacyParser: useLegacyParser,
        offset: offset,
        timeout: timeout,
        cancellation: value,
      );
}

/// 请求级取消令牌，不依赖界面、Dio 或平台插件。
class VideoSourceCancellation {
  final _events = StreamController<void>.broadcast(sync: true);
  bool _cancelled = false;

  bool get isCancelled => _cancelled;
  Stream<void> get onCancel => _events.stream;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _events.add(null);
    unawaited(_events.close());
  }
}

abstract interface class IVideoSourceProvider {
  Future<VideoSource> resolve(VideoSourceResolveRequest request);
  void cancel();
  Future<void> dispose();
}

typedef VideoSourceProviderFactory = IVideoSourceProvider Function();

/// WebView 等外部解析能力向应用层提供的单次采集事件。
class VideoSourceCapture {
  const VideoSourceCapture({
    required this.url,
    required this.offset,
    this.method,
    this.responseBody,
  });

  final String url;
  final int offset;
  final String? method;
  final String? responseBody;
}

/// 一次解析会话所需的外部能力。
///
/// 应用层负责串行、淘汰、超时和释放顺序；实现层负责初始化、加载页面、
/// 保存嗅探到的播放列表并释放原生资源。
abstract interface class VideoSourceResolverSession {
  Future<void> initialize();
  Stream<VideoSourceCapture> get captures;
  Future<void> load(VideoSourceResolveRequest request);
  Future<VideoSource> materialize(VideoSourceCapture capture);
  Future<void> unload();
  Future<void> dispose();
}

typedef VideoSourceResolverSessionFactory = VideoSourceResolverSession Function();

/// 串行执行视频源解析，新请求会替代尚未完成的旧请求。
class VideoSourceResolver implements IVideoSourceProvider {
  VideoSourceResolver({
    this.resolvePlayback,
    required VideoSourceResolverSessionFactory sessionFactory,
  }) : _sessionFactory = sessionFactory;

  final Future<String> Function(PlaybackReference, Future<void> cancelled)? resolvePlayback;
  final VideoSourceResolverSessionFactory _sessionFactory;
  Future<void> _tail = Future<void>.value();
  _ResolveOperation? _active;
  VideoSourceResolverSession? _session;
  final _retirements = <Future<void>>{};
  Future<void>? _disposal;

  @override
  Future<VideoSource> resolve(VideoSourceResolveRequest request) {
    if (_disposal != null || request.cancellation?.isCancelled == true) {
      return Future.error(const VideoSourceCancelledException());
    }
    cancel();
    final operation = _active = _ResolveOperation(request);
    final work = _tail.then((_) => _run(operation));
    _tail = work.then<void>((_) {}, onError: (Object error) {});
    return operation.wait(work);
  }

  Future<VideoSource> _run(_ResolveOperation operation) async {
    VideoSourceResolverSession? session;
    StreamSubscription<VideoSourceCapture>? subscription;
    Completer<VideoSourceCapture>? captured;
    try {
      operation.check();
      operation.startTimeout();
      final request = operation.request;
      final reference = PlaybackReference.fromEpisodeUrl(request.episodeUrl);
      if (reference != null) {
        _releaseSession();
        final url = reference.directUrl ?? await _resolveApi(reference, operation);
        operation.check();
        return VideoSource(url: url, offset: request.offset, type: VideoSourceType.online);
      }
      session = _session;
      if (session == null) {
        session = _session = _sessionFactory();
        await operation.wait(session.initialize());
        operation.check();
      }

      final source = captured = Completer<VideoSourceCapture>();
      subscription = session.captures.listen(
        (event) {
          if (!source.isCompleted) source.complete(event);
        },
        onError: (Object error, StackTrace stack) {
          if (!source.isCompleted) source.completeError(error, stack);
        },
        onDone: () {
          if (!source.isCompleted) {
            source.completeError(const VideoSourceNotFoundException());
          }
        },
      );
      // 先监听再加载，原生事件可能在 load 返回前到达。
      final results = await operation.wait(Future.wait<Object?>(
        [session.load(operation.request), source.future],
        eagerError: true,
      ));
      final capture = results[1]! as VideoSourceCapture;
      final resolved = await operation.wait(session.materialize(capture));
      operation.check();
      await operation.wait(session.unload());
      operation.check();
      return resolved;
    } catch (_) {
      if (session != null) _releaseSession();
      rethrow;
    } finally {
      await subscription?.cancel();
      if (captured != null && !captured.isCompleted) {
        captured.completeError(const VideoSourceCancelledException());
      }
      operation.finish();
      if (identical(_active, operation)) _active = null;
    }
  }

  Future<String> _resolveApi(PlaybackReference reference, _ResolveOperation operation) {
    final resolve = resolvePlayback;
    if (resolve == null) throw const VideoSourceNotFoundException();
    return operation.wait(resolve(reference, operation._aborted.future));
  }

  void _releaseSession() {
    final session = _session;
    if (session == null) return;
    _session = null;
    final cleanup = Future<void>.sync(session.dispose).catchError(
      (Object error) {},
    );
    _retirements.add(cleanup);
    unawaited(cleanup.then((_) => _retirements.remove(cleanup)));
  }

  @override
  void cancel() => _active?.abort(const VideoSourceCancelledException());

  @override
  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> _dispose() async {
    cancel();
    await _tail;
    _releaseSession();
    await Future.wait(_retirements.toList());
  }
}

class _ResolveOperation {
  _ResolveOperation(this.request) {
    final cancellation = request.cancellation;
    if (cancellation != null) {
      _subscription =
          cancellation.onCancel.listen((_) => abort(const VideoSourceCancelledException()));
      if (cancellation.isCancelled) {
        abort(const VideoSourceCancelledException());
      }
    }
  }

  final VideoSourceResolveRequest request;
  final _aborted = Completer<void>();
  Exception? _error;
  Timer? _timer;
  StreamSubscription<void>? _subscription;

  void startTimeout() {
    _timer = Timer(
      request.timeout,
      () => abort(VideoSourceTimeoutException(request.timeout)),
    );
  }

  void check() {
    if (_error != null) throw _error!;
  }

  void abort(Exception error) {
    if (_error != null) return;
    _error = error;
    _aborted.complete();
  }

  Future<T> wait<T>(Future<T> work) => Future.any([
        work,
        _aborted.future.then<T>((_) => throw _error!),
      ]);

  void finish() {
    _timer?.cancel();
    unawaited(_subscription?.cancel());
  }
}
