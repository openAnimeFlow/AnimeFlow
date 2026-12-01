import 'dart:ffi';
import 'dart:io';

import 'polling_network_speed_service.dart';

typedef _VisitInterface = Void Function(Uint64, Uint64, Uint64);

final class WindowsNetworkSpeedService extends PollingNetworkSpeedService {
  static final _read = DynamicLibrary.executable().lookupFunction<
          Uint32 Function(Pointer<NativeFunction<_VisitInterface>>),
          int Function(Pointer<NativeFunction<_VisitInterface>>)>(
      'AnimeFlowVisitNetworkInterfaces');

  @override
  TrafficSample readSample() {
    final interfaces = <int, TrafficCounters>{};
    final visitor = NativeCallable<_VisitInterface>.isolateLocal(
      (int luid, int received, int sent) {
        interfaces[luid] = (rxBytes: received, txBytes: sent);
      },
    );
    try {
      final status = _read(visitor.nativeFunction);
      if (status != 0) throw OSError('GetIfTable2 failed', status);
      return (interfaces: interfaces, elapsedMs: elapsedMs);
    } finally {
      visitor.close();
    }
  }
}
