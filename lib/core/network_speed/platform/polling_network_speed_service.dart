import 'dart:async';
import 'dart:math' as math;

import '../network_speed_service.dart';

typedef TrafficCounters = ({int rxBytes, int txBytes});
typedef TrafficSample = ({
  Map<Object, TrafficCounters> interfaces,
  int elapsedMs
});

abstract base class PollingNetworkSpeedService implements NetworkSpeedService {
  final _clock = Stopwatch()..start();
  int get elapsedMs => _clock.elapsedMilliseconds;

  FutureOr<TrafficSample> readSample();

  StreamController<NetworkSpeed>? _controller;
  Timer? _timer;

  @override
  Stream<NetworkSpeed> start({int interval = 1000}) {
    if (interval <= 0) throw ArgumentError.value(interval, 'interval');
    unawaited(stop());
    final controller = StreamController<NetworkSpeed>.broadcast();
    _controller = controller;
    TrafficSample? previous;

    var reading = false;
    Future<void> sample() async {
      if (reading || controller.isClosed) return;
      reading = true;
      try {
        final current = await readSample();
        if (controller.isClosed) return;
        if (current.interfaces.values
            .any((c) => c.rxBytes < 0 || c.txBytes < 0)) {
          throw UnsupportedError('Network traffic counters are unavailable');
        }
        final last = previous;
        previous = current;
        if (last == null) return;
        final elapsedMs = current.elapsedMs - last.elapsedMs;
        if (elapsedMs <= 0) {
          previous = last;
          return;
        }
        var received = 0;
        var sent = 0;
        for (final entry in current.interfaces.entries) {
          final before = last.interfaces[entry.key];
          if (before == null) continue;
          received += math.max(0, entry.value.rxBytes - before.rxBytes);
          sent += math.max(0, entry.value.txBytes - before.txBytes);
        }
        controller.add(NetworkSpeed(
          download: received * 1000 ~/ elapsedMs,
          upload: sent * 1000 ~/ elapsedMs,
        ));
      } catch (error, stack) {
        previous = null;
        if (!controller.isClosed) controller.addError(error, stack);
      } finally {
        reading = false;
      }
    }

    // 让订阅方先接入，首次读取计数器失败时也能收到错误。
    scheduleMicrotask(() {
      if (controller.isClosed) return;
      unawaited(sample());
      _timer =
          Timer.periodic(Duration(milliseconds: interval), (_) => sample());
    });
    return controller.stream;
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    final controller = _controller;
    _controller = null;
    await controller?.close();
  }
}
