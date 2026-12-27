import 'dart:convert';

/// 在线状态 WebSocket v1 的纯协议编解码。
class PresenceProtocol {
  const PresenceProtocol();

  static const version = 1;

  String hello({
    required String requestId,
    required String presenceId,
    required String visitorId,
    required String clientType,
    required String? appVersion,
    required int? subjectId,
    required PresenceCredentials? credentials,
  }) {
    return jsonEncode({
      'v': version,
      'type': 'presence.hello',
      'requestId': requestId,
      'seq': 0,
      'data': {
        'presenceId': presenceId,
        'visitorId': visitorId,
        'clientType': clientType,
        if (appVersion != null) 'appVersion': appVersion,
        'subjectId': subjectId,
      },
      if (credentials != null) 'auth': credentials.toJson(),
    });
  }

  String update({
    required String requestId,
    required int seq,
    required int? subjectId,
  }) {
    return jsonEncode({
      'v': version,
      'type': 'presence.update',
      'requestId': requestId,
      'seq': seq,
      'data': {'subjectId': subjectId},
    });
  }

  String ping({required String requestId}) {
    return jsonEncode({
      'v': version,
      'type': 'presence.ping',
      'requestId': requestId,
    });
  }

  String reauth({
    required String requestId,
    required PresenceCredentials? credentials,
  }) {
    return jsonEncode({
      'v': version,
      'type': 'presence.reauth',
      'requestId': requestId,
      'auth': credentials?.toJson(),
    });
  }

  String offline({required String requestId}) {
    return jsonEncode({
      'v': version,
      'type': 'presence.offline',
      'requestId': requestId,
    });
  }

  PresenceServerMessage decode(String payload) {
    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('在线状态消息必须是 JSON 对象');
    }
    final version = decoded['v'];
    if (version is! int || version != PresenceProtocol.version) {
      throw const FormatException('不支持的在线状态协议版本');
    }
    final type = decoded['type'];
    if (type is! String || type.isEmpty) {
      throw const FormatException('在线状态消息缺少类型');
    }
    final requestId = _optionalString(decoded, 'requestId');
    switch (type) {
      case 'presence.ready':
        final data = _requiredObject(decoded, 'data');
        return PresenceReady(
          requestId: requestId,
          connectionId: _requiredString(data, 'connectionId'),
          heartbeatIntervalMs:
              _requiredPositiveInt(data, 'heartbeatIntervalMs'),
          offlineAfterMs: _requiredPositiveInt(data, 'offlineAfterMs'),
          leaseTtlMs: _requiredPositiveInt(data, 'leaseTtlMs'),
          maxFrameBytes: _requiredPositiveInt(data, 'maxFrameBytes'),
        );
      case 'presence.ack':
        final data = _requiredObject(decoded, 'data');
        return PresenceAck(
          requestId: requestId,
          seq: _optionalNonNegativeInt(decoded, 'seq'),
          leaseExpiresAt: _optionalPositiveInt(data, 'leaseExpiresAt'),
        );
      case 'presence.pong':
        final data = _requiredObject(decoded, 'data');
        return PresencePong(
          requestId: requestId,
          serverTime: _requiredPositiveInt(data, 'serverTime'),
          leaseExpiresAt: _requiredPositiveInt(data, 'leaseExpiresAt'),
        );
      case 'presence.error':
        final data = _requiredObject(decoded, 'data');
        return PresenceError(
          requestId: requestId,
          code: _requiredString(data, 'code'),
          message: _requiredString(data, 'message', allowEmpty: true),
          retryable: _requiredBool(data, 'retryable'),
        );
      default:
        return PresenceUnknownMessage(requestId: requestId, type: type);
    }
  }

  static Map<String, dynamic> _requiredObject(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = source[field];
    if (value is! Map<String, dynamic>) {
      throw FormatException('在线状态消息字段 $field 必须是对象');
    }
    return value;
  }

  static String _requiredString(
    Map<String, dynamic> source,
    String field, {
    bool allowEmpty = false,
  }) {
    final value = source[field];
    if (value is! String || (!allowEmpty && value.isEmpty)) {
      throw FormatException('在线状态消息字段 $field 无效');
    }
    return value;
  }

  static String? _optionalString(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = source[field];
    if (value == null) return null;
    if (value is! String) {
      throw FormatException('在线状态消息字段 $field 无效');
    }
    return value;
  }

  static int _requiredInt(Map<String, dynamic> source, String field) {
    final value = source[field];
    if (value is! int) {
      throw FormatException('在线状态消息字段 $field 无效');
    }
    return value;
  }

  static int _requiredPositiveInt(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = _requiredInt(source, field);
    if (value <= 0) {
      throw FormatException('在线状态消息字段 $field 必须为正整数');
    }
    return value;
  }

  static int? _optionalNonNegativeInt(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = source[field];
    if (value == null) return null;
    if (value is! int || value < 0) {
      throw FormatException('在线状态消息字段 $field 无效');
    }
    return value;
  }

  static int? _optionalPositiveInt(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = source[field];
    if (value == null) return null;
    if (value is! int || value <= 0) {
      throw FormatException('在线状态消息字段 $field 必须为正整数');
    }
    return value;
  }

  static bool _requiredBool(
    Map<String, dynamic> source,
    String field,
  ) {
    final value = source[field];
    if (value is! bool) {
      throw FormatException('在线状态消息字段 $field 无效');
    }
    return value;
  }
}

class PresenceCredentials {
  const PresenceCredentials({
    required this.scheme,
    required this.accessToken,
  });

  final String scheme;
  final String accessToken;

  Map<String, dynamic> toJson() => {
        'scheme': scheme,
        'accessToken': accessToken,
      };

  bool sameAs(PresenceCredentials? other) =>
      other != null &&
      scheme == other.scheme &&
      accessToken == other.accessToken;
}

sealed class PresenceServerMessage {
  const PresenceServerMessage({required this.requestId});

  final String? requestId;
}

final class PresenceReady extends PresenceServerMessage {
  const PresenceReady({
    required super.requestId,
    required this.connectionId,
    required this.heartbeatIntervalMs,
    required this.offlineAfterMs,
    required this.leaseTtlMs,
    required this.maxFrameBytes,
  });

  final String connectionId;
  final int heartbeatIntervalMs;
  final int offlineAfterMs;
  final int leaseTtlMs;
  final int maxFrameBytes;
}

final class PresenceAck extends PresenceServerMessage {
  const PresenceAck({
    required super.requestId,
    required this.seq,
    required this.leaseExpiresAt,
  });

  final int? seq;
  final int? leaseExpiresAt;
}

final class PresencePong extends PresenceServerMessage {
  const PresencePong({
    required super.requestId,
    required this.serverTime,
    required this.leaseExpiresAt,
  });

  final int serverTime;
  final int leaseExpiresAt;
}

final class PresenceError extends PresenceServerMessage {
  const PresenceError({
    required super.requestId,
    required this.code,
    required this.message,
    required this.retryable,
  });

  final String code;
  final String message;
  final bool retryable;
}

final class PresenceUnknownMessage extends PresenceServerMessage {
  const PresenceUnknownMessage({
    required super.requestId,
    required this.type,
  });

  final String type;
}
