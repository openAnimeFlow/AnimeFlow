import 'package:anime_flow/features/settings/presentation/pages/about/about_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/about/author_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/about/sponsor_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/about/thanks_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/about/updates_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/about/website_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/account_settings_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/agreement_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/danmaku_setting_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/download_settings.dart';
import 'package:anime_flow/features/settings/presentation/pages/error_logs_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/font_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/general_settings.dart';
import 'package:anime_flow/features/settings/presentation/pages/page_settings_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/playback_settings.dart';
import 'package:anime_flow/features/settings/presentation/pages/player_shortcuts_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/plugins/add_plugins.dart';
import 'package:anime_flow/features/settings/presentation/pages/plugins/download_plugins.dart';
import 'package:anime_flow/features/settings/presentation/pages/plugins/plugins.dart';
import 'package:anime_flow/features/settings/presentation/pages/settings_page.dart';
import 'package:anime_flow/features/settings/presentation/pages/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

part 'settings_routes.g.dart';

@TypedShellRoute<SettingsShellRoute>(
  routes: [
    TypedGoRoute<SettingsRoute>(path: '/settings', routes: [
      TypedGoRoute<SettingAccountRoute>(path: 'account'),
      TypedGoRoute<SettingLogsRoute>(path: 'logs'),
      TypedGoRoute<SettingGeneralRoute>(path: 'general'),
      TypedGoRoute<SettingPageRoute>(path: 'page'),
      TypedGoRoute<SettingPlaybackRoute>(path: 'playback'),
      TypedGoRoute<SettingPlayerShortcutsRoute>(path: 'player-shortcuts'),
      TypedGoRoute<SettingDownloadPluginsRoute>(path: 'download-plugins'),
      TypedGoRoute<SettingDanmakuRoute>(path: 'danmaku'),
      TypedGoRoute<SettingDownloadRoute>(path: 'download'),
      TypedGoRoute<SettingAboutRoute>(path: 'about'),
      TypedGoRoute<SettingAuthorRoute>(path: 'author'),
      TypedGoRoute<SettingUpdatesRoute>(path: 'updates'),
      TypedGoRoute<SettingWebsiteRoute>(path: 'website'),
      TypedGoRoute<SettingPluginsRoute>(path: 'plugins'),
      TypedGoRoute<SettingAddPluginsRoute>(path: 'add-plugins'),
      TypedGoRoute<SettingThemeRoute>(path: 'theme'),
      TypedGoRoute<SettingFontRoute>(path: 'font'),
      TypedGoRoute<SettingThanksRoute>(path: 'thanks'),
      TypedGoRoute<SettingSponsorRoute>(path: 'sponsor'),
      TypedGoRoute<SettingAgreementRoute>(path: 'agreement'),
    ]),
  ],
)
class SettingsShellRoute extends ShellRouteData {
  const SettingsShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      SettingsPage(location: state.uri.path, child: navigator);
}

// 设置页外壳负责覆盖子页面使用的布局 Provider。
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsMenuPage();
}

class SettingAccountRoute extends GoRouteData with $SettingAccountRoute {
  const SettingAccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AccountSettingsPage();
}

class SettingLogsRoute extends GoRouteData with $SettingLogsRoute {
  const SettingLogsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ErrorLogsPage();
}

class SettingGeneralRoute extends GoRouteData with $SettingGeneralRoute {
  const SettingGeneralRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const GeneralSettingsPage();
}

class SettingPageRoute extends GoRouteData with $SettingPageRoute {
  const SettingPageRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PageSettingsPage();
}

class SettingPlaybackRoute extends GoRouteData with $SettingPlaybackRoute {
  const SettingPlaybackRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlaybackSettingsPage();
}

class SettingPlayerShortcutsRoute extends GoRouteData
    with $SettingPlayerShortcutsRoute {
  const SettingPlayerShortcutsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlayerShortcutsPage();
}

class SettingDownloadPluginsRoute extends GoRouteData
    with $SettingDownloadPluginsRoute {
  const SettingDownloadPluginsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DownloadPluginsPage();
}

class SettingDanmakuRoute extends GoRouteData with $SettingDanmakuRoute {
  const SettingDanmakuRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DanmakuSettingPage();
}

class SettingDownloadRoute extends GoRouteData with $SettingDownloadRoute {
  const SettingDownloadRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DownloadSettingsPage();
}

class SettingAboutRoute extends GoRouteData with $SettingAboutRoute {
  const SettingAboutRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AboutSettingsPage();
}

class SettingAuthorRoute extends GoRouteData with $SettingAuthorRoute {
  const SettingAuthorRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const AuthorPage();
}

class SettingWebsiteRoute extends GoRouteData with $SettingWebsiteRoute {
  const SettingWebsiteRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WebsitePage();
}

class SettingUpdatesRoute extends GoRouteData with $SettingUpdatesRoute {
  const SettingUpdatesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const UpdatesPage();
}

class SettingPluginsRoute extends GoRouteData with $SettingPluginsRoute {
  const SettingPluginsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PluginsPage();
}

class SettingAddPluginsRoute extends GoRouteData with $SettingAddPluginsRoute {
  const SettingAddPluginsRoute({this.editPluginKey});

  final String? editPluginKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      AddPluginsPage(editPluginKey: editPluginKey);
}

class SettingThemeRoute extends GoRouteData with $SettingThemeRoute {
  const SettingThemeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ThemePage();
}

class SettingFontRoute extends GoRouteData with $SettingFontRoute {
  const SettingFontRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const FontSettingsPage();
}

class SettingThanksRoute extends GoRouteData with $SettingThanksRoute {
  const SettingThanksRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ThanksPage();
}

class SettingSponsorRoute extends GoRouteData with $SettingSponsorRoute {
  const SettingSponsorRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SponsorPage();
}

class SettingAgreementRoute extends GoRouteData with $SettingAgreementRoute {
  const SettingAgreementRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AgreementPage();
}
