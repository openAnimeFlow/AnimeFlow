// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(downloadRepository)
final downloadRepositoryProvider = DownloadRepositoryProvider._();

final class DownloadRepositoryProvider extends $FunctionalProvider<
    IDownloadRepository,
    IDownloadRepository,
    IDownloadRepository> with $Provider<IDownloadRepository> {
  DownloadRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'downloadRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$downloadRepositoryHash();

  @$internal
  @override
  $ProviderElement<IDownloadRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IDownloadRepository create(Ref ref) {
    return downloadRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IDownloadRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IDownloadRepository>(value),
    );
  }
}

String _$downloadRepositoryHash() =>
    r'6c42770d2ddb4ad5b57d9e49e4fe15cce3433c52';

@ProviderFor(downloadManager)
final downloadManagerProvider = DownloadManagerProvider._();

final class DownloadManagerProvider extends $FunctionalProvider<
    IDownloadManager,
    IDownloadManager,
    IDownloadManager> with $Provider<IDownloadManager> {
  DownloadManagerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'downloadManagerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$downloadManagerHash();

  @$internal
  @override
  $ProviderElement<IDownloadManager> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IDownloadManager create(Ref ref) {
    return downloadManager(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IDownloadManager value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IDownloadManager>(value),
    );
  }
}

String _$downloadManagerHash() => r'df104043a75b14308bc4ce300205e54e8368e1ef';

@ProviderFor(downloadDanmakuService)
final downloadDanmakuServiceProvider = DownloadDanmakuServiceProvider._();

final class DownloadDanmakuServiceProvider extends $FunctionalProvider<
    IDownloadDanmakuService,
    IDownloadDanmakuService,
    IDownloadDanmakuService> with $Provider<IDownloadDanmakuService> {
  DownloadDanmakuServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'downloadDanmakuServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$downloadDanmakuServiceHash();

  @$internal
  @override
  $ProviderElement<IDownloadDanmakuService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IDownloadDanmakuService create(Ref ref) {
    return downloadDanmakuService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IDownloadDanmakuService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IDownloadDanmakuService>(value),
    );
  }
}

String _$downloadDanmakuServiceHash() =>
    r'ab5b80675f497f155919c2f986fac1763b3d1106';

@ProviderFor(videoSourceResolverPool)
final videoSourceResolverPoolProvider = VideoSourceResolverPoolProvider._();

final class VideoSourceResolverPoolProvider extends $FunctionalProvider<
    IVideoSourceResolverPool,
    IVideoSourceResolverPool,
    IVideoSourceResolverPool> with $Provider<IVideoSourceResolverPool> {
  VideoSourceResolverPoolProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'videoSourceResolverPoolProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$videoSourceResolverPoolHash();

  @$internal
  @override
  $ProviderElement<IVideoSourceResolverPool> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IVideoSourceResolverPool create(Ref ref) {
    return videoSourceResolverPool(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IVideoSourceResolverPool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IVideoSourceResolverPool>(value),
    );
  }
}

String _$videoSourceResolverPoolHash() =>
    r'71dcab84ad884a641e64653e7723f8515ca75544';

/// 下载资源弹窗内的交互解析，与弹窗生命周期绑定。

@ProviderFor(downloadResourceResolverPool)
final downloadResourceResolverPoolProvider =
    DownloadResourceResolverPoolProvider._();

/// 下载资源弹窗内的交互解析，与弹窗生命周期绑定。

final class DownloadResourceResolverPoolProvider extends $FunctionalProvider<
    IVideoSourceResolverPool,
    IVideoSourceResolverPool,
    IVideoSourceResolverPool> with $Provider<IVideoSourceResolverPool> {
  /// 下载资源弹窗内的交互解析，与弹窗生命周期绑定。
  DownloadResourceResolverPoolProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'downloadResourceResolverPoolProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$downloadResourceResolverPoolHash();

  @$internal
  @override
  $ProviderElement<IVideoSourceResolverPool> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IVideoSourceResolverPool create(Ref ref) {
    return downloadResourceResolverPool(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IVideoSourceResolverPool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IVideoSourceResolverPool>(value),
    );
  }
}

String _$downloadResourceResolverPoolHash() =>
    r'd2f1f268425f2d4238a960a56c3f07c18083d00d';

@ProviderFor(DownloadController)
final downloadControllerProvider = DownloadControllerProvider._();

final class DownloadControllerProvider
    extends $NotifierProvider<DownloadController, DownloadState> {
  DownloadControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'downloadControllerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$downloadControllerHash();

  @$internal
  @override
  DownloadController create() => DownloadController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadState>(value),
    );
  }
}

String _$downloadControllerHash() =>
    r'a7de59d15c8b51f73bb365839315603849aaf860';

abstract class _$DownloadController extends $Notifier<DownloadState> {
  DownloadState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DownloadState, DownloadState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<DownloadState, DownloadState>,
        DownloadState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
