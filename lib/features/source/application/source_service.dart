import 'package:anime_flow/core/crawler/rule_api_level.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';
import 'package:anime_flow/features/source/domain/plugin_install_failure.dart';
import 'package:anime_flow/features/source/domain/source_store.dart';
import 'package:anime_flow/features/source/application/rule_installer.dart';

/// T 是爬虫运行时配置，排序与兼容性判断只读取规则元数据。
class SourceService<T extends Object> {
  const SourceService(this._store);

  final SourceStore<T> _store;

  void Function() onChanged(void Function() listener) => _store.onChanged(listener);

  Future<List<T>> getSources() async {
    final configs = await _store.loadConfigs();
    final storedOrder = await _store.loadOrder();
    final ordered = _applyOrder(configs, storedOrder);
    final normalizedOrder = ordered.map((config) => _store.info(config).name).toList();

    if (!_sameOrder(storedOrder, normalizedOrder)) {
      await _store.saveOrder(normalizedOrder);
    }
    return ordered;
  }

  Future<List<SourceInfo>> listSources() async {
    final configs = await getSources();
    return configs.map(_store.info).toList();
  }

  Future<T?> getSource(String name) {
    return _store.loadConfig(name);
  }

  Future<String> exportPlugin(String name) => _store.exportPlugin(name);

  Future<void> saveSource(
    T config, {
    String? originalName,
  }) async {
    final name = _store.info(config).name;
    final storedOrder = await _store.loadOrder();
    final oldIndex = originalName == null ? -1 : storedOrder.indexOf(originalName);
    if (originalName != null && originalName != name) {
      await _store.deleteConfig(originalName);
    }
    await _store.saveConfig(config);

    final names = [...storedOrder]..remove(originalName);
    names.remove(name);
    final insertIndex = oldIndex >= 0 && oldIndex <= names.length ? oldIndex : names.length;
    names.insert(insertIndex, name);
    final orderedSources = await getSources();
    final availableNames = orderedSources.map((source) => _store.info(source).name).toSet();
    await _store.saveOrder(
      [
        ...names.where(availableNames.contains),
        ...orderedSources
            .map((source) => _store.info(source).name)
            .where((name) => !names.contains(name)),
      ],
    );
  }

  Future<RuleAction?> installRule(PluginCatalogItem item) async {
    final local = _store.loadConfigSync(item.name);
    final action = ruleAction(item, local == null ? null : _store.info(local).version);
    if (action != RuleAction.download && action != RuleAction.update) return null;
    await installPlugin(item);
    return action;
  }

  Future<void> installPlugin(PluginCatalogItem item) async {
    final data = await _store.fetchRule(item.path);
    _ensureCompatible(_store.info(data));
    // 目录版本号是这次下载的权威版本，覆盖规则文件里自带的值。
    await saveSource(_store.withVersion(data, item.version));
  }

  void _ensureCompatible(SourceInfo info) {
    final compatibility = RuleApiLevel.check(info.api);
    if (compatibility != RuleCompatibility.compatible) {
      throw PluginInstallException(
        compatibility == RuleCompatibility.requiresNewerClient
            ? PluginInstallFailure.requiresNewerClient
            : PluginInstallFailure.invalidRule,
        RuleApiLevel.describe(info.api, ruleName: info.name),
      );
    }
  }

  Future<bool> hasInstalledRules() async => (await _store.loadConfigs()).isNotEmpty;

  Future<void> deleteSource(String name) async {
    await _store.deleteConfig(name);
    final order = await _store.loadOrder();
    order.removeWhere((item) => item == name);
    await _store.saveOrder(order);
  }

  Future<void> reorderSources(int oldIndex, int newIndex) async {
    final sources = await getSources();
    if (oldIndex < 0 || oldIndex >= sources.length) return;
    if (newIndex < 0 || newIndex >= sources.length) return;

    final names = sources.map((source) => _store.info(source).name).toList();
    final item = names.removeAt(oldIndex);
    names.insert(newIndex, item);
    await _store.saveOrder(names);
  }

  List<T> _applyOrder(
    List<T> configs,
    List<String> storedOrder,
  ) {
    final configsByName = {
      for (final config in configs) _store.info(config).name: config,
    };
    final result = <T>[];
    final addedNames = <String>{};

    for (final name in storedOrder) {
      final config = configsByName[name];
      if (config != null && addedNames.add(name)) {
        result.add(config);
      }
    }
    for (final config in configs) {
      if (addedNames.add(_store.info(config).name)) {
        result.add(config);
      }
    }
    return result;
  }

  bool _sameOrder(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }
}
