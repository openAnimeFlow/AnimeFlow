import 'package:anime_flow/core/video_source/application/chapter_collection_service.dart';
import 'package:anime_flow/core/video_source/domain/video_chapter.dart';
import 'package:anime_flow/core/video_source/domain/video_source_catalog.dart';
import 'package:anime_flow/shared/models/player/play/video/episode_resources_item.dart';
import 'package:anime_flow/shared/models/player/play/video/resources_item.dart';

/// 将界面资源列表投影为纯业务选源目录。
extension VideoSourceCatalogPresentation on List<ResourcesItem> {
  List<VideoSourceCatalogItem> toVideoSourceCatalog() {
    return [
      for (var websiteIndex = 0; websiteIndex < length; websiteIndex++)
        VideoSourceCatalogItem(
          websiteName: this[websiteIndex].websiteName,
          websiteIcon: this[websiteIndex].websiteIcon,
          baseUrl: this[websiteIndex].baseUrl,
          chapters: [
            for (final chapter in this[websiteIndex].episodeResources)
              VideoChapterSource(
                resourceTitle: chapter.subjectsTitle,
                lineName: chapter.lineNames,
                matchRatio: chapter.matchRatio,
                episodes: [
                  for (final episode in chapter.episodes)
                    VideoEpisode(
                      episodeSort: episode.episodeSort,
                      url: episode.like,
                    ),
                ],
              ),
          ],
        ),
    ];
  }
}

/// 将核心章节结果适配为播放器和下载共用的界面线路模型。
extension CollectedChaptersPresentation on List<CollectedChapterSource> {
  List<EpisodeResourcesItem> toEpisodeResourcesItems() {
    return [
      for (final chapter in this)
        EpisodeResourcesItem(
          subjectsTitle: chapter.subjectsTitle,
          lineNames: chapter.lineName,
          matchRatio: chapter.matchRatio,
          episodes: [
            for (final episode in chapter.episodes)
              Episode(
                episodeSort: episode.episodeSort,
                like: episode.url,
              ),
          ],
        ),
    ];
  }
}
