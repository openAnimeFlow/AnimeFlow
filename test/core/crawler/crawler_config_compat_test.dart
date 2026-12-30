import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anime_flow/core/crawler/item/anti_crawler_config.dart';
import 'package:anime_flow/core/crawler/item/api_rule_config.dart';
import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/crawler/rule_api_level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
// 测试需要构造「老版本」的原始二进制负载，只能使用 Hive 的内部 reader。
// ignore: implementation_imports
import 'package:hive_ce/src/binary/binary_reader_impl.dart';
// ignore: implementation_imports
import 'package:hive_ce/src/registry/type_registry_impl.dart';

/// Hive 二进制值类型中的 String 标记。
const int _stringType = 4;

/// Hive 二进制值类型中的 int / bool 标记。
const int _intType = 1;
const int _boolType = 3;

/// 按 Hive 二进制格式写入一个 String（类型字节 + 小端长度 + UTF-8 内容）。
void _addString(BytesBuilder out, String value) {
  final bytes = utf8.encode(value);
  out
    ..addByte(_stringType)
    ..add(<int>[
      bytes.length & 0xFF,
      (bytes.length >> 8) & 0xFF,
      (bytes.length >> 16) & 0xFF,
      (bytes.length >> 24) & 0xFF,
    ])
    ..add(bytes);
}

/// 构造一份「老版本」CrawlConfigItem 的适配器负载：只有前 11 个字段，
/// 没有 searchMode / chapterMode / API 配置 / api 级别。
///
/// Hive 按字段索引读取，新字段在老数据里缺失，必须能被默认值兜底。
Uint8List _legacyCrawlConfigBytes() {
  final out = BytesBuilder();
  out.addByte(11); // numOfFields

  void field(int index, String value) {
    out.addByte(index);
    _addString(out, value);
  }

  field(0, '1.0.4');
  field(1, '七色动漫');
  field(2, 'https://example.com/icon.ico');
  field(3, 'https://example.com/');
  field(4, 'https://example.com/search?wd={keyword}');
  field(5, "//div[@class='video anim']");
  field(6, '/div[2] /text()');
  field(7, '/a');
  field(8, '//span');
  field(9, '//ul');
  field(10, '//a');

  // 老数据允许 antiCrawlerConfig 为空。
  out
    ..addByte(11)
    ..addByte(0);
  return out.toBytes();
}

void _addInt(BytesBuilder out, int value) {
  out.addByte(_intType);
  final data = ByteData(8)..setFloat64(0, value.toDouble(), Endian.little);
  out.add(data.buffer.asUint8List());
}

void _addBool(BytesBuilder out, bool value) {
  out
    ..addByte(_boolType)
    ..addByte(value ? 1 : 0);
}

/// 构造一份「老版本」AntiCrawlerConfig 负载：只有前 5 个字段，
/// 没有 captchaDetectType / captchaDetectValue / captchaPageUrl / captchaScript。
Uint8List _legacyAntiCrawlerBytes() {
  final out = BytesBuilder();
  out.addByte(5);
  out.addByte(0);
  _addBool(out, true);
  out.addByte(1);
  _addInt(out, CaptchaType.imageCaptcha);
  out.addByte(2);
  _addString(out, '//img[@id="cap"]');
  out.addByte(3);
  _addString(out, '//input[@name="code"]');
  out.addByte(4);
  _addString(out, '//button[@type="submit"]');
  return out.toBytes();
}

CrawlConfigItem _legacyCrawlConfig() {
  final reader = BinaryReaderImpl(
    _legacyCrawlConfigBytes(),
    TypeRegistryImpl.nullImpl,
  );
  return CrawlConfigItemAdapter().read(reader);
}

