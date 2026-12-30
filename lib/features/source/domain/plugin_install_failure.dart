/// 规则下载/更新失败的原因。
enum PluginInstallFailure {
  /// 规则要求的客户端版本高于当前客户端。
  requiresNewerClient,

  /// 规则内容不合法（JSON 格式错误、字段非法等）。
  invalidRule,
}

/// 规则下载/更新失败。
///
/// [failure] 供 UI 区分提示，[message] 是可读原因；
/// 网络类错误不会包装成本异常，仍按原异常向上抛。
class PluginInstallException implements Exception {
  const PluginInstallException(this.failure, this.message);

  final PluginInstallFailure failure;
  final String message;

  @override
  String toString() => message;
}
