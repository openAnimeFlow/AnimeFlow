import 'package:anime_flow/features/play/presentation/widgets/player/ui/player_more_menu.dart';
import 'package:anime_flow/features/play/presentation/widgets/player_settings_sheet.dart';
import 'package:anime_flow/features/play/presentation/widgets/dialog/danmaku_setting_dialog.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/playback_info_provider.dart';
import 'package:anime_flow/core/constants/assets_path_constants.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/core/network/core/flow_response.dart';
import 'package:anime_flow/core/network_speed/network_speed_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_source_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_query_providers.dart';
import 'package:anime_flow/features/play/presentation/widgets/player/ui/video_settings_menu.dart';
import 'package:anime_flow/core/utils/playback_format.dart';
import 'package:anime_flow/shared/models/enums/collect_type.dart';
import 'package:anime_flow/shared/widgets/ios_battery_icon.dart';
import 'package:anime_flow/shared/widgets/network_icon.dart';
import 'package:anime_flow/shared/widgets/collection_menu.dart';
import 'package:anime_flow/shared/widgets/jelly_menu.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:anime_flow/features/play/presentation/widgets/dialog/play_video_source_dialog.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_provider.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

/// 顶部区域控件
@Dependencies([
  playSession,
  PlaybackInfo,
  VideoUiNotifier,
  PlayStateNotifier,
  playExtra,
  Episodes,
  AnimeInfo,
  subjectOnlineCount,
  VideoSourceNotifier,
])
class TopAreaControl extends ConsumerStatefulWidget {
  const TopAreaControl({super.key});

  @override
  ConsumerState<TopAreaControl> createState() => _TopAreaControlState();
}

class _TopAreaControlState extends ConsumerState<TopAreaControl> {
  late int _skipDuration;
  int _moreMenuOpenCount = 0;

  @override
  void initState() {
    super.initState();
    _skipDuration = ref.read(playPreferencesProvider).skipDuration;
  }

  void _skipAhead() {
    // 点击时读取最新进度，避免使用上次构建时的旧值。
    final position = ref.read(playStateProvider).position;
    ref.read(playSessionProvider).seekTo(
          position + Duration(seconds: _skipDuration),
        );
    ref.read(videoUiProvider.notifier).restartControlsAutoHideTimer();
  }

