import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/infrastructure/api_playback_resolver.dart';
import 'package:anime_flow/core/video_source/infrastructure/webview_video_source_session.dart';
import 'package:anime_flow/core/webview/video/video_webview_controller_factory.dart';
import 'package:anime_flow/features/play/domain/player/player_engine.dart';
import 'package:anime_flow/features/play/infrastructure/player/player_engine_factory.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/shaders/shaders_controller.dart';
import 'package:anime_flow/features/source/source.dart';
import 'package:anime_flow/shared/providers/video_source_provider_factory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final playbackOverrides = [
  videoSourceProviderFactoryProvider.overrideWith(_videoSourceFactory),
  playerEngineFactoryProvider.overrideWith(_playerEngineFactory),
];

VideoSourceProviderFactory _videoSourceFactory(Ref ref) {
  final api = ApiPlaybackResolver(ref.watch(sourceServiceProvider).getSource);
  return () => VideoSourceResolver(
        resolvePlayback: api.resolve,
        sessionFactory: () => WebViewVideoSourceSession(VideoWebviewControllerFactory.getController()),
      );
}

PlayerEngineFactory _playerEngineFactory(Ref ref) {
  return (kernel, {required adBlocker, required hardwareDecoder}) => createNativePlayerEngine(
        kernel,
        adBlocker: adBlocker,
        hardwareDecoder: hardwareDecoder,
        loadShadersDirectory: () => ref.read(shadersDirectoryProvider.future),
      );
}
