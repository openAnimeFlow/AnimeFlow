import 'dart:convert';

import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/features/play/infrastructure/player/video_player/video_player_upscale_shaders.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => debugDefaultTargetPlatformOverride = null);
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS
  ]) {
    test(
        '$platform loads and shares a complete efficiency bundle after a failure',
        () async {
      debugDefaultTargetPlatformOverride = platform;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (_) async => null);
      try {
        await expectLater(
            VideoPlayerUpscaleShaders.load(UpscalePreset.efficiency),
            throwsA(isA<FlutterError>()));
      } finally {
        messenger.setMockMessageHandler('flutter/assets', null);
      }

      final loading = VideoPlayerUpscaleShaders.load(UpscalePreset.efficiency);
      expect(VideoPlayerUpscaleShaders.load(UpscalePreset.efficiency),
          same(loading));
      final bundle = await loading;
      final json = jsonDecode(bundle.encoded) as Map<String, dynamic>;
      final passes = json['passes'] as List<dynamic>;
      final sources = json['shaders'] as Map<String, dynamic>;
      expect(json['version'], 1);
      expect(passes, hasLength(31));
      for (final pass in passes) {
        expect(
            sources[pass['asset']],
            platform == TargetPlatform.android
                ? startsWith('#version 300 es')
                : contains('fragment float4 videoFragment('));
      }
      expect(await VideoPlayerUpscaleShaders.load(UpscalePreset.efficiency),
          same(bundle));
    });

    test('$platform lightweight runs only CNN S restoration and upscaling',
        () async {
      debugDefaultTargetPlatformOverride = platform;
      final bundle =
          await VideoPlayerUpscaleShaders.load(UpscalePreset.lightweight);
      final json = jsonDecode(bundle.encoded) as Map<String, dynamic>;
      final passes = json['passes'] as List<dynamic>;
      expect(passes.map((pass) => pass['source']), [
        ...List.filled(4, 'Anime4K_Restore_CNN_S.glsl'),
        ...List.filled(5, 'Anime4K_Upscale_CNN_x2_S.glsl'),
      ]);
      for (final pass in passes) {
        expect(json['shaders'][pass['asset']], isNotEmpty);
      }
    });

    test('$platform caches FSR separately and runs EASU before RCAS', () async {
      debugDefaultTargetPlatformOverride = platform;
      final android = platform == TargetPlatform.android;
      final ext = android ? 'glsl' : 'metal';
      final bundle =
          await VideoPlayerUpscaleShaders.load(UpscalePreset.lowPower);
      expect(await VideoPlayerUpscaleShaders.load(UpscalePreset.lowPower),
          same(bundle));
      expect(await VideoPlayerUpscaleShaders.load(UpscalePreset.efficiency),
          isNot(same(bundle)));
      final json = jsonDecode(bundle.encoded) as Map<String, dynamic>;
      final passes = json['passes'] as List<dynamic>;
      expect(passes.map((pass) => pass['asset']),
          ['fsr_easu.$ext', 'fsr_rcas.$ext']);
      // RCAS only runs if EASU enlarged both dimensions.
      expect(passes.first['when'],
          'OUTPUT.w MAIN.w 1.15 * > OUTPUT.h MAIN.h 1.15 * > *');
      expect(passes.last['when'], 'MAIN.w NATIVE.w > MAIN.h NATIVE.h > *');
      for (final pass in passes) {
        expect(
            json['shaders'][pass['asset']],
            android
                ? startsWith('#version 300 es')
                : contains('fragment float4 videoFragment('));
      }
    });
  }
}
