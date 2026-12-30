import 'dart:convert';

import 'package:anime_flow/core/network/clients/rules_repo_client.dart';
import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/network/api_path.dart';
import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'package:anime_flow/features/source/data/datasources/source_local_datasource.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';
import 'package:anime_flow/features/source/domain/plugin_install_failure.dart';
import 'package:anime_flow/features/source/domain/source_store.dart';
import 'package:dio/dio.dart';

class LocalSourceStore extends SourceLocalDataSource implements SourceStore<CrawlConfigItem> {
  @override
  SourceInfo info(CrawlConfigItem config) =>
      (name: config.name, version: config.version, api: config.api, iconUrl: config.iconUrl);

  @override
  CrawlConfigItem withVersion(CrawlConfigItem config, String version) =>
      config.copyWith(version: version);

  @override
  void Function() onChanged(void Function() listener) {
    final changes = listenable;
    changes.addListener(listener);
    return () => changes.removeListener(listener);
  }

  @override
  Future<String> exportPlugin(String name) async {
    final config = await loadConfig(name);
    if (config == null) {
      throw StateError('找不到插件：$name');
    }
    return jsonEncode(config.toJson());
  }

  @override
  Future<CrawlConfigItem> fetchRule(String pluginPath) async {
    final raw = await RulesRepoClient.instance.getText('${CommonApi.pluginRepo}/$pluginPath');
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('插件配置必须是 JSON 对象');
      }
      return CrawlConfigItem.fromJson(decoded);
    } on FormatException catch (error) {
      throw PluginInstallException(PluginInstallFailure.invalidRule, error.message);
    } on TypeError catch (error) {
      throw PluginInstallException(PluginInstallFailure.invalidRule, error.toString());
    }
  }
}

class RemoteCatalog implements CatalogRequest {
  final _token = CancelToken();

  @override
  void cancel() => _token.cancel('插件目录请求已取消');

  @override
  Future<List<PluginCatalogItem>> load() async {
    final data = await RulesRepoClient.instance
        .getText('${CommonApi.pluginRepo}/index.json', cancelToken: _token);
    final json = jsonDecode(data);
    if (json is! List) {
      throw const FormatException('插件目录格式无效');
    }

    return json
        .map((item) => parseCatalogItem(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }
}

PluginCatalogItem parseCatalogItem(Map<String, dynamic> json) {
  return PluginCatalogItem(
    name: json['name'] as String,
    path: json['path'] as String,
    version: json['version'].toString(),
    icon: json['icon'] as String?,
    updateTime: json['updateTime']?.toString(),
    api: json['api']?.toString(),
  );
}

class SettingsRulesMirror implements RulesMirrorStore {
  @override
  RulesMirror get current => AppSettings.rulesMirror;

  @override
  Future<void> save(RulesMirror mirror) => AppSettings.setRulesMirror(mirror);
}
