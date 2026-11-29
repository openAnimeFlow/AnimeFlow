// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_info_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PlaybackInfo)
final playbackInfoProvider = PlaybackInfoProvider._();

final class PlaybackInfoProvider
    extends $NotifierProvider<PlaybackInfo, PlaybackInfoState> {
  PlaybackInfoProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'playbackInfoProvider',
          isAutoDispose: true,
          dependencies: <ProviderOrFamily>[
            playExtraProvider,
            playStateProvider,
            episodesProvider,
            playSessionProvider
          ],
          $allTransitiveDependencies: <ProviderOrFamily>{
            PlaybackInfoProvider.$allTransitiveDependencies0,
            PlaybackInfoProvider.$allTransitiveDependencies1,
            PlaybackInfoProvider.$allTransitiveDependencies2,
            PlaybackInfoProvider.$allTransitiveDependencies3,
            PlaybackInfoProvider.$allTransitiveDependencies4,
            PlaybackInfoProvider.$allTransitiveDependencies5,
          },
        );

  static final $allTransitiveDependencies0 = playExtraProvider;
  static final $allTransitiveDependencies1 = playStateProvider;
  static final $allTransitiveDependencies2 = episodesProvider;
  static final $allTransitiveDependencies3 = playSessionProvider;
  static final $allTransitiveDependencies4 =
      PlaySessionProvider.$allTransitiveDependencies2;
  static final $allTransitiveDependencies5 =
      PlaySessionProvider.$allTransitiveDependencies3;

  @override
  String debugGetCreateSourceHash() => _$playbackInfoHash();

  @$internal
  @override
  PlaybackInfo create() => PlaybackInfo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackInfoState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackInfoState>(value),
    );
  }
}

String _$playbackInfoHash() => r'd6fbe631d8fcc71cd24ab7ca88cf8a88282511b4';

abstract class _$PlaybackInfo extends $Notifier<PlaybackInfoState> {
  PlaybackInfoState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlaybackInfoState, PlaybackInfoState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<PlaybackInfoState, PlaybackInfoState>,
        PlaybackInfoState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
