import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'dart:io';

import 'package:anime_flow/core/settings/startup_page.dart';
import 'package:anime_flow/core/settings/storage_key.dart';
import 'package:anime_flow/core/settings/ech_image_route.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/shared/models/enums/collection_sort.dart';
import 'package:anime_flow/shared/models/enums/collect_type.dart';

/// 应用持久化配置的统一访问入口。
abstract final class AppSettings {
  static bool get onboardingComplete =>
      getSetting<bool>(SettingKey.onboardingComplete) ?? false;

  static Future<void> completeOnboarding() =>
      setSetting(SettingKey.onboardingComplete, true);

  // 在启动服务写入默认偏好之前识别升级安装。中途退出的用户保留 false。
  static Future<void> initializeOnboarding() async {
    if (Storage.setting.containsKey(SettingKey.onboardingComplete)) return;
    final existing = Storage.setting.isNotEmpty ||
        Storage.playHistory.isNotEmpty ||
        Storage.searchHistory.isNotEmpty ||
        Storage.downloads.isNotEmpty;
    await setSetting(SettingKey.onboardingComplete, existing);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    final value = Storage.setting.get(key, defaultValue: defaultValue);
    return value is T ? value : defaultValue;
  }

  static Future<void> setSetting(String key, Object? value) =>
      Storage.setting.put(key, value);

  static Future<void> deleteSetting(String key) => Storage.setting.delete(key);

  static RulesMirror get rulesMirror => RulesMirror.fromSettings(
        getSetting<String>(SettingKey.rulesMirror),
      );

  static Future<void> setRulesMirror(RulesMirror mirror) =>
      setSetting(SettingKey.rulesMirror, mirror.name);

  static RulesMirror get fontRepoMirror {
    final saved = getSetting<String>(SettingKey.fontRepoMirror);
    if (saved != null) return RulesMirror.fromSettings(saved);

    final useCdn = getSetting<Object>(SettingKey.fontRepoUseCdn);
    return switch (useCdn) {
      true => RulesMirror.jsDelivr,
      int value when value != 0 => RulesMirror.jsDelivr,
      _ => RulesMirror.ghProxy,
    };
  }

  static Future<void> setFontRepoMirror(RulesMirror mirror) =>
      setSetting(SettingKey.fontRepoMirror, mirror.name);

  static RulesMirror get danmakuFaceModelMirror =>
      getSetting<String>(SettingKey.danmakuFaceModelMirror) ==
              RulesMirror.direct.name
          ? RulesMirror.direct
          : RulesMirror.ghProxy;

  static Future<void> setDanmakuFaceModelMirror(RulesMirror mirror) =>
      setSetting(SettingKey.danmakuFaceModelMirror, mirror.name);

  static StartupPage get startupPage {
    final saved = getSetting<String>(SettingKey.startupPage);
    return StartupPage.values.firstWhere(
      (page) => page.name == saved,
      orElse: () => StartupPage.recommend,
    );
  }

  static Future<void> setStartupPage(StartupPage page) =>
      setSetting(SettingKey.startupPage, page.name);

  static CollectType get defaultCollectionType {
    final saved = getSetting<int>(SettingKey.defaultCollectionType);
    final type = CollectType.fromValue(saved ?? 0);
    return type.isCollected ? type : CollectType.watching;
  }

  static Future<void> setDefaultCollectionType(CollectType type) {
    if (!type.isCollected) throw ArgumentError.value(type, 'type');
    return setSetting(SettingKey.defaultCollectionType, type.value);
  }

  static Stream<CollectType> watchDefaultCollectionType() => Storage.setting
      .watch(key: SettingKey.defaultCollectionType)
      .map((_) => defaultCollectionType);

  /// 每种收藏类型分别保存排序；旧版本用户保持默认排序。
  static CollectionSort getCollectionSort(int type) {
    final value = getSetting<String>('${SettingKey.collectionSort}_$type');
    return CollectionSort.values.firstWhere(
      (sort) => sort.apiValue == value,
      orElse: () => CollectionSort.defaultSort,
    );
  }

