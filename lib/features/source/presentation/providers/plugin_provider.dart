import 'package:anime_flow/features/source/presentation/providers/source_dependencies.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'plugin_provider.g.dart';

@riverpod
class PluginCatalog extends _$PluginCatalog {
  @override
  Future<List<PluginCatalogItem>> build() {
    final request = ref.watch(catalogRequestProvider)();
    ref.onDispose(request.cancel);
    return request.load();
  }

  Future<void> reload() async {
    if (!ref.mounted) return;
    // Let Riverpod cancel the previous build subscription as well as the HTTP
    // request, so an old response cannot overwrite the newly selected route.
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The provider's AsyncError is rendered by the catalog page.
    }
  }
}
