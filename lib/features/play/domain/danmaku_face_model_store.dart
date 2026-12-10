enum DanmakuFaceModelRoute { ghProxy, github }

/// Highest model input/output contract supported by the current detector.
const danmakuModelApiVersion = 1;

bool supportsDanmakuModelApi(int? version) =>
    version != null && version > 0 && version <= danmakuModelApiVersion;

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

abstract interface class DanmakuFaceModelStore {
  Future<DanmakuFaceModels> readInstallations();

  Future<List<DanmakuFaceModelRelease>> fetchRelease({
    required DanmakuFaceModelRoute route,
  });

  Future<void> delete(String name);

  Future<void> select(String name);

  /// Invokes [beforeActivate] after verification and before publishing the
  /// installation and making it active.
  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
    required void Function(double progress) onProgress,
    Future<void> Function()? beforeActivate,
  });
}
