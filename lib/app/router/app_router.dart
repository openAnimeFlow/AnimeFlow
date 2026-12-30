import 'dart:io' show Platform;

import 'package:anime_flow/app/app_version.dart';
import 'package:anime_flow/features/auth/presentation/account_login_form.dart';
import 'package:anime_flow/features/onboarding/presentation/onboarding_page.dart';
import 'package:anime_flow/features/source/source_ui.dart';

import 'package:anime_flow/features/shell/presentation/widgets/android_exit_scope.dart';
import 'package:anime_flow/core/settings/app_settings.dart';
import 'package:anime_flow/core/settings/startup_page.dart';
import 'package:anime_flow/features/anime_info/presentation/pages/anime_info_page.dart';
import 'package:anime_flow/features/anime_info/presentation/pages/producers_page.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_provider.dart';
import 'package:anime_flow/features/anime_preview/presentation/pages/anime_preview.dart';
import 'package:anime_flow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:anime_flow/features/character_info/presentation/pages/character_info_page.dart';
import 'package:anime_flow/features/anime_info/presentation/pages/characters_page.dart';
import 'package:anime_flow/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:anime_flow/features/auth/presentation/pages/login_page.dart';
import 'package:anime_flow/features/download/presentation/pages/download_page.dart';
import 'package:anime_flow/features/download/presentation/pages/video_resource_download_page.dart';
import 'package:anime_flow/features/play/presentation/pages/play_page.dart';
import 'package:anime_flow/features/play/presentation/pages/play_record_page.dart';
import 'package:anime_flow/features/shell/presentation/pages/app_shell_page.dart';
import 'package:anime_flow/features/user/presentation/pages/user_page.dart';
import 'package:anime_flow/features/auth/presentation/pages/oauth_callback_page.dart';
import 'package:anime_flow/features/ranking/presentation/pages/ranking_page.dart';
import 'package:anime_flow/features/recommend/presentation/pages/recommend.dart';
import 'package:anime_flow/features/recommend/presentation/pages/wallpaper_detail_page.dart';
import 'package:anime_flow/features/recommend/presentation/pages/favorite_wallpapers_page.dart';
import 'package:anime_flow/features/auth/presentation/pages/register_page.dart';
import 'package:anime_flow/features/search/presentation/pages/image_search_page.dart';
import 'package:anime_flow/features/search/presentation/pages/search_page.dart';
import 'package:anime_flow/features/user_space/presentation/pages/user_space_page.dart';
import 'package:anime_flow/shared/widgets/image_preview.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/shared/navigation/args/info_route_extra.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/anime_info_args_provider.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/characters_args_provider.dart';
import 'package:anime_flow/features/character_info/presentation/providers/character_info_args_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/shared/navigation/app_route_observer.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:anime_flow/shared/navigation/args/character_info_extra.dart';
import 'package:anime_flow/shared/navigation/args/image_viewer_extra.dart';
import 'package:anime_flow/shared/navigation/args/wallpaper_detail_args.dart';
import 'package:anime_flow/shared/navigation/args/play_route_extra.dart';
import 'package:anime_flow/shared/navigation/args/video_resource_download_route_args.dart';

import 'settings_routes.dart' as settings;

// 修改路由定义后，在项目根目录运行以下命令重新生成路由代码。
// dart run build_runner build
part 'app_router.g.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

@TypedStatefulShellRoute<MainShellRoute>(
  branches: [
    TypedStatefulShellBranch<RecommendBranch>(
      routes: [TypedGoRoute<RecommendRoute>(path: '/recommend')],
    ),
    TypedStatefulShellBranch<RankingBranch>(
      routes: [TypedGoRoute<RankingRoute>(path: '/ranking')],
    ),
    TypedStatefulShellBranch<UserBranch>(
      routes: [TypedGoRoute<UserRoute>(path: '/user')],
    ),
  ],
)
class MainShellRoute extends StatefulShellRouteData {
  const MainShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    final shell = AppShellPage(navigationShell: navigationShell);
    final page = AppSettings.onboardingComplete
        ? AppVersionUpdateListener(child: shell)
        : shell;
    if (!Platform.isAndroid || ModalRoute.isFirstOf(context) != true) {
      return page;
    }
    return AndroidExitScope(
      branchIndex: navigationShell.currentIndex,
      child: page,
    );
  }
}

/// 推荐分支
class RecommendBranch extends StatefulShellBranchData {}

/// 排行分支
class RankingBranch extends StatefulShellBranchData {}

/// 我的分支
class UserBranch extends StatefulShellBranchData {}

// ---- 分支路由 ----

class RecommendRoute extends GoRouteData with $RecommendRoute {
  const RecommendRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final delegate = GoRouter.of(context).routerDelegate;
    return ListenableBuilder(
      listenable: delegate,
      builder: (context, _) => RecommendPage(
        active: delegate.state.matchedLocation == state.matchedLocation,
      ),
    );
  }
}

