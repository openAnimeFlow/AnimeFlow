import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/producers_provider.dart';
import 'package:anime_flow/shared/models/bangumi/producers_item.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/args/image_viewer_extra.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/features/anime_info/presentation/widgets/portrait_card_skeleton.dart';
import 'package:anime_flow/shared/widgets/image_preview.dart';
import 'package:anime_flow/shared/widgets/no_more_indicator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ProducersPage extends StatelessWidget {
  const ProducersPage({super.key, required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context) {
    final provider = producersListProvider(subjectId);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Consumer(builder: (context, ref, _) {
          final total = ref.watch(provider.select((state) => state.total));
          return Text(
            '${l10n.producersTitle}${total == null ? '' : '($total)'}',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          );
        }),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final safePadding = MediaQuery.paddingOf(context);
          final safeWidth = (constraints.maxWidth - safePadding.horizontal)
              .clamp(0.0, constraints.maxWidth);
          final width = safeWidth.clamp(0.0, 1400.0);
          final columns = ((width - 32) / 320).floor().clamp(1, 4);
          final scale = MediaQuery.textScalerOf(context).scale(20) / 20;
          final padding = safePadding +
              EdgeInsets.symmetric(
                horizontal: (safeWidth - width) / 2 + 10,
                vertical: 10,
              );
          final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 160 * scale.clamp(1.0, double.infinity),
          );
          return Consumer(builder: (context, ref, _) {
            final state = ref.watch(provider);
            final loading = state.status == ProducersStatus.loading;
            final skeletonCount = loading ? 3 : 0;
            if (state.items.isEmpty && !loading) {
              return Padding(
                padding: safePadding,
                child: Center(
                  child: state.status == ProducersStatus.failed
                      ? TextButton(
                          onPressed: ref.read(provider.notifier).loadMore,
                          child: Text('${l10n.loadFailed} · ${l10n.retry}'),
                        )
                      : Text(l10n.noData),
                ),
              );
            }
            final grid = SliverGrid.builder(
              gridDelegate: gridDelegate,
              itemCount: state.items.length + skeletonCount,
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  final offset = index - state.items.length;
                  return Semantics(
                    label: offset == 0 ? l10n.loading : null,
                    child: PortraitCardSkeleton(index: offset),
                  );
                }
                if (index == state.items.length - 1) {
                  ref.read(provider.notifier).onEndVisible();
                }
                return _ProducerCard(item: state.items[index], index: index);
              },
            );
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      grid,
                      if (!state.hasMore)
                        const SliverToBoxAdapter(child: NoMoreIndicator()),
                    ],
                  ),
                ),
              ],
            );
          });
        },
      ),
    );
  }
}

class _ProducerCard extends StatelessWidget {
  const _ProducerCard({required this.item, required this.index});

  final StaffData item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final staff = item.staff;
    final name = staff.nameCN?.trim() ?? '';
    final medium = staff.images?.medium.trim() ?? '';
    final large = staff.images?.large.trim() ?? '';
    final preview = large.isNotEmpty ? large : medium;
    final heroTag = ImageViewer.heroTagFor(preview, index);
    final avatar = AnimationNetworkImage(
      url: preview.isEmpty ? Constants.notImage : preview,
      borderRadius: BorderRadius.circular(10),
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
    );
    final positions = item.positions
        .map((position) =>
            position.type.cn.isEmpty ? position.type.jp : position.type.cn)
        .where((label) => label.isNotEmpty)
        .toSet()
        .join(' · ');
    const detailStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.w600);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          height: 160,
          child: preview.isEmpty || preview == Constants.notImage
              ? avatar
              : InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => appNavigatorOf(context).openImagePreview<void>(
                    ImageViewerRouteArgs(
                        imageUrls: [preview], heroTag: heroTag),
                  ),
                  child: Hero(tag: heroTag, child: avatar),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? staff.name : name,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (name.isNotEmpty && name != staff.name) ...[
                const SizedBox(height: 2),
                Text(
                  staff.name,
                  style: detailStyle.copyWith(color: theme.disabledColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (positions.isNotEmpty)
                Tooltip(
                  message: positions,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(
                      positions,
                      style: detailStyle.copyWith(
                          color: theme.colorScheme.primary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              if (staff.info.isNotEmpty) ...[
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    staff.info,
                    style: detailStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
