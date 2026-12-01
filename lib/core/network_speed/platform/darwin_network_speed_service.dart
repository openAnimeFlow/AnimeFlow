import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'darwin_network.g.dart' as native;
import 'polling_network_speed_service.dart';

base class DarwinNetworkSpeedService extends PollingNetworkSpeedService {
  DarwinNetworkSpeedService({required this.onlyUp, native.DarwinNetwork? api})
      : _api = api ?? native.DarwinNetwork(DynamicLibrary.process());

  final bool onlyUp;
  final native.DarwinNetwork _api;

  @override
  TrafficSample readSample() => using((arena) {
        final mib = arena<Int>(6);
        mib[0] = native.CTL_NET;
        mib[1] = native.PF_ROUTE;
        mib[4] = native.NET_RT_IFLIST2;
        final length = arena<Size>();
        final errno = _api.errnoAddress();
        for (var attempt = 0;; attempt++) {
          if (_api.sysctl(mib, 6, nullptr, length, nullptr, 0) != 0) {
            throw OSError('sysctl NET_RT_IFLIST2 size', errno.value);
          }
          final capacity = length.value;
          if (capacity == 0) {
            return (interfaces: <int, TrafficCounters>{}, elapsedMs: elapsedMs);
          }
          final buffer = arena<Uint8>(capacity);
          if (_api.sysctl(mib, 6, buffer.cast(), length, nullptr, 0) == 0) {
            if (length.value > capacity) {
              throw const FormatException('Invalid routing table size');
            }
            return (
              interfaces: _readInterfaces(buffer, length.value),
              elapsedMs: elapsedMs
            );
          }
          // 网卡列表可能在两次 sysctl 之间增长，重新查询缓冲区大小。
          final code = errno.value;
          if (attempt != 0 || code != native.ENOMEM) {
            throw OSError('sysctl NET_RT_IFLIST2', code);
          }
        }
      });

  Map<int, TrafficCounters> _readInterfaces(Pointer<Uint8> buffer, int length) {
    final interfaces = <int, TrafficCounters>{};
    var offset = 0;
    while (offset < length) {
      // 路由消息共用前四个字节：长度、版本、消息类型。
      final remaining = length - offset;
      if (remaining < 4) {
        throw const FormatException('Truncated routing message');
      }
      final header = (buffer + offset).cast<native.if_msghdr2>().ref;
      final size = header.ifm_msglen;
      if (size < 4 || size > remaining) {
        throw const FormatException('Invalid routing message length');
      }
      offset += size;
      if (header.ifm_version != native.RTM_VERSION ||
          header.ifm_type != native.RTM_IFINFO2) {
        continue;
      }
      if (size < sizeOf<native.if_msghdr2>()) {
        throw const FormatException('Truncated interface statistics');
      }
      if ((header.ifm_flags & native.IFF_LOOPBACK) != 0 ||
          (onlyUp && (header.ifm_flags & native.IFF_UP) == 0)) {
        continue;
      }
      interfaces[header.ifm_index] = (
        rxBytes: header.ifm_data.ifi_ibytes,
        txBytes: header.ifm_data.ifi_obytes,
      );
    }
    return interfaces;
  }
}
