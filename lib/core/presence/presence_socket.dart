/// 在线状态状态机依赖的最小 WebSocket 能力边界。
abstract interface class PresenceSocket {
  Stream<Object?> get messages;

  int? get closeCode;

  String? get closeReason;

  void send(String message);

  /// 关闭连接；实现必须保证半开连接不会无限阻塞资源释放。
  Future<void> close([int? code, String? reason]);
}