  static Future<void> setCollectionSort(int type, CollectionSort sort) =>
      setSetting('${SettingKey.collectionSort}_$type', sort.apiValue);

  static ({Set<String> included, Set<String> excluded}) get calendarTagFilter {
    final saved = getSetting<Map>(SettingKey.calendarTagFilter);
    final excluded = _readCalendarTags(saved?['excluded']);
    final included = _readCalendarTags(saved?['included'])..removeAll(excluded);
    return (included: included, excluded: excluded);
  }

  static Future<void> setCalendarTagFilter({
    required Iterable<String> included,
    required Iterable<String> excluded,
  }) {
    final excludedTags = _readCalendarTags(excluded.toList());
    final includedTags = _readCalendarTags(included.toList())
      ..removeAll(excludedTags);
    return setSetting(SettingKey.calendarTagFilter, {
      'included': includedTags.toList()..sort(),
      'excluded': excludedTags.toList()..sort(),
    });
  }

  static Set<String> _readCalendarTags(Object? value) => value is List
      ? value
          .whereType<String>()
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toSet()
      : <String>{};

  static const defaultAutoUpdate = true;
  static const defaultDownloadDanmaku = true;
  static const defaultDownloadMaxParallelEpisodes = 3;
  static const defaultDownloadMaxParallelSegments = 5;

  static bool get autoUpdate =>
      _readBool(StorageKey.autoUpdateKey, defaultAutoUpdate);

  static Future<void> setAutoUpdate(bool value) =>
      setSetting(StorageKey.autoUpdateKey, value);

  static bool get downloadDanmaku {
    try {
      return _readBool(DownloadKey.downloadDanmaku, defaultDownloadDanmaku);
    } catch (_) {
      // Downloads can be initialized before the settings box is available.
      return defaultDownloadDanmaku;
    }
  }

  static Future<void> setDownloadDanmaku(bool value) =>
      setSetting(DownloadKey.downloadDanmaku, value);

  static String get downloadDirectory {
    try {
      return getSetting<String>(DownloadKey.downloadDirectory)?.trim() ?? '';
    } catch (_) {
      return '';
    }
  }

  static Future<void> setDownloadDirectory(String value) =>
      setSetting(DownloadKey.downloadDirectory, value.trim());

  static int get downloadMaxParallelEpisodes => _readDownloadParallelism(
        DownloadKey.maxParallelEpisodes,
        defaultDownloadMaxParallelEpisodes,
      );

  static int get downloadMaxParallelSegments => _readDownloadParallelism(
        DownloadKey.maxParallelSegments,
        defaultDownloadMaxParallelSegments,
      );

  static Future<void> setDownloadMaxParallelEpisodes(int value) =>
      setSetting(DownloadKey.maxParallelEpisodes, value.clamp(1, 10).toInt());

  static Future<void> setDownloadMaxParallelSegments(int value) =>
      setSetting(DownloadKey.maxParallelSegments, value.clamp(1, 10).toInt());

  static int _readDownloadParallelism(String key, int fallback) {
    try {
      final value = getSetting<int>(key);
      return value?.clamp(1, 10).toInt() ?? fallback;
    } catch (_) {
      return fallback;
    }
  }

  static bool get echImageLoading =>
      getSetting<bool>(SettingKey.echImageLoading, defaultValue: true) ?? true;

  static Future<void> setEchImageLoading(bool value) =>
      setSetting(SettingKey.echImageLoading, value);

  static const defaultEchImageHosts = ['wsrv.nl', 'lain.bgm.tv'];
  static const defaultEchImageFixedIps = {
    'wsrv.nl': [
      '172.67.134.140',
      '104.21.6.61',
      '172.67.73.67',
    ],
    'lain.bgm.tv': [
      '172.67.134.140',
      '104.21.6.61',
      '172.67.73.67',
    ],
  };

