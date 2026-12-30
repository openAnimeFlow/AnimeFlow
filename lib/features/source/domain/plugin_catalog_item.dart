import 'package:anime_flow/core/crawler/rule_api_level.dart';

class PluginCatalogItem {
  const PluginCatalogItem({
    required this.name,
    required this.path,
    required this.version,
    required this.icon,
    required this.updateTime,
    this.api,
  });

  final String name;
  final String path;
  final String version;
  final String? icon;
  final String? updateTime;

  /// 规则要求的客户端规则 API 级别。
  ///
  /// 目录未提供该字段时为 null，此时按兼容处理，真正的拦截在下载后由
  /// 安装用例依规则内容判断。
  final String? api;

  bool get requiresNewerClient => RuleApiLevel.requiresNewerClient(api);
}
