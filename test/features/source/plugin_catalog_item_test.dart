import 'package:anime_flow/core/crawler/rule_api_level.dart';
import 'package:anime_flow/features/source/data/repositories/source_store_impl.dart';
import 'package:anime_flow/features/source/application/rule_installer.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _entry({Object? api}) {
  return <String, dynamic>{
    'name': 'API 源',
    'path': 'api.json',
    'version': '1.0.0',
    'icon': null,
    'updateTime': null,
    if (api != null) 'api': api,
  };
}

void main() {
  group('PluginCatalogItem', () {
    test('仅允许下载未安装的规则或升级旧版本', () {
      final item = parseCatalogItem(_entry());
      expect(ruleAction(item, null), RuleAction.download);
      expect(ruleAction(item, '0.9.0'), RuleAction.update);
      expect(ruleAction(item, '1.0.0'), RuleAction.installed);
      expect(ruleAction(item, '1.1.0'), RuleAction.installed);
    });

    test('目录未声明 api 时按兼容处理', () {
      final item = parseCatalogItem(_entry());

      expect(item.api, isNull);
      expect(item.requiresNewerClient, isFalse);
    });

    test('目录声明的 api 兼容当前客户端', () {
      final item = parseCatalogItem(_entry(api: '1'));

      expect(item.api, '1');
      expect(item.requiresNewerClient, isFalse);
    });

    test('目录声明当前客户端级别时兼容', () {
      final item = parseCatalogItem(
        _entry(api: RuleApiLevel.current),
      );

      expect(item.requiresNewerClient, isFalse);
    });

    test('目录声明高于当前客户端一级时标记为需要更新', () {
      const requiredApi = RuleApiLevel.current + 1;
      final item = parseCatalogItem(_entry(api: requiredApi));

      expect(item.api, requiredApi.toString());
      expect(item.requiresNewerClient, isTrue);
      expect(ruleAction(item, null), RuleAction.incompatible);
      expect(ruleAction(item, '0.9.0'), RuleAction.incompatible);
    });

    test('目录声明非法 api 时按兼容处理，交由下载后校验兜底', () {
      final item = parseCatalogItem(_entry(api: 'abc'));

      expect(item.requiresNewerClient, isFalse);
    });
  });
}
