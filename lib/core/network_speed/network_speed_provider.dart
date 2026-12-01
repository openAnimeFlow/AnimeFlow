import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network_speed_service.dart';
import 'platform/android_network_speed_service.dart';
import 'platform/ios_network_speed_service.dart';
import 'platform/linux_network_speed_service.dart';
import 'platform/macos_network_speed_service.dart';
import 'platform/windows_network_speed_service.dart';

/// 用于依赖注入：每次调用都创建一个独立实例。
final networkSpeedServiceFactoryProvider =
    Provider<NetworkSpeedService Function()>(
  (ref) => _createNetworkSpeedService,
);

NetworkSpeedService _createNetworkSpeedService() {
  if (kIsWeb) throw UnsupportedError('Network speed monitoring on web');
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => AndroidNetworkSpeedService(),
    TargetPlatform.iOS => IOSNetworkSpeedService(),
    TargetPlatform.macOS => MacOSNetworkSpeedService(),
    TargetPlatform.windows => WindowsNetworkSpeedService(),
    TargetPlatform.linux => LinuxNetworkSpeedService(),
    TargetPlatform.fuchsia =>
      throw UnsupportedError('Network speed monitoring on Fuchsia'),
  };
}

/// Riverpod 托管 start/stop 生命周期。
/// - 首次 watch 时自动 start
/// - autoDispose 时自动 stop
final networkSpeedStreamProvider =
    StreamProvider.autoDispose.family<NetworkSpeed, int>(
  (ref, intervalMs) {
    final service = ref.read(networkSpeedServiceFactoryProvider)();
    final stream = service.start(interval: intervalMs);
    ref.onDispose(() {
      unawaited(service.stop());
    });
    return stream;
  },
);
