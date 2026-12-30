import 'package:anime_flow/core/crawler/api_crawler.dart';
import 'package:anime_flow/core/crawler/item/api_rule_config.dart';
import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/crawler/rule_api_level.dart';
import 'package:anime_flow/core/crawler/rule_template.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JSON 请求与嵌套章节规则', () {
    final plugin = CrawlConfigItem.fromJson({
      'api': '${RuleApiLevel.apiMode}',
      'name': 'example',
      'version': '1.0.0',
      'baseUrl': 'https://example.org',
      'searchMode': 'api',
      'chapterMode': 'api',
      'searchApiConfig': {
        'request': {
          'method': 'POST',
          'url': 'https://example.org/search',
          'bodyType': 'json',
          'body': {'search_term': '{keyword}', 'page_number': 1, 'items_per_page': 24},
        },
        'listPath': r'$[*]',
        'namePath': r'$.title',
        'sourcePath': r'$.id',
      },
      'chapterApiConfig': {
        'request': {
          'method': 'POST',
          'url': 'https://example.org/chapters',
          'bodyType': 'json',
          'body': {'p_id': '{source}'},
        },
        'format': 'nested',
        'roadsPath': r'$.sources[*]',
        'roadNamePath': r'$.name',
        'episodesPath': r'$.episodes[*]',
        'episodeNamePath': r'$.title',
        'episodeUrlPath': r'$.id',
        'episodePage': {'url': 'https://example.org/anime/{source}/play/{episodeUrl}'},
      },
    });

    test('校验搜索和章节的 API 配置', () {
      ApiCrawler.validateSearchConfig(plugin.searchApiConfig);
      ApiCrawler.validateChapterConfig(plugin.chapterApiConfig);
    });

    test('搜索与章节都走 API 模式，POST + JSON 请求体', () {
      expect(plugin.usesApiSearch, isTrue);
      expect(plugin.usesApiChapter, isTrue);
      expect(plugin.searchApiConfig.request.method, 'POST');
      expect(plugin.searchApiConfig.request.bodyType, ApiBodyType.json);
      expect(plugin.chapterApiConfig.request.method, 'POST');
      expect(plugin.chapterApiConfig.format, ApiChapterFormat.nested);
    });

    test('声明到 API 模式所需的规则级别', () {
      expect(plugin.api, '${RuleApiLevel.apiMode}');
      expect(plugin.isRuleCompatible, isTrue);
    });

    test('搜索响应按 listPath 与 title/id 解析', () {
      const payload = '[{"id":"anime-1","title":"进击的巨人"},'
          '{"id":"anime-2","title":"进击的巨人 第二季"}]';

      final items = ApiCrawler.parseSearch(payload, plugin.searchApiConfig);

      expect(items.map((item) => item.name).toList(), [
        '进击的巨人',
        '进击的巨人 第二季',
      ]);
      expect(items.first.link, 'anime-1');
    });

    test('请求体中的占位符可正确渲染', () {
      expect(
        RuleTemplate.renderValue(
          plugin.searchApiConfig.request.body,
          <String, Object?>{'keyword': '巨人'},
        ),
        <String, dynamic>{
          'search_term': '巨人',
          'page_number': 1,
          'items_per_page': 24,
        },
      );
      expect(
        RuleTemplate.renderValue(
          plugin.chapterApiConfig.request.body,
          <String, Object?>{'source': '1548'},
        ),
        <String, dynamic>{'p_id': '1548'},
      );
    });

    test('章节响应按 sources/episodes 解析', () {
      const payload = '{"sources":[{"name":"线路A","episodes":['
          '{"id":"ep-1","title":"第1集"},{"id":"ep-2","title":"第2集"}]}]}';

      final roads = ApiCrawler.parseChapters(
        payload,
        plugin.chapterApiConfig,
        source: 'anime-1',
        baseUrl: plugin.baseUrl,
      );

      expect(roads, hasLength(1));
      expect(roads.single.lineNames, '线路A');
      expect(roads.single.episodes.map((episode) => episode.like).toList(), [
        'https://example.org/anime/anime-1/play/ep-1',
        'https://example.org/anime/anime-1/play/ep-2',
      ]);
    });

    test('播放页模板不带多余的空查询串', () {
      const payload = '{"sources":[{"name":"线路A","episodes":[{"id":"ep-1"}]}]}';

      final roads = ApiCrawler.parseChapters(
        payload,
        plugin.chapterApiConfig,
        source: 'anime-1',
        baseUrl: plugin.baseUrl,
      );

      expect(
        roads.single.episodes.single.like,
        'https://example.org/anime/anime-1/play/ep-1',
      );
      expect(roads.single.episodes.single.like, isNot(endsWith('?')));
    });
  });
}
