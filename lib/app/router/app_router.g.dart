// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
      $mainShellRoute,
      $loginRoute,
      $registerRoute,
      $forgotPasswordRoute,
      $oauthCallbackRoute,
      $animeInfoRoute,
      $playRoute,
      $searchRoute,
      $calendarRoute,
      $producersRoute,
      $charactersRoute,
      $characterInfoRoute,
      $playRecordRoute,
      $downloadRoute,
      $videoResourceDownloadRoute,
      $userSpaceRoute,
      $animePreviewPageRoute,
      $imageSearchRoute,
      $wallpaperDetailRoute,
      $favoriteWallpapersRoute,
      $welcomeRoute,
      $imagePreviewRoute,
    ];

RouteBase get $mainShellRoute => StatefulShellRouteData.$route(
      factory: $MainShellRouteExtension._fromState,
      branches: [
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/recommend',
              hasOverriddenOnExit: false,
              factory: $RecommendRoute._fromState,
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/ranking',
              hasOverriddenOnExit: false,
              factory: $RankingRoute._fromState,
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/user',
              hasOverriddenOnExit: false,
              factory: $UserRoute._fromState,
            ),
          ],
        ),
      ],
    );

extension $MainShellRouteExtension on MainShellRoute {
  static MainShellRoute _fromState(GoRouterState state) =>
      const MainShellRoute();
}

