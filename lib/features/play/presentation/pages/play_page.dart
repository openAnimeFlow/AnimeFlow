import 'dart:async';

import 'package:anime_flow/core/logger/app_log.dart';
import 'package:anime_flow/features/play/application/offline_playback.dart';
import 'package:anime_flow/features/play/application/play_session.dart';
import 'package:anime_flow/features/play/domain/player/playback_phase.dart';
import 'package:anime_flow/features/play/domain/player/video_validation_exception.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/playback_info_provider.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_args_provider.dart';
import 'package:anime_flow/core/constants/layout_constant.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_state_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_source_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/widgets/player/player.dart';
import 'package:anime_flow/features/play/presentation/utils/playback_screen_awake.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/shared/navigation/app_route_observer.dart';
import 'package:anime_flow/shared/widgets/danmaku_text_field.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:anime_flow/features/play/presentation/providers/play_query_providers.dart';

import '../widgets/content/comments_view.dart';
import '../widgets/content/introduce_view.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_provider.dart';

@Dependencies([
  playSession,
  PlaybackInfo,
  PlayStateNotifier,
  VideoUiNotifier,
  VideoSourceNotifier,
  Episodes,
  playExtra,
  animeInfoArgs,
  AnimeInfo,
  subjectOnlineCount,
  DanmakuStateNotifier,
  recommendation,
  SubjectComments,
  SubjectStills,
  SubjectCharacters,
  SubjectProducers,
  SubjectRelated,
  episodeComments
])
class PlayPage extends ConsumerStatefulWidget {
  const PlayPage({super.key});

