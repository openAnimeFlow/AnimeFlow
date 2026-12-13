import 'package:anime_flow/features/anime_info/presentation/widgets/portrait_card_skeleton.dart';
import 'package:anime_flow/shared/models/bangumi/actor_item.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/characters_provider.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/args/character_info_extra.dart';
import 'package:anime_flow/core/utils/bgm_utils.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/shared/widgets/no_more_indicator.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

/// 角色列表页面
@Dependencies([CharactersList])
class CharacterPage extends StatefulWidget {
  const CharacterPage({super.key});

  @override
  State<CharacterPage> createState() => _CharacterPageState();
}

class _CharacterPageState extends State<CharacterPage> {
  final ScrollController _scrollController = ScrollController();
  bool _autoFillChecked = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int _calculateCrossAxisCount(double screenWidth) {
    const minItemWidth = 320.0;
    if (screenWidth < 450) return 1;
    return (screenWidth / minItemWidth).floor().clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const maxWidth = 1400.0;
    const double itemHeight = 160.0;

    return Consumer(
      builder: (context, ref, _) {
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollUpdateNotification &&
                notification.metrics.axis == Axis.vertical) {
              ref.read(charactersListProvider.notifier).onScroll(
                    pixels: notification.metrics.pixels,
                    maxScrollExtent: notification.metrics.maxScrollExtent,
                  );
            }
            return false;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Consumer(
                builder: (context, ref, _) {
                  final charactersAsync = ref.watch(charactersListProvider);
                  final total = charactersAsync.asData?.value.characters.total;
                  return Text(
                    '${l10n.charactersTitle}${total != null ? '($total)' : ''}',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                final safePadding = MediaQuery.paddingOf(context);
                final safeWidth =
                    (constraints.maxWidth - safePadding.horizontal)
                        .clamp(0.0, constraints.maxWidth);
                final contentWidth = safeWidth.clamp(0.0, maxWidth);
                final sidePadding = (safeWidth - contentWidth) / 2 + 10;
                final crossAxisCount =
                    _calculateCrossAxisCount(contentWidth - 32);

                return Consumer(
                  builder: (context, ref, _) {
                    final charactersAsync = ref.watch(charactersListProvider);

                    return charactersAsync.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (_, __) => Center(
                        child: Text(l10n.charactersLoadFailed),
                      ),
                      data: (viewState) {
                        final charactersData = viewState.characters;
                        final skeletonCount = viewState.isLoadingMore ? 3 : 0;
                        if (charactersData.data.isEmpty) {
                          return Center(
                            child: Text(l10n.noCharacters),
                          );
                        }

                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (_autoFillChecked ||
                              !_scrollController.hasClients) {
                            return;
                          }
                          _autoFillChecked = true;
                          ref
                              .read(charactersListProvider.notifier)
                              .maybeAutoFillShortContent(
                                _scrollController.position.maxScrollExtent,
                              );
                        });

                        return CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                sidePadding + safePadding.left,
                                10,
                                sidePadding + safePadding.right,
                                10 + safePadding.bottom,
                              ),
                              sliver: SliverMainAxisGroup(slivers: [
                                SliverGrid.builder(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    mainAxisExtent: itemHeight,
                                  ),
                                  itemCount: charactersData.data.length +
                                      skeletonCount,
                                  itemBuilder: (context, index) {
                                    if (index >= charactersData.data.length) {
                                      final offset =
                                          index - charactersData.data.length;
                                      return Semantics(
                                        label:
                                            offset == 0 ? l10n.loading : null,
                                        child:
                                            PortraitCardSkeleton(index: offset),
                                      );
                                    }
                                    final characterData =
                                        charactersData.data[index];
                                    return _buildCharacterCard(
                                      context,
                                      characterData,
                                      itemHeight,
                                    );
                                  },
                                ),
                                if (!viewState.hasMore)
                                  const SliverToBoxAdapter(
                                      child: NoMoreIndicator()),
                              ]),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCharacterCard(
    BuildContext context,
    CharacterActorData characterData,
    double itemHeight,
  ) {
    final disabledColor = Theme.of(context).disabledColor;
    final primary = Theme.of(context).colorScheme.primary;
    const textFontWeight = FontWeight.w600;

    return SizedBox(
      height: itemHeight,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          appNavigatorOf(context).openCharacterInfo<void>(
              id: characterData.character.id,
              name: characterData.character.nameCN.isNotEmpty
                  ? characterData.character.nameCN
                  : characterData.character.name,
              image: characterData.character.images.large,
              extra: CharacterInfoExtra(
                characterId: characterData.character.id,
                characterName: characterData.character.name,
                characterImage: characterData.character.images.large,
                casts: characterData.casts,
              ));
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: itemHeight,
              width: 110,
              child: Hero(
                tag: 'character:${characterData.character.images.large}',
                child: AnimationNetworkImage(
                  alignment: Alignment.topCenter,
                  borderRadius: BorderRadius.circular(10),
                  url: characterData.character.images.medium,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    characterData.character.nameCN.isEmpty
                        ? characterData.character.name
                        : characterData.character.nameCN,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (characterData.character.nameCN.isNotEmpty &&
                      characterData.character.nameCN !=
                          characterData.character.name) ...[
                    const SizedBox(height: 2),
                    Text(
                      characterData.character.name,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: textFontWeight,
                        color: disabledColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(
                      BgmUtils.getCharacterType(characterData.type),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: textFontWeight,
                        color: primary,
                      ),
                    ),
                  ),
                  if (characterData.character.info.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      characterData.character.info,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: textFontWeight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const Spacer(),
                  if (characterData.actors.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: characterData.actors.take(2).map((actor) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (actor.images.medium.isNotEmpty) ...[
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: AnimationNetworkImage(
                                  borderRadius: BorderRadius.circular(6),
                                  url: actor.images.medium,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                actor.nameCN ?? actor.name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: textFontWeight,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