  static List<EchImageRoute> get defaultEchImageRoutes => List.unmodifiable(
        defaultEchImageHosts.map((host) => EchImageRoute(
              host: host,
              fixedIps: defaultEchImageFixedIps[host]!,
            )),
      );

  static List<EchImageRoute> get echImageRoutes {
    final saved = getSetting<List<dynamic>>(SettingKey.echImageRoutes);
    if (saved != null) {
      final routes = <EchImageRoute>[];
      final hosts = <String>{};
      for (final entry in saved) {
        if (entry is! Map || entry['host'] is! String) continue;
        final host = (entry['host'] as String).trim().toLowerCase();
        if (!isValidEchImageHost(host) || !hosts.add(host)) continue;
        final ips = entry['fixedIps'];
        routes.add(EchImageRoute(
          host: host,
          fixedIps: ips is List
              ? ips
                  .whereType<String>()
                  .map((ip) => ip.trim())
                  .where(
                    (ip) => InternetAddress.tryParse(ip) != null,
                  )
                  .toSet()
                  .toList()
              : const [],
        ));
      }
      if (routes.isNotEmpty) return List.unmodifiable(routes);
    }

    // Preserve the domain and IP addresses saved by the single-route UI.
    final legacyHost =
        getSetting<String>(SettingKey.echImageHost)?.trim().toLowerCase();
    final legacyIps = getSetting<String>(SettingKey.echImageFixedIp) ?? '';
    final fixedIps = parseEchImageFixedIps(legacyIps)
        .where((ip) => InternetAddress.tryParse(ip) != null)
        .toList();
    if (legacyHost == null || !isValidEchImageHost(legacyHost)) {
      // Legacy IP-only settings belonged to wsrv.nl, regardless of list order.
      return List.unmodifiable(
          defaultEchImageRoutes.map((route) => EchImageRoute(
                host: route.host,
                fixedIps: route.host == 'wsrv.nl' && fixedIps.isNotEmpty
                    ? fixedIps
                    : route.fixedIps,
              )));
    }
    return List.unmodifiable([
      EchImageRoute(
        host: legacyHost,
        fixedIps: fixedIps,
      ),
    ]);
  }

  static List<String> parseEchImageFixedIps(String value) => value
      .split(RegExp(r'[\s,，;；]+'))
      .map((ip) => ip.trim())
      .where((ip) => ip.isNotEmpty)
      .toSet()
      .toList();

  static bool isValidEchImageHost(String value) {
    final host = value.trim().toLowerCase();
    if (host.isEmpty || host.length > 253) return false;
    final label = RegExp(r'^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$');
    return host.split('.').every(
          (part) => part.length <= 63 && label.hasMatch(part),
        );
  }

  static Future<void> setEchImageRoutes(List<EchImageRoute> routes) async {
    if (routes.isEmpty) {
      throw ArgumentError('At least one image domain is required');
    }
    final hosts = <String>{};
    final saved = <Map<String, Object>>[];
    for (final route in routes) {
      final host = route.host.trim().toLowerCase();
      if (!isValidEchImageHost(host) || !hosts.add(host)) {
        throw ArgumentError('Invalid or duplicate image domain: $host');
      }
      final ips = route.fixedIps.map((ip) => ip.trim()).toSet().toList();
      if (ips.any((ip) => InternetAddress.tryParse(ip) == null)) {
        throw ArgumentError('Invalid IP address for image domain: $host');
      }
      saved.add({'host': host, 'fixedIps': ips});
    }
    await setSetting(SettingKey.echImageRoutes, saved);
  }

