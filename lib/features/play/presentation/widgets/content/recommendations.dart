import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/shared/models/bangumi/subject_item.dart';
import 'package:anime_flow/shared/models/bangumi/subject_recommendation.dart';
import 'package:anime_flow/core/network/core/flow_response.dart';
import 'package:anime_flow/features/play/presentation/providers/play_query_providers.dart';
import 'package:anime_flow/shared/navigation/args/info_route_extra.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:url_launcher/url_launcher.dart';

@Dependencies([recommendation])
class RecommendationsView extends ConsumerWidget {
  const RecommendationsView({super.key});

  static const _coverWidth = 80.0;
  static const _coverHeight = 116.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recommendations = ref.watch(recommendationProvider);

    return recommendations.when(
      loading: () => _buildSection(
        l10n: l10n,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: LinearProgressIndicator(),
        ),
      ),
      error: (error, _) => _buildSection(
        l10n: l10n,
        child: _buildRecommendationError(
          context,
          message: resolveAnimeFlowErrorMessage(
            error,
            fallback: l10n.recommendationLoadFailed,
          ),
          onRetry: () => ref.invalidate(recommendationProvider),
          retryLabel: l10n.retry,
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildSection(
          l10n: l10n,
          child: Column(
            spacing: 10,
            children: [
              for (final item in items)
                switch (item) {
                  RecommendedSubject(:final subject) =>
                    _buildRecommendationCard(context, subject),
                  RecommendationAd() => _buildAdCard(context, item),
                },
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection({
    required Widget child,
    required AppLocalizations l10n,
  }) {
    return Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Text(
            l10n.recommendationsTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildAdCard(BuildContext context, RecommendationAd ad) {
    final l10n = AppLocalizations.of(context);
    return _buildCard(
      context,
      title: ad.title.isEmpty ? ad.url.host : ad.title,
      description: ad.description,
      cover: ad.cover,
      onTap: () async {
        await launchUrl(ad.url, mode: LaunchMode.externalApplication);
      },
      metadata: [
        Text(l10n.recommendationAd, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildRecommendationCard(BuildContext context, Subject subject) {
    final title = subject.nameCN.isEmpty ? subject.name : subject.nameCN;
    final rating = subject.rating;
    final metadata = [
      if (rating.score > 0)
        _buildRecommendationMeta(
          context,
          icon: Icons.star_rounded,
          label: rating.score.toStringAsFixed(1),
        ),
      if (rating.rank > 0)
        _buildRecommendationMeta(
          context,
          icon: Icons.leaderboard_rounded,
          label: '#${rating.rank}',
        ),
      if (rating.total > 0)
        _buildRecommendationMeta(
          context,
          icon: Icons.people_alt_rounded,
          label: '${rating.total}',
        ),
    ];

    return _buildCard(
      context,
      title: title,
      description: subject.info,
      cover: subject.images.large.isNotEmpty
          ? subject.images.large
          : subject.images.common,
      metadata: metadata,
      onTap: () => appNavigatorOf(context).openAnimeInfoFromExtra<void>(
        InfoRouteExtra(
            id: subject.id, name: title, image: subject.images.large),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required String description,
    required String cover,
    required List<Widget> metadata,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final coverUrl = cover.trim();
    final coverPlaceholder = ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined,
            color: colorScheme.onSurfaceVariant, size: 28),
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _coverWidth,
              height: _coverHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: coverUrl.isEmpty
                    ? coverPlaceholder
                    : AnimationNetworkImage(
                        url: coverUrl,
                        fit: BoxFit.cover,
                        errorWidget: coverPlaceholder,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _coverHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (description.isNotEmpty)
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    if (metadata.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: metadata,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationMeta(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationError(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
    required String retryLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
