import 'dart:math' as math;

import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/args/image_viewer_extra.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/shared/widgets/image_preview.dart';
import 'package:material_ui/material_ui.dart';

class AnimePreviewPage extends StatelessWidget {
  final List<String> images;
  final String? title;

  const AnimePreviewPage({super.key, required this.images, this.title});

  @override
  Widget build(BuildContext context) {
    const maxContentWidth = 2000.0;
    const itemWidth = 320.0;
    const innerPadding = 16.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('${title ?? '预览图'} (${images.length})'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final safeWidth = math.max(
            0.0,
            constraints.maxWidth - MediaQuery.paddingOf(context).horizontal,
          );
          final sidePadding =
              math.max(0.0, (safeWidth - maxContentWidth) / 2) + innerPadding;
          final gridWidth = safeWidth - sidePadding * 2;
          final crossAxisCount = (gridWidth / itemWidth).floor().clamp(2, 7);

          return CustomScrollView(
            semanticChildCount: images.length,
            slivers: [
              SliverSafeArea(
                top: false,
                sliver: SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sidePadding,
                    vertical: innerPadding,
                  ),
                  sliver: SliverGrid.builder(
                    itemCount: images.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 16 / 9,
                    ),
                    itemBuilder: (context, index) {
                      final image = images[index];
                      final heroTag = ImageViewer.heroTagFor(image, index);
                      return GestureDetector(
                        onTap: () =>
                            appNavigatorOf(context).openImagePreview<void>(
                          ImageViewerRouteArgs(
                            imageUrls: images,
                            initialIndex: index,
                            heroTag: heroTag,
                          ),
                        ),
                        child: Hero(
                          tag: heroTag,
                          child: AnimationNetworkImage(
                            url: image,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
