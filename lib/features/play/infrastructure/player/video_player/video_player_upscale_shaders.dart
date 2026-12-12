import 'dart:convert';

import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Application-owned presets, loaded lazily in the native backend's shader language.
class VideoPlayerUpscaleShaders {
  static const _directories = {
    TargetPlatform.android: 'android',
    TargetPlatform.iOS: 'apple',
    TargetPlatform.macOS: 'apple',
  };

  static bool get isSupported =>
      _directories.containsKey(defaultTargetPlatform);

  static final _cache =
      <(TargetPlatform, UpscalePreset), Future<VideoShaderBundle>>{};

  static Future<VideoShaderBundle> load(UpscalePreset preset) {
    final platform = defaultTargetPlatform;
    final directory = _directories[platform];
    if (directory == null) {
      return Future.error(
        UnsupportedError('Video shader bundles are unavailable on $platform'),
      );
    }
    final manifest = switch (preset) {
      UpscalePreset.lightweight => 'lightweight',
      UpscalePreset.efficiency => 'efficiency',
      UpscalePreset.lowPower => 'low_power',
      _ => null,
    };
    if (manifest == null) {
      return Future.error(
          UnsupportedError('Unsupported shader preset: $preset'));
    }
    final key = (platform, preset);
    return _cache.putIfAbsent(key, () async {
      try {
        return await _load(directory, manifest);
      } catch (_) {
        _cache.remove(key);
        rethrow;
      }
    });
  }

  static Future<VideoShaderBundle> _load(String backend, String name) async {
    final directory = 'assets/shaders/video_player/$backend';
    final manifest =
        await rootBundle.loadString('$directory/$name.json', cache: false);
    final passes = jsonDecode(manifest) as List<dynamic>;
    final names =
        passes.map((pass) => (pass as Map)['asset'] as String).toSet();
    final shaders = <String, String>{};
    for (final name in names) {
      shaders[name] =
          await rootBundle.loadString('$directory/$name', cache: false);
    }
    return VideoShaderBundle(manifest: manifest, shaders: shaders);
  }
}
