import 'dart:convert';
import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/core/network/core/flow_response.dart';
import 'package:anime_flow/core/network/core/api_signature.dart';
import 'package:anime_flow/core/auth/models/flow_token.dart';
import 'package:anime_flow/core/auth/repository/token_repository.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:dio/dio.dart';

typedef RefreshFlowToken = Future<FlowToken> Function(
    {required String refreshToken});

class _RefreshState {
  Future<bool>? future;
  int generation = 0;
}

/// Refresh a Flow session once per request, sharing refreshes across Dio instances.
class FlowRefreshTokenInterceptor extends Interceptor {
  FlowRefreshTokenInterceptor(
    this._dio,
    this._flowTokenRepository, {
    required RefreshFlowToken refreshToken,
  }) : _refreshToken = refreshToken;

  static const skipKey = 'skipFlowTokenRefresh';
  static const _retriedKey = 'flowTokenRetried';
  static final _states = Expando<_RefreshState>();

  final Dio _dio;
  final TokenRepository<FlowToken> _flowTokenRepository;
  final RefreshFlowToken _refreshToken;

  static void Function()? onSessionExpired;
  static void Function()? onTokenRefreshed;
  static final Set<void Function()> _sessionExpiredListeners = {};
  static final Set<void Function()> _tokenRefreshedListeners = {};

  static void addSessionExpiredListener(void Function() listener) {
    _sessionExpiredListeners.add(listener);
  }

  static void removeSessionExpiredListener(void Function() listener) {
    _sessionExpiredListeners.remove(listener);
  }

  static void addTokenRefreshedListener(void Function() listener) {
    _tokenRefreshedListeners.add(listener);
  }

  static void removeTokenRefreshedListener(void Function() listener) {
    _tokenRefreshedListeners.remove(listener);
  }

  /// Prevent a refresh started before logout from restoring the old session.
  static void invalidatePendingRefresh(TokenRepository<FlowToken> repository) {
    final state = _states[repository];
    if (state != null) state.generation++;
  }

