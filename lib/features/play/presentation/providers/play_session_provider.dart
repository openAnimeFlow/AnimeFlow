import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_face_model_provider.dart';
import 'dart:async';

import 'package:anime_flow/features/play/application/play_session.dart';
import 'package:anime_flow/features/play/domain/play_state.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/user/user_api.dart';
import 'package:anime_flow/features/play/domain/danmaku_chinese_mode.dart';
import 'package:anime_flow/features/play/application/danmaku_session.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_state_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/subject_episodes/application/subject_episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'play_session_provider.g.dart';

/// 在装配处将业务会话连接到路由内的状态和 UI 实现。
@Riverpod(
  dependencies: [
    playExtra,
    PlayStateNotifier,
    DanmakuStateNotifier,
    VideoUiNotifier,
    Episodes,
  ],
)
PlaySession playSession(Ref ref) {
  ref.watch(playExtraProvider);
  // 模式变化由下方 ref.listen 处理，不能 watch 重建整个播放会话。
  final initialDanmakuChineseMode = ref.read(danmakuChineseModeProvider);
  final playStateActions = ref.watch(playStateProvider.notifier);
  final preferences = ref.watch(playPreferencesProvider);
  final danmaku = DanmakuSession(
    repository: ref.watch(danmakuRepositoryProvider),
    useDanmakuColor: () => preferences.danmakuColor,
    saveEnabled: preferences.setDanmakuOn,
    store: ref.watch(danmakuStateProvider.notifier),
    converter: ref.watch(danmakuConverterProvider),
    initialChineseMode: initialDanmakuChineseMode,
    readPlayback: () {
      final state = ref.read(playStateProvider);
      return DanmakuPlaybackSnapshot(
        position: state.position,
        duration: state.duration,
        playing: state.playing,
      );
    },
    currentUserId: () => ref.read(currentUserInfoProvider).value?.id,
  );
  // 保留路由内的 UI 状态，控件暂时隐藏时仍能响应播放状态变化。
  ref.watch(videoUiProvider.notifier);
  final faceModelReady = danmakuFaceModelProvider.select(
    (model) => !model.isLoading && model.value?.isReady == true,
  );
  final controller = PlaySession(
    preferences: preferences,
    platform: ref.watch(playbackPlatformProvider),
    history: ref.watch(playHistoryRepositoryProvider),
    markEpisodeWatched: ref.watch(markWatchedProvider),
    playStateActions: playStateActions,
    readPlayState: () => ref.read(playStateProvider),
    episodesActions: ref.watch(episodesProvider.notifier),
    danmaku: danmaku,
    createFaceDetector: ref.read(danmakuFaceDetectorFactoryProvider),
    isFaceModelReady: () => ref.mounted && ref.read(faceModelReady),
    engineFactory: ref.read(playerEngineFactoryProvider),
    setEpisodeWatched: ({
      required subjectId,
      required episodeId,
      required watched,
    }) {
      if (!ref.mounted) return;
      ref.read(subjectEpisodesProvider(subjectId).notifier).setEpisodeWatched(
            episodeId: episodeId,
            watched: watched,
          );
    },
  )..init();

  final analysis = controller.faceAnalysis;
  if (analysis != null) {
    final unregister = ref
        .read(danmakuFaceModelProvider.notifier)
        .registerModelRelease(analysis.releaseDetector);
    ref.onDispose(() {
      unawaited(analysis.dispose().then(
            (_) => unregister(),
            onError: (Object _) => unregister(),
          ));
    });
    ref.listen(
      faceModelReady,
      (_, __) => controller.refreshFaceAnalysis(),
      fireImmediately: true,
    );
  }

  ref.listen<DanmakuChineseMode>(
    danmakuChineseModeProvider,
    (previous, next) {
      if (previous != next) {
        unawaited(danmaku.applyChineseMode(next));
      }
    },
  );

  ref.listen<PlayState>(
    playStateProvider,
    (previous, next) {
      controller.handlePlayStateChanged(
        next,
        isLoggedIn: ref.read(isLoggedInProvider).value ?? false,
      );
    },
  );
  ref.onDispose(controller.dispose);

  return controller;
}
