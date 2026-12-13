import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'dart:async';

import 'package:anime_flow/features/play/application/play_session.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/playback_info_provider.dart';
import 'package:anime_flow/features/play/presentation/extensions/video_fit_presentation.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_source_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/widgets/danmaku/danmaku_view.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'face_analysis_overlay.dart';
import 'gesture/desktop_gesture_detector.dart';
import 'gesture/mobile_gesture_detector.dart';
import 'ui/control/bottom_area_control.dart';
import 'ui/control/middle_area_control.dart';
import 'ui/control/right_area_control.dart';
import 'ui/control/top_area_control.dart';
import 'ui/screenshot_preview.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_query_providers.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_state_provider.dart';

@Dependencies([
  playSession,
  PlaybackInfo,
  PlayStateNotifier,
  VideoUiNotifier,
  VideoSourceNotifier,
  Episodes,
  playExtra,
  AnimeInfo,
  subjectOnlineCount,
  DanmakuStateNotifier
])
class PlayerView extends ConsumerStatefulWidget {
  const PlayerView({super.key});

  @override
  ConsumerState<PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends ConsumerState<PlayerView> {
  late final PlaySession playController;
  late final VideoUiNotifier videoUiStateController;
  late final VideoSourceNotifier videoSourceController;
  late final void Function() stopObservingWindow;
  int lastEpisodeIndex = 0;

  @override
  void initState() {
    super.initState();
    playController = ref.read(playSessionProvider);
    videoUiStateController = ref.read(videoUiProvider.notifier);
    videoSourceController = ref.read(videoSourceProvider.notifier);

    stopObservingWindow = ref.read(playbackDeviceProvider).observeWindow(
          onRestore: videoUiStateController.checkDesktopFullscreen,
          onFullscreen: videoUiStateController.setIsFullscreen,
        );
  }

  @override
  void dispose() {
    stopObservingWindow();
    super.dispose();
  }

  /// 请求自动选择资源。
  void requestAutoSelectResource() {
    videoSourceController.autoSelectAvailableResource(
      force: true,
      preferCurrentWebsite: true,
    );
    videoUiStateController.showParsingIndicator();
  }

  @override
  Widget build(BuildContext context) {
    // 监听集数变化：首次设置或切换集数时重新选择资源
    ref.listen<int>(
      episodesProvider.select((state) => state.asData?.value.episodeIndex ?? 0),
      (previous, episode) {
        // 本地剧集由 PlayPage 打开，不触发在线选源。
        if (ref.read(playExtraProvider).isOfflineMode) return;
        if (episode <= 0 || episode == lastEpisodeIndex) {
          return;
        }
        lastEpisodeIndex = episode;
        // 首次设置集数时无需停止播放或清弹幕
        if (previous != null && previous > 0) {
          playController.clearDanmakuIfEpisodeMismatch(episode);
          videoSourceController.resetManualSelection();
          videoSourceController.resetAutoSelectionForCurrentEpisode();
          unawaited(playController.stop());
        }
        requestAutoSelectResource();
      },
    );
    final overlayAnalysis = kDebugMode ? playController.faceAnalysis : null;
    return Stack(
      children: [
        /// 视频层
        Consumer(
          builder: (context, ref, child) {
            final (videoFit, kernel, switching) = ref.watch(
                playStateProvider.select((state) =>
                    (state.videoFit, state.kernel, state.switchingKernel)));
            return Positioned.fill(
              child: KeyedSubtree(
                // 切换播放内核时强制重建视频渲染子树
                key: ValueKey((kernel, switching)),
                child: ref.watch(playerSurfaceProvider)(
                  playController.playbackCoordinator.videoSurface,
                  videoFit.boxFit,
                ),
              ),
            );
          },
        ),

        /// 弹幕层
        const Positioned.fill(
          child: DanmakuView(),
        ),
        // 仅在调试模式下绘制人脸检测结果。
        if (overlayAnalysis case final analysis?)
          Positioned.fill(
            child: Consumer(builder: (context, ref, child) {
              final fit = ref
                  .watch(playStateProvider.select((state) => state.videoFit));
              return FaceAnalysisOverlay(analysis: analysis, fit: fit.boxFit);
            }),
          ),

        /// 播放控件层
        Positioned.fill(
          child: Consumer(
            builder: (context, ref, child) {
              final locked = ref.watch(
                videoUiProvider.select((state) => state.controlsLocked),
              );
              late final middleArea = MiddleAreaControl(
                readCacheSpeed:
                    playController.playbackCoordinator.readCacheSpeed,
              );
              return Stack(
                children: [
                  if (locked)
                    const Positioned.fill(child: AbsorbPointer())
                  else ...[
                    Positioned.fill(
                      child: ref.read(playbackDeviceProvider).isMobile
                          ? MobileGestureDetector(child: middleArea)
                          : DesktopGestureDetector(child: middleArea),
                    ),
                    const Positioned(
                        top: 0, left: 0, right: 0, child: TopAreaControl()),
                    const Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: BottomAreaControl()),
                  ],
                  const Positioned(
                    key: ValueKey('rightControls'),
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: RightAreaControl(),
                  ),
                  if (!locked) const ScreenshotPreviewOverlay(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