void _registerAdaptersOnce() {
  void register<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter<T>(adapter);
    }
  }

  register<AntiCrawlerConfig>(AntiCrawlerConfigAdapter());
  register<ApiRequestConfig>(ApiRequestConfigAdapter());
  register<ApiSearchConfig>(ApiSearchConfigAdapter());
  register<ApiEpisodePageConfig>(ApiEpisodePageConfigAdapter());
  register<ApiChapterConfig>(ApiChapterConfigAdapter());
  register<CrawlConfigItem>(CrawlConfigItemAdapter());
}

CrawlConfigItem _apiRule() {
  return CrawlConfigItem(
    version: '1.0.0',
    name: '示例 API 源',
    iconUrl: 'https://example.com/icon.ico',
    baseUrl: 'https://example.com',
    searchUrl: 'https://example.com/s?wd={keyword}',
    searchList: '//div',
    searchName: 'x',
    searchLink: 'y',
    lineNames: 'l',
    lineList: 'll',
    episode: 'e',
    searchMode: RuleMode.api,
    chapterMode: RuleMode.api,
    searchApiConfig: ApiSearchConfig(
      request: ApiRequestConfig(
        method: 'get',
        url: 'https://example.com/api/search',
        headers: <String, dynamic>{'referer': 'https://example.com/'},
        query: <String, dynamic>{'wd': '@keyword'},
      ),
      listPath: r'$.data[*]',
      namePath: r'$.name',
      sourcePath: r'$.url',
    ),
    chapterApiConfig: ApiChapterConfig(
      request: ApiRequestConfig(
        method: 'POST',
        url: 'https://example.com/api/detail',
        bodyType: ApiBodyType.json,
        body: <String, dynamic>{'id': '@source'},
      ),
      format: ApiChapterFormat.nested,
      variables: <String, String>{'ver': r'$.version'},
      episodePage: ApiEpisodePageConfig(
        url: 'https://example.com/play/@episodeUrl',
        query: <String, dynamic>{'ep': '@episodeNumber'},
      ),
    ),
  );
}

