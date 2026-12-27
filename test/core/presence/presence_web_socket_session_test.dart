import 'dart:async';
import 'dart:convert';

import 'package:anime_flow/core/presence/presence_protocol.dart';
import 'package:anime_flow/core/presence/presence_socket.dart';
import 'package:anime_flow/core/presence/presence_web_socket_session.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_socket_channel/status.dart' as status;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sends hello, deduplicated subject updates and explicit offline', () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();

      final socket = harness.sockets.single;
      final hello = socket.sent.single;
      expect(hello['type'], 'presence.hello');
      expect(hello['data']['subjectId'], isNull);
      socket.emit(_ready(hello['requestId'] as String));
      clock.flushMicrotasks();

      session
        ..updateSubject(10)
        ..updateSubject(10)
        ..updateSubject(20)
        ..updateSubject(null);

      final updates = socket.sent
          .where((message) => message['type'] == 'presence.update')
          .toList();
      expect(updates.map((message) => message['seq']), [1, 2, 3]);
      expect(
        updates.map((message) => message['data']['subjectId']),
        [10, 20, null],
      );

      var stopped = false;
      unawaited(session.suspend().then((_) => stopped = true));
      clock.flushMicrotasks();
      expect(socket.sent.last['type'], 'presence.offline');
      unawaited(socket.remoteClose(status.normalClosure));
      clock.flushMicrotasks();
      expect(stopped, isTrue);
      clock.elapse(const Duration(minutes: 2));
      expect(harness.sockets, hasLength(1));
    });
  });

  test('hello keeps the latest subject and pre-ready updates wait for ready',
      () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session()..updateSubject(7);
      unawaited(session.start());
      clock.flushMicrotasks();

      final socket = harness.sockets.single;
      final hello = socket.sent.single;
      expect(hello['data']['subjectId'], 7);
      session.updateSubject(8);
      expect(socket.sent, hasLength(1));

      socket.emit(_ready(hello['requestId'] as String));
      clock.flushMicrotasks();
      final update = socket.sent.last;
      expect(update['type'], 'presence.update');
      expect(update['seq'], 1);
      expect(update['data']['subjectId'], 8);
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });

  test('ready controls ping period and silent connection recovery', () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final first = harness.sockets.single;
      first.emit(
        _ready(
          first.sent.single['requestId'] as String,
          heartbeatMs: 30000,
          offlineAfterMs: 90000,
        ),
      );
      clock.flushMicrotasks();

      clock.elapse(const Duration(seconds: 30));
      expect(
        first.sent.where((message) => message['type'] == 'presence.ping'),
        hasLength(1),
      );
      clock.elapse(const Duration(seconds: 60));
      clock.flushMicrotasks();
      expect(first.localClosed, isTrue);
      clock.elapse(const Duration(seconds: 1));
      clock.flushMicrotasks();
      expect(harness.sockets, hasLength(2));
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });

  test('unexpected disconnect reconnects with latest subject without offline',
      () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final first = harness.sockets.single;
      first.emit(_ready(first.sent.single['requestId'] as String));
      clock.flushMicrotasks();
      session.updateSubject(12);

      unawaited(
        first.remoteClose(status.goingAway, 'PRESENCE_SERVER_SHUTDOWN'),
      );
      clock.flushMicrotasks();
      expect(
        first.sent.where((message) => message['type'] == 'presence.offline'),
        isEmpty,
      );
      clock.elapse(const Duration(seconds: 1));
      clock.flushMicrotasks();

      expect(harness.sockets, hasLength(2));
      final secondHello = harness.sockets.last.sent.single;
      expect(secondHello['type'], 'presence.hello');
      expect(secondHello['data']['subjectId'], 12);
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });

  test('local close is bounded when the peer never completes shutdown', () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final socket = harness.sockets.single;
      socket.emit(_ready(socket.sent.single['requestId'] as String));
      clock.flushMicrotasks();

      final closeGate = Completer<void>();
      socket.closeGate = closeGate;
      var suspended = false;
      unawaited(session.suspend().then((_) => suspended = true));
      clock.flushMicrotasks();
      expect(socket.localClosed, isTrue);
      expect(suspended, isFalse);

      clock.elapse(const Duration(seconds: 2));
      clock.flushMicrotasks();
      expect(suspended, isTrue);
      expect(harness.sockets, hasLength(1));

      closeGate.complete();
      clock.flushMicrotasks();
    });
  });

  test('replaced connection 4409 stops automatic reconnects', () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final socket = harness.sockets.single;
      socket.emit(_ready(socket.sent.single['requestId'] as String));
      clock.flushMicrotasks();

      unawaited(socket.remoteClose(4409, 'PRESENCE_REPLACED'));
      clock.flushMicrotasks();
      unawaited(session.resume());
      clock.elapse(const Duration(minutes: 2));
      clock.flushMicrotasks();
      expect(harness.sockets, hasLength(1));
    });
  });

  test('unauthorized connection refreshes credentials before reconnecting', () {
    fakeAsync((clock) {
      final credentials = _Credentials(
        const PresenceCredentials(scheme: 'Bearer', accessToken: 'old'),
      );
      final harness = _Harness(
        credentials: credentials,
        recoverUnauthorized: (_) async {
          credentials.value = const PresenceCredentials(
            scheme: 'Bearer',
            accessToken: 'new',
          );
          return true;
        },
      );
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final first = harness.sockets.single;
      first.emit(_ready(first.sent.single['requestId'] as String));
      clock.flushMicrotasks();

      unawaited(first.remoteClose(4401, 'PRESENCE_UNAUTHORIZED'));
      clock.flushMicrotasks();
      expect(harness.refreshCalls, 1);
      clock.elapse(const Duration(seconds: 1));
      clock.flushMicrotasks();

      expect(harness.sockets, hasLength(2));
      expect(
        harness.sockets.last.sent.single['auth']['accessToken'],
        'new',
      );
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });

  test('failed unauthorized recovery backs off before retrying', () {
    fakeAsync((clock) {
      final harness = _Harness(
        recoverUnauthorized: (_) async => false,
      );
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final first = harness.sockets.single;
      first.emit(_ready(first.sent.single['requestId'] as String));
      clock.flushMicrotasks();

      unawaited(first.remoteClose(4401, 'PRESENCE_UNAUTHORIZED'));
      clock.flushMicrotasks();
      clock.elapse(const Duration(seconds: 1));
      clock.flushMicrotasks();
      expect(harness.sockets, hasLength(1));

      clock.elapse(const Duration(seconds: 29));
      clock.flushMicrotasks();
      expect(harness.sockets, hasLength(2));
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });

  test('authentication changes use reauth while connection stays online', () {
    fakeAsync((clock) {
      final harness = _Harness();
      final session = harness.session();
      unawaited(session.start());
      clock.flushMicrotasks();
      final socket = harness.sockets.single;
      socket.emit(_ready(socket.sent.single['requestId'] as String));
      clock.flushMicrotasks();

      harness.credentials.value = null;
      unawaited(session.synchronizeAuthentication());
      clock.flushMicrotasks();
      harness.credentials.value = const PresenceCredentials(
        scheme: 'Bearer',
        accessToken: 'next',
      );
      unawaited(session.synchronizeAuthentication());
      clock.flushMicrotasks();

      final reauth = socket.sent
          .where((message) => message['type'] == 'presence.reauth')
          .toList();
      expect(reauth, hasLength(2));
      expect(reauth.first['auth'], isNull);
      expect(reauth.last['auth']['accessToken'], 'next');
      unawaited(session.suspend());
      clock.flushMicrotasks();
    });
  });
}

String _ready(
  String requestId, {
  int heartbeatMs = 60000,
  int offlineAfterMs = 150000,
}) =>
    jsonEncode({
      'v': 1,
      'type': 'presence.ready',
      'requestId': requestId,
      'data': {
        'connectionId': 'connection',
        'heartbeatIntervalMs': heartbeatMs,
        'offlineAfterMs': offlineAfterMs,
        'leaseTtlMs': 180000,
        'maxFrameBytes': 8192,
      },
    });

class _Credentials {
  _Credentials(this.value);

  PresenceCredentials? value;
}

class _Harness {
  _Harness({
    _Credentials? credentials,
    Future<bool> Function(PresenceCredentials? rejected)? recoverUnauthorized,
  })  : credentials = credentials ??
            _Credentials(
              const PresenceCredentials(
                scheme: 'Bearer',
                accessToken: 'initial',
              ),
            ),
        _recoverUnauthorized = recoverUnauthorized;

  final _Credentials credentials;
  final Future<bool> Function(PresenceCredentials? rejected)?
      _recoverUnauthorized;
  final sockets = <_FakePresenceSocket>[];
  int refreshCalls = 0;

  PresenceWebSocketSession session() => PresenceWebSocketSession(
        visitorId: 'v_1',
        presenceId: 'p_1',
        clientType: 'WINDOWS',
        appVersion: '2.8.1',
        readCredentials: () async => credentials.value,
        connectSocket: () async {
          final socket = _FakePresenceSocket();
          sockets.add(socket);
          return socket;
        },
        recoverUnauthorized: (rejected) async {
          refreshCalls++;
          final recover = _recoverUnauthorized;
          if (recover == null) return false;
          return recover(rejected);
        },
      );
}

class _FakePresenceSocket implements PresenceSocket {
  final _controller = StreamController<Object?>(sync: true);
  final List<Map<String, dynamic>> sent = [];
  Completer<void>? closeGate;

  @override
  int? closeCode;

  @override
  String? closeReason;

  bool localClosed = false;

  @override
  Stream<Object?> get messages => _controller.stream;

  @override
  void send(String message) {
    sent.add(jsonDecode(message) as Map<String, dynamic>);
  }

  void emit(String message) => _controller.add(message);

  Future<void> remoteClose(int code, [String? reason]) async {
    closeCode = code;
    closeReason = reason;
    if (!_controller.isClosed) unawaited(_controller.close());
  }

  @override
  Future<void> close([int? code, String? reason]) async {
    localClosed = true;
    closeCode ??= code;
    closeReason ??= reason;
    await closeGate?.future;
    if (!_controller.isClosed) unawaited(_controller.close());
  }
}
