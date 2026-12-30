import 'package:anime_flow/features/source/domain/source_store.dart';
import 'package:anime_flow/features/source/presentation/providers/source_dependencies.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'source_configs_provider.g.dart';

@riverpod
class SourceConfigs extends _$SourceConfigs {
  @override
  Future<List<SourceInfo>> build() async {
    final service = ref.watch(sourceServiceProvider);

    final unsubscribe = service.onChanged(() {
      Future<void>.microtask(() {
        if (ref.mounted) ref.invalidateSelf();
      });
    });
    ref.onDispose(unsubscribe);

    return service.listSources();
  }

  void reorder(int oldIndex, int newIndex) {
    final current = state.value;
    if (current == null) return;
    if (oldIndex < 0 || oldIndex >= current.length) return;
    if (newIndex < 0 || newIndex >= current.length) return;
    if (oldIndex == newIndex) return;

    final reordered = [...current];
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);
    state = AsyncData(reordered);
  }
}
