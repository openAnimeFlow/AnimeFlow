import 'dart:async';
import 'dart:io';

import 'package:anime_flow/core/auth/repository/flow_token_storage.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/network/api_path.dart';
import 'package:anime_flow/core/network/core/dio_factory.dart';
import 'package:anime_flow/core/network/flow/flow_endpoint_pool.dart';
import 'package:anime_flow/core/network/interceptors/flow_refresh_token_interceptor.dart';
import 'package:anime_flow/core/presence/playback_presence_registry.dart';
import 'package:anime_flow/core/presence/presence_protocol.dart';
import 'package:anime_flow/core/presence/presence_web_socket_session.dart';
import 'package:anime_flow/core/presence/presence_web_socket_transport.dart';
import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/core/settings/storage_key.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

/// 应用级在线状态服务，将前台生命周期和登录身份同步到 WebSocket 会话。
class PresenceService with WidgetsBindingObserver {
  PresenceService._() {
    _authenticationChanged = _handleAuthenticationChanged;
  }

  static final PresenceService instance = PresenceService._();
  static const Uuid _uuid = Uuid();

  String? get presenceId => _presenceId;

  late final void Function() _authenticationChanged;

  void _handleAuthenticationChanged() {
    final session = _session;
    if (session != null) {
      unawaited(session.synchronizeAuthentication());
    }
  }

  String? _visitorId;
  String? _presenceId;
  String? _appVersion;
  int? _subjectId;
  final PlaybackPresenceRegistry _playbackPresence = PlaybackPresenceRegistry();
  PresenceWebSocketSession? _session;
  bool _started = false;

  Future<void> start({required String appVersion}) async {
    if (_started) return;
    _started = true;
    _appVersion = appVersion;
    _visitorId = await _getOrCreateId(StorageKey.visitorId, 'v');
    _presenceId = await _getOrCreateId(StorageKey.presenceId, 'p');
    if (!_started) return;

    final transport = PresenceWebSocketTransport(
      pool: FlowEndpointPool.instance,
      baseUri: Uri.parse(DioFactory.animeFlowDio.options.baseUrl),
      path: AnimeFlowApi.presenceWebSocket,
    );
    final session = PresenceWebSocketSession(
      visitorId: _visitorId!,
      presenceId: _presenceId!,
      clientType: Platform.operatingSystem.toUpperCase(),
      appVersion: _appVersion!,
      readCredentials: _readCredentials,
      connectSocket: transport.connect,
      recoverUnauthorized: (rejected) => DioFactory.refreshFlowSession(
        expectedAuthorization: rejected == null
            ? null
            : '${rejected.scheme} ${rejected.accessToken}',
      ),
    )..updateSubject(_subjectId);
    _session = session;
    WidgetsBinding.instance.addObserver(this);
    FlowRefreshTokenInterceptor.addTokenRefreshedListener(
      _authenticationChanged,
    );
    FlowRefreshTokenInterceptor.addSessionExpiredListener(
      _authenticationChanged,
    );
    await session.start();
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    FlowRefreshTokenInterceptor.removeTokenRefreshedListener(
      _authenticationChanged,
    );
    FlowRefreshTokenInterceptor.removeSessionExpiredListener(
      _authenticationChanged,
    );
    final session = _session;
    _session = null;
    await session?.stop();
  }

  /// 登录、登出或令牌刷新后立即同步在线连接使用的身份。
  Future<void> synchronizeAuthentication() async {
    if (!_started) return;
    await _session?.synchronizeAuthentication();
  }

  /// 更新指定播放会话正在观看的条目。
  void setPlaybackSubject(Object owner, int subjectId) {
    _playbackPresence.update(owner, subjectId);
    _synchronizePlaybackSubject();
  }

  /// 移除指定播放会话；仍有下层播放页时恢复其条目。
  void clearPlaybackSubject(Object owner) {
    _playbackPresence.clear(owner);
    _synchronizePlaybackSubject();
  }

  void _synchronizePlaybackSubject() {
    final subjectId = _playbackPresence.currentSubjectId;
    if (_subjectId == subjectId) return;
    _subjectId = subjectId;
    _session?.updateSubject(subjectId);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final session = _session;
    if (!_started || session == null) return;
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(session.resume());
      case AppLifecycleState.inactive:
        // 桌面窗口失焦不代表用户离开，保持当前连接。
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        unawaited(session.suspend());
    }
  }

  Future<PresenceCredentials?> _readCredentials() async {
    try {
      final token = await FlowTokenStorage.instance.getToken();
      if (token == null) return null;
      return PresenceCredentials(
        scheme: token.tokenType,
        accessToken: token.accessToken,
      );
    } catch (error, stackTrace) {
      LiggLogger().w(
        '读取在线状态登录凭证失败',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<String> _getOrCreateId(String key, String prefix) async {
    final existing = AppSettings.getSetting<String>(key);
    if (existing is String && existing.isNotEmpty) return existing;
    final value = '${prefix}_${_uuid.v4()}';
    await AppSettings.setSetting(key, value);
    return value;
  }
}
