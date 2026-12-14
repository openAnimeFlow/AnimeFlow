import 'package:anime_flow/features/shell/presentation/widgets/shell_navigation_rail.dart';
import 'package:anime_flow/features/shell/presentation/widgets/shell_bottom_navigation.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/shared/widgets/bottom_occlusion.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/settings_destination.dart';
import 'package:anime_flow/features/auth/auth_api.dart';
import 'package:anime_flow/features/user/user_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

typedef _ShellTab = ({
  String title,
  IconData icon,
  IconData activeIcon,
});

/// 主页面 — 使用 [StatefulNavigationShell] 管理三个 Tab 分支页面。
class AppShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShellPage({super.key, required this.navigationShell});

  static const _navigationIconSize = 26.0;

  String? _avatar(WidgetRef ref) {
    final userInfo = ref.watch(currentUserInfoProvider).value;
    final isLoggedIn = ref.watch(isLoggedInProvider).value ?? false;
    return isLoggedIn && (userInfo?.avatar?.isNotEmpty ?? false)
        ? userInfo!.avatar
        : null;
  }

  List<NavigationRailDestination> _railDestinations({
    required List<_ShellTab> tabs,
    required ColorScheme colorScheme,
    required String? avatar,
  }) {
    return tabs.asMap().entries.map((entry) {
      final index = entry.key;
      final tab = entry.value;
      if (index == 2 && avatar != null) {
        Widget buildAvatar() {
          return AnimationNetworkImage(
            borderRadius: BorderRadius.circular(50),
            url: avatar,
            width: 24,
            height: 24,
            fit: BoxFit.cover,
          );
        }

        return NavigationRailDestination(
          icon: buildAvatar(),
          selectedIcon: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: colorScheme.primary,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(50),
            ),
            child: buildAvatar(),
          ),
          label: Text(tab.title),
        );
      }
      return NavigationRailDestination(
        icon: Icon(tab.icon),
        selectedIcon: Icon(tab.activeIcon, color: colorScheme.primary),
        label: Text(tab.title),
      );
    }).toList();
  }

  List<ShellBottomNavigationItem> _bottomNavigationItems({
    required List<_ShellTab> tabs,
    required ThemeData theme,
    required String? avatar,
  }) {
    return tabs.asMap().entries.map((entry) {
      final index = entry.key;
      final tab = entry.value;
      return ShellBottomNavigationItem(
        semanticLabel: tab.title,
        iconBuilder: (context, selected, foreground) {
          if (index == 2 && avatar != null) {
            return Container(
              width: _navigationIconSize,
              height: _navigationIconSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    selected ? Border.all(color: foreground, width: 1.5) : null,
              ),
              child: AnimationNetworkImage(
                borderRadius: BorderRadius.circular(_navigationIconSize / 2),
                url: avatar,
                width: _navigationIconSize,
                height: _navigationIconSize,
                fit: BoxFit.cover,
              ),
            );
          }
          return Icon(
            tab.activeIcon,
            size: _navigationIconSize,
            color: foreground,
          );
        },
        labelBuilder: (context, selected, foreground) {
          return Text(
            tab.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          );
        },
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isDesktop = constraints.maxWidth >= 640;
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      final l10n = AppLocalizations.of(context);
      final tabs = <_ShellTab>[
        (
          title: l10n.recommend,
          icon: Icons.smart_display_outlined,
          activeIcon: Icons.smart_display_rounded,
        ),
        (
          title: l10n.rankingTitle,
          icon: Icons.leaderboard_outlined,
          activeIcon: Icons.leaderboard_rounded,
        ),
        (
          title: l10n.mine,
          icon: Icons.person_outline,
          activeIcon: Icons.person,
        ),
      ];
      final scaffold = Scaffold(
        extendBody: true,
        body: Row(
          children: [
            if (isDesktop)
              Consumer(
                builder: (context, ref, _) {
                  return ShellNavigationRail(
                    destinations: _railDestinations(
                      tabs: tabs,
                      colorScheme: colorScheme,
                      avatar: _avatar(ref),
                    ),
                    selectedIndex: navigationShell.currentIndex,
                    onSelected: navigationShell.goBranch,
                    onSearch: () => appNavigatorOf(context).openSearch<void>(),
                    onSettings: () =>
                        appNavigatorOf(context).openSettings<void>(
                      destination: SettingsDestination.menu,
                    ),
                  );
                },
              ),
            Expanded(
              child: ClipRect(
                child: ColoredBox(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Builder(builder: (context) {
                    // extendBody 提供的底部 padding 包含悬浮导航栏的实际高度。
                    final bottomInset = MediaQuery.paddingOf(context).bottom;
                    return BottomOcclusionScope(
                      height: isDesktop ? 0 : bottomInset,
                      child: Stack(
                        children: [
                          Positioned.fill(child: navigationShell),
                          if (!isDesktop &&
                              MediaQuery.viewInsetsOf(context).bottom == 0)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: bottomInset + 48,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        colorScheme.surface
                                            .withValues(alpha: 0),
                                        colorScheme.surface
                                            .withValues(alpha: 0.4),
                                        colorScheme.surface
                                            .withValues(alpha: 0.9),
                                      ],
                                      stops: const [0, 0.6, 1],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: isDesktop
            ? null
            : Consumer(
                builder: (context, ref, _) {
                  final avatar = _avatar(ref);
                  return ShellBottomNavigation(
                    items: _bottomNavigationItems(
                      tabs: tabs,
                      theme: theme,
                      avatar: avatar,
                    ),
                    selectedIndex: navigationShell.currentIndex,
                    onSelected: navigationShell.goBranch,
                  );
                },
              ),
      );
      if (defaultTargetPlatform != TargetPlatform.android) return scaffold;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: (theme.appBarTheme.systemOverlayStyle ??
                const SystemUiOverlayStyle())
            .copyWith(
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
          systemNavigationBarIconBrightness:
              theme.brightness == Brightness.light
                  ? Brightness.dark
                  : Brightness.light,
        ),
        child: scaffold,
      );
    });
  }
}
