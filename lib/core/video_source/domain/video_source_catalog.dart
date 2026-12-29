import 'package:anime_flow/core/video_source/domain/video_chapter.dart';

class VideoSourceCatalogItem {
  const VideoSourceCatalogItem({
    required this.websiteName,
    required this.websiteIcon,
    required this.baseUrl,
    required this.chapters,
  });

  final String websiteName;
  final String websiteIcon;
  final String baseUrl;
  final List<VideoChapterSource> chapters;
}

/// 搜索结果对应到某个站点后的线路与匹配信息。
class VideoChapterSource {
  const VideoChapterSource({
    required this.resourceTitle,
    required this.lineName,
    required this.matchRatio,
    required this.episodes,
  });

  final String resourceTitle;
  final String lineName;
  final double matchRatio;
  final List<VideoEpisode> episodes;
}

/// 某个站点中可用于指定集数的来源。
class EpisodeSourceCandidate {
  const EpisodeSourceCandidate({
    required this.websiteIndex,
    required this.chapterIndex,
    required this.website,
    required this.chapter,
    required this.episode,
  });

  final int websiteIndex;
  final int chapterIndex;
  final VideoSourceCatalogItem website;
  final VideoChapterSource chapter;
  final VideoEpisode episode;
}

/// 剧集对应和候选排序的统一入口。
class EpisodeSourceMatcher {
  static bool matchesEpisode(VideoEpisode episode, num episodeNumber) =>
      episode.episodeSort == episodeNumber;

  static T? findEpisode<T extends VideoEpisode>(
    List<T> episodes,
    num episodeNumber,
  ) {
    for (final episode in episodes) {
      if (matchesEpisode(episode, episodeNumber)) return episode;
    }
    return null;
  }

  static List<EpisodeSourceCandidate> buildCandidates(
    List<VideoSourceCatalogItem> catalog, {
    required num episodeIndex,
    String? preferredWebsiteName,
  }) {
    final candidates = <EpisodeSourceCandidate>[];
    for (var websiteIndex = 0; websiteIndex < catalog.length; websiteIndex++) {
      final website = catalog[websiteIndex];
      for (var chapterIndex = 0; chapterIndex < website.chapters.length; chapterIndex++) {
        final chapter = website.chapters[chapterIndex];
        final episode = findEpisode(chapter.episodes, episodeIndex);
        if (episode == null) continue;
        candidates.add(EpisodeSourceCandidate(
          websiteIndex: websiteIndex,
          chapterIndex: chapterIndex,
          website: website,
          chapter: chapter,
          episode: episode,
        ));
      }
    }

    candidates.sort((a, b) {
      if (preferredWebsiteName != null && preferredWebsiteName.isNotEmpty) {
        final aPreferred = a.website.websiteName == preferredWebsiteName;
        final bPreferred = b.website.websiteName == preferredWebsiteName;
        if (aPreferred != bPreferred) return aPreferred ? -1 : 1;
      }
      final matchRatioCompare = b.chapter.matchRatio.compareTo(a.chapter.matchRatio);
      if (matchRatioCompare != 0) return matchRatioCompare;
      return a.websiteIndex.compareTo(b.websiteIndex);
    });
    return candidates;
  }
}
