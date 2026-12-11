import 'package:anime_flow/core/logger/app_log.dart';
import 'package:anime_flow/features/play/application/danmaku_face_model_manager.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final danmakuFaceModelStoreProvider = Provider<DanmakuFaceModelStore>(
  (ref) => throw StateError(
      'The face model store must be supplied by playback composition'),
);

final danmakuFaceModelManagerProvider = Provider<DanmakuFaceModelManager>(
  (ref) => DanmakuFaceModelManager(ref.watch(danmakuFaceModelStoreProvider)),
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
        _isChangingActiveModel = false,
        download = null;

  const DanmakuFaceModelState.updating(
    this.models, {
    required bool isChangingActiveModel,
    this.download,
  })  : isUpdating = true,
        _isChangingActiveModel = isChangingActiveModel;

  final DanmakuFaceModels models;
  final bool isUpdating;
  final bool _isChangingActiveModel;
  final ({DanmakuFaceModelRelease release, double progress})? download;

  bool get isReady => !_isChangingActiveModel && models.activeName != null;
}

class DanmakuFaceModelController extends AsyncNotifier<DanmakuFaceModelState> {
  DanmakuFaceModelDownloadCancellation? _cancellation;

  @override
  Future<DanmakuFaceModelState> build() async => DanmakuFaceModelState(
        await ref.watch(danmakuFaceModelStoreProvider).readInstallations(),
      );

  /// Stops the running download; the row returns to its not-downloaded state
  /// once the store has discarded the partial bytes.
  void cancelDownload() => _cancellation?.cancel();

  Future<void> delete(String name) => _change(
        (manager, _, onActivating) =>
            manager.delete(name, onActivating: onActivating),
      );

  Future<void> select(String name) => _change(
        (manager, _, onActivating) =>
            manager.select(name, onActivating: onActivating),
      );

  Future<void> _change(
    Future<void> Function(
      DanmakuFaceModelManager,
      void Function(double),
      void Function(),
    ) change, {
    DanmakuFaceModelRelease? downloadingRelease,
  }) async {
    if (state.isLoading || state.value?.isUpdating == true) return;
    final manager = ref.read(danmakuFaceModelManagerProvider);
    final store = ref.read(danmakuFaceModelStoreProvider);
    final models = state.value?.models ??
        (installed: const <DanmakuFaceModelInstallation>[], activeName: null);
    var changingActiveModel = false;
    var progress = 0.0;
    void publish() {
      if (!ref.mounted) return;
      state = AsyncData(DanmakuFaceModelState.updating(
        models,
        isChangingActiveModel: changingActiveModel,
        download: downloadingRelease == null
            ? null
            : (release: downloadingRelease, progress: progress),
      ));
    }

    publish();
    try {
      await change(manager, (value) {
        progress = value;
        publish();
      }, () {
        changingActiveModel = true;
        publish();
      });
    } catch (error, stackTrace) {
      if (error is! DanmakuFaceModelDownloadCancelled) {
        logError('更新人脸检测模型失败', error: error, stackTrace: stackTrace);
      }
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
  }) {
    final cancellation = DanmakuFaceModelDownloadCancellation();
    _cancellation = cancellation;
    return _change(
      (manager, onProgress, onActivating) => manager.download(
        release: release,
        route: route,
        onProgress: onProgress,
        onActivating: onActivating,
        cancellation: cancellation,
      ),
      downloadingRelease: release,
    ).whenComplete(() {
      if (identical(_cancellation, cancellation)) _cancellation = null;
    });
  }
}