  @override
  ConsumerState<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends ConsumerState<PlayPage>
    with SingleTickerProviderStateMixin, RouteAware {
  late final PlaySession playSession;
  late final PlaybackScreenAwake _screenAwake;
  late final VideoSourceNotifier videoSourceController;
  late final AnimationController _contentAnimationController;
  late final Animation<double> _contentSizeFactor;

  final GlobalKey _videoKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();

  bool _hasInitResources = false;
  late final OfflinePlayback _offlinePlayback;
  bool? _lastReportedIsWideScreen;
  bool _subscribedRouteObserver = false;
  bool _resumeWhenRouteVisible = false;
  bool _faceAnalysisRouteVisible = true;
  AppLifecycleListener? _faceAnalysisLifecycle;

  @override
  void initState() {
    super.initState();
    videoSourceController = ref.listenManual(videoSourceProvider.notifier, (_, __) {}).read();
    playSession = ref.listenManual(playSessionProvider, (_, __) {}).read();
    if (playSession.faceAnalysis != null) {
      _faceAnalysisLifecycle = AppLifecycleListener(
        onStateChange: (_) => _updateFaceAnalysisVisibility(),
      );
      _updateFaceAnalysisVisibility();
    }
    _offlinePlayback =
        OfflinePlayback(ref.read(playHistoryServiceProvider), playSession.replacePlayback);
    _screenAwake = PlaybackScreenAwake(
        playSession.playbackCoordinator.events, ref.read(playbackDeviceProvider).keepScreenOn);
    _contentAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: ref.read(videoUiProvider).isContentExpanded ? 1 : 0,
    );
    _contentSizeFactor = CurvedAnimation(
      parent: _contentAnimationController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    if (!ref.read(playExtraProvider).isOfflineMode) {
      videoSourceController.initVideoResources();
    }
  }

  @override
  void dispose() {
    _faceAnalysisLifecycle?.dispose();
    playSession.setFaceAnalysisForeground(false);
    _offlinePlayback.dispose();
    unawaited(_screenAwake.dispose());
    if (_subscribedRouteObserver) {
      appRouteObserver.unsubscribe(this);
    }
    _contentAnimationController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_subscribedRouteObserver) return;
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) {
      appRouteObserver.subscribe(this, route);
      _subscribedRouteObserver = true;
    }
  }

  @override
  void didPushNext() {
    _faceAnalysisRouteVisible = false;
    _updateFaceAnalysisVisibility();
    _resumeWhenRouteVisible = ref.read(playStateProvider).playing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      playSession.pauseForRouteCover();
    });
  }

  @override
  void didPopNext() {
    _faceAnalysisRouteVisible = true;
    _updateFaceAnalysisVisibility();
    if (!_resumeWhenRouteVisible) return;
    _resumeWhenRouteVisible = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      playSession.startPlaying();
    });
  }

  void _updateFaceAnalysisVisibility() {
    final state = WidgetsBinding.instance.lifecycleState;
    playSession.setFaceAnalysisForeground(
      _faceAnalysisRouteVisible && (state == null || state == AppLifecycleState.resumed),
    );
  }

  void _initResources(String subjectName) {
    if (ref.read(playExtraProvider).isOfflineMode) return;
    if (_hasInitResources) return;
    if (subjectName.isNotEmpty) {
      _hasInitResources = true;
      videoSourceController.initResources(subjectName);
    }
  }

  Future<void> _initOfflinePlayback(EpisodesData episodesState) async {
    final extra = ref.read(playExtraProvider);
    if (!extra.isOfflineMode) return;
    final file = ref.read(episodesProvider.notifier).selection.offlineMediaFor(episodesState);
    try {
      await _offlinePlayback.select(
          episodes: episodesState,
          path: file?.localMediaPath ?? extra.offlineMediaPath,
          danmakuPath: file?.localDanmakuPath.trim().isNotEmpty == true
              ? file!.localDanmakuPath
              : extra.offlineDanmakuPath,
          subjectId: extra.playExtra.subjectId,
          name: extra.playExtra.subjectName,
          cover: extra.playExtra.subjectCover,
          aliases: extra.playExtra.subjectAliases);
    } catch (error, stackTrace) {
      if (!mounted) return;
      logWarning('本地视频打开失败', error: error, stackTrace: stackTrace);
      final notice =
          error is VideoValidationException ? error.notice : PlaybackNotice.localVideoOpenFailed;
      ref.read(playStateProvider.notifier).setPlaybackPhase(
            PlaybackPhase.error,
            notice: notice,
          );
    }
  }

  void _syncIsWideScreenAfterBuild(bool isWideScreen) {
    if (_lastReportedIsWideScreen == isWideScreen) return;
    _lastReportedIsWideScreen = isWideScreen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(videoUiProvider.notifier).setIsWideScreen(isWideScreen);
    });
  }

  @override
  Widget build(BuildContext context) {
    // 监听剧集加载完成 → 初始化视频资源搜索
    ref.listen(episodesProvider, (prev, next) {
      final episodesState = next.asData?.value;
      if (episodesState?.episodes != null) {
        final extra = ref.read(playExtraProvider);
        if (extra.isOfflineMode) {
          unawaited(_initOfflinePlayback(episodesState!));
        } else {
          _initResources(extra.playExtra.subjectName);
        }
      }
    });
    ref.listen<bool>(
      videoUiProvider.select((state) => state.isContentExpanded),
      (_, isExpanded) {
        if (isExpanded) {
          _contentAnimationController.forward();
        } else {
          _contentAnimationController.reverse();
        }
      },
    );
    return LayoutBuilder(builder: (context, constraints) {
      final isWideScreen = constraints.maxWidth > 600;
      _syncIsWideScreenAfterBuild(isWideScreen);

      final isFullscreen = ref.watch(
        videoUiProvider.select((state) => state.isFullscreen),
      );
      Widget content;
      if (isFullscreen) {
        content = Scaffold(
          backgroundColor: Colors.black,
          resizeToAvoidBottomInset: !ref.read(playbackDeviceProvider).isMobile,
          body: Stack(
            fit: StackFit.expand,
            children: [
              PlayerView(key: _videoKey),
              Offstage(
                child: TickerMode(
                  enabled: false,
                  child: _ContentView(key: _contentKey),
                ),
              ),
            ],
          ),
        );
      } else {
        content = isWideScreen
            ? Scaffold(
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Center(
                        child: PlayerView(key: _videoKey),
                      ),
                    ),
                    ClipRect(
                      child: SizeTransition(
                        axis: Axis.horizontal,
                        alignment: Alignment.centerRight,
                        sizeFactor: _contentSizeFactor,
                        child: SizedBox(
                          width: LayoutConstant.playContentWidth,
                          child: _ContentView(key: _contentKey),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Scaffold(
                appBar: AppBar(
                  toolbarHeight: 0,
                  backgroundColor: Colors.black,
                  systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
                    systemNavigationBarColor: Colors.transparent,
                    systemNavigationBarIconBrightness:
                        Theme.of(context).brightness == Brightness.light
                            ? Brightness.dark
                            : Brightness.light,
                  ),
                ),
                body: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: PlayerView(key: _videoKey),
                      ),
                      Expanded(
                        child: _ContentView(key: _contentKey),
                      ),
                    ],
                  ),
                ),
              );
      }

      if (ref.read(playbackDeviceProvider).isMobile) {
        return PopScope(
          canPop: !isFullscreen,
          onPopInvokedWithResult: (bool didPop, dynamic result) {
            if (!didPop && isFullscreen) {
              ref.read(videoUiProvider.notifier).exitFullScreen();
            }
          },
          child: content,
        );
      }
      return content;
    });
  }
}

@Dependencies([
  playExtra,
  animeInfoArgs,
  playSession,
  episodeComments,
  recommendation,
  AnimeInfo,
  Episodes,
  PlayStateNotifier,
  VideoUiNotifier,
  VideoSourceNotifier,
  DanmakuStateNotifier,
  SubjectComments,
  SubjectStills,
  SubjectCharacters,
  SubjectProducers,
  SubjectRelated,
])
class _ContentView extends ConsumerStatefulWidget {
  const _ContentView({super.key});

