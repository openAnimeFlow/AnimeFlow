import 'dart:math' as math;

import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/features/play/presentation/widgets/loading_animation.dart';
import 'package:anime_flow/features/play/presentation/widgets/episode_load_more_error.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:anime_flow/features/play/domain/episodes_data.dart';

class EpisodesListView extends StatefulWidget {
  const EpisodesListView({
    super.key,
    required this.episodesAsync,
    required this.subjectCover,
    required this.isPlaying,
    required this.onEpisodeSelected,
    required this.onLoadMore,
    required this.onRetry,
    required this.onRetryLoadMore,
    this.onToggleWatched,
  });

  final AsyncValue<EpisodesData> episodesAsync;
  final String subjectCover;
  final bool isPlaying;
  final ValueChanged<EpisodeData> onEpisodeSelected;
  final ValueChanged<EpisodeData>? onToggleWatched;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;
  final VoidCallback onRetryLoadMore;

  @override
  State<EpisodesListView> createState() => _EpisodesListViewState();
}

class _EpisodesListViewState extends State<EpisodesListView> {
  final controller = ScrollController();

  (int, double)? _lastScrollTarget;
  static const double _spacing = 10;
  static const double _coverWidth = 127;
  static const double _indicatorSize = 35;
  static const double _loadMoreTriggerDistance = 80;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    controller.removeListener(_onScroll);
    controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      controller.position.pointerScroll(event.scrollDelta.dy);
    });
  }

  void _onScroll() {
    if (!controller.hasClients) return;
    final position = controller.position;
    if (position.pixels >=
        position.maxScrollExtent - _loadMoreTriggerDistance) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return widget.episodesAsync.when(
      skipLoadingOnReload: true,
      loading: () => Column(
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
          Text(l10n.fetchingEpisodes),
        ],
      ),
      error: (error, _) => _buildLoadError(error),
      data: (episodesState) {
        final episodes = episodesState.episodes?.data ?? const <EpisodeData>[];
        final selectedEpisodeId = episodesState.episodeId;
        final itemCount =
            episodes.length + (episodesState.isLoadingMore ? 1 : 0);
        return Column(
          children: [
            if (episodes.isEmpty)
              Text(l10n.noEpisodeData)
            else
              _buildEpisodes(episodes, selectedEpisodeId, itemCount),
            if (episodesState.loadMoreError case final error?)
              EpisodeLoadMoreError(
                error: error,
                onRetry: widget.onRetryLoadMore,
              ),
          ],
        );
      },
    );
  }

  Widget _buildLoadError(Object error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context).episodeLoadFailed),
            const SizedBox(height: 8),
            Text(
              '$error',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: widget.onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEpisodes(
    List<EpisodeData> episodes,
    int selectedEpisodeId,
    int itemCount,
  ) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final itemWidth = itemCount == 1 ? width : math.min(width * 0.88, 340.0);
      final target = (selectedEpisodeId, itemWidth);
      if (_lastScrollTarget != target) {
        _lastScrollTarget = target;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !controller.hasClients ||
              _lastScrollTarget != target) {
            return;
          }
          final index = episodes.indexWhere((e) => e.id == selectedEpisodeId);
          if (index < 0) return;
          final offset = index * (itemWidth + _spacing);
          controller.animateTo(
            offset.clamp(0.0, controller.position.maxScrollExtent),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        });
      }

      final behavior = ScrollConfiguration.of(context);
      return SizedBox(
        height: (76 + (width - 330) / 2).clamp(76.0, 96.0),
        child: Listener(
          onPointerSignal: _onPointerSignal,
          child: ScrollConfiguration(
            behavior: behavior.copyWith(
              dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
            ),
            child: ListView.separated(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemExtentBuilder: (index, _) =>
                  index.isOdd ? _spacing : itemWidth,
              separatorBuilder: (_, __) => const SizedBox.shrink(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= episodes.length) {
                  return const Center(
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                final episode = episodes[index];
                return _buildEpisodeListTile(
                  episode,
                  isSelected: selectedEpisodeId == episode.id,
                );
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEpisodeListTile(
    EpisodeData episode, {
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final watched = episode.watched == true;
    final cardColor = theme.cardTheme.color ??
        (theme.useMaterial3 ? colors.surfaceContainerLow : theme.cardColor);

    final coverUrl = episode.cover;
    final cover = SizedBox(
      width: _coverWidth,
      height: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: colors.surfaceContainerHighest,
            child: AnimationNetworkImage(
              url: coverUrl != null && coverUrl.isNotEmpty
                  ? coverUrl
                  : widget.subjectCover,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Colors.black54, Colors.transparent],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Text(
                episode.sort.toString().padLeft(2, '0'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
    final details = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  episode.nameCN.isEmpty ? episode.name : episode.nameCN,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.2),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (episode.type != 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          episodesTypeLabels[episode.type] ?? '',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    if (episode.airdate.isNotEmpty)
                      Text(
                        episode.airdate,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // if (isSelected)
        //   LoadingAnimation(
        //     size: _indicatorSize,
        //     isPlaying: widget.isPlaying,
        //   ),
      ],
    );

    return Material(
      color: watched ? colors.surfaceContainerHighest : cardColor,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      animationDuration: Duration.zero,
      child: InkWell(
        onTap: () => widget.onEpisodeSelected(episode),
        onLongPress: widget.onToggleWatched == null
            ? null
            : () => widget.onToggleWatched!(episode),
        child: Row(
          children: [
            cover,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: details,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
