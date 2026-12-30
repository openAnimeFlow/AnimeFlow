// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_configs_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SourceConfigs)
final sourceConfigsProvider = SourceConfigsProvider._();

final class SourceConfigsProvider
    extends $AsyncNotifierProvider<SourceConfigs, List<SourceInfo>> {
  SourceConfigsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sourceConfigsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sourceConfigsHash();

  @$internal
  @override
  SourceConfigs create() => SourceConfigs();
}

String _$sourceConfigsHash() => r'2ac8ad04778490ff1e75435875b88d4f03c499eb';

abstract class _$SourceConfigs extends $AsyncNotifier<List<SourceInfo>> {
  FutureOr<List<SourceInfo>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<SourceInfo>>, List<SourceInfo>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<List<SourceInfo>>, List<SourceInfo>>,
        AsyncValue<List<SourceInfo>>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
