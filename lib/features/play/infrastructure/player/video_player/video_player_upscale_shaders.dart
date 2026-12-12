import 'dart:convert';

import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Application-owned presets, loaded lazily in the native backend's shader language.
class VideoPlayerUpscaleShaders {
  static final _cache =
      <(TargetPlatform, UpscalePreset), Future<VideoShaderBundle>>{};

  static Future<VideoShaderBundle> load(UpscalePreset preset) {
    final platform = defaultTargetPlatform;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return Future.error(
        UnsupportedError('Video shader bundles require Android or iOS'),
      );
    }
    final manifest = switch (preset) {
      UpscalePreset.efficiency => 'efficiency',
      UpscalePreset.lowPower when platform == TargetPlatform.android =>
        'low_power',
      _ => null,
    };
    if (manifest == null) {
      return Future.error(
          UnsupportedError('Unsupported shader preset: $preset'));
    }
    final key = (platform, preset);
    return _cache.putIfAbsent(key, () async {
      try {
        return await _load(platform, manifest);
      } catch (_) {
        _cache.remove(key);
        rethrow;
      }
    });
  }

  static Future<VideoShaderBundle> _load(
      TargetPlatform platform, String name) async {
    final directory =
        'assets/shaders/video_player/${platform == TargetPlatform.iOS ? 'ios' : 'android'}';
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