class RankingRoute extends GoRouteData with $RankingRoute {
  const RankingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const RankingPage();
}

class UserRoute extends GoRouteData with $UserRoute {
  const UserRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const UserPage();
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const LoginPage();
}

@TypedGoRoute<RegisterRoute>(path: '/register')
class RegisterRoute extends GoRouteData with $RegisterRoute {
  const RegisterRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const RegisterPage();
}

@TypedGoRoute<ForgotPasswordRoute>(path: '/forgot-password')
class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ForgotPasswordPage();
}

@TypedGoRoute<OauthCallbackRoute>(path: '/oauth/callback')
class OauthCallbackRoute extends GoRouteData with $OauthCallbackRoute {
  const OauthCallbackRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      OAuthCallbackPage(callbackUri: state.uri);
}

@TypedGoRoute<AnimeInfoRoute>(path: '/anime-info')
class AnimeInfoRoute extends GoRouteData with $AnimeInfoRoute {
  const AnimeInfoRoute({
    required this.id,
    required this.name,
    required this.image,
    this.$extra,
  });

  factory AnimeInfoRoute.fromExtra(InfoRouteExtra extra) => AnimeInfoRoute(
        id: extra.id,
        name: extra.name,
        image: extra.image,
        $extra: extra,
      );

  final int id;
  final String name;
  final String image;
  final InfoRouteExtra? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final extra = $extra ?? InfoRouteExtra(id: id, name: name, image: image);
    return ProviderScope(
      overrides: [
        animeInfoArgsProvider.overrideWithValue(extra),
      ],
      child: const AnimeInfoPage(),
    );
  }
}

@TypedGoRoute<PlayRoute>(path: '/play')
class PlayRoute extends GoRouteData with $PlayRoute {
  const PlayRoute({
    required this.id,
    required this.name,
    required this.image,
    this.continueEpisodeId,
    this.$extra,
  });

  factory PlayRoute.fromExtra(PlayRouteExtra extra) => PlayRoute(
        id: extra.playExtra.subjectId,
        name: extra.playExtra.subjectName,
        image: extra.playExtra.subjectCover,
        continueEpisodeId: extra.continueEpisodeId,
        $extra: extra,
      );

  final int id;
  final String name;
  final String image;
  final int? continueEpisodeId;
  final PlayRouteExtra? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final extra = $extra ??
        PlayRouteExtra(
          playExtra: PlayExtra(
            subjectId: id,
            subjectName: name,
            subjectCover: image,
            subjectAliases: const [],
          ),
          continueEpisodeId: continueEpisodeId,
        );
    return ProviderScope(
      overrides: [
        playExtraProvider.overrideWithValue(extra),
        animeInfoArgsProvider.overrideWithValue(
          InfoRouteExtra(
            id: extra.playExtra.subjectId,
            name: extra.playExtra.subjectName,
            image: extra.playExtra.subjectCover,
          ),
        ),
        if (extra.subjectInfo != null)
          animeInfoInitialProvider.overrideWithValue(
            extra.subjectInfo,
          ),
      ],
      child: const PlayPage(),
    );
  }
}

@TypedGoRoute<SearchRoute>(path: '/search')
class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute({this.keywords});

  final String? keywords;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      SearchPage(keywords: keywords);
}

@TypedGoRoute<CalendarRoute>(path: '/calendar')
class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const CalendarPage();
}

@TypedGoRoute<ProducersRoute>(path: '/producers')
class ProducersRoute extends GoRouteData with $ProducersRoute {
  const ProducersRoute({required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProducersPage(subjectId: subjectId);
}

@TypedGoRoute<CharactersRoute>(path: '/characters')
class CharactersRoute extends GoRouteData with $CharactersRoute {
  const CharactersRoute({required this.subjectsId});

  final int subjectsId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProviderScope(
      overrides: [
        charactersArgsProvider.overrideWithValue(subjectsId),
      ],
      child: const CharacterPage(),
    );
  }
}

@TypedGoRoute<CharacterInfoRoute>(path: '/character-info')
class CharacterInfoRoute extends GoRouteData with $CharacterInfoRoute {
  const CharacterInfoRoute({
    required this.id,
    required this.name,
    required this.image,
    this.$extra,
  });

  factory CharacterInfoRoute.fromExtra(CharacterInfoExtra extra) =>
      CharacterInfoRoute(
        id: extra.characterId,
        name: extra.characterName,
        image: extra.characterImage,
        $extra: extra,
      );

  final int id;
  final String name;
  final String image;
  final CharacterInfoExtra? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final extra = CharacterInfoExtra(
      characterId: id,
      characterName: name,
      characterImage: image,
      casts: $extra?.casts ?? const [],
    );
    return ProviderScope(
      overrides: [
        characterInfoArgsProvider.overrideWithValue(extra),
      ],
      child: const CharacterInfo(),
    );
  }
}