mixin $RecommendRoute on GoRouteData {
  static RecommendRoute _fromState(GoRouterState state) =>
      const RecommendRoute();

  @override
  String get location => GoRouteData.$location(
        '/recommend',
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

mixin $RankingRoute on GoRouteData {
  static RankingRoute _fromState(GoRouterState state) => const RankingRoute();

  @override
  String get location => GoRouteData.$location(
        '/ranking',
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

mixin $UserRoute on GoRouteData {
  static UserRoute _fromState(GoRouterState state) => const UserRoute();

  @override
  String get location => GoRouteData.$location(
        '/user',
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

RouteBase get $loginRoute => GoRouteData.$route(
      path: '/login',
      hasOverriddenOnExit: false,
      factory: $LoginRoute._fromState,
    );

mixin $LoginRoute on GoRouteData {
  static LoginRoute _fromState(GoRouterState state) => const LoginRoute();

  @override
  String get location => GoRouteData.$location(
        '/login',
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

RouteBase get $registerRoute => GoRouteData.$route(
      path: '/register',
      hasOverriddenOnExit: false,
      factory: $RegisterRoute._fromState,
    );

mixin $RegisterRoute on GoRouteData {
  static RegisterRoute _fromState(GoRouterState state) => const RegisterRoute();

  @override
  String get location => GoRouteData.$location(
        '/register',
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

RouteBase get $forgotPasswordRoute => GoRouteData.$route(
      path: '/forgot-password',
      hasOverriddenOnExit: false,
      factory: $ForgotPasswordRoute._fromState,
    );

mixin $ForgotPasswordRoute on GoRouteData {
  static ForgotPasswordRoute _fromState(GoRouterState state) =>
      const ForgotPasswordRoute();

  @override
  String get location => GoRouteData.$location(
        '/forgot-password',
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

RouteBase get $oauthCallbackRoute => GoRouteData.$route(
      path: '/oauth/callback',
      hasOverriddenOnExit: false,
      factory: $OauthCallbackRoute._fromState,
    );

mixin $OauthCallbackRoute on GoRouteData {
  static OauthCallbackRoute _fromState(GoRouterState state) =>
      const OauthCallbackRoute();

  @override
  String get location => GoRouteData.$location(
        '/oauth/callback',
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

RouteBase get $animeInfoRoute => GoRouteData.$route(
      path: '/anime-info',
      hasOverriddenOnExit: false,
      factory: $AnimeInfoRoute._fromState,
    );

mixin $AnimeInfoRoute on GoRouteData {
  static AnimeInfoRoute _fromState(GoRouterState state) => AnimeInfoRoute(
        id: int.parse(state.uri.queryParameters['id']!),
        name: state.uri.queryParameters['name']!,
        image: state.uri.queryParameters['image']!,
        $extra: state.extra as InfoRouteExtra?,
      );

  AnimeInfoRoute get _self => this as AnimeInfoRoute;

  @override
  String get location => GoRouteData.$location(
        '/anime-info',
        queryParams: {
          'id': _self.id.toString(),
          'name': _self.name,
          'image': _self.image,
        },
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $playRoute => GoRouteData.$route(
      path: '/play',
      hasOverriddenOnExit: false,
      factory: $PlayRoute._fromState,
    );

mixin $PlayRoute on GoRouteData {
  static PlayRoute _fromState(GoRouterState state) => PlayRoute(
        id: int.parse(state.uri.queryParameters['id']!),
        name: state.uri.queryParameters['name']!,
        image: state.uri.queryParameters['image']!,
        continueEpisodeId: _$convertMapValue(
            'continue-episode-id', state.uri.queryParameters, int.tryParse),
        $extra: state.extra as PlayRouteExtra?,
      );

  PlayRoute get _self => this as PlayRoute;

  @override
  String get location => GoRouteData.$location(
        '/play',
        queryParams: {
          'id': _self.id.toString(),
          'name': _self.name,
          'image': _self.image,
          if (_self.continueEpisodeId != null)
            'continue-episode-id': _self.continueEpisodeId!.toString(),
        },
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

RouteBase get $searchRoute => GoRouteData.$route(
      path: '/search',
      hasOverriddenOnExit: false,
      factory: $SearchRoute._fromState,
    );

mixin $SearchRoute on GoRouteData {
  static SearchRoute _fromState(GoRouterState state) => SearchRoute(
        keywords: state.uri.queryParameters['keywords'],
      );

  SearchRoute get _self => this as SearchRoute;

  @override
  String get location => GoRouteData.$location(
        '/search',
        queryParams: {
          if (_self.keywords != null) 'keywords': _self.keywords,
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

RouteBase get $calendarRoute => GoRouteData.$route(
      path: '/calendar',
      hasOverriddenOnExit: false,
      factory: $CalendarRoute._fromState,
    );

mixin $CalendarRoute on GoRouteData {
  static CalendarRoute _fromState(GoRouterState state) => const CalendarRoute();

  @override
  String get location => GoRouteData.$location(
        '/calendar',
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

RouteBase get $producersRoute => GoRouteData.$route(
      path: '/producers',
      hasOverriddenOnExit: false,
      factory: $ProducersRoute._fromState,
    );

mixin $ProducersRoute on GoRouteData {
  static ProducersRoute _fromState(GoRouterState state) => ProducersRoute(
        subjectId: int.parse(state.uri.queryParameters['subject-id']!),
      );

  ProducersRoute get _self => this as ProducersRoute;

  @override
  String get location => GoRouteData.$location(
        '/producers',
        queryParams: {
          'subject-id': _self.subjectId.toString(),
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

RouteBase get $charactersRoute => GoRouteData.$route(
      path: '/characters',
      hasOverriddenOnExit: false,
      factory: $CharactersRoute._fromState,
    );

mixin $CharactersRoute on GoRouteData {
  static CharactersRoute _fromState(GoRouterState state) => CharactersRoute(
        subjectsId: int.parse(state.uri.queryParameters['subjects-id']!),
      );

  CharactersRoute get _self => this as CharactersRoute;

  @override
  String get location => GoRouteData.$location(
        '/characters',
        queryParams: {
          'subjects-id': _self.subjectsId.toString(),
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

RouteBase get $characterInfoRoute => GoRouteData.$route(
      path: '/character-info',
      hasOverriddenOnExit: false,
      factory: $CharacterInfoRoute._fromState,
    );

mixin $CharacterInfoRoute on GoRouteData {
  static CharacterInfoRoute _fromState(GoRouterState state) =>
      CharacterInfoRoute(
        id: int.parse(state.uri.queryParameters['id']!),
        name: state.uri.queryParameters['name']!,
        image: state.uri.queryParameters['image']!,
        $extra: state.extra as CharacterInfoExtra?,
      );

  CharacterInfoRoute get _self => this as CharacterInfoRoute;

  @override
  String get location => GoRouteData.$location(
        '/character-info',
        queryParams: {
          'id': _self.id.toString(),
          'name': _self.name,
          'image': _self.image,
        },
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $playRecordRoute => GoRouteData.$route(
      path: '/play-record',
      hasOverriddenOnExit: false,
      factory: $PlayRecordRoute._fromState,
    );

mixin $PlayRecordRoute on GoRouteData {
  static PlayRecordRoute _fromState(GoRouterState state) =>
      const PlayRecordRoute();

  @override
  String get location => GoRouteData.$location(
        '/play-record',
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

RouteBase get $downloadRoute => GoRouteData.$route(
      path: '/download',
      hasOverriddenOnExit: false,
      factory: $DownloadRoute._fromState,
    );

mixin $DownloadRoute on GoRouteData {
  static DownloadRoute _fromState(GoRouterState state) => const DownloadRoute();

  @override
  String get location => GoRouteData.$location(
        '/download',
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

RouteBase get $videoResourceDownloadRoute => GoRouteData.$route(
      path: '/video-resource-download',
      hasOverriddenOnExit: false,
      factory: $VideoResourceDownloadRoute._fromState,
    );

mixin $VideoResourceDownloadRoute on GoRouteData {
  static VideoResourceDownloadRoute _fromState(GoRouterState state) =>
      VideoResourceDownloadRoute(
        $extra: state.extra as VideoResourceDownloadRouteArgs?,
      );

  VideoResourceDownloadRoute get _self => this as VideoResourceDownloadRoute;

  @override
  String get location => GoRouteData.$location(
        '/video-resource-download',
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $userSpaceRoute => GoRouteData.$route(
      path: '/user-space',
      hasOverriddenOnExit: false,
      factory: $UserSpaceRoute._fromState,
    );

mixin $UserSpaceRoute on GoRouteData {
  static UserSpaceRoute _fromState(GoRouterState state) => UserSpaceRoute(
        name: state.uri.queryParameters['name']!,
      );

  UserSpaceRoute get _self => this as UserSpaceRoute;

  @override
  String get location => GoRouteData.$location(
        '/user-space',
        queryParams: {
          'name': _self.name,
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

RouteBase get $animePreviewPageRoute => GoRouteData.$route(
      path: '/anime-preview',
      hasOverriddenOnExit: false,
      factory: $AnimePreviewPageRoute._fromState,
    );

mixin $AnimePreviewPageRoute on GoRouteData {
  static AnimePreviewPageRoute _fromState(GoRouterState state) =>
      AnimePreviewPageRoute(
        images:
            state.uri.queryParametersAll['images']?.map((e) => e).toList() ??
                const [],
        title: state.uri.queryParameters['title'],
      );

  AnimePreviewPageRoute get _self => this as AnimePreviewPageRoute;

  @override
  String get location => GoRouteData.$location(
        '/anime-preview',
        queryParams: {
          'images': _self.images.map((e) => e).toList(),
          if (_self.title != null) 'title': _self.title,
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

RouteBase get $imageSearchRoute => GoRouteData.$route(
      path: '/image-search',
      hasOverriddenOnExit: false,
      factory: $ImageSearchRoute._fromState,
    );

mixin $ImageSearchRoute on GoRouteData {
  static ImageSearchRoute _fromState(GoRouterState state) =>
      const ImageSearchRoute();

  @override
  String get location => GoRouteData.$location(
        '/image-search',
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

RouteBase get $wallpaperDetailRoute => GoRouteData.$route(
      path: '/wallpaper',
      hasOverriddenOnExit: false,
      factory: $WallpaperDetailRoute._fromState,
    );

mixin $WallpaperDetailRoute on GoRouteData {
  static WallpaperDetailRoute _fromState(GoRouterState state) =>
      WallpaperDetailRoute(
        $extra: state.extra as WallpaperDetailArgs,
      );

  WallpaperDetailRoute get _self => this as WallpaperDetailRoute;

  @override
  String get location => GoRouteData.$location(
        '/wallpaper',
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $favoriteWallpapersRoute => GoRouteData.$route(
      path: '/favorite-wallpapers',
      hasOverriddenOnExit: false,
      factory: $FavoriteWallpapersRoute._fromState,
    );

mixin $FavoriteWallpapersRoute on GoRouteData {
  static FavoriteWallpapersRoute _fromState(GoRouterState state) =>
      const FavoriteWallpapersRoute();

  @override
  String get location => GoRouteData.$location(
        '/favorite-wallpapers',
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

RouteBase get $welcomeRoute => GoRouteData.$route(
      path: '/welcome',
      hasOverriddenOnExit: false,
      factory: $WelcomeRoute._fromState,
    );

mixin $WelcomeRoute on GoRouteData {
  static WelcomeRoute _fromState(GoRouterState state) => const WelcomeRoute();

  @override
  String get location => GoRouteData.$location(
        '/welcome',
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

RouteBase get $imagePreviewRoute => GoRouteData.$route(
      path: '/image-preview',
      hasOverriddenOnExit: false,
      factory: $ImagePreviewRoute._fromState,
    );

mixin $ImagePreviewRoute on GoRouteData {
  static ImagePreviewRoute _fromState(GoRouterState state) => ImagePreviewRoute(
        $extra: state.extra as ImageViewerRouteArgs,
      );

  ImagePreviewRoute get _self => this as ImagePreviewRoute;

  @override
  String get location => GoRouteData.$location(
        '/image-preview',
      );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}
