import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/play/presentation/widgets/content/recommendations.dart';
import 'package:anime_flow/features/play/presentation/widgets/content/danmaku_card.dart';
import 'package:anime_flow/features/play/presentation/widgets/content/episodes.dart';
import 'package:anime_flow/features/play/presentation/widgets/content/resources.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/core/network/core/flow_response.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_provider.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/args/video_resource_download_route_args.dart';
import 'package:anime_flow/shared/widgets/collection_menu.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_source_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_state_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_query_providers.dart';
import 'package:anime_flow/features/play/presentation/widgets/dialog/play_video_source_dialog.dart';
import 'package:anime_flow/features/play/presentation/widgets/dialog/episodes_dialog.dart';
import 'package:anime_flow/features/play/presentation/widgets/loading_animation.dart';
import 'package:anime_flow/features/play/presentation/widgets/player_settings_sheet.dart';
import 'package:anime_flow/features/anime_info/presentation/widgets/anime_info_view.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_args_provider.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:anime_flow/features/subject_episodes/application/subject_episodes_provider.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';

@Dependencies([
  playExtra,
  AnimeInfo,
  Episodes,
  playSession,
  PlayStateNotifier,
  VideoUiNotifier,
  VideoSourceNotifier,
  DanmakuStateNotifier,
  recommendation,
  animeInfoArgs,
  SubjectComments,
  SubjectStills,
  SubjectCharacters,
  SubjectProducers,
  SubjectRelated,
])
class IntroduceView extends StatefulWidget {
  const IntroduceView({super.key});

  @override
  State<IntroduceView> createState() => _IntroduceViewState();
}

