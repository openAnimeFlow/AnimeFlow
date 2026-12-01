// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
      $settingsShellRoute,
    ];

RouteBase get $settingsShellRoute => ShellRouteData.$route(
      factory: $SettingsShellRouteExtension._fromState,
      routes: [
        GoRouteData.$route(
          path: '/settings',
          hasOverriddenOnExit: false,
          factory: $SettingsRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'account',
              hasOverriddenOnExit: false,
              factory: $SettingAccountRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'logs',
              hasOverriddenOnExit: false,
              factory: $SettingLogsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'general',
              hasOverriddenOnExit: false,
              factory: $SettingGeneralRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'page',
              hasOverriddenOnExit: false,
              factory: $SettingPageRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'playback',
              hasOverriddenOnExit: false,
              factory: $SettingPlaybackRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'player-shortcuts',
              hasOverriddenOnExit: false,
              factory: $SettingPlayerShortcutsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'download-plugins',
              hasOverriddenOnExit: false,
              factory: $SettingDownloadPluginsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'danmaku',
              hasOverriddenOnExit: false,
              factory: $SettingDanmakuRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'download',
              hasOverriddenOnExit: false,
              factory: $SettingDownloadRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'about',
              hasOverriddenOnExit: false,
              factory: $SettingAboutRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'author',
              hasOverriddenOnExit: false,
              factory: $SettingAuthorRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'updates',
              hasOverriddenOnExit: false,
              factory: $SettingUpdatesRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'website',
              hasOverriddenOnExit: false,
              factory: $SettingWebsiteRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'plugins',
              hasOverriddenOnExit: false,
              factory: $SettingPluginsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'add-plugins',
              hasOverriddenOnExit: false,
              factory: $SettingAddPluginsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'theme',
              hasOverriddenOnExit: false,
              factory: $SettingThemeRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'font',
              hasOverriddenOnExit: false,
              factory: $SettingFontRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'thanks',
              hasOverriddenOnExit: false,
              factory: $SettingThanksRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'sponsor',
              hasOverriddenOnExit: false,
              factory: $SettingSponsorRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'agreement',
              hasOverriddenOnExit: false,
              factory: $SettingAgreementRoute._fromState,
            ),
          ],
        ),
      ],
    );

extension $SettingsShellRouteExtension on SettingsShellRoute {
  static SettingsShellRoute _fromState(GoRouterState state) =>
      const SettingsShellRoute();
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingAccountRoute on GoRouteData {
  static SettingAccountRoute _fromState(GoRouterState state) =>
      const SettingAccountRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/account',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingLogsRoute on GoRouteData {
  static SettingLogsRoute _fromState(GoRouterState state) =>
      const SettingLogsRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/logs',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingGeneralRoute on GoRouteData {
  static SettingGeneralRoute _fromState(GoRouterState state) =>
      const SettingGeneralRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/general',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingPageRoute on GoRouteData {
  static SettingPageRoute _fromState(GoRouterState state) =>
      const SettingPageRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/page',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingPlaybackRoute on GoRouteData {
  static SettingPlaybackRoute _fromState(GoRouterState state) =>
      const SettingPlaybackRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/playback',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingPlayerShortcutsRoute on GoRouteData {
  static SettingPlayerShortcutsRoute _fromState(GoRouterState state) =>
      const SettingPlayerShortcutsRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/player-shortcuts',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingDownloadPluginsRoute on GoRouteData {
  static SettingDownloadPluginsRoute _fromState(GoRouterState state) =>
      const SettingDownloadPluginsRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/download-plugins',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingDanmakuRoute on GoRouteData {
  static SettingDanmakuRoute _fromState(GoRouterState state) =>
      const SettingDanmakuRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/danmaku',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingDownloadRoute on GoRouteData {
  static SettingDownloadRoute _fromState(GoRouterState state) =>
      const SettingDownloadRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/download',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingAboutRoute on GoRouteData {
  static SettingAboutRoute _fromState(GoRouterState state) =>
      const SettingAboutRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/about',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingAuthorRoute on GoRouteData {
  static SettingAuthorRoute _fromState(GoRouterState state) =>
      const SettingAuthorRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/author',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingUpdatesRoute on GoRouteData {
  static SettingUpdatesRoute _fromState(GoRouterState state) =>
      const SettingUpdatesRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/updates',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingWebsiteRoute on GoRouteData {
  static SettingWebsiteRoute _fromState(GoRouterState state) =>
      const SettingWebsiteRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/website',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingPluginsRoute on GoRouteData {
  static SettingPluginsRoute _fromState(GoRouterState state) =>
      const SettingPluginsRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/plugins',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingAddPluginsRoute on GoRouteData {
  static SettingAddPluginsRoute _fromState(GoRouterState state) =>
      SettingAddPluginsRoute(
        editPluginKey: state.uri.queryParameters['edit-plugin-key'],
      );

  SettingAddPluginsRoute get _self => this as SettingAddPluginsRoute;

  @override
  String get location => GoRouteData.$location(
        '/settings/add-plugins',
        queryParams: {
          if (_self.editPluginKey != null)
            'edit-plugin-key': _self.editPluginKey,
        },
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingThemeRoute on GoRouteData {
  static SettingThemeRoute _fromState(GoRouterState state) =>
      const SettingThemeRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/theme',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingFontRoute on GoRouteData {
  static SettingFontRoute _fromState(GoRouterState state) =>
      const SettingFontRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/font',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingThanksRoute on GoRouteData {
  static SettingThanksRoute _fromState(GoRouterState state) =>
      const SettingThanksRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/thanks',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingSponsorRoute on GoRouteData {
  static SettingSponsorRoute _fromState(GoRouterState state) =>
      const SettingSponsorRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/sponsor',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingAgreementRoute on GoRouteData {
  static SettingAgreementRoute _fromState(GoRouterState state) =>
      const SettingAgreementRoute();

  @override
  String get location => GoRouteData.$location(
        '/settings/agreement',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
