import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/features/source/application/source_service.dart';
import 'package:anime_flow/features/source/domain/source_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sourceServiceProvider = Provider<SourceService<CrawlConfigItem>>(
  (ref) => throw UnimplementedError('sourceServiceProvider'),
);

final catalogRequestProvider = Provider<CatalogRequest Function()>(
  (ref) => throw UnimplementedError('catalogRequestProvider'),
);

final rulesMirrorProvider = Provider<RulesMirrorStore>(
  (ref) => throw UnimplementedError('rulesMirrorProvider'),
);
