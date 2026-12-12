import 'dart:io';

import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/features/play/infrastructure/player/media_kit/media_kit_engine.dart';
import 'package:anime_flow/features/play/infrastructure/player/media_kit/mpv_upscale_shaders.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('MPV 低功耗档加载独立的 EASU 和 RCAS，关闭时清空滤镜', () async {
    final directory = Directory('assets/shaders/common');
    final shaders = MpvUpscaleShaders(() async => directory);
    final file = await shaders.resolve(UpscalePreset.lowPower);
    final source = await rootBundle.loadString(file.replaceAll(r'\', '/'));
    expect(source, contains('//!DESC FSR 1.0 EASU'));
    expect(source, contains('//!DESC FSR 1.0 RCAS'));
    expect(await shaders.resolve(UpscalePreset.off), isEmpty);
    final engine = MediaKitEngine(
      adBlocker: false,
      loadShadersDirectory: () async => directory,
    );
    addTearDown(engine.dispose);
    expect(engine.capabilities.supportsUpscalePreset(UpscalePreset.lowPower),
        isTrue);
    await engine.initialize();
    await engine.setUpscalePreset(UpscalePreset.lowPower);
    await engine.setUpscalePreset(UpscalePreset.lightweight);
    await engine.setUpscalePreset(UpscalePreset.efficiency);
    await engine.setUpscalePreset(UpscalePreset.off);
  });
}
