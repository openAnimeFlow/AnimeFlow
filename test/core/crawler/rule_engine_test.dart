import 'dart:async';

import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:anime_flow/core/crawler/item/anti_crawler_config.dart';
import 'package:anime_flow/core/crawler/item/api_rule_config.dart';
import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/crawler/rule_engine.dart';
import 'package:anime_flow/core/crawler/playback_reference.dart';
import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/crawler/rule_request.dart';
import 'package:anime_flow/core/network/core/network_exception.dart';
import 'package:flutter_test/flutter_test.dart';

CrawlConfigItem _apiRule({
  String searchRequestUrl = 'https://api.site.com/search',
  String chapterRequestUrl = 'https://api.site.com/detail',
  AntiCrawlerConfig? antiCrawlerConfig,
}) {
  return CrawlConfigItem(
    version: '1.0.0',
    name: 'API 源',
    iconUrl: '',
    baseUrl: 'https://api.site.com',
    searchUrl: '',
    searchList: '',
    searchName: '',
    searchLink: '',
    lineNames: '',
    lineList: '',
    episode: '',
    searchMode: RuleMode.api,
    chapterMode: RuleMode.api,
    searchApiConfig: ApiSearchConfig(
      request: ApiRequestConfig(method: 'GET', url: searchRequestUrl),
    ),
    chapterApiConfig: ApiChapterConfig(
      request: ApiRequestConfig(method: 'GET', url: chapterRequestUrl),
    ),
    antiCrawlerConfig: antiCrawlerConfig,
  );
}

/// 使用假传输验证请求编排、重试和异常分类，真实 HTTP 由端到端测试覆盖。
RuleEngine _engine(RuleRequestTransport transport) {
  return RuleEngine(transport: transport);
}

