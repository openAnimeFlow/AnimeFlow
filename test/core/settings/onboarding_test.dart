import 'dart:io';

import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/features/download/domain/download_record.dart';
import 'package:anime_flow/shared/models/player/play/play_history.dart';
import 'package:anime_flow/shared/models/search/search_history_module.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory directory;

  setUpAll(() async {
    directory = Directory.systemTemp.createTempSync('intro-');
    Hive.init(directory.path);
    Storage.setting = await Hive.openBox<dynamic>('settings');
    Storage.playHistory = await Hive.openBox<PlayHistory>('play');
    Storage.searchHistory = await Hive.openBox<SearchHistory>('search');
    Storage.downloads = await Hive.openBox<DownloadRecord>('downloads');
  });

  tearDown(() => Storage.setting.clear());
  tearDownAll(() async {
    await Hive.close();
    directory.deleteSync(recursive: true);
  });

  test('首次启动后中途退出，新增偏好不会被误判为升级安装', () async {
    await AppSettings.initializeOnboarding();
    expect(AppSettings.onboardingComplete, isFalse);
    await AppSettings.setSetting('preference', true);
    await AppSettings.initializeOnboarding();
    expect(AppSettings.onboardingComplete, isFalse);
    await AppSettings.completeOnboarding();
    await AppSettings.initializeOnboarding();
    expect(AppSettings.onboardingComplete, isTrue);
  });

  test('已有设置的升级安装跳过引导', () async {
    await AppSettings.setSetting('preference', true);
    await AppSettings.initializeOnboarding();
    expect(AppSettings.onboardingComplete, isTrue);
  });
}
