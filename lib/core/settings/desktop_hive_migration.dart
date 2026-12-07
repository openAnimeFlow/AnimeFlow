import 'dart:io';

import 'package:anime_flow/core/settings/storage_key.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

const _legacyBoxNames = [
  StorageKey.settingsKey,
  StorageKey.crawlConfigs,
  StorageKey.playHistoryKey,
  StorageKey.searchHistoryKey,
  StorageKey.downloadsKey,
  StorageKey.animeInfoCacheKey,
  StorageKey.characterDataCacheKey,
  StorageKey.subjectMetadataCacheKey,
  StorageKey.subjectCommentsCacheKey,
  StorageKey.subjectEpisodesCacheKey,
  StorageKey.popularAnimeCacheKey,
  StorageKey.calendarCacheKey,
  StorageKey.userDataCacheKey,
  // Boxes left behind by older builds.
  StorageKey.playPositionKey,
  'anime_info_cache',
  'wallpaper_favorites',
];

/// Relocates only AnimeFlow's Hive files before any boxes are opened.
Future<void> migrateDesktopHiveFiles(Directory oldDir, Directory newDir) async {
  if (!await oldDir.exists() ||
      path.equals(await oldDir.resolveSymbolicLinks(),
          await newDir.resolveSymbolicLinks())) {
    return;
  }

  final migrationLock = await File(path.join(newDir.path, '.migration.lock'))
      .open(mode: FileMode.append);
  try {
    await migrationLock.lock(FileLock.blockingExclusive);
    for (final box in _legacyBoxNames) {
      await _migrateBox(box, oldDir, newDir);
    }
  } finally {
    await migrationLock.close();
  }
}

Future<void> _migrateBox(String box, Directory oldDir, Directory newDir) async {
  final oldData = File(path.join(oldDir.path, '$box.hive'));
  final oldCompacted = File(path.join(oldDir.path, '$box.hivec'));
  final oldLock = File(path.join(oldDir.path, '$box.lock'));
  if (!await oldData.exists() &&
      !await oldCompacted.exists() &&
      !await oldLock.exists()) {
    return;
  }

  final lock = await oldLock.open(mode: FileMode.append);
  try {
    // Use the same lock as Hive so migration fails safely if the old app is open.
    await lock.lock();
    final source = await oldData.exists() ? oldData : oldCompacted;
    if (await source.exists()) {
      final newData = File(path.join(newDir.path, '$box.hive'));
      final newCompacted = File(path.join(newDir.path, '$box.hivec'));
      // Hive prefers .hive and recovers .hivec when .hive is absent.
      final target = await newData.exists() ? newData : newCompacted;
      if (await target.exists()) {
        // Publishing may have succeeded before an interrupted cleanup.
        // Preserve both versions when the new box contains different data.
        if (!await _sameContents(source, target)) return;
      } else {
        // Stage on the destination filesystem so publishing is atomic even if
        // Documents was redirected to another drive or mount.
        final staging = await source.copy('${newData.path}.migrating');
        final data = await staging.open(mode: FileMode.append);
        try {
          await data.flush();
        } finally {
          await data.close();
        }
        await staging.rename(newData.path);
      }

      // Delete the obsolete compaction file first so a retry cannot mistake it
      // for the newest data when both source files were present.
      if (await oldCompacted.exists()) await oldCompacted.delete();
      if (await oldData.exists()) await oldData.delete();
    }
  } finally {
    await lock.close();
  }
  await oldLock.delete();
}

Future<bool> _sameContents(File source, File target) async {
  final sourceReader = await source.open();
  try {
    final targetReader = await target.open();
    try {
      var remaining = await sourceReader.length();
      if (remaining != await targetReader.length()) return false;
      while (remaining > 0) {
        const chunkSize = 64 * 1024;
        final count = remaining < chunkSize ? remaining : chunkSize;
        final sourceBytes = await sourceReader.read(count);
        final targetBytes = await targetReader.read(count);
        if (sourceBytes.length != count ||
            !listEquals(sourceBytes, targetBytes)) {
          return false;
        }
        remaining -= count;
      }
      return true;
    } finally {
      await targetReader.close();
    }
  } finally {
    await sourceReader.close();
  }
}
