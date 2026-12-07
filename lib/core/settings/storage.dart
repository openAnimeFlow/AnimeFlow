import 'dart:io';

import 'package:anime_flow/core/crawler/item/crawler_config_item.dart';
import 'package:anime_flow/core/settings/desktop_hive_migration.dart';
import 'package:anime_flow/core/settings/storage_key.dart';
import 'package:anime_flow/features/download/data/storage/download_hive_adapters.dart';
import 'package:anime_flow/hive_registrar.g.dart';
import 'package:anime_flow/features/download/domain/download_record.dart';
import 'package:anime_flow/shared/models/player/play/play_history.dart';
import 'package:anime_flow/shared/models/search/search_history_module.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class Storage {
  static late final Box<dynamic> setting;
  static late final Box<CrawlConfigItem> crawlConfigs;
  static late final Box<PlayHistory> playHistory;
  static late final Box<SearchHistory> searchHistory;
  static late final Box<DownloadRecord> downloads;

  static late final Box<String> animeInfoCache;
  static late final Box<String> characterDataCache;
  static late final Box<String> subjectMetadataCache;
  static late final Box<String> subjectCommentsCache;
  static late final Box<String> subjectEpisodesCache;
  static late final Box<String> popularAnimeCache;
  static late final Box<String> calendarCache;
  static late final Box<String> userDataCache;

  static Future<void> init() async {
    await _initializeHive();
    Hive.registerAdapters();
    Hive.registerDownloadAdapters();
    crawlConfigs = await _openCrawlConfigs();
    setting = await _openBoxWithFallback<dynamic>(StorageKey.settingsKey);
    playHistory =
        await _openBoxWithFallback<PlayHistory>(StorageKey.playHistoryKey);
    searchHistory =
        await _openBoxWithFallback<SearchHistory>(StorageKey.searchHistoryKey);
    downloads =
        await _openBoxWithFallback<DownloadRecord>(StorageKey.downloadsKey);
    animeInfoCache =
        await _openBoxWithFallback<String>(StorageKey.animeInfoCacheKey);
    characterDataCache =
        await _openBoxWithFallback<String>(StorageKey.characterDataCacheKey);
    subjectMetadataCache =
        await _openBoxWithFallback<String>(StorageKey.subjectMetadataCacheKey);
    subjectCommentsCache =
        await _openBoxWithFallback<String>(StorageKey.subjectCommentsCacheKey);
    subjectEpisodesCache =
        await _openBoxWithFallback<String>(StorageKey.subjectEpisodesCacheKey);
    popularAnimeCache =
        await _openBoxWithFallback<String>(StorageKey.popularAnimeCacheKey);
    calendarCache =
        await _openBoxWithFallback<String>(StorageKey.calendarCacheKey);
    userDataCache =
        await _openBoxWithFallback<String>(StorageKey.userDataCacheKey);
  }

  static Future<void> _initializeHive() async {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) {
      await Hive.initFlutter();
      return;
    }

    final support = await getApplicationSupportDirectory();
    // Windows and Linux already return an application-specific directory.
    final directory = Directory(Platform.isMacOS
        ? path.join(support.path, 'AnimeFlow', 'hive')
        : path.join(support.path, 'hive'));
    await directory.create(recursive: true);

    Directory? documents;
    try {
      documents = await getApplicationDocumentsDirectory();
    } on MissingPlatformDirectoryException {
      // For example, Linux can run without an XDG documents directory.
    }
    if (documents != null) {
      await migrateDesktopHiveFiles(documents, directory);
    }

    Hive.init(directory.path);
    // Match the adapter registration performed by Hive.initFlutter().
    final colorAdapter = ColorAdapter();
    const timeOfDayAdapter = TimeOfDayAdapter();
    if (!Hive.isAdapterRegistered(colorAdapter.typeId)) {
      Hive.registerAdapter(colorAdapter);
    }
    if (!Hive.isAdapterRegistered(timeOfDayAdapter.typeId)) {
      Hive.registerAdapter(timeOfDayAdapter);
    }
  }

  static Future<Box<CrawlConfigItem>> _openCrawlConfigs() async {
    final legacyBox = await _openBoxWithFallback<dynamic>(
      StorageKey.crawlConfigs,
    );

    // Before the typed box was introduced, configurations were persisted as
    // JSON maps. Convert them in place so existing users keep their plugins.
    for (final entry in legacyBox.toMap().entries) {
      final value = entry.value;
      if (value is CrawlConfigItem) continue;
      if (value is Map) {
        await legacyBox.put(
          entry.key,
          CrawlConfigItem.fromJson(Map<String, dynamic>.from(value)),
        );
      }
    }

    await legacyBox.close();
    return Hive.openBox<CrawlConfigItem>(StorageKey.crawlConfigs);
  }

  static Future<Box<T>> _openBoxWithFallback<T>(String boxName) async {
    try {
      return await Hive.openBox<T>(boxName);
    } on FileSystemException {
      // A lock held by another instance or a filesystem error can be retried.
      rethrow;
    } catch (_) {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box<dynamic>(boxName).close();
      }
      // Give Windows a moment to release file handles after a failed open.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await Hive.deleteBoxFromDisk(boxName);
      return await Hive.openBox<T>(boxName);
    }
  }
}
