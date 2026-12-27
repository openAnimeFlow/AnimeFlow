import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:anime_flow/core/logger/logger.dart';
import 'package:web_socket_channel/status.dart' as status;

import 'presence_protocol.dart';
import 'presence_socket.dart';

/// 管理在线状态 WebSocket 的连接、续约、鉴权同步、重连和显式下线。
class PresenceWebSocketSession {
  PresenceWebSocketSession({
    required this.visitorId,
    required this.presenceId,
    required this.clientType,
    required this.appVersion,
    required Future<PresenceCredentials?> Function() readCredentials,
    required Future<PresenceSocket> Function() connectSocket,
    required Future<bool> Function(PresenceCredentials? rejected)
        recoverUnauthorized,
  })  : _readCredentials = readCredentials,
        _connectSocket = connectSocket,
        _recoverUnauthorized = recoverUnauthorized;

  static const _protocol = PresenceProtocol();
  static const _helloTimeout = Duration(seconds: 10);
  static const _closeTimeout = Duration(seconds: 2);
  static const _rateLimitedDelay = Duration(seconds: 30);

  final String visitorId;
  final String presenceId;
  final String clientType;
  final String appVersion;
  final Future<PresenceCredentials?> Function() _readCredentials;
  final Future<PresenceSocket> Function() _connectSocket;
  final Future<bool> Function(PresenceCredentials? rejected)
      _recoverUnauthorized;

  bool _desiredOnline = false;
  bool _reconnectBlocked = false;
  int _generation = 0;
  int? _connectingGeneration;
  int _retryAttempt = 0;
  int _requestSequence = 0;
  int? _subjectId;
  final math.Random _random = math.Random();
  Timer? _retryTimer;
  _PresenceConnection? _connection;

  Future<void> start() => resume();

  Future<void> resume() async {
    final resuming = !_desiredOnline;
    _desiredOnline = true;
    if (resuming) {
      _reconnectBlocked = false;
      _retryAttempt = 0;
      _retryTimer?.cancel();
      _retryTimer = null;
    } else if (_reconnectBlocked) {
      return;
    }
    if (_connection != null ||
        _retryTimer != null ||
        _connectingGeneration == _generation) {
      return;
    }
    await _startConnection();
  }