void main() {
  test('直连模式从分隔符章节选集，保留签名参数且只请求一次章节', () async {
    final config = _apiRule().copyWith(
      playbackMode: RuleMode.direct,
      chapterApiConfig: ApiChapterConfig(
        request: ApiRequestConfig(url: 'https://api.site.com/detail'),
        format: ApiChapterFormat.delimited,
        roadNamesPath: r'$.lines',
        roadEpisodesPath: r'$.items',
      ),
    );
    expect(config.api, '5');
    expect(CrawlConfigItem.fromJson(config.toJson()).playbackMode, RuleMode.direct);
    var requests = 0;
    final engine = _engine((request, _) async {
      requests++;
      return r'{"lines":"a$$$b","items":"01$/1.mp4#02$/2.mp4#03$https://cdn.example/3.mp4?k=a%2Fb&v=1$$$01$/1.m3u8"}';
    });
    final roads = await engine.fetchEpisodeResources(sourceUrl: '42', config: config);
    final resolver = VideoSourceResolver(
      sessionFactory: () => throw StateError('unexpected WebView'),
    );
    addTearDown(resolver.dispose);
    final third = await resolver.resolve(VideoSourceResolveRequest(
      episodeUrl: roads.first.episodes[2].like,
      offset: 15,
    ));
    expect(third.url, 'https://cdn.example/3.mp4?k=a%2Fb&v=1');
    expect(third.offset, 15);
    final other = await resolver.resolve(VideoSourceResolveRequest(
      episodeUrl: roads.last.episodes.single.like,
    ));
    expect(other.url, 'https://api.site.com/1.m3u8');
    expect(requests, 1);
    await expectLater(
      resolver.resolve(VideoSourceResolveRequest(
        episodeUrl: PlaybackReference.direct(config.name, 'file:///local').encode(),
      )),
      throwsA(isA<ApiRuleFormatException>()),
    );
  });

  test('API 5 选集后按线路获取媒体，保留数字类型及进度，不创建 WebView', () async {
    final config = CrawlConfigItem.fromJson({
      ...(_apiRule().toJson()..remove('playbackMode')),
      'playbackApiConfig': {
        'request': {
          'method': 'POST',
          'url': 'https://api.site.com/play/{source}',
          'bodyType': 'json',
          'body': {'line': '{line}', 'item': '{item}'},
        },
        'roadVariables': {'line': r'$.key'},
        'episodeVariables': {'item': r'$.number'},
        'urlPath': r'$.streams[*].src',
      },
    });
    expect(config.api, '5');
    expect(config.playbackMode, RuleMode.api);
    final webview = config.copyWith(playbackMode: RuleMode.webview);
    final restored = CrawlConfigItem.fromJson(webview.toJson());
    expect(restored.activePlaybackApi, isNull);
    expect(restored.playbackApiConfig?.toJson(), config.playbackApiConfig?.toJson());
    expect(CrawlConfigItem.fromJson(config.toJson()).toJson(), config.toJson());
    var plays = 0;
    final engine = _engine((request, _) async {
      if (request.url.endsWith('/detail')) {
        return '{"data":{"roads":[{"key":8,"episodes":[{"number":31}]},{"key":9,"episodes":[{"number":31}]}]}}';
      }
      plays++;
      expect(request.url, 'https://api.site.com/play/a%2Fb');
      expect(request.body, {'line': 9, 'item': 31});
      return '{"streams":[{"src":""},{"src":"https://cdn.example/$plays.m3u8"}]}';
    });
    final roads = await engine.fetchEpisodeResources(sourceUrl: 'a/b', config: config);
    expect(plays, 0);
    expect(roads.first.episodes.single.like, isNot(roads.last.episodes.single.like));
    final resolver = VideoSourceResolver(
      sessionFactory: () => throw StateError('unexpected WebView'),
      resolvePlayback: (ref, _) => engine.fetchPlayback(config, ref),
    );
    addTearDown(resolver.dispose);
    final request =
        VideoSourceResolveRequest(episodeUrl: roads.last.episodes.single.like, offset: 42);
    final result = await resolver.resolve(request);
    expect(result.offset, 42);
    expect(result.url, 'https://cdn.example/1.m3u8');
    expect((await resolver.resolve(request)).url, 'https://cdn.example/2.m3u8');
  });

  test('播放接口超时通知传输层取消，不切换到页面解析', () async {
    final cancelled = Completer<void>();
    final resolver = VideoSourceResolver(
      sessionFactory: () => throw StateError('unexpected WebView'),
      resolvePlayback: (_, signal) async {
        await signal;
        cancelled.complete();
        return 'https://cdn.example/late.mp4';
      },
    );
    addTearDown(resolver.dispose);
    await expectLater(
        resolver.resolve(VideoSourceResolveRequest(
          episodeUrl: PlaybackReference('test', {}).encode(),
          timeout: const Duration(milliseconds: 10),
        )),
        throwsA(isA<VideoSourceTimeoutException>()));
    await cancelled.future.timeout(const Duration(seconds: 1));
  });

  test('播放 GET 支持查询参数，拒绝本地文件地址', () async {
    final config = CrawlConfigItem.fromJson({
      ..._apiRule().toJson(),
      'playbackMode': RuleMode.api,
      'playbackApiConfig': {
        'request': {
          'url': 'https://api.site.com/video',
          'query': {'id': '{episodeUrl}'}
        },
        'urlPath': r'$.url',
      },
    });
    final engine = _engine((request, _) async {
      expect(request.query, {'id': 'abc'});
      return '{"url":"file:///etc/data"}';
    });
    await expectLater(
        engine.fetchPlayback(config, PlaybackReference(config.name, {'episodeUrl': 'abc'})),
        throwsA(isA<ApiRuleFormatException>()));
  });

  test('搜索无结果抛出 NoResultException', () async {
    var attempts = 0;
    final engine = _engine((request, config) async {
      attempts++;
      return '{"data":[]}';
    });

    await expectLater(
      engine.search(keyword: '巨人', config: _apiRule()),
      throwsA(isA<NoResultException>()),
    );
    expect(attempts, 1);
  });

  test('第二次搜索成功后不再尝试去空格关键词', () async {
    final terms = <String?>[];
    final engine = _engine((request, config) async {
      terms.add(Uri.parse(request.url).queryParameters['wd']);
      return terms.length == 1 ? '{"data":[]}' : '{"data":[{"name":"巨人 第二季","url":"/d/2"}]}';
    });
    final items = await engine.search(
      keyword: '巨人 第二季',
      config: _apiRule(searchRequestUrl: 'https://api.site.com/?wd={keyword}'),
    );

    expect(items.single.name, '巨人 第二季');
    expect(terms, ['巨人 第二季', '巨人 第二季']);
  });

  test('去空格后仍无结果时以第三次为限', () async {
    final terms = <String?>[];
    final engine = _engine((request, config) async {
      terms.add(Uri.parse(request.url).queryParameters['wd']);
      return '{"data":[]}';
    });
    await expectLater(
      engine.search(
        keyword: '巨人 第二季',
        config: _apiRule(searchRequestUrl: 'https://api.site.com/?wd={keyword}'),
      ),
      throwsA(isA<NoResultException>()),
    );
    expect(terms, ['巨人 第二季', '巨人 第二季', '巨人第二季']);
  });

  test('请求准备失败抛出 SearchErrorException', () async {
    final engine = _engine((request, config) async => '{}');

    await expectLater(
      engine.search(keyword: '巨人', config: _apiRule(searchRequestUrl: '')),
      throwsA(isA<SearchErrorException>()),
    );
  });

  test('章节请求准备失败抛出 ChapterErrorException', () async {
    final engine = _engine((request, config) async => '{}');

    await expectLater(
      engine.fetchEpisodeResources(
        sourceUrl: '/d/1',
        config: _apiRule(chapterRequestUrl: ''),
      ),
      throwsA(isA<ChapterErrorException>()),
    );
  });

  test('响应解析失败抛出 SearchErrorException 而不是原始异常', () async {
    final engine = _engine((request, config) async => '<html>not json</html>');

    await expectLater(
      engine.search(keyword: '巨人', config: _apiRule()),
      throwsA(isA<SearchErrorException>()),
    );
  });

  test('传输失败抛出 SearchErrorException 并保留原因', () async {
    const cause = NetworkException(
      type: NetworkExceptionType.connectionError,
      message: '连接错误，请检查网络设置',
    );
    final engine = _engine((request, config) async => throw cause);

    await expectLater(
      engine.search(keyword: '巨人', config: _apiRule()),
      throwsA(
        isA<SearchErrorException>().having((error) => error.cause, 'cause', same(cause)),
      ),
    );
  });

  test('需要验证的异常不被包装，直接透传给调用方', () async {
    final engine = _engine(
      (request, config) async => throw const CaptchaRequiredException('API 源'),
    );

    await expectLater(
      engine.search(keyword: '巨人', config: _apiRule()),
      throwsA(isA<CaptchaRequiredException>()),
    );
    await expectLater(
      engine.fetchEpisodeResources(sourceUrl: '/d/1', config: _apiRule()),
      throwsA(isA<CaptchaRequiredException>()),
    );
  });

  test('章节解析失败抛出 ChapterErrorException', () async {
    final engine = _engine((request, config) async => 'not json');

    await expectLater(
      engine.fetchEpisodeResources(sourceUrl: '/d/1', config: _apiRule()),
      throwsA(isA<ChapterErrorException>()),
    );
  });
}