  @override
  ConsumerState<_ContentView> createState() => _ContentViewState();
}

class _ContentViewState extends ConsumerState<_ContentView> with SingleTickerProviderStateMixin {
  static const _controlHeight = 44.0;
  static const _tabInset = 3.0;
  static const _indicatorWeight = 2.0;

  late final PlaySession playSession;
  late final VideoUiNotifier videoUiStateController;
  late TabController tabController;
  int? _dragTarget;

  @override
  void initState() {
    super.initState();
    playSession = ref.read(playSessionProvider);
    videoUiStateController = ref.read(videoUiProvider.notifier);
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  Future<void> onSendDanmaku(String text, int type, Color color) async {
    final l10n = AppLocalizations.of(context);
    final success = await playSession.danmaku.send(text, type: type, color: color.toARGB32());
    if (!mounted) return;
    NotificationToast.show(
      success ? l10n.danmakuSent : l10n.danmakuUnsupported,
      title: l10n.tip,
    );
  }

  Widget _withTabDrag(Widget child) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final rtl = Directionality.of(context) == TextDirection.rtl;

      void update(double x) {
        if (tabController.indexIsChanging || width <= 0) return;
        // 两个等宽标签的中心分别对应动画进度 0 和 1。
        final position = ((rtl ? width - x : x) * 2 / width - 0.5).clamp(0.0, 1.0);
        final target = position.round();
        if (target != (_dragTarget ?? tabController.index)) {
          HapticFeedback.heavyImpact();
        }
        _dragTarget = target;
        // 留出最后一小段动画，让松手时的 animateTo 通知 TabBarView 翻页。
        tabController.offset = (position - tabController.index).clamp(-0.999, 0.999);
      }

      void finish({bool cancel = false}) {
        final target = _dragTarget;
        _dragTarget = null;
        if (target == null || tabController.indexIsChanging) return;
        if (cancel || target == tabController.index) {
          tabController.offset = 0;
        } else {
          tabController.animateTo(target);
        }
      }

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (details) => update(details.localPosition.dx),
        onHorizontalDragUpdate: (details) => update(details.localPosition.dx),
        onHorizontalDragEnd: (_) => finish(),
        onHorizontalDragCancel: () => finish(cancel: true),
        child: Listener(
          onPointerCancel: (_) => finish(cancel: true),
          child: child,
        ),
      );
    });
  }

  Widget _buildTabs(BuildContext context, {required bool isWideScreen}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    Widget tab(String label, IconData icon) {
      return Tab(
        height: _controlHeight - 2 * _tabInset - _indicatorWeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Icon(icon),
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      );
    }

    return Material(
      color: colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(_tabInset),
        child: _withTabDrag(
          TabBar(
            controller: tabController,
            indicatorWeight: _indicatorWeight,
            tabAlignment: TabAlignment.fill,
            dividerHeight: 0,
            labelPadding: EdgeInsets.symmetric(horizontal: isWideScreen ? 16 : 6),
            labelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            labelColor: colors.onPrimary,
            unselectedLabelColor: colors.onSurfaceVariant,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorAnimation: TabIndicatorAnimation.elastic,
            indicator: ShapeDecoration(
              color: colors.primary,
              shape: const StadiumBorder(),
            ),
            splashBorderRadius: BorderRadius.circular(24),
            tabs: [
              tab(l10n.introduction, Icons.article_outlined),
              tab(l10n.commentsTitle, Icons.chat),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = ref.watch(
      videoUiProvider.select((state) => state.isWideScreen),
    );
    return MediaQuery.removePadding(
      context: context,
      removeLeft: isWideScreen,
      child: SafeArea(
        left: !isWideScreen,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: isWideScreen
                  ? _buildTabs(context, isWideScreen: true)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 10,
                      children: [
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: _buildTabs(context, isWideScreen: false),
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 152),
                          child: Consumer(
                            builder: (context, ref, _) {
                              final danmakuOn = ref.watch(
                                danmakuStateProvider.select((state) => state.enabled),
                              );
                              final isLoggedIn = ref.watch(isLoggedInProvider).value ?? false;
                              return DanmakuTextField(
                                height: _controlHeight,
                                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                                inputVisible: danmakuOn,
                                onFocusChange: (hasFocus) {
                                  if (hasFocus) {
                                    playSession.stopPlaying();
                                    videoUiStateController.cancelUiTimer();
                                  } else {
                                    playSession.startPlaying();
                                    videoUiStateController.hideControlsUi();
                                  }
                                },
                                onSend: isLoggedIn ? onSendDanmaku : null,
                                onClose: playSession.toggleDanmaku,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: const [
                  IntroduceView(),
                  CommentsView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
