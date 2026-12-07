import 'dart:io';

import 'package:anime_flow/core/settings/desktop_hive_migration.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/core/settings/storage_key.dart';
// The locked Hive adapter stores Flutter's original TimeOfDay type.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Color, Colors, TimeOfDay;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:path/path.dart' as path;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory root;
  late Directory documents;
  late Directory support;
  late Directory destination;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('desktop_hive_migration_');
    documents = await Directory(path.join(root.path, 'documents')).create();
    support = await Directory(path.join(root.path, 'app_data')).create();
    destination = await Directory(Platform.isMacOS
            ? path.join(support.path, 'AnimeFlow', 'hive')
            : path.join(support.path, 'hive'))
        .create(recursive: true);
  });

  tearDown(() async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    await Hive.close();
    await root.delete(recursive: true);
  });

  File oldFile(String name) => File(path.join(documents.path, name));
  File newFile(String name) => File(path.join(destination.path, name));

  test('desktop startup opens migrated settings and converts legacy sources',
      () async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) {
      return switch (call.method) {
        'getApplicationDocumentsDirectory' => Future.value(documents.path),
        'getApplicationSupportDirectory' => Future.value(support.path),
        _ => throw MissingPluginException(call.method),
      };
    });
    await Hive.initFlutter();
    final settings = await Hive.openBox<dynamic>(StorageKey.settingsKey);
    await settings.put('accent', Colors.red);
    await settings.put('time', const TimeOfDay(hour: 9, minute: 30));
    await settings.put('theme_mode', 'dark');
    final sources = await Hive.openBox<dynamic>(StorageKey.crawlConfigs);
    await sources.put('legacy', {'name': 'Legacy source'});
    await Hive.close();
    Hive.resetAdapters();
    await oldFile('unrelated.hive').writeAsString('unrelated data');

    await Storage.init();

    expect(Storage.setting.get('theme_mode'), 'dark');
    expect(Storage.setting.get('accent'), isA<Color>());
    expect(Storage.setting.get('time'), const TimeOfDay(hour: 9, minute: 30));
    expect(Storage.crawlConfigs.get('legacy')?.name, 'Legacy source');
    expect(Storage.setting.path, newFile('settings_key.hive').path);
    expect(
        await documents.list().map((file) => path.basename(file.path)).toList(),
        ['unrelated.hive']);
  }, skip: !(Platform.isWindows || Platform.isMacOS || Platform.isLinux));

  test('recovers a compacted box and retries a partially staged migration',
      () async {
    Hive.init(documents.path);
    final history = await Hive.openBox<String>(StorageKey.searchHistoryKey);
    await history.put('query', 'old search');
    await Hive.close();
    await oldFile('search_history_key.hive')
        .rename(oldFile('search_history_key.hivec').path);
    await oldFile('search_history_key.lock').create();
    await newFile('search_history_key.hive.migrating').writeAsString('partial');
    await oldFile('play_position_key.lock').create();
    await oldFile('wallpaper_favorites.hive').writeAsString('legacy data');

    await migrateDesktopHiveFiles(documents, destination);
    await migrateDesktopHiveFiles(documents, destination);

    Hive.init(destination.path);
    final migrated = await Hive.openBox<String>(StorageKey.searchHistoryKey);
    expect(migrated.get('query'), 'old search');
    expect(await newFile('wallpaper_favorites.hive').readAsString(),
        'legacy data');
    expect(
        await newFile('search_history_key.hive.migrating').exists(), isFalse);
    expect(await documents.list().toList(), isEmpty);
  });

  test('cleans up a completed copy and preserves conflicting versions',
      () async {
    await oldFile('settings_key.hive').writeAsString('legacy settings');
    await newFile('settings_key.hive').writeAsString('current settings');
    await oldFile('downloads_key.hive').writeAsString('completed copy');
    await oldFile('downloads_key.hivec').writeAsString('stale compaction');
    await oldFile('downloads_key.hive')
        .copy(newFile('downloads_key.hive').path);

    await migrateDesktopHiveFiles(documents, destination);

    expect(
        await oldFile('settings_key.hive').readAsString(), 'legacy settings');
    expect(
        await newFile('settings_key.hive').readAsString(), 'current settings');
    expect(await oldFile('downloads_key.hive').exists(), isFalse);
    expect(await oldFile('downloads_key.hivec').exists(), isFalse);
  });
}
