import 'dart:async';

import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/crawler/playback_reference.dart';
import 'package:anime_flow/core/crawler/rule_engine.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:dio/dio.dart';

class ApiPlaybackResolver {
  ApiPlaybackResolver(this._loadRule);

  final Future<CrawlConfigItem?> Function(String name) _loadRule;
  final _engine = RuleEngine();

  Future<String> resolve(PlaybackReference reference, Future<void> cancelled) async {
    final token = CancelToken();
    unawaited(cancelled.then((_) => token.cancel()));
    final config = await _loadRule(reference.rule);
    if (config == null) throw const VideoSourceNotFoundException();
    return _engine.fetchPlayback(config, reference, cancelToken: token);
  }
}