  Future<void> _updateCollectionType(CollectType newType) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(animeInfoProvider.notifier).updateCollectionType(newType.value);
    } on AnimeFlowApiException catch (e) {
      NotificationToast.show(e.message, title: l10n.updateFailed);
      rethrow;
    } catch (e) {
      NotificationToast.show(e.toString(), title: l10n.updateFailed);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final videoUiStateController = ref.read(videoUiProvider.notifier);
    final isShowControlsUi = ref.watch(videoUiProvider.select((s) => s.isShowControlsUi));
    final fullscreen = ref.watch(videoUiProvider.select((s) => s.isFullscreen));
    final leftPadding = MediaQuery.of(context).padding.left;
    // 自动隐藏时保留子树，避免中断流订阅。
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: isShowControlsUi ? 1 : 0,
        end: isShowControlsUi ? 1 : 0,
      ),
      duration: const Duration(milliseconds: 200),
      curve: isShowControlsUi ? Curves.easeOutCubic : Curves.easeInCubic,
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: value,
            child: Transform.translate(
              offset: Offset(0, -12 * (1 - value)),
              child: IgnorePointer(
                ignoring: !isShowControlsUi,
                child: ExcludeSemantics(
                  excluding: !isShowControlsUi,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black45, Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: leftPadding <= 0 ? 5 : leftPadding,
            right: 5,
            top: 2,
          ),
          child: Column(
            children: [
              //全屏时顶部信息展示
              if (fullscreen)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  height: 16,
                  child: _buildTopInfoBar(context),
                ),
              Row(
                children: [
                  IconButton(
                    tooltip: fullscreen ? l10n.exitFullscreen : l10n.back,
                    onPressed: () {
                      if (fullscreen) {
                        videoUiStateController.exitFullScreen();
                      } else {
                        context.pop();
                      }
                    },
                    icon: const Icon(
                      Icons.arrow_back_outlined,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (ref.read(playbackDeviceProvider).isDesktop || fullscreen)
                    Expanded(child: Consumer(builder: _buildTitle)),
                  const Spacer(),
                  Consumer(builder: (context, ref, _) => _buildActions(ref, fullscreen)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context, WidgetRef ref, Widget? child) {
    final subjectName = ref.watch(playExtraProvider.select((e) => e.playExtra.subjectName));
    final (title, sort) = ref.watch(episodesProvider.select((state) {
      final episode = state.asData?.value;
      return (episode?.episodeTitle ?? '', episode?.episodeSort ?? 0);
    }));
    const episodeStyle = TextStyle(color: Colors.white, fontSize: 15);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(subjectName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        if (title.isNotEmpty)
          Row(spacing: 8, children: [
            Text(sort.toString().padLeft(2, '0'), style: episodeStyle),
            Expanded(
                child:
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: episodeStyle)),
          ]),
      ],
    );
  }

  Widget _buildActions(WidgetRef ref, bool fullscreen) {
    final videoUiStateController = ref.read(videoUiProvider.notifier);
    final isDesktop = ref.read(playbackDeviceProvider).isDesktop;
    final (isWideScreen, isContentExpanded) = ref.watch(
      videoUiProvider.select((s) => (s.isWideScreen, s.isContentExpanded)),
    );
    final panelCollapsed = isWideScreen && !isContentExpanded;
    final showCollection = fullscreen || (isDesktop && panelCollapsed);
    // 只在进度跨过零时更新跳过按钮的可见性。
    final showSkip = ref.watch(playStateProvider.select(
      (state) => state.position > Duration.zero,
    ));
    final isLoggedIn = showCollection &&
        ref.watch(isLoggedInProvider.select(
          (state) => state.value ?? false,
        ));
    final collection = isLoggedIn
        ? ref.watch(animeInfoProvider.select((state) {
            final subject = state.asData?.value;
            return subject == null ? null : (id: subject.id, type: subject.interest?.type);
          }))
        : null;
    return Row(
      children: [
        if (showSkip)
          _SkipButton(
            skipDuration: _skipDuration,
            onPressed: _skipAhead,
          ),
        if (collection != null)
          CollectionMenu.icon(
            key: ValueKey(collection.id),
            iconColor: Colors.white,
            iconSize: 29,
            collectType: collectTypeFromApiType(collection.type),
            onOpenChanged: (isOpen) {
              if (isOpen) {
                videoUiStateController.cancelUiTimer();
              } else {
                videoUiStateController.hideControlsUi(
                  duration: const Duration(seconds: 2),
                );
              }
            },
            onCollectTypeChanged: _updateCollectionType,
          ),
        _buildMenu(isWideScreen),
        if (fullscreen || panelCollapsed)
          IconButton(
            padding: EdgeInsets.zero,
            onPressed: _openVideoSource,
            icon: const Icon(
              Icons.reset_tv_outlined,
              size: 29,
              color: Colors.white,
            ),
          ),
        if (isDesktop && !fullscreen && isWideScreen)
          IconButton(
            onPressed: videoUiStateController.toggleContentExpanded,
            padding: EdgeInsets.zero,
            icon: AnimatedRotation(
              turns: isContentExpanded ? 0 : 0.5,
              duration: const Duration(milliseconds: 300),
              child: SvgPicture.asset(
                AssetsPathConstants.rightPanelClose,
                width: 30,
                height: 30,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMenu(bool isWideScreen) {
    final l10n = AppLocalizations.of(context);
    final videoUiStateController = ref.read(videoUiProvider.notifier);
    final menu = JellyMenu<VoidCallback>(
      tooltip: isWideScreen ? l10n.settings : l10n.moreMenu,
      triggerColor: Colors.transparent,
      preferredVerticalDirection: VerticalDirection.down,
      triggerBuilder: (context, open) => isWideScreen
          ? IconButton(
              onPressed: open,
              icon: const Icon(Icons.settings_outlined, size: 29, color: Colors.white))
          : SizedBox.square(
              dimension: 48,
              child: IconButton(
                onPressed: open,
                icon: const Icon(Icons.more_vert, color: Colors.white),
              ),
            ),
      onOpenChanged: (isOpen) {
        if (isOpen) {
          videoUiStateController.cancelUiTimer();
          if (!isWideScreen) setState(() => _moreMenuOpenCount++);
        } else {
          videoUiStateController.hideControlsUi(
            duration: const Duration(seconds: 3),
          );
        }
      },
      onSelected: (action) => action(),
      menuBuilder: isWideScreen
          ? (context, _) => AnimatedSize(
                alignment: Alignment.topRight,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: MediaQuery.removePadding(
                    context: context, removeLeft: true, child: const VideoSettingsMenu()),
              )
          : (_, select) => PlayerMoreMenu(
                key: ValueKey(_moreMenuOpenCount),
                onSelect: select,
                onOpenDanmakuSettings: () => showPlayerSettingsSheet(
                  context: context,
                  label: l10n.danmakuSettings,
                  child: const DanmakuSettingDialog(),
                  onOpen: videoUiStateController.cancelUiTimer,
                  onClose: videoUiStateController.restartControlsAutoHideTimer,
                ),
              ),
    );
    return isWideScreen
        ? menu
        : MediaQuery.removePadding(context: context, removeLeft: true, child: menu);
  }

  void _openVideoSource() {
    final l10n = AppLocalizations.of(context);
    final subjectName = ref.read(playExtraProvider).playExtra.subjectName;
    showPlayerSettingsSheet(
      context: context,
      label: l10n.videoSource,
      forceSide: true,
      child: PlayerSheet(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        forceSide: true,
        builder: (context, scrollController, _) => PlayVideoSourceDialog(
          scrollController: scrollController,
          subjectName: subjectName,
        ),
      ),
    );
  }

  ///顶部信息栏
  Widget _buildTopInfoBar(BuildContext context) {
    return Row(
      children: [
        //网络图标
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 5,
            children: [
              const NetworkIcon(),
              Consumer(builder: (context, ref, child) {
                final speedAsync = ref.watch(networkSpeedStreamProvider(2000));
                final data = speedAsync.asData?.value;
                final download = data?.download ?? 0;
                final upload = data?.upload ?? 0;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (download > 0) ...[
                      const RotatedBox(
                        quarterTurns: 1,
                        child: Icon(
                          Icons.arrow_right_alt_outlined,
                          size: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        formatBytesPerSec(download),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    if (upload > 0) ...[
                      const RotatedBox(
                        quarterTurns: 3,
                        child: Icon(
                          Icons.arrow_right_alt_outlined,
                          size: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        formatBytesPerSec(upload),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      )
                    ],
                  ],
                );
              })
            ],
          ),
        ),
        //系统时间
        Consumer(
          builder: (context, ref, child) {
            final currentTime = ref.watch(
              videoUiProvider.select((state) => state.currentTime),
            );
            return Text(
              currentTime,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            );
          },
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Consumer(builder: (context, ref, child) {
                final canShow = ref.watch(playExtraProvider.select(
                  (state) => !state.isOfflineMode && state.playExtra.subjectId > 0,
                ));
                if (!canShow) return const SizedBox.shrink();
                final onlineUsers = ref.watch(subjectOnlineCountProvider.select(
                  (state) => state.asData?.value.onlineUsers ?? 0,
                ));
                return _OnlineCountIndicator(onlineUsers: onlineUsers);
              }),
              if (ref.read(playbackDeviceProvider).isMobile) ...[
                const SizedBox(width: 8),
                //电池图标
                Consumer(
                  builder: (context, ref, child) {
                    final battery = ref.watch(
                      videoUiProvider.select((state) => state.batteryLevel),
                    );
                    final isCharging = ref.watch(
                      videoUiProvider.select((state) => state.charging),
                    );
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IosBatteryIcon(
                          batteryLevel: battery,
                          isCharging: isCharging,
                          size: 35,
                        ),
                        if (isCharging)
                          const Icon(Icons.flash_on_outlined,
                              size: 13, color: IosBatteryIcon.chargingColor),
                      ],
                    );
                  },
                ),
              ]
            ],
          ),
        )
      ],
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.skipDuration, required this.onPressed});

  final int skipDuration;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.skipSeconds(skipDuration),
      child: IconButton(
        onPressed: onPressed,
        icon: SvgPicture.asset(
          AssetsPathConstants.blockGrove,
          width: 25,
          height: 25,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      ),
    );
  }
}

class _OnlineCountIndicator extends StatelessWidget {
  const _OnlineCountIndicator({required this.onlineUsers});

  final int onlineUsers;

  @override
  Widget build(BuildContext context) {
    if (onlineUsers <= 0) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.totalWatchers,
      child: SizedBox(
        height: 18,
        child: Row(
          spacing: 2,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: Center(
                child: Icon(
                  Icons.people_outline_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(
              height: 18,
              child: Center(
                child: Text(
                  onlineUsers.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
