// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 跟随播放页路由作用域；播放会话重建时仍保持原来的页面顺序。

@ProviderFor(playPresenceOwner)
final playPresenceOwnerProvider = PlayPresenceOwnerProvider._();

/// 跟随播放页路由作用域；播放会话重建时仍保持原来的页面顺序。

final class PlayPresenceOwnerProvider extends $FunctionalProvider<
    PlaybackPresenceOwner,
    PlaybackPresenceOwner,
    PlaybackPresenceOwner> with $Provider<PlaybackPresenceOwner> {
  /// 跟随播放页路由作用域；播放会话重建时仍保持原来的页面顺序。
  PlayPresenceOwnerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'playPresenceOwnerProvider',
          isAutoDispose: true,
          dependencies: <ProviderOrFamily>[playExtraProvider],
          $allTransitiveDependencies: <ProviderOrFamily>[
            PlayPresenceOwnerProvider.$allTransitiveDependencies0,
          ],
        );

  static final $allTransitiveDependencies0 = playExtraProvider;

  @override
  String debugGetCreateSourceHash() => _$playPresenceOwnerHash();

  @$internal
  @override
  $ProviderElement<PlaybackPresenceOwner> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlaybackPresenceOwner create(Ref ref) {
    return playPresenceOwner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackPresenceOwner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackPresenceOwner>(value),
    );
  }
}

String _$playPresenceOwnerHash() => r'2943103fb94cdaadc773d129260982d399c90503';

/// 在装配处将业务会话连接到路由内的状态和 UI 实现。

@ProviderFor(playSession)
final playSessionProvider = PlaySessionProvider._();

/// 在装配处将业务会话连接到路由内的状态和 UI 实现。

final class PlaySessionProvider
    extends $FunctionalProvider<PlaySession, PlaySession, PlaySession>
    with $Provider<PlaySession> {
  /// 在装配处将业务会话连接到路由内的状态和 UI 实现。
  PlaySessionProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'playSessionProvider',
          isAutoDispose: true,
          dependencies: <ProviderOrFamily>[
            playExtraProvider,
            playPresenceOwnerProvider,
            playStateProvider,
            danmakuStateProvider,
            videoUiProvider,
            episodesProvider
          ],
          $allTransitiveDependencies: <ProviderOrFamily>{
            PlaySessionProvider.$allTransitiveDependencies0,
            PlaySessionProvider.$allTransitiveDependencies1,
            PlaySessionProvider.$allTransitiveDependencies2,
            PlaySessionProvider.$allTransitiveDependencies3,
            PlaySessionProvider.$allTransitiveDependencies4,
            PlaySessionProvider.$allTransitiveDependencies5,
          },
        );

  static final $allTransitiveDependencies0 = playExtraProvider;
  static final $allTransitiveDependencies1 = playPresenceOwnerProvider;
  static final $allTransitiveDependencies2 = playStateProvider;
  static final $allTransitiveDependencies3 = danmakuStateProvider;
  static final $allTransitiveDependencies4 = videoUiProvider;
  static final $allTransitiveDependencies5 = episodesProvider;

  @override
  String debugGetCreateSourceHash() => _$playSessionHash();

  @$internal
  @override
  $ProviderElement<PlaySession> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlaySession create(Ref ref) {
    return playSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaySession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaySession>(value),
    );
  }
}

String _$playSessionHash() => r'1a280c4f2bbf631e5a1359ef6a071adf43707527';
