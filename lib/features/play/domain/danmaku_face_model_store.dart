enum DanmakuFaceModelRoute { ghProxy, github }

/// Highest model input/output contract supported by the current detector.
const danmakuModelApiVersion = 1;

bool supportsDanmakuModelApi(int? version) =>
    version != null && version > 0 && version <= danmakuModelApiVersion;

/// Reads a model API version from decoded JSON, ignoring unusable values.
int? parseDanmakuModelApiVersion(Object? value) =>
    value is int && value > 0 ? value : null;

typedef DanmakuFaceModelRelease = ({
  String name,
  int size,
  String sha256Digest,
  String downloadUrl,
  DanmakuFaceModelDetails? details,
});

typedef DanmakuFaceModelDetails = ({
  int? apiVersion,
  Map<String, String> displayName,
});

typedef DanmakuFaceModelInstallation = ({
  String name,
  int size,
  String? digest,
  int? apiVersion,
});

bool canUseDanmakuModelInstallation(DanmakuFaceModelInstallation? model) =>
    model?.digest != null && supportsDanmakuModelApi(model?.apiVersion);

typedef DanmakuFaceModels = ({
  List<DanmakuFaceModelInstallation> installed,
  String? activeName,
});

/// Cooperative cancellation for one model download.
///
/// Cancelling discards the partial bytes and keeps the previously installed
/// model usable; the next download starts over.
final class DanmakuFaceModelDownloadCancellation {
  final _listeners = <void Function()>[];
  var _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final listener in List.of(_listeners)) {
      listener();
    }
    _listeners.clear();
  }

  /// Runs [listener] once when [cancel] is called. Returns the remover.
  void Function() addListener(void Function() listener) {
    if (_isCancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }
}

/// Thrown when a download was cancelled before it was verified and installed.
final class DanmakuFaceModelDownloadCancelled implements Exception {
  const DanmakuFaceModelDownloadCancelled();
}

abstract interface class DanmakuFaceModelStore {
  Future<DanmakuFaceModels> readInstallations();

  Future<List<DanmakuFaceModelRelease>> fetchRelease({
    required DanmakuFaceModelRoute route,
  });

  Future<void> delete(String name);

  Future<void> select(String name);

  /// Invokes [beforeActivate] after verification and before publishing the
  /// installation and making it active.
  ///
  /// Cancelling [cancellation] aborts the transfer and leaves the installed
  /// model untouched.
  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
    required void Function(double progress) onProgress,
    DanmakuFaceModelDownloadCancellation? cancellation,
    Future<void> Function()? beforeActivate,
  });
}