  static const bool defaultAutoPlayNext = true;
  static const bool defaultEpisodesProgress = true;
  static const double defaultFastForwardSpeed = 2.0;
  static const bool defaultAdBlocker = false;
  static const int defaultSkipDuration = 85;
  static const bool defaultHardwareDecoder = true;
  static const bool defaultShowMiniProgressBar = true;
  static const String defaultPreferredPlayerKernel = 'mediaKit';
  static const bool defaultDanmakuOn = true;
  static const double defaultDanmakuFontSize = 16.0;
  static const double defaultDanmakuArea = 0.25;
  static const double defaultDanmakuOpacity = 1.0;
  static const double defaultDanmakuDuration = 8.0;
  static const _minDanmakuSpeed = 10.0;
  static const _maxDanmakuSpeed = 100.0;
  static const _danmakuSpeedStep = 5;
  static const _danmakuDurationAtZeroSpeed = 16.0;
  static const _fastestDanmakuDuration = 2.0;
  static const _danmakuDurationRange =
      _danmakuDurationAtZeroSpeed - _fastestDanmakuDuration;
  static const double defaultDanmakuLineHeight = 1.6;
  static const int defaultDanmakuFontWeight = 4;
  static const bool defaultDanmakuMassiveMode = false;
  static const double defaultDanmakuStrokeWidth = 1.5;
  static const bool defaultDanmakuColor = true;
  static const bool defaultDanmakuHideScroll = false;
  static const bool defaultDanmakuHideTop = false;
  static const bool defaultDanmakuHideBottom = true;
  static const bool defaultDanmakuPlatformEnabled = true;
  static const String defaultDanmakuChineseMode = 'none';

  static bool get danmakuOn =>
      _readBool(DanmakuKey.danmakuOn, defaultDanmakuOn);

  static Future<void> setDanmakuOn(bool value) =>
      setSetting(DanmakuKey.danmakuOn, value);

  static bool get danmakuFaceAnalysis =>
      _readBool(DanmakuKey.danmakuFaceAnalysis, false);

  static Future<void> setDanmakuFaceAnalysis(bool value) =>
      setSetting(DanmakuKey.danmakuFaceAnalysis, value);

  static double get danmakuFontSize =>
      _readDouble(DanmakuKey.danmakuFontSize, defaultDanmakuFontSize);

  static double get danmakuArea =>
      _readDouble(DanmakuKey.danmakuArea, defaultDanmakuArea);

  static double get danmakuOpacity =>
      _readDouble(DanmakuKey.danmakuOpacity, defaultDanmakuOpacity);

  static double get danmakuDuration => _clampDanmakuDuration(
        _readDouble(DanmakuKey.danmakuDuration, defaultDanmakuDuration),
      );

  static Future<void> setDanmakuDuration(double duration) => setDanmakuValue(
        DanmakuKey.danmakuDuration,
        _clampDanmakuDuration(duration),
      );

  static ({double percent, double min, double max, int divisions})
      get danmakuSpeed {
    final percent = (_danmakuDurationAtZeroSpeed - danmakuDuration) /
        _danmakuDurationRange *
        _maxDanmakuSpeed;
    return (
      percent: percent.clamp(_minDanmakuSpeed, _maxDanmakuSpeed),
      min: _minDanmakuSpeed,
      max: _maxDanmakuSpeed,
      divisions: (_maxDanmakuSpeed - _minDanmakuSpeed) ~/ _danmakuSpeedStep,
    );
  }

  static double danmakuDurationForSpeed(double percent) =>
      _danmakuDurationAtZeroSpeed -
      (percent.clamp(_minDanmakuSpeed, _maxDanmakuSpeed) / _maxDanmakuSpeed) *
          _danmakuDurationRange;

  static double _clampDanmakuDuration(double duration) => duration.clamp(
        _fastestDanmakuDuration,
        danmakuDurationForSpeed(_minDanmakuSpeed),
      );

  static double get danmakuLineHeight =>
      _readDouble(DanmakuKey.danmakuLineHeight, defaultDanmakuLineHeight);

  static int get danmakuFontWeight =>
      _readInt(DanmakuKey.danmakuFontWeight, defaultDanmakuFontWeight);

