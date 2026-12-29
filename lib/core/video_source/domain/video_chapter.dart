/// 站点线路中的一个剧集条目。
class VideoEpisode {
  const VideoEpisode({
    required this.episodeSort,
    required this.url,
  });

  final int episodeSort;

  /// 剧集页的相对地址或绝对地址。
  final String url;
}

/// 一个视频站点返回的播放线路。
class VideoChapterLine {
  const VideoChapterLine({
    required this.lineName,
    required this.episodes,
  });

  final String lineName;
  final List<VideoEpisode> episodes;
}
