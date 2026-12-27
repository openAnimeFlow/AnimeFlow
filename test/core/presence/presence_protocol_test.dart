import 'dart:convert';

import 'package:anime_flow/core/presence/presence_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const protocol = PresenceProtocol();

  test('hello carries identity, optional auth and latest subject', () {
    final message = jsonDecode(
      protocol.hello(
        requestId: 'c-1',
        presenceId: 'p_1',
        visitorId: 'v_1',
        clientType: 'WINDOWS',
        appVersion: '2.8.1',
        subjectId: 42,
        credentials: const PresenceCredentials(
          scheme: 'Bearer',
          accessToken: 'token',
        ),
      ),
    ) as Map<String, dynamic>;

    expect(message['v'], 1);
    expect(message['type'], 'presence.hello');
    expect(message['requestId'], 'c-1');
    expect(message['seq'], 0);
    expect(message['data'], {
      'presenceId': 'p_1',
      'visitorId': 'v_1',
      'clientType': 'WINDOWS',
      'appVersion': '2.8.1',
      'subjectId': 42,
    });
    expect(message['auth'], {
      'scheme': 'Bearer',
      'accessToken': 'token',
    });
  });

  test('update contains only the watched subject snapshot', () {
    final message = jsonDecode(
      protocol.update(requestId: 'c-2', seq: 3, subjectId: null),
    ) as Map<String, dynamic>;

    expect(message['type'], 'presence.update');
    expect(message['seq'], 3);
    expect(message['data'], {'subjectId': null});
  });

  test('reauth supports clearing authentication', () {
    final message = jsonDecode(
      protocol.reauth(requestId: 'c-4', credentials: null),
    ) as Map<String, dynamic>;

    expect(message['type'], 'presence.reauth');
    expect(message.containsKey('auth'), isTrue);
    expect(message['auth'], isNull);
  });

  test('decodes ready, ack, pong, error and unknown messages', () {
    final ready = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.ready',
      'requestId': 'c-1',
      'data': {
        'connectionId': 'connection',
        'heartbeatIntervalMs': 60000,
        'offlineAfterMs': 150000,
        'leaseTtlMs': 180000,
        'maxFrameBytes': 8192,
      },
    }));
    expect(ready, isA<PresenceReady>());
    expect((ready as PresenceReady).heartbeatIntervalMs, 60000);

    final ack = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.ack',
      'requestId': 'c-2',
      'seq': 1,
      'data': {'leaseExpiresAt': 1000},
    }));
    expect((ack as PresenceAck).seq, 1);
    expect(ack.leaseExpiresAt, 1000);

    final emptyAck = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.ack',
      'requestId': 'c-2b',
      'data': <String, dynamic>{},
    }));
    expect((emptyAck as PresenceAck).leaseExpiresAt, isNull);

    final pong = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.pong',
      'requestId': 'c-3',
      'data': {'serverTime': 100, 'leaseExpiresAt': 1000},
    }));
    expect((pong as PresencePong).serverTime, 100);

    final error = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.error',
      'requestId': 'c-4',
      'data': {
        'code': 'PRESENCE_UNAUTHORIZED',
        'message': 'expired',
        'retryable': false,
      },
    }));
    expect((error as PresenceError).code, 'PRESENCE_UNAUTHORIZED');
    expect(error.retryable, isFalse);

    final unknown = protocol.decode(jsonEncode({
      'v': 1,
      'type': 'presence.future',
    }));
    expect((unknown as PresenceUnknownMessage).type, 'presence.future');
  });

  test('rejects unsupported versions and malformed payloads', () {
    expect(
      () => protocol.decode('{"v":2,"type":"presence.ready"}'),
      throwsFormatException,
    );
    expect(
      () => protocol.decode('[]'),
      throwsFormatException,
    );
    expect(
      () => protocol.decode(jsonEncode({
        'v': 1,
        'type': 'presence.error',
        'data': {'code': 4401, 'message': 'expired', 'retryable': false},
      })),
      throwsFormatException,
    );
  });
}