  static ({bool enabled, String? family}) get danmakuFont => (
        enabled: _readBool(DanmakuKey.danmakuUseFont, true),
        family: getSetting<String>(DanmakuKey.danmakuFontFamily),
      );

  static Stream<({bool enabled, String? family})> watchDanmakuFont() =>
      Storage.setting
          .watch()
          .where((event) =>
              event.key == DanmakuKey.danmakuUseFont ||
              event.key == DanmakuKey.danmakuFontFamily)
          .map((_) => danmakuFont)
          .distinct();

  static Future<void> setDanmakuFontEnabled(bool enabled) =>
      setDanmakuValue(DanmakuKey.danmakuUseFont, enabled);

  static Future<void> setDanmakuFontFamily(String? family) =>
      setDanmakuValue(DanmakuKey.danmakuFontFamily, family);

  static bool get danmakuMassiveMode =>
      _readBool(DanmakuKey.danmakuMassiveMode, defaultDanmakuMassiveMode);

  static double get danmakuStrokeWidth {
    final value = getSetting<Object?>(DanmakuKey.danmakuBorder);
    if (value is bool) {
      // 兼容旧版本的开关配置。
      return value ? defaultDanmakuStrokeWidth : 0.0;
    }
    if (value is num) {
      return value.toDouble().clamp(0.0, 3.0).toDouble();
    }
    return defaultDanmakuStrokeWidth;
  }

  static bool get danmakuColor =>
      _readBool(DanmakuKey.danmakuColor, defaultDanmakuColor);

  static bool get danmakuHideScroll =>
      _readBool(DanmakuKey.danmakuHideScroll, defaultDanmakuHideScroll);

  static bool get danmakuHideTop =>
      _readBool(DanmakuKey.danmakuHideTop, defaultDanmakuHideTop);

  static bool get danmakuHideBottom =>
      _readBool(DanmakuKey.danmakuHideBottom, defaultDanmakuHideBottom);

  static bool get danmakuPlatformBilibili => _readBool(
      DanmakuKey.danmakuPlatformBilibili, defaultDanmakuPlatformEnabled);

  static bool get danmakuPlatformGamer =>
      _readBool(DanmakuKey.danmakuPlatformGamer, defaultDanmakuPlatformEnabled);

  static bool get danmakuPlatformDanDanPlay => _readBool(
        DanmakuKey.danmakuPlatformDanDanPlay,
        defaultDanmakuPlatformEnabled,
      );

  static String get danmakuChineseMode =>
      getSetting<Object?>(DanmakuKey.danmakuChineseMode,
          defaultValue: defaultDanmakuChineseMode) as String? ??
      defaultDanmakuChineseMode;

  static Future<void> setDanmakuValue(String key, Object? value) =>
      setSetting(key, value);

  static Future<void> setDanmakuChineseMode(String value) =>
      setDanmakuValue(DanmakuKey.danmakuChineseMode, value);

  static bool get autoPlayNext => _readBool(
        PlaybackKey.autoPlayNext,
        defaultAutoPlayNext,
      );

  static Future<void> setAutoPlayNext(bool value) =>
      setSetting(PlaybackKey.autoPlayNext, value);

  static bool get episodesProgress => _readBool(
        PlaybackKey.episodesProgress,
        defaultEpisodesProgress,
      );

  static Future<void> setEpisodesProgress(bool value) =>
      setSetting(PlaybackKey.episodesProgress, value);

  static double get fastForwardSpeed {
    final value = getSetting<Object?>(
      PlaybackKey.fastForwardSpeed,
      defaultValue: defaultFastForwardSpeed,
    );
    return value is num ? value.toDouble() : defaultFastForwardSpeed;
  }

  static Future<void> setFastForwardSpeed(double value) =>
      setSetting(PlaybackKey.fastForwardSpeed, value);

