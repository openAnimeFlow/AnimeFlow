import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';

typedef SourceInfo = ({String name, String version, String api, String iconUrl});

abstract interface class SourceStore<T extends Object> {
  SourceInfo info(T config);
  T withVersion(T config, String version);
  void Function() onChanged(void Function() listener);
  Future<List<T>> loadConfigs();
  Future<T?> loadConfig(String name);
  T? loadConfigSync(String name);
  Future<void> saveConfig(T config);
  Future<void> deleteConfig(String name);
  Future<List<String>> loadOrder();
  Future<void> saveOrder(List<String> names);
  Future<String> exportPlugin(String name);
  Future<T> fetchRule(String pluginPath);
}

abstract interface class CatalogRequest {
  Future<List<PluginCatalogItem>> load();
  void cancel();
}

abstract interface class RulesMirrorStore {
  RulesMirror get current;
  Future<void> save(RulesMirror mirror);
}
