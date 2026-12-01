import 'dart:ffi';
import 'dart:io';

import 'package:anime_flow/core/network_speed/platform/android_network_speed_service.dart';
import 'package:anime_flow/core/network_speed/platform/ios_network_speed_service.dart';
import 'package:anime_flow/core/network_speed/platform/linux_network_speed_service.dart';
import 'package:anime_flow/core/network_speed/platform/darwin_network.g.dart'
    as native;
import 'package:anime_flow/core/network_speed/platform/macos_network_speed_service.dart';
import 'package:anime_flow/core/network_speed/platform/polling_network_speed_service.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('实时网速', () {
    testWidgets('按实际时间计算速率，计数器回退或采样恢复时不会产生尖峰', (tester) async {
      var sample = (rxBytes: 1000, txBytes: 500, elapsedMs: 0);
      final service = AndroidNetworkSpeedService(
          readSample: () => (
                interfaces: {
                  'device': (rxBytes: sample.rxBytes, txBytes: sample.txBytes)
                },
                elapsedMs: sample.elapsedMs,
              ));
      final rates = <(num, num)>[];
      final errors = <Object>[];
      service.start().listen(
            (s) => rates.add((s.download, s.upload)),
            onError: errors.add,
          );
      await tester.pump();
      sample = (rxBytes: 1600, txBytes: 100, elapsedMs: 2000);
      await tester.pump(const Duration(seconds: 1));
      expect(rates.single, (300, 0));

      sample = (rxBytes: -1, txBytes: -1, elapsedMs: 3000);
      await tester.pump(const Duration(seconds: 1));
      expect(errors.single, isA<UnsupportedError>());
      sample = (rxBytes: 100000, txBytes: 50000, elapsedMs: 4000);
      await tester.pump(const Duration(seconds: 1));
      sample = (rxBytes: 100000, txBytes: 50200, elapsedMs: 5000);
      await tester.pump(const Duration(seconds: 1));
      expect(rates, [(300, 0), (0, 200)]);
      await service.stop();
    });

    test('Linux 汇总非回环接口的 64 位收发字节', () async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/dev');
      await file.writeAsString('''
Inter-| Receive | Transmit
 face | bytes packets errs drop fifo frame compressed multicast | bytes packets errs drop fifo colls carrier compressed
   lo: 99 0 0 0 0 0 0 0 99 0 0 0 0 0 0 0
 eth0: 4294967297 2 0 0 0 0 0 0 30 1 0 0 0 0 0 0
 wlan0: 10 1 0 0 0 0 0 0 40 1 0 0 0 0 0 0
''');
      final sample =
          await LinuxNetworkSpeedService(deviceStats: file).readSample();
      expect(sample.interfaces, {
        'eth0': (rxBytes: 4294967297, txBytes: 30),
        'wlan0': (rxBytes: 10, txBytes: 40),
      });
    });

    testWidgets('接口移除或带历史计数重新加入时只计算连续接口', (tester) async {
      var time = 0;
      var interfaces = {
        'wifi': (rxBytes: 100, txBytes: 50),
        'vpn': (rxBytes: 9000, txBytes: 4000)
      };
      final service = AndroidNetworkSpeedService(
          readSample: () => (interfaces: interfaces, elapsedMs: time));
      final rates = <(num, num)>[];
      service.start().listen((s) => rates.add((s.download, s.upload)));
      await tester.pump();
      time += 2000;
      interfaces = {'wifi': (rxBytes: 200, txBytes: 70)};
      await tester.pump(const Duration(seconds: 1));
      time += 2000;
      interfaces = {
        'wifi': (rxBytes: 300, txBytes: 90),
        'vpn': (rxBytes: 1 << 30, txBytes: 1 << 30)
      };
      await tester.pump(const Duration(seconds: 1));
      time += 2000;
      interfaces = {'vpn': (rxBytes: (1 << 30) + 80, txBytes: (1 << 30) + 20)};
      await tester.pump(const Duration(seconds: 1));
      expect(rates, [(50, 10), (50, 10), (40, 10)]);
      await service.stop();
    });

    testWidgets('Darwin 接口跨过 4 GiB 时仍返回正确增量', (tester) async {
      final arena = Arena();
      addTearDown(arena.releaseAll);
      final api = _DarwinFixture(arena<Int>());
      final mac = MacOSNetworkSpeedService(api: api);
      final ios = IOSNetworkSpeedService(api: api);
      expect(mac.readSample().interfaces.keys, [1]);
      expect(ios.readSample().interfaces.keys, [1, 2]);
      var time = 0;
      final service = _TimedDarwinService(mac, () => time);
      final rates = <num>[];
      service.start().listen((s) => rates.add(s.download));
      await tester.pump();
      api.received = 0x100000020;
      time = 1000;
      await tester.pump(const Duration(seconds: 1));
      expect(rates.single, 48);
      await service.stop();
    });

    test('在 Darwin 系统上直接读取接口统计', () {
      final service = Platform.isMacOS
          ? MacOSNetworkSpeedService()
          : IOSNetworkSpeedService();
      final counters = service.readSample().interfaces.values;
      expect(counters.every((c) => c.rxBytes >= 0 && c.txBytes >= 0), isTrue);
    }, skip: !Platform.isMacOS && !Platform.isIOS);
  });
}

final class _TimedDarwinService extends PollingNetworkSpeedService {
  _TimedDarwinService(this.service, this.clock);
  final MacOSNetworkSpeedService service;
  final int Function() clock;
  @override
  TrafficSample readSample() =>
      (interfaces: service.readSample().interfaces, elapsedMs: clock());
}

class _DarwinFixture implements native.DarwinNetwork {
  _DarwinFixture(this.errno);
  final Pointer<Int> errno;
  int received = 0xfffffff0;

  @override
  Pointer<Int> errnoAddress() => errno;

  @override
  int sysctl(Pointer<Int> mib, int count, Pointer<Void> buffer,
      Pointer<Size> length, Pointer<Void> newValue, int newLength) {
    expectSync([for (var i = 0; i < count; i++) mib[i]],
        [native.CTL_NET, native.PF_ROUTE, 0, 0, native.NET_RT_IFLIST2, 0]);
    final size = sizeOf<native.if_msghdr2>();
    length.value = size * 3;
    if (buffer == nullptr) return 0;
    for (var i = 0; i < 3; i++) {
      final header = buffer.cast<native.if_msghdr2>()[i];
      header.ifm_msglen = size;
      header.ifm_version = native.RTM_VERSION;
      header.ifm_type = native.RTM_IFINFO2;
      header.ifm_flags = [native.IFF_UP, 0, native.IFF_LOOPBACK][i];
      header.ifm_index = i + 1;
      header.ifm_data.ifi_ibytes = received;
      header.ifm_data.ifi_obytes = 20;
    }
    return 0;
  }
}