  @override
  Future<void> onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) async {
    await _decodeStreamError(response);
    if (_shouldSkip(response.requestOptions) ||
        !_isFlowAccessFailure(response.data) ||
        !_hasAuthorization(response.requestOptions)) {
      return handler.next(response);
    }
    try {
      if (!await _refreshTokenIfNeeded(response.requestOptions)) {
        return handler.next(response);
      }
      handler.resolve(await _retryRequest(response.requestOptions));
    } catch (error, stackTrace) {
      handler.reject(_asDioError(error, stackTrace, response.requestOptions));
    }
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (err.response != null) await _decodeStreamError(err.response!);
    if (err.response?.statusCode != 401 ||
        !_allowsFlowRefresh(err.response?.data) ||
        _shouldSkip(err.requestOptions) ||
        !_hasAuthorization(err.requestOptions)) {
      return handler.next(err);
    }
    try {
      if (!await _refreshTokenIfNeeded(err.requestOptions)) {
        return handler.next(err);
      }
      handler.resolve(await _retryRequest(err.requestOptions));
    } catch (error, stackTrace) {
      handler.next(_asDioError(error, stackTrace, err.requestOptions));
    }
  }

  // Streaming handshakes can still return ordinary JSON authentication errors.
  Future<void> _decodeStreamError(Response<dynamic> response) async {
    final body = response.data;
    if (body is! ResponseBody ||
        response.headers.value('content-type')?.contains('application/json') !=
            true) {
      return;
    }
    try {
      response.data = jsonDecode(await utf8.decoder.bind(body.stream).join());
    } catch (_) {
      response.data = null;
    }
  }

  DioException _asDioError(
          Object error, StackTrace stackTrace, RequestOptions options) =>
      error is DioException
          ? error
          : DioException(
              requestOptions: options, error: error, stackTrace: stackTrace);

  bool _shouldSkip(RequestOptions options) {
    if (options.extra[skipKey] == true || options.extra[_retriedKey] == true) {
      return true;
    }
    final path = options.path;
    return path.contains('/account/refresh') ||
        path.contains('/account/email/login') ||
        path.contains('/account/oauth/bangumi/login') ||
        path.contains('/account/logout') ||
        path.contains('/account/register');
  }

  bool _hasAuthorization(RequestOptions options) =>
      options.headers[Constants.authorization]?.toString().isNotEmpty == true;

  bool _allowsFlowRefresh(dynamic data) {
    final reason = data is Map ? data['authReason'] : null;
    return reason == 'access_token_expired';
  }

  bool _isFlowAccessFailure(dynamic data) =>
      _readBusinessCode(data) == 401 && _allowsFlowRefresh(data);

  int? _readBusinessCode(dynamic data) {
    if (data is! Map) return null;
    final code = data['code'];
    return code is int ? code : int.tryParse('$code');
  }

  Future<bool> _refreshTokenIfNeeded(RequestOptions options) {
    return _shareRefresh(
      expectedAuthorization:
          options.headers[Constants.authorization]?.toString(),
    );
  }

  /// Refresh the current session for transports without an HTTP request,
  /// such as the presence WebSocket.
  Future<bool> refreshCurrentSession({String? expectedAuthorization}) =>
      _shareRefresh(expectedAuthorization: expectedAuthorization);

  Future<bool> _shareRefresh({String? expectedAuthorization}) {
    final state = _states[_flowTokenRepository] ??= _RefreshState();
    // Publish the shared Future before the first asynchronous storage read.
    return state.future ??= _refreshSession(
      state,
      state.generation,
      expectedAuthorization: expectedAuthorization,
    ).whenComplete(() {
      state.future = null;
    });
  }

  Future<bool> _refreshSession(
    _RefreshState state,
    int generation, {
    String? expectedAuthorization,
  }) async {
    try {
      final oldToken = await _flowTokenRepository.getToken();
      if (oldToken == null || state.generation != generation) return false;
      // A late 401 may belong to the access token replaced by another request.
      if (expectedAuthorization != null &&
          expectedAuthorization !=
              '${oldToken.tokenType} ${oldToken.accessToken}') {
        return true;
      }
      if (oldToken.refreshToken.isEmpty) {
        await _clearSession(oldToken, state, generation);
        return false;
      }

      FlowToken newToken;
      try {
        newToken = await _refreshToken(refreshToken: oldToken.refreshToken);
      } on AnimeFlowApiException catch (error) {
        if (error.code == 401 && error.authReason == 'refresh_token_invalid') {
          await _clearSession(oldToken, state, generation);
          return false;
        }
        rethrow;
      }
      if (!await _isCurrent(oldToken, state, generation)) return false;
      await _flowTokenRepository.saveToken(newToken);
      _notifyTokenRefreshed();
      return true;
    } catch (error) {
      // Temporary refresh and storage failures preserve the current session.
      LiggLogger().w('处理 FlowToken 刷新失败 (${error.runtimeType})');
      return false;
    }
  }

  Future<void> _clearSession(
      FlowToken oldToken, _RefreshState state, int generation) async {
    if (!await _isCurrent(oldToken, state, generation)) return;
    await _flowTokenRepository.removeToken();
    _notifySessionExpired();
  }

  void _notifyTokenRefreshed() {
    onTokenRefreshed?.call();
    for (final listener in List.of(_tokenRefreshedListeners)) {
      listener();
    }
  }

  void _notifySessionExpired() {
    onSessionExpired?.call();
    for (final listener in List.of(_sessionExpiredListeners)) {
      listener();
    }
  }

  Future<bool> _isCurrent(
      FlowToken oldToken, _RefreshState state, int generation) async {
    final current = await _flowTokenRepository.getToken();
    return state.generation == generation &&
        current?.sessionId == oldToken.sessionId &&
        current?.refreshToken == oldToken.refreshToken;
  }

  Future<Response<dynamic>> _retryRequest(RequestOptions options) async {
    final token = await _flowTokenRepository.getToken();
    if (token == null) {
      throw DioException(requestOptions: options, message: '登录会话已结束');
    }
    final data = options.data;
    return _dio.fetch(options.copyWith(
      headers: {
        ...options.headers,
        if (options.headers.containsKey('X-Signature'))
          ...ApiSignature.headers(options.path),
        Constants.authorization: '${token.tokenType} ${token.accessToken}',
      },
      extra: {...options.extra, _retriedKey: true},
      data: data is FormData ? data.clone() : data,
    ));
  }
}
