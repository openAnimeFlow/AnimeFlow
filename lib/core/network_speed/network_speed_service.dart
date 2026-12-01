/// 设备网络接口的实时上下行速率。
abstract interface class NetworkSpeedService {
  /// 按毫秒间隔采样，重复调用时替换上一次监听。
  Stream<NetworkSpeed> start({int interval = 1000});

  Future<void> stop();
}

class NetworkSpeed {
  /// 每秒接收和发送的字节数。
  final num download;
  final num upload;

  const NetworkSpeed({required this.download, required this.upload});
}
