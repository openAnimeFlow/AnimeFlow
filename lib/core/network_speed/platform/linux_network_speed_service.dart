import 'dart:io';

import 'polling_network_speed_service.dart';

final class LinuxNetworkSpeedService extends PollingNetworkSpeedService {
  LinuxNetworkSpeedService({File? deviceStats})
      : _deviceStats = deviceStats ?? File('/proc/net/dev');

  final File _deviceStats;
  static final _whitespace = RegExp(r'\s+');

  @override
  Future<TrafficSample> readSample() async {
    final lines = await _deviceStats.readAsLines();
    if (lines.length < 2) {
      throw const FormatException('Missing /proc/net/dev headers');
    }
    final interfaces = <String, TrafficCounters>{};
    for (final line in lines.skip(2)) {
      if (line.trim().isEmpty) continue;
      final separator = line.lastIndexOf(':');
      if (separator < 0) throw FormatException('Invalid interface row', line);
      final name = line.substring(0, separator).trim();
      if (name == 'lo' || name == 'lo0') continue;
      final columns = line.substring(separator + 1).trim().split(_whitespace);
      if (columns.length < 16) {
        throw FormatException('Missing interface counters', line);
      }
      interfaces[name] =
          (rxBytes: int.parse(columns[0]), txBytes: int.parse(columns[8]));
    }
    return (interfaces: interfaces, elapsedMs: elapsedMs);
  }
}