  Future<void> suspend() async {
    _desiredOnline = false;
    _generation++;
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryAttempt = 0;
    final connection = _connection;
    _connection = null;
    if (connection == null) return;
    connection.cancelTimers();
    if (connection.ready) {
      try {
        connection.socket.send(
          _protocol.offline(requestId: _nextRequestId()),
        );
      } catch (error, stackTrace) {
        LiggLogger().w(
          '发送在线状态下线消息失败',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    await _closeSocket(
      connection.socket,
      status.normalClosure,
      'NORMAL_CLOSURE',
    );
    unawaited(connection.subscription?.cancel());
    connection.markClosed();
  }

  Future<void> stop() => suspend();

  /// 只在番剧切换或退出播放页时提交最新条目，不发送播放器内部状态。
  void updateSubject(int? subjectId) {
    if (subjectId != null && subjectId <= 0) return;
    if (_subjectId == subjectId) return;
    _subjectId = subjectId;
    final connection = _connection;
    if (connection != null && connection.ready) {
      _flushSubject(connection);
    }
  }

  /// 登录、登出或令牌刷新后同步在线连接使用的身份。
  Future<void> synchronizeAuthentication() async {
    if (!_desiredOnline) return;
    final connection = _connection;
    if (connection != null && connection.ready) {
      final next = await _readCredentials();
      if (!identical(_connection, connection) || !connection.ready) return;
      if (_sameCredentials(next, connection.credentials)) return;
      _sendReauth(connection, next);
      return;
    }
    if (connection != null || _connectingGeneration == _generation) return;
    _reconnectBlocked = false;
    _retryAttempt = 0;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _startConnection();
  }

  Future<void> _startConnection() async {
    if (!_desiredOnline || _reconnectBlocked || _connection != null) return;
    final generation = ++_generation;
    _connectingGeneration = generation;
    try {
      final credentials = await _readCredentials();
      if (!_isCurrent(generation)) return;
      final socket = await _connectSocket();
      if (!_isCurrent(generation)) {
        await _closeSocket(socket, status.normalClosure, 'NORMAL_CLOSURE');
        return;
      }
      final helloSubjectId = _subjectId;
      final connection =
          _PresenceConnection(socket, credentials, helloSubjectId);
      _connection = connection;
      _connectingGeneration = null;
      connection.subscription = socket.messages.listen(
        (message) => _handleMessage(connection, message),
        onError: (Object error, StackTrace stackTrace) {
          LiggLogger().w(
            '在线状态连接异常',
            error: error,
            stackTrace: stackTrace,
          );
          unawaited(_retire(connection, cancelSubscription: false));
        },
        onDone: () => _handleDone(connection),
        cancelOnError: true,
      );
      connection.helloRequestId = _nextRequestId();
      if (!_send(
        connection,
        _protocol.hello(
          requestId: connection.helloRequestId!,
          presenceId: presenceId,
          visitorId: visitorId,
          clientType: clientType,
          appVersion: appVersion,
          subjectId: helloSubjectId,
          credentials: credentials,
        ),
      )) {
        return;
      }
      connection.helloTimeout = Timer(
        _helloTimeout,
        () => unawaited(_retire(connection)),
      );
    } catch (error, stackTrace) {
      if (_connectingGeneration == generation) {
        _connectingGeneration = null;
      }
      if (!_isCurrent(generation)) return;
      LiggLogger().w(
        '在线状态连接失败',
        error: error,
        stackTrace: stackTrace,
      );
      _scheduleRetry();
    }
  }

  bool _isCurrent(int generation) =>
      _desiredOnline && generation == _generation;

  void _handleMessage(_PresenceConnection connection, Object? raw) {
    if (!identical(_connection, connection)) return;
    _touch(connection);
    if (raw is! String) {
      LiggLogger().w('在线状态服务返回了非文本帧');
      unawaited(_retire(connection, forcedCloseCode: 4400));
      return;
    }
    final PresenceServerMessage message;
    try {
      message = _protocol.decode(raw);
    } catch (error, stackTrace) {
      LiggLogger().w(
        '解析在线状态消息失败',
        error: error,
        stackTrace: stackTrace,
      );
      unawaited(_retire(connection, forcedCloseCode: 4400));
      return;
    }
    switch (message) {
      case PresenceReady():
        if (connection.ready ||
            message.requestId != connection.helloRequestId) {
          unawaited(_retire(connection, forcedCloseCode: 4400));
          return;
        }
        _markReady(connection, message);
        _flushSubject(connection);
        unawaited(_syncAuthenticationAfterReady(connection));
      case PresenceAck():
        break;
      case PresencePong():
        break;
      case PresenceError():
        LiggLogger().w(
          '在线状态服务错误 ${message.code}: ${message.message}',
        );
      case PresenceUnknownMessage():
        // v1 允许服务端在不升级版本时追加新的下行消息类型。
        break;
    }
  }

  void _markReady(
    _PresenceConnection connection,
    PresenceReady message,
  ) {
    connection.ready = true;
    connection.maxFrameBytes = message.maxFrameBytes;
    connection.helloTimeout?.cancel();
    connection.helloTimeout = null;
    _retryAttempt = 0;
    connection.heartbeatTimer = Timer.periodic(
      Duration(milliseconds: message.heartbeatIntervalMs),
      (_) {
        if (!identical(_connection, connection) || !connection.ready) return;
        _send(
          connection,
          _protocol.ping(requestId: _nextRequestId()),
        );
      },
    );
    connection.offlineAfter = Duration(milliseconds: message.offlineAfterMs);
    _touch(connection);
  }

  void _touch(_PresenceConnection connection) {
    final timeout = connection.offlineAfter;
    if (!connection.ready || timeout == null) return;
    connection.livenessTimer?.cancel();
    connection.livenessTimer = Timer(
      timeout,
      () => unawaited(_retire(connection)),
    );
  }

  Future<void> _syncAuthenticationAfterReady(
    _PresenceConnection connection,
  ) async {
    final next = await _readCredentials();
    if (!identical(_connection, connection) || !connection.ready) return;
    if (_sameCredentials(next, connection.credentials)) return;
    _sendReauth(connection, next);
  }

  bool _sameCredentials(
    PresenceCredentials? left,
    PresenceCredentials? right,
  ) {
    if (left == null || right == null) return left == right;
    return left.sameAs(right);
  }

  void _sendReauth(
    _PresenceConnection connection,
    PresenceCredentials? credentials,
  ) {
    if (!_send(
      connection,
      _protocol.reauth(
        requestId: _nextRequestId(),
        credentials: credentials,
      ),
    )) {
      return;
    }
    connection.credentials = credentials;
  }

  void _flushSubject(_PresenceConnection connection) {
    if (!connection.ready || connection.sentSubjectId == _subjectId) return;
    final seq = connection.nextSeq;
    final payload = _protocol.update(
      requestId: _nextRequestId(),
      seq: seq,
      subjectId: _subjectId,
    );
    final bytes = utf8.encode(payload).length;
    final maxFrameBytes = connection.maxFrameBytes;
    if (maxFrameBytes != null && bytes > maxFrameBytes) {
      LiggLogger().w(
        '在线状态更新帧过大 ($bytes > $maxFrameBytes)，已跳过',
      );
      return;
    }
    if (!_send(connection, payload)) return;
    connection.nextSeq++;
    connection.sentSubjectId = _subjectId;
  }

  bool _send(_PresenceConnection connection, String payload) {
    try {
      connection.socket.send(payload);
      return true;
    } catch (error, stackTrace) {
      LiggLogger().w(
        '发送在线状态消息失败',
        error: error,
        stackTrace: stackTrace,
      );
      unawaited(_retire(connection));
      return false;
    }
  }

  void _handleDone(_PresenceConnection connection) {
    if (!identical(_connection, connection)) {
      connection.markClosed();
      return;
    }
    unawaited(_retire(connection, cancelSubscription: false));
  }

  Future<void> _retire(
    _PresenceConnection connection, {
    int? forcedCloseCode,
    bool cancelSubscription = true,
  }) async {
    if (!identical(_connection, connection)) return;
    _connection = null;
    _generation++;
    connection.cancelTimers();
    final closeCode = connection.socket.closeCode ?? forcedCloseCode;
    final closeReason = connection.socket.closeReason;
    if (cancelSubscription) {
      unawaited(connection.subscription?.cancel());
    }
    await _closeSocket(
      connection.socket,
      forcedCloseCode,
      forcedCloseCode == null ? null : 'PRESENCE_PROTOCOL_ERROR',
    );
    connection.markClosed();
    if (!_desiredOnline || _reconnectBlocked) return;
    if (closeCode == 4409 || closeCode == 4400) {
      _reconnectBlocked = true;
      LiggLogger().w(
        '在线状态连接停止重连: code=$closeCode'
        '${closeReason == null ? '' : ', reason=$closeReason'}',
      );
      return;
    }
    var recovered = false;
    if (closeCode == 4401) {
      final retiredGeneration = _generation;
      try {
        recovered = await _recoverUnauthorized(connection.credentials);
      } catch (error, stackTrace) {
        LiggLogger().w(
          '在线状态令牌刷新失败',
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (!_desiredOnline ||
          _reconnectBlocked ||
          _generation != retiredGeneration) {
        return;
      }
    }
    _scheduleRetry(
      delay: closeCode == 4429 || (closeCode == 4401 && !recovered)
          ? _rateLimitedDelay
          : null,
    );
  }

  void _scheduleRetry({Duration? delay}) {
    if (!_desiredOnline || _reconnectBlocked) return;
    if (_retryTimer != null || _connection != null) return;
    if (_connectingGeneration == _generation) return;
    _retryAttempt++;
    final fallback = switch (_retryAttempt) {
      1 => const Duration(seconds: 1),
      2 => const Duration(seconds: 2),
      3 => const Duration(seconds: 4),
      4 => const Duration(seconds: 8),
      5 => const Duration(seconds: 16),
      _ => const Duration(seconds: 30),
    };
    _retryTimer = Timer(delay ?? _jitter(fallback), () {
      _retryTimer = null;
      unawaited(_startConnection());
    });
  }

  /// 在半个周期到完整周期之间随机取延迟，保留退避上界并打散同时重连。
  Duration _jitter(Duration maximum) {
    final halfMillis = maximum.inMilliseconds ~/ 2;
    return Duration(
      milliseconds: halfMillis + _random.nextInt(halfMillis + 1),
    );
  }

  String _nextRequestId() => 'c-${++_requestSequence}';

  Future<void> _closeSocket(
    PresenceSocket socket,
    int? code,
    String? reason,
  ) async {
    try {
      await socket.close(code, reason).timeout(_closeTimeout);
    } catch (error, stackTrace) {
      LiggLogger().w(
        '关闭在线状态连接失败',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

class _PresenceConnection {
  _PresenceConnection(this.socket, this.credentials, this.sentSubjectId);

  final PresenceSocket socket;
  PresenceCredentials? credentials;
  StreamSubscription<Object?>? subscription;
  Timer? helloTimeout;
  Timer? heartbeatTimer;
  Timer? livenessTimer;
  String? helloRequestId;
  int nextSeq = 1;
  int? sentSubjectId;
  int? maxFrameBytes;
  bool ready = false;
  Duration? offlineAfter;

  void cancelTimers() {
    helloTimeout?.cancel();
    heartbeatTimer?.cancel();
    livenessTimer?.cancel();
    helloTimeout = null;
    heartbeatTimer = null;
    livenessTimer = null;
  }

  void markClosed() {
    cancelTimers();
  }
}
