import 'android_traffic_stats.g.dart';
import 'polling_network_speed_service.dart';

final class AndroidNetworkSpeedService extends PollingNetworkSpeedService {
  AndroidNetworkSpeedService({TrafficSample Function()? readSample})
      : _readSample = readSample ?? _readSystemSample;

  final TrafficSample Function() _readSample;

  static TrafficSample _readSystemSample() => (
        interfaces: {
          'device': (
            rxBytes: TrafficStats.totalRxBytes,
            txBytes: TrafficStats.totalTxBytes
          )
        },
        elapsedMs: SystemClock.elapsedRealtime(),
      );

  @override
  TrafficSample readSample() => _readSample();
}