void main() {
  group('RuleApiLevel', () {
    test('搜索地址模板需要 API 3', () {
      expect(
          RuleApiLevel.requiredFor(
            usesApiSearch: true,
            usesApiChapter: false,
            usesSourceTemplate: true,
          ),
          3);
      expect(
          RuleApiLevel.declarationFor(
            usesApiSearch: true,
            usesApiChapter: false,
            usesSourceTemplate: true,
          ),
          '3');
    });
    test('缺省 api 视为兼容', () {
      expect(RuleApiLevel.check(null), RuleCompatibility.compatible);
      expect(RuleApiLevel.check(''), RuleCompatibility.compatible);
      expect(RuleApiLevel.check('   '), RuleCompatibility.compatible);
    });

    test('等于或低于 current 兼容', () {
      expect(
        RuleApiLevel.check('${RuleApiLevel.current}'),
        RuleCompatibility.compatible,
      );
      expect(RuleApiLevel.check(1), RuleCompatibility.compatible);
    });

    test('高于 current 需要更高客户端', () {
      expect(
        RuleApiLevel.check('${RuleApiLevel.current + 1}'),
        RuleCompatibility.requiresNewerClient,
      );
    });

    test('非法值判定为 invalid', () {
      expect(RuleApiLevel.check('abc'), RuleCompatibility.invalid);
      expect(RuleApiLevel.check('0'), RuleCompatibility.invalid);
      expect(RuleApiLevel.check('-1'), RuleCompatibility.invalid);
    });

    test('当前级别覆盖纯 XPath、API、模板与捕获播放列表规则', () {
      expect(RuleApiLevel.legacyXpath, 1);
      expect(RuleApiLevel.apiMode, 2);
      expect(RuleApiLevel.sourceTemplate, 3);
      expect(RuleApiLevel.current, 5);
      // 向下兼容：低级别规则仍可用。
      expect(
        RuleApiLevel.check('${RuleApiLevel.legacyXpath}'),
        RuleCompatibility.compatible,
      );
      expect(
        RuleApiLevel.check('${RuleApiLevel.apiMode}'),
        RuleCompatibility.compatible,
      );
      expect(
        RuleApiLevel.check('${RuleApiLevel.sourceTemplate}'),
        RuleCompatibility.compatible,
      );
      expect(
        RuleApiLevel.check('${RuleApiLevel.current}'),
        RuleCompatibility.compatible,
      );
      expect(
        RuleApiLevel.check('${RuleApiLevel.current + 1}'),
        RuleCompatibility.requiresNewerClient,
      );
    });

    test('WebView 保留显式声明的 API 4，普通网页无需升级', () {
      final rule = CrawlConfigItem.fromJson({'api': '4'});
      expect(rule.playbackMode, RuleMode.webview);
      expect(rule.isRuleCompatible, isTrue);
      expect(rule.api, '4');
      expect(
        RuleApiLevel.declarationFor(
          usesApiSearch: true,
          usesApiChapter: true,
          declared: rule.api,
        ),
        '4',
      );
      expect(rule.copyWith(api: '2').api, '2');
    });

    test('API 播放和直链最低要求为 5，保留更高及非法版本声明', () {
      expect(RuleApiLevel.requiredFor(usesPlaybackApi: true), 5);
      for (final mode in [RuleMode.api, RuleMode.direct]) {
        final rule = CrawlConfigItem.fromJson({
          'playbackMode': mode,
          if (mode == RuleMode.api)
            'playbackApiConfig': {
              'request': {'url': 'https://example.com/play'},
              'urlPath': r'$.url',
            },
        });
        expect(rule.api, '5');
        expect(rule.copyWith(api: '2').api, '5');
        expect(rule.copyWith(api: '9').api, '9');
        expect(rule.copyWith(api: 'invalid').ruleCompatibility, RuleCompatibility.invalid);
      }
    });

    test('按规则内容推导应声明的 api', () {
      // 纯 XPath 规则声明 1。
      expect(
        RuleApiLevel.declarationFor(
          usesApiSearch: false,
          usesApiChapter: false,
          declared: null,
        ),
        '1',
      );
      // 任一侧使用 API 模式就至少声明 2。
      for (final usesApiSearch in [true, false]) {
        for (final usesApiChapter in [true, false]) {
          if (!usesApiSearch && !usesApiChapter) continue;
          expect(
            RuleApiLevel.declarationFor(
              usesApiSearch: usesApiSearch,
              usesApiChapter: usesApiChapter,
              declared: null,
            ),
            '2',
          );
        }
      }
      // 原有更高声明不被降级。
      expect(
        RuleApiLevel.declarationFor(
          usesApiSearch: true,
          usesApiChapter: true,
          declared: '5',
        ),
        '5',
      );
      // 原有低声明会被提升到内容所需级别。
      expect(
        RuleApiLevel.declarationFor(
          usesApiSearch: true,
          usesApiChapter: false,
          declared: '1',
        ),
        '2',
      );
    });
  });

  group('CrawlConfigItem JSON 兼容', () {
    test('老规则 JSON 缺省为 XPath 且兼容', () {
      final item = CrawlConfigItem.fromJson(<String, dynamic>{
        'version': '1.0.4',
        'name': '七色动漫',
        'baseUrl': 'https://example.com/',
        'searchUrl': 'https://example.com/search?wd={keyword}',
        'searchList': '//div',
        'searchName': '/div[2]',
        'searchLink': '/a',
        'lineNames': '//span',
        'lineList': '//ul',
        'episode': '//a',
      });

      expect(item.searchMode, RuleMode.xpath);
      expect(item.chapterMode, RuleMode.xpath);
      expect(item.usesApiSearch, isFalse);
      expect(item.api, RuleApiLevel.defaultApi);
      expect(item.isRuleCompatible, isTrue);
      expect(item.searchApiConfig.listPath, r'$.data[*]');
      expect(item.chapterApiConfig.format, ApiChapterFormat.nested);
    });

    test('toJson/fromJson 往返保留 API 配置', () {
      final restored = CrawlConfigItem.fromJson(_apiRule().toJson());

      expect(restored.usesApiSearch, isTrue);
      expect(restored.usesApiChapter, isTrue);
      expect(restored.searchApiConfig.request.method, 'GET');
      expect(restored.searchApiConfig.request.query['wd'], '@keyword');
      expect(restored.chapterApiConfig.request.bodyType, ApiBodyType.json);
      expect(
        restored.chapterApiConfig.request.body,
        <String, dynamic>{'id': '@source'},
      );
      expect(restored.chapterApiConfig.variables['ver'], r'$.version');
      expect(
        restored.chapterApiConfig.episodePage?.url,
        'https://example.com/play/@episodeUrl',
      );
    });

    test('切换模式后未激活的一侧配置仍然保留', () {
      final switched = CrawlConfigItem.fromJson(<String, dynamic>{
        ..._apiRule().toJson(),
        'searchMode': RuleMode.xpath,
      });

      expect(switched.usesApiSearch, isFalse);
      expect(
        switched.searchApiConfig.request.url,
        'https://example.com/api/search',
      );
      expect(switched.toJson()['searchApiConfig'], isNotNull);
    });
  });

  group('Hive 二进制兼容', () {
    test('老数据缺少新字段时读出默认值', () {
      final item = _legacyCrawlConfig();

      expect(item.name, '七色动漫');
      expect(item.antiCrawlerConfig.enabled, isFalse);
      expect(item.searchMode, RuleMode.xpath);
      expect(item.chapterMode, RuleMode.xpath);
      expect(item.api, RuleApiLevel.defaultApi);
      expect(item.isRuleCompatible, isTrue);
      expect(item.searchApiConfig.request.method, 'GET');
      expect(item.chapterApiConfig.episodesPath, r'$.episodes[*]');
    });

    test('反爬配置老数据缺少新字段时读出默认值', () {
      final reader = BinaryReaderImpl(
        _legacyAntiCrawlerBytes(),
        TypeRegistryImpl.nullImpl,
      );
      final config = AntiCrawlerConfigAdapter().read(reader);

      expect(config.enabled, isTrue);
      expect(config.captchaType, CaptchaType.imageCaptcha);
      expect(config.captchaButton, '//button[@type="submit"]');
      expect(config.captchaDetectType, CaptchaDetectType.xpath);
      expect(config.captchaDetectValue, '');
      expect(config.captchaPageUrl, '');
      expect(config.captchaScript, '');
    });

    test('新增字段可完整写入并读回', () async {
      _registerAdaptersOnce();
      final tempDir = Directory.systemTemp.createTempSync('animeflow_hive');
      Hive.init(tempDir.path);
      final box = await Hive.openBox<CrawlConfigItem>('crawlConfigs');

      try {
        final source = _apiRule();
        await box.put(source.name, source);
        // 关闭再打开，强制从磁盘按适配器重新解码。
        await box.close();

        final reopened = await Hive.openBox<CrawlConfigItem>('crawlConfigs');
        final restored = reopened.get(source.name)!;

        expect(restored.searchMode, RuleMode.api);
        expect(restored.chapterMode, RuleMode.api);
        expect(restored.api, RuleApiLevel.defaultApi);
        expect(restored.searchApiConfig.request.method, 'GET');
        expect(
          restored.searchApiConfig.request.headers['referer'],
          'https://example.com/',
        );
        expect(restored.searchApiConfig.request.query['wd'], '@keyword');
        expect(restored.chapterApiConfig.request.method, 'POST');
        expect(restored.chapterApiConfig.request.bodyType, ApiBodyType.json);
        expect(restored.chapterApiConfig.variables['ver'], r'$.version');
        expect(
          restored.chapterApiConfig.episodePage?.query['ep'],
          '@episodeNumber',
        );

        await reopened.close();
      } finally {
        await Hive.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}
