enum DanmakuFaceModelRoute { ghProxy, github }

typedef DanmakuFaceModelRelease = ({
  String name,
  int size,
  String sha256Digest,
  String downloadUrl,
});

typedef DanmakuFaceModelInstallation = ({
  String name,
  int size,
  String? digest,
});

typedef DanmakuFaceModels = ({
  List<DanmakuFaceModelInstallation> installed,
  String? activeName,
});

abstract interface class DanmakuFaceModelStore {
  Future<DanmakuFaceModels> readInstallations();

  Future<List<DanmakuFaceModelRelease>> fetchRelease();

  Future<void> delete(String name);

  Future<void> select(String name);

  Future<void> download({
    required DanmakuFaceModelRelease release,
    required DanmakuFaceModelRoute route,
    required void Function(double progress) onProgress,
  });
}