@TypedGoRoute<PlayRecordRoute>(path: '/play-record')
class PlayRecordRoute extends GoRouteData with $PlayRecordRoute {
  const PlayRecordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PlayRecordPage();
}

@TypedGoRoute<DownloadRoute>(path: '/download')
class DownloadRoute extends GoRouteData with $DownloadRoute {
  const DownloadRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DownloadPage();
}

@TypedGoRoute<VideoResourceDownloadRoute>(path: '/video-resource-download')
class VideoResourceDownloadRoute extends GoRouteData
    with $VideoResourceDownloadRoute {
  const VideoResourceDownloadRoute({this.$extra});

  final VideoResourceDownloadRouteArgs? $extra;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      $extra == null ? const DownloadRoute().location : null;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final args = $extra!;
    return VideoResourceDownloadPage(
      subjectAliases: args.subjectAliases,
      subjectName: args.subjectName,
      subjectCover: args.subjectCover,
      episodes: args.episodes,
    );
  }
}

@TypedGoRoute<UserSpaceRoute>(path: '/user-space')
class UserSpaceRoute extends GoRouteData with $UserSpaceRoute {
  const UserSpaceRoute({required this.name});

  final String name;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      UserSpacePage(username: name);
}

@TypedGoRoute<AnimePreviewPageRoute>(path: '/anime-preview')
class AnimePreviewPageRoute extends GoRouteData with $AnimePreviewPageRoute {
  final List<String> images;
  final String? title;

  const AnimePreviewPageRoute({required this.images, this.title});

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AnimePreviewPage(
      images: images,
      title: title,
    );
  }
}

@TypedGoRoute<ImageSearchRoute>(path: '/image-search')
class ImageSearchRoute extends GoRouteData with $ImageSearchRoute {
  const ImageSearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ImageSearchPage();
}

@TypedGoRoute<WallpaperDetailRoute>(path: '/wallpaper')
class WallpaperDetailRoute extends GoRouteData with $WallpaperDetailRoute {
  const WallpaperDetailRoute({required this.$extra});

  final WallpaperDetailArgs $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      WallpaperDetailPage(args: $extra);
}

@TypedGoRoute<FavoriteWallpapersRoute>(path: '/favorite-wallpapers')
class FavoriteWallpapersRoute extends GoRouteData
    with $FavoriteWallpapersRoute {
  const FavoriteWallpapersRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const FavoriteWallpapersPage();
}

@TypedGoRoute<WelcomeRoute>(path: '/welcome')
class WelcomeRoute extends GoRouteData with $WelcomeRoute {
  const WelcomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => OnboardingPage(
    rules: const RulePicker(),
    loginBuilder: (onSubmitting) =>
        AccountLoginForm(showHeading: false, onSubmitting: onSubmitting),
    onFinish: () async {
      await AppSettings.completeOnboarding();
      if (context.mounted) context.go(_startupLocation);
    },
  );
}

@TypedGoRoute<ImagePreviewRoute>(path: '/image-preview')
class ImagePreviewRoute extends GoRouteData with $ImagePreviewRoute {
  const ImagePreviewRoute({required this.$extra});

  factory ImagePreviewRoute.fromArgs(ImageViewerRouteArgs args) =>
      ImagePreviewRoute($extra: args);

  final ImageViewerRouteArgs $extra;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      opaque: false,
      child: ImageViewer(
        imageUrls: $extra.imageUrls,
        imageBytes: $extra.imageBytes,
        initialIndex: $extra.initialIndex,
        heroTag: $extra.heroTag,
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}

// =====================================================================
// GoRouter 实例
// =====================================================================
String get _startupLocation => switch (AppSettings.startupPage) {
      StartupPage.recommend => const RecommendRoute().location,
      StartupPage.ranking => const RankingRoute().location,
      StartupPage.user => const UserRoute().location,
    };

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  observers: [BotToastNavigatorObserver(), appRouteObserver],
  initialLocation:
      AppSettings.onboardingComplete ? _startupLocation : const WelcomeRoute().location,
  redirect: (context, state) {
    final uri = state.uri;
    if (isOAuthAppCallbackUri(uri)) {
      final q = uri.hasQuery ? '?${uri.query}' : '';
      return '/oauth/callback$q';
    }
    if (state.matchedLocation == const WelcomeRoute().location && AppSettings.onboardingComplete) {
      return _startupLocation;
    }
    if (!AppSettings.onboardingComplete && state.matchedLocation == const UserRoute().location) {
      return const WelcomeRoute().location;
    }
    return null;
  },
  routes: [...$appRoutes, ...settings.$appRoutes],
);