  static const defaultShortcutSeekSeconds = 10;
  static const defaultShortcutSpeedStep = 0.25;
  static const shortcutSpeedSteps = [0.1, 0.25, 0.5, 1.0];

  static double get shortcutSpeedStep {
    final value = getSetting<Object?>(PlayerShortcutKey.speedStep);
    return value is num && shortcutSpeedSteps.contains(value.toDouble())
        ? value.toDouble()
        : defaultShortcutSpeedStep;
  }

  static Future<void> setShortcutSpeedStep(double value) {
    if (!shortcutSpeedSteps.contains(value)) {
      throw ArgumentError.value(
          value, 'step', 'Unsupported playback speed step');
    }
    return setSetting(PlayerShortcutKey.speedStep, value);
  }

  static const minShortcutSeekSeconds = 1;
  static const maxShortcutSeekSeconds = 120;

  static int get shortcutSeekBackwardSeconds =>
      _readShortcutSeekSeconds(PlayerShortcutKey.seekBackwardSeconds);

  static int get shortcutSeekForwardSeconds =>
      _readShortcutSeekSeconds(PlayerShortcutKey.seekForwardSeconds);

  static Future<void> setShortcutSeekBackwardSeconds(int value) =>
      _setShortcutSeekSeconds(PlayerShortcutKey.seekBackwardSeconds, value);

  static Future<void> setShortcutSeekForwardSeconds(int value) =>
      _setShortcutSeekSeconds(PlayerShortcutKey.seekForwardSeconds, value);

  static int _readShortcutSeekSeconds(String key) {
    final value = getSetting<Object?>(key);
    return value is int &&
            value >= minShortcutSeekSeconds &&
            value <= maxShortcutSeekSeconds
        ? value
        : defaultShortcutSeekSeconds;
  }

  static Future<void> _setShortcutSeekSeconds(String key, int value) {
    RangeError.checkValueInInterval(
        value, minShortcutSeekSeconds, maxShortcutSeekSeconds, 'seconds');
    return setSetting(key, value);
  }

  static bool get adBlocker => _readBool(
        PlaybackKey.adBlocker,
        defaultAdBlocker,
      );

  static Future<void> setAdBlocker(bool value) =>
      setSetting(PlaybackKey.adBlocker, value);

  static int get skipDuration => _readInt(
        PlaybackKey.skipDuration,
        defaultSkipDuration,
      );

  static Future<void> setSkipDuration(int value) =>
      setSetting(PlaybackKey.skipDuration, value);

  static bool get hardwareDecoder => _readBool(
        PlaybackKey.hardwareDecoder,
        defaultHardwareDecoder,
      );

  static Future<void> setHardwareDecoder(bool value) =>
      setSetting(PlaybackKey.hardwareDecoder, value);

  static bool get showMiniProgressBar => _readBool(
        PlaybackKey.showMiniProgressBar,
        defaultShowMiniProgressBar,
      );

  static Future<void> setShowMiniProgressBar(bool value) =>
      setSetting(PlaybackKey.showMiniProgressBar, value);

  static String get preferredPlayerKernelName =>
      getSetting<Object?>(
        PlaybackKey.preferredPlayerKernel,
        defaultValue: defaultPreferredPlayerKernel,
      ) as String? ??
      defaultPreferredPlayerKernel;

  static Future<void> setPreferredPlayerKernel(String value) =>
      setSetting(PlaybackKey.preferredPlayerKernel, value);

  static bool _readBool(String key, bool fallback) {
    final value = getSetting<Object?>(key, defaultValue: fallback);
    return value is bool ? value : fallback;
  }

  static int _readInt(String key, int fallback) {
    final value = getSetting<Object?>(key, defaultValue: fallback);
    return value is num ? value.toInt() : fallback;
  }

  static double _readDouble(String key, double fallback) {
    final value = getSetting<Object?>(key, defaultValue: fallback);
    return value is num ? value.toDouble() : fallback;
  }
}
