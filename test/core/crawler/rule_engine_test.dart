import 'package:anime_flow/core/crawler/item/anti_crawler_config.dart';
import 'package:anime_flow/core/crawler/item/api_rule_config.dart';
import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/crawler/rule_engine.dart';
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
      return terms.length == 1
          ? '{"data":[]}'
          : '{"data":[{"name":"巨人 第二季","url":"/d/2"}]}';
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
        isA<SearchErrorException>()
            .having((error) => error.cause, 'cause', same(cause)),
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