class _IntroduceViewState extends State<IntroduceView>
    with AutomaticKeepAliveClientMixin {
  bool _detailsOpen = false;

  Future<void> _showDetails() async {
    if (_detailsOpen) return;
    _detailsOpen = true;
    var busy = false;
    try {
      await showPlayerSettingsSheet(
        context: context,
        label: AppLocalizations.of(context).detailsTitle,
        child: PlayerSheet(
          closeOnMinExtent: true,
          builder: (context, scrollController, isBottomSheet) =>
              MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            removeTop: true,
            child: StatefulBuilder(
              builder: (context, setSheetState) => Consumer(
                builder: (context, ref, _) {
                  Future<void> play(Future<void> Function() action) async {
                    if (busy || !context.mounted) return;
                    final route = ModalRoute.of(context);
                    if (route == null || !route.isActive) return;

                    setSheetState(() => busy = true);
                    try {
                      await action();
                      if (context.mounted && route.isCurrent) {
                        Navigator.of(context).pop();
                      }
                    } catch (error) {
                      if (context.mounted && route.isActive) {
                        NotificationToast.show(
                          error.toString(),
                          title: AppLocalizations.of(context).error,
                        );
                      }
                    } finally {
                      busy = false;
                      if (context.mounted) setSheetState(() {});
                    }
                  }

                  return AbsorbPointer(
                    absorbing: busy,
                    child: AnimeInfoView(
                      scrollController: scrollController,
                      onPlay: () => play(
                        () => ref.read(playSessionProvider).startPlaying(),
                      ),
                      onPlayEpisode: (id) =>
                          play(() => _selectDetailsEpisode(context, ref, id)),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    } finally {
      _detailsOpen = false;
    }
  }

  Future<void> _selectDetailsEpisode(
    BuildContext context,
    WidgetRef ref,
    int episodeId,
  ) async {
    final route = ModalRoute.of(context);
    final extra = ref.read(playExtraProvider);
    if (!extra.isOfflineMode) {
      await ref
          .read(subjectEpisodesProvider(extra.playExtra.subjectId).notifier)
          .loadUntilEpisodeId(episodeId);
    }
    if (!context.mounted || route?.isActive != true) return;
    final current = await ref.read(episodesProvider.future);
    if (!context.mounted || route?.isActive != true) return;
    if (current.episodeId == episodeId) {
      await ref.read(playSessionProvider).startPlaying();
      return;
    }
    ref.read(episodesProvider.notifier).selectEpisode(episodeId);
  }

  void _loadMoreEpisodes(WidgetRef ref, {bool retry = false}) {
    final extra = ref.read(playExtraProvider);
    if (extra.isOfflineMode) return;
    final provider = subjectEpisodesProvider(extra.playExtra.subjectId);
    final state = ref.read(provider).asData?.value;
    if (state == null ||
        !state.hasMore ||
        state.isLoadingMore ||
        (!retry && state.loadMoreError != null)) {
      return;
    }
    ref.read(provider.notifier).loadMore();
  }

  void _retryEpisodes(WidgetRef ref) {
    final extra = ref.read(playExtraProvider);
    if (extra.isOfflineMode) return;
    ref
        .read(subjectEpisodesProvider(extra.playExtra.subjectId).notifier)
        .retry();
  }

  Future<void> _updateEpisodeWatched(WidgetRef ref, EpisodeData episode) async {
    if (ref.read(playExtraProvider).isOfflineMode) return;
    try {
      await ref.read(playSessionProvider).updateEpisodeWatched(
            episode.id,
            watched: episode.watched != true,
          );
    } on AnimeFlowApiException catch (e) {
      if (!mounted) return;
      NotificationToast.show(e.message, title: '更新失败');
    } catch (e) {
      if (!mounted) return;
      NotificationToast.show(e.toString(), title: '更新失败');
    }
  }

  void _showEpisodes() {
    showPlayerSettingsSheet(
      context: context,
      label: AppLocalizations.of(context).episodeSelection,
      child: PlayerSheet(
        closeOnMinExtent: true,
        builder: (context, controller, isBottomSheet) => Consumer(
          builder: (context, ref, _) => EpisodesDialog(
            scrollController: controller,
            isSelectedIcon: LoadingAnimation(
              size: 30,
              isPlaying: ref.watch(playStateProvider.select((s) => s.playing)),
            ),
            onEpisodeLongPress: ref.watch(playExtraProvider).isOfflineMode
                ? null
                : (episode) => _updateEpisodeWatched(ref, episode),
          ),
        ),
      ),
    );
  }

  void _showSourceDrawer(String subjectName) {
    showPlayerSettingsSheet(
      context: context,
      label: AppLocalizations.of(context).videoSource,
      child: PlayerSheet(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        avoidKeyboard: true,
        initialSize: 0.60,
        snapSizes: const [0.3, 0.52, 0.95],
        closeOnMinExtent: true,
        builder: (context, scrollController, isBottomSheet) =>
            PlayVideoSourceDialog(
          keyboardInsetHandled: isBottomSheet,
          scrollController: scrollController,
          subjectName: subjectName,
        ),
      ),
    );
  }

  Future<void> _openSourcePage(String videoUrl) async {
    await launchUrl(Uri.parse(videoUrl.trim()),
        mode: LaunchMode.externalApplication);
  }

  Future<void> _copySourcePage(String videoUrl) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: videoUrl.trim()));
    NotificationToast.show(l10n.sourceLinkCopied, title: l10n.copied);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final paddingOf = MediaQuery.paddingOf(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
              left: 10, top: 10, right: 10, bottom: paddingOf.bottom + 10),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Consumer(builder: (context, ref, child) {
                  final extra = ref.watch(playExtraProvider).playExtra;
                  final isLoggedIn =
                      ref.watch(isLoggedInProvider).value ?? false;
                  final subject = ref.watch(animeInfoProvider).asData?.value;
                  final l10n = AppLocalizations.of(context);

                  return Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _showDetails,
                          borderRadius: BorderRadius.circular(10),
                          child: Text(
                            extra.subjectName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.left,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (isLoggedIn && subject != null)
                        CollectionMenu.icon(
                          key: ValueKey(extra.subjectId),
                          collectType:
                              collectTypeFromApiType(subject.interest?.type),
                          iconSize: 25,
                          onCollectTypeChanged: (newType) async {
                            try {
                              await ref
                                  .read(animeInfoProvider.notifier)
                                  .updateCollectionType(newType.value);
                            } on AnimeFlowApiException catch (e) {
                              NotificationToast.show(
                                e.message,
                                title: l10n.updateFailed,
                              );
                              rethrow;
                            } catch (e) {
                              NotificationToast.show(
                                e.toString(),
                                title: l10n.updateFailed,
                              );
                              rethrow;
                            }
                          },
                        ),
                    ],
                  );
                }),
                //章节
                Consumer(builder: (context, ref, child) {
                  final l10n = AppLocalizations.of(context);
                  final episodesAsync = ref.watch(episodesProvider);
                  final episodes = episodesAsync.value?.episodes?.data;
                  final extra = ref.watch(playExtraProvider);
                  final isPlaying = ref.watch(
                    playStateProvider.select((state) => state.playing),
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsetsGeometry.only(left: 5),
                            child: Text(l10n.episodeSelection),
                          ),
                          if (episodes != null && episodes.isNotEmpty)
                            Row(
                              children: [
                                IconButton(
                                    onPressed: () {
                                      appNavigatorOf(context)
                                          .openVideoResourceDownload<void>(
                                        VideoResourceDownloadRouteArgs(
                                          subjectName:
                                              extra.playExtra.subjectName,
                                          subjectAliases:
                                              extra.playExtra.subjectAliases,
                                          subjectCover:
                                              extra.playExtra.subjectCover,
                                          episodes: episodes,
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.download_rounded)),
                                IconButton(
                                  onPressed: _showEpisodes,
                                  icon: const Icon(
                                      Icons.format_list_numbered_rounded),
                                  tooltip: l10n.episodeSelection,
                                ),
                              ],
                            ),
                        ],
                      ),
                      EpisodesListView(
                        episodesAsync: episodesAsync,
                        subjectCover: extra.playExtra.subjectCover,
                        isPlaying: isPlaying,
                        onEpisodeSelected: (episode) => ref
                            .read(episodesProvider.notifier)
                            .selectEpisode(episode.id),
                        onToggleWatched: extra.isOfflineMode
                            ? null
                            : (episode) => _updateEpisodeWatched(ref, episode),
                        onLoadMore: () => _loadMoreEpisodes(ref),
                        onRetry: () => _retryEpisodes(ref),
                        onRetryLoadMore: () =>
                            _loadMoreEpisodes(ref, retry: true),
                      ),
                    ],
                  );
                }),
                //数据源
                Consumer(builder: (context, ref, child) {
                  final state = ref.watch(videoSourceProvider);
                  return VideoResourcesView(
                    isSearchCompleted: state.isSearchCompleted,
                    source: state.selectedPlaybackSource,
                    onSwitchSource: () => _showSourceDrawer(
                        ref.read(playExtraProvider).playExtra.subjectName),
                    onOpenSourcePage: _openSourcePage,
                    onCopySourcePage: _copySourcePage,
                  );
                }),
                //弹幕
                const DanmakuCard(),
                const RecommendationsView(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
