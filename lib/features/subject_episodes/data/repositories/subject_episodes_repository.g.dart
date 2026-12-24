// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_episodes_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 按会话保存剧集分页，避免不同账号的观看状态相互覆盖。

@ProviderFor(HiveSubjectEpisodesRepository)
final hiveSubjectEpisodesRepositoryProvider =
    HiveSubjectEpisodesRepositoryProvider._();

/// 按会话保存剧集分页，避免不同账号的观看状态相互覆盖。
final class HiveSubjectEpisodesRepositoryProvider
    extends $NotifierProvider<HiveSubjectEpisodesRepository, void> {
  /// 按会话保存剧集分页，避免不同账号的观看状态相互覆盖。
  HiveSubjectEpisodesRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'hiveSubjectEpisodesRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$hiveSubjectEpisodesRepositoryHash();

  @$internal
  @override
  HiveSubjectEpisodesRepository create() => HiveSubjectEpisodesRepository();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$hiveSubjectEpisodesRepositoryHash() =>
    r'eb712fb80ce6444adb0725b8e412f072d06b6c74';

/// 按会话保存剧集分页，避免不同账号的观看状态相互覆盖。

abstract class _$HiveSubjectEpisodesRepository extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
