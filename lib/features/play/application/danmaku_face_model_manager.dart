import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';
import 'package:anime_flow/features/play/serial_operation_queue.dart';

final class DanmakuFaceModelManager {
  DanmakuFaceModelManager(this._store);

  final DanmakuFaceModelStore _store;
  final _changes = SerialOperationQueue(ensureReady: () {});
  final _releaseCallbacks = <Future<void> Function()>{};

  void Function() registerDetector(Future<void> Function() release) {
    _releaseCallbacks.add(release);
    return () => _releaseCallbacks.remove(release);
  }

  Future<void> delete(String name, {required void Function() onActivating}) =>
      _changes.run(() async {
        final models = await _store.readInstallations();
        if (models.activeName == name) await _releaseDetectors(onActivating);
        await _store.delete(name);
      });

  Future<void> select(String name, {required void Function() onActivating}) =>
      _changes.run(() async {
        final models = await _store.readInstallations();
        final installation =
            models.installed.where((model) => model.name == name).firstOrNull;
        if (!canUseDanmakuModelInstallation(installation)) {
          throw StateError('Model is not verified or uses an unsupported API');
        }
        if (models.activeName != name) await _releaseDetectors(onActivating);
        await _store.select(name);
      });

  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
    required void Function(double) onProgress,
    required void Function() onActivating,
    DanmakuFaceModelDownloadCancellation? cancellation,
  }) =>
      _changes.run(() => _store.download(
            release: release,
            route: route,
            onProgress: onProgress,
            cancellation: cancellation,
            beforeActivate: () => _releaseDetectors(onActivating),
          ));

  Future<void> _releaseDetectors(void Function() onActivating) async {
    onActivating();
    await Future.wait(_releaseCallbacks.toList().map((release) => release()));
  }
}

/// A model's installed copy and its downloadable release can have different
/// sizes and API versions even when they share an asset name.
typedef DanmakuFaceModelEntry = ({
  String name,
  DanmakuFaceModelInstallation? installation,
  DanmakuFaceModelRelease? availableDownload,
  Map<String, String>? displayName,
  bool isActive,
  bool canUseInstallation,
  bool canDownload,
});

List<DanmakuFaceModelEntry> listDanmakuFaceModels(
  DanmakuFaceModels? models,
  Iterable<DanmakuFaceModelRelease> releases,
) {
  final installed = {
    for (final model in models?.installed ?? []) model.name: model,
  };
  final remote = {for (final release in releases) release.name: release};
  return [
    for (final name in {...remote.keys, ...installed.keys})
      _entry(name, installed[name], remote[name], models?.activeName == name),
  ];
}

DanmakuFaceModelEntry _entry(
  String name,
  DanmakuFaceModelInstallation? installation,
  DanmakuFaceModelRelease? release,
  bool isActive,
) {
  final download =
      release?.sha256Digest != installation?.digest ? release : null;
  return (
    name: name,
    installation: installation,
    availableDownload: download,
    displayName: release?.details?.displayName,
    isActive: isActive,
    canUseInstallation: canUseDanmakuModelInstallation(installation),
    canDownload: download != null &&
        supportsDanmakuModelApi(download.details?.apiVersion),
  );
}
