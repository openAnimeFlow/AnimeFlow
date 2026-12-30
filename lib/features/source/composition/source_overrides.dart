import 'package:anime_flow/features/source/application/source_service.dart';
import 'package:anime_flow/features/source/data/repositories/source_store_impl.dart';
import 'package:anime_flow/features/source/presentation/providers/source_dependencies.dart';

final sourceFeatureOverrides = [
  sourceServiceProvider.overrideWith((ref) => SourceService(LocalSourceStore())),
  catalogRequestProvider.overrideWithValue(RemoteCatalog.new),
  rulesMirrorProvider.overrideWith((ref) => SettingsRulesMirror()),
];
