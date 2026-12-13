import 'package:anime_flow/shared/models/player/bangumi/episodes_item.dart';

class VideoResourceDownloadRouteArgs {
  VideoResourceDownloadRouteArgs({
    required this.subjectName,
    List<String> subjectAliases = const [],
    required this.subjectCover,
    required List<EpisodeData> episodes,
  })  : subjectAliases = List.unmodifiable(subjectAliases),
        episodes = List.unmodifiable(episodes);

  final String subjectName;
  final List<String> subjectAliases;
  final String subjectCover;
  final List<EpisodeData> episodes;
}
