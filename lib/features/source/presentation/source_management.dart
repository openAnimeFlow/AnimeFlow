import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';
import 'package:anime_flow/features/source/presentation/providers/plugin_provider.dart';
import 'package:anime_flow/features/source/presentation/providers/source_configs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 设置页使用的规则摘要和排序操作，隐藏目录请求和本地订阅的生命周期。
final sourceManagementProvider = Provider.autoDispose((ref) {
  final configs = ref.watch(sourceConfigsProvider);
  final plugins = ref.watch(pluginCatalogProvider).asData?.value ?? const <PluginCatalogItem>[];
  return (
    configs: configs,
    catalog: {for (final item in plugins) item.name: item},
    reorder: ref.read(sourceConfigsProvider.notifier).reorder,
    refresh: () => ref.invalidate(sourceConfigsProvider),
  );
});
