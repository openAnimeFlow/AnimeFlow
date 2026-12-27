import 'dart:async';
import 'dart:io';

import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/network/flow/flow_connection_connector.dart';
import 'package:anime_flow/core/network/flow/flow_endpoint_pool.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

import 'presence_socket.dart';

/// 复用 Flow 优选 IP、DoH 回退和系统代理建立在线状态连接。
class PresenceWebSocketTransport {
  PresenceWebSocketTransport({
    required this.pool,
    required this.baseUri,
    required this.path,
    this.connectTimeout = const Duration(seconds: 8),
  });

  final FlowEndpointPool pool;
  final Uri baseUri;
  final String path;
  final Duration connectTimeout;

  /// WebSocket 协议层心跳，用于及时关闭没有对端响应的半开连接。
  static const _pingInterval = Duration(seconds: 30);

  Uri get _webSocketUri {
    final scheme = switch (baseUri.scheme) {
      'https' => 'wss',
      'http' => 'ws',
      _ => throw StateError('在线状态不支持 ${baseUri.scheme} 协议'),
    };
    return baseUri.replace(
      scheme: scheme,
      path: path,
      query: null,
      fragment: null,
    );
  }

  Future<PresenceSocket> connect() async {
    final webSocketUri = _webSocketUri;
    final startedAt = DateTime.now();
    LiggLogger().d('WS: --> GET $webSocketUri');
    final generation = pool.networkGeneration;
    final connector = FlowConnectionConnector(
      endpoint: pool.endpoint,
      addresses: List.of(pool.preferredAddresses),
      isAddressAvailable: pool.isAddressAvailable,
      hostResolver: pool.dohResolver.resolve,
      onAddressFailure: (address) =>
          pool.reportConnectionFailure(address, generation),
    );
    final client = connector.createClient()..connectionTimeout = connectTimeout;
    final context = FlowConnectionContext(budget: connectTimeout);
    try {
      final connected = await runZoned(
        () async {
          final pending = IOWebSocketChannel.connect(
            webSocketUri,
            customClient: client,
            connectTimeout: connectTimeout,
            pingInterval: _pingInterval,
          );
          await pending.ready.timeout(connectTimeout);
          return pending;
        },
        zoneValues: {FlowConnectionContext.zoneKey: context},
      );
      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
      LiggLogger().d('WS: <-- 101 GET $webSocketUri ${elapsed}ms');
      return _IoPresenceSocket(connected, client);
    } catch (error) {
      context.cancel();
      client.close(force: true);
      if (_isConnectionFailure(error) &&
          webSocketUri.host == pool.endpoint.host) {
        pool.requestRevalidation();
      }
      rethrow;
    }
  }

  static bool _isConnectionFailure(Object error) {
    if (error is WebSocketChannelException && error.inner != null) {
      return _isConnectionFailure(error.inner!);
    }
    return error is SocketException ||
        error is HandshakeException ||
        error is TimeoutException;
  }
}

class _IoPresenceSocket implements PresenceSocket {
  _IoPresenceSocket(this._channel, this._client);

  static const _closeTimeout = Duration(seconds: 2);

  final IOWebSocketChannel _channel;
  final HttpClient _client;
  bool _closed = false;

  @override
  Stream<Object?> get messages => _channel.stream;

  @override
  int? get closeCode => _channel.closeCode;

  @override
  String? get closeReason => _channel.closeReason;

  @override
  void send(String message) {
    if (_closed) throw StateError('在线状态连接已关闭');
    _channel.sink.add(message);
  }

  @override
  Future<void> close([int? code, String? reason]) async {
    if (_closed) return;
    _closed = true;
    try {
      await _channel.sink.close(code, reason).timeout(_closeTimeout);
    } catch (_) {
      // 连接可能已由远端关闭，此时仍需释放底层 HttpClient。
    } finally {
      _client.close(force: true);
    }
  }
}
