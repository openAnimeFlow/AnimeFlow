import 'dart:async';
import 'dart:io';

import 'package:anime_flow/app/app.dart';
import 'package:anime_flow/features/download/composition/download_bindings.dart';
import 'package:anime_flow/features/play/composition/play_overrides.dart';
import 'package:anime_flow/features/play/infrastructure/player/player_engine_factory.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/recommend/composition/wallpaper_bindings.dart';
import 'package:anime_flow/app/router/go_app_navigator.dart';
import 'package:anime_flow/app/router/app_router.dart';
import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/infrastructure/webview_video_source_session.dart';
import 'package:anime_flow/core/webview/captcha/infrastructure/webview_captcha_session.dart';
import 'package:anime_flow/core/webview/video/video_webview_controller_factory.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/providers/captcha_session_provider.dart';
import 'package:anime_flow/shared/providers/video_source_provider_factory.dart';
import 'package:anime_flow/features/app_update/application/app_info_provider.dart';
import 'package:anime_flow/features/shaders/shaders_controller.dart';
import 'package:anime_flow/features/subject_episodes/composition/subject_episodes_providers.dart';
import 'package:anime_flow/features/download/infrastructure/download_foreground_service.dart';
import 'package:anime_flow/features/download/application/download_path_migration.dart';
import 'package:anime_flow/features/download/application/download_directory/restore_download_directory_access.dart';
import 'package:anime_flow/features/settings/presentation/providers/font_provider.dart';
import 'package:anime_flow/core/network/flow/flow_endpoint_pool.dart';
import 'package:anime_flow/core/network/flow/flow_network_service.dart';
import 'package:anime_flow/core/network/image/ech_http_licenses.dart';
import 'package:anime_flow/core/network/image/image_cache_manager.dart';
import 'package:anime_flow/core/presence/presence_service.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/core/settings/storage.dart';
import 'package:anime_flow/features/source/composition/source_overrides.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:media_kit/media_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerEchHttpLicenses();
  initializeErrorLogging();
  MediaKit.ensureInitialized();
  await Storage.init();
  await AppSettings.initializeOnboarding();
  if (Platform.isIOS) {
    await rebaseIosDownloadPaths(Storage.downloads);
  }
  await restoreDownloadDirectoryAccess();
  CachedNetworkImageProvider.defaultCacheManager = AnimeImageCacheManager.instance;
  await DownloadForegroundService.initialize();
  await SelectedFont.initOnStartup();
  appPackageInfo = await PackageInfo.fromPlatform();
  await FlowEndpointPool.instance.initialize();
  unawaited(FlowNetworkService.instance.start());
  unawaited(
    PresenceService.instance.start(appVersion: appPackageInfo!.version),
  );

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    final windowOptions = WindowOptions(
      titleBarStyle: Platform.isWindows ? TitleBarStyle.hidden : TitleBarStyle.normal,
      minimumSize: Platform.isWindows ? const Size(400, 600) : null,
      center: true,
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  final container = ProviderContainer(
      retry: (retryCount, error) =>
          ProviderContainer.defaultRetry(retryCount, error, maxRetries: 2),
      overrides: [
        videoSourceProviderFactoryProvider.overrideWithValue(
              () => VideoSourceResolver(
            sessionFactory: () => WebViewVideoSourceSession(
              controllerFactory: VideoWebviewControllerFactory.getController,
            ),
          ),
        ),
        captchaSessionFactoryProvider.overrideWithValue(
          WebviewCaptchaSession.new,
        ),
        ...sourceFeatureOverrides,
        ...playFeatureOverrides,
        playerEngineFactoryProvider.overrideWith(
              (ref) => (
              kernel, {
                required adBlocker,
                required hardwareDecoder,
              }) =>
              createNativePlayerEngine(
                kernel,
                adBlocker: adBlocker,
                hardwareDecoder: hardwareDecoder,
                loadShadersDirectory: () => ref.read(shadersDirectoryProvider.future),
              ),
        ),
        ...wallpaperFeatureOverrides,
        ...downloadFeatureOverrides,
        ...subjectEpisodesFeatureOverrides,
        overrideAppNavigator(GoAppNavigator(appRouter)),
      ]);
  container.read(appInfoProvider);
  unawaited(container.read(shadersDirectoryProvider.future));

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const MyApp(),
    ),
  );
}
