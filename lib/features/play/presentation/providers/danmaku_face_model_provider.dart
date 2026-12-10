import 'package:anime_flow/core/logger/app_log.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final danmakuFaceModelStoreProvider = Provider<DanmakuFaceModelStore>(
  (ref) => throw StateError(
      'The face model store must be supplied by playback composition'),
);

final danmakuFaceModelProvider =
    AsyncNotifierProvider<DanmakuFaceModelController, DanmakuFaceModelState>(
  DanmakuFaceModelController.new,
  retry: (_, __) => null,
);

final danmakuFaceModelReleaseProvider = FutureProvider.autoDispose
    .family<List<DanmakuFaceModelRelease>, DanmakuFaceModelRoute>(
  (ref, route) =>
      ref.watch(danmakuFaceModelStoreProvider).fetchRelease(route: route),
  retry: (_, __) => null,
);

final class DanmakuFaceModelState {
  const DanmakuFaceModelState(this.models)
      : isUpdating = false,
        download = null;

  const DanmakuFaceModelState.updating(this.models, {this.download})
      : isUpdating = true;

  final DanmakuFaceModels models;
  final bool isUpdating;
  final ({DanmakuFaceModelRelease release, double progress})? download;

  bool get isReady => !isUpdating && models.activeName != null;
}

class DanmakuFaceModelController extends AsyncNotifier<DanmakuFaceModelState> {
  final _releaseCallbacks = <Future<void> Function()>{};

  @override
  Future<DanmakuFaceModelState> build() async => DanmakuFaceModelState(
        await ref.watch(danmakuFaceModelStoreProvider).readInstallations(),
      );

  void Function() registerModelRelease(Future<void> Function() release) {
    _releaseCallbacks.add(release);
    return () => _releaseCallbacks.remove(release);
  }

  Future<void> delete(String name) => _change((store, _) => store.delete(name));

  Future<void> select(String name) => _change((store, _) => store.select(name));

  Future<void> _change(
    Future<void> Function(DanmakuFaceModelStore, void Function(double))
        change, {
    DanmakuFaceModelRelease? downloadingRelease,
  }) async {
    if (state.isLoading || state.value?.isUpdating == true) return;
    final store = ref.read(danmakuFaceModelStoreProvider);
    final models = state.value?.models ??
        (installed: const <DanmakuFaceModelInstallation>[], activeName: null);
    void updateProgress(double progress) {
      if (!ref.mounted) return;
      state = AsyncData(DanmakuFaceModelState.updating(
        models,
        download: downloadingRelease == null
            ? null
            : (release: downloadingRelease, progress: progress),
      ));
    }

    updateProgress(0);
    try {
      // Native runtimes can keep the model file open while the detector exists.
      await Future.wait(_releaseCallbacks.toList().map((release) => release()));
      await change(store, updateProgress);
    } catch (error, stackTrace) {
      logError('更新人脸检测模型失败', error: error, stackTrace: stackTrace);
      rethrow;
    } finally {
      final installations = await AsyncValue.guard(
        () async => DanmakuFaceModelState(await store.readInstallations()),
      );
      if (ref.mounted) state = installations;
    }
  }

  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
  }) =>
      _change(
        (store, onProgress) => store.download(
          release: release,
          route: route,
          onProgress: onProgress,
        ),
        downloadingRelease: release,
      );
}
