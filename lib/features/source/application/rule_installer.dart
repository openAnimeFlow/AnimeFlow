import 'package:anime_flow/core/utils/version_compare.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';

enum RuleAction { download, update, installed, incompatible }

RuleAction ruleAction(PluginCatalogItem item, String? localVersion) {
  if (item.requiresNewerClient) return RuleAction.incompatible;
  if (localVersion == null) return RuleAction.download;
  return compareVersionNumbers(item.version, localVersion) > 0
      ? RuleAction.update
      : RuleAction.installed;
}
