import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/shared/widgets/glass_capsule.dart';
import 'package:material_ui/material_ui.dart';

class ShellNavigationRail extends StatelessWidget {
  const ShellNavigationRail(
      {super.key,
      required this.destinations,
      required this.selectedIndex,
      required this.onSelected,
      required this.onSearch,
      required this.onSettings});
  final List<NavigationRailDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onSearch;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = NavigationRailTheme.of(context).backgroundColor ??
        colorScheme.surfaceContainerHighest;
    final l10n = AppLocalizations.of(context);
    final rail = NavigationRail(
      backgroundColor: Colors.transparent,
      selectedIndex: selectedIndex,
      groupAlignment: 1.0,
      scrollable: true,
      onDestinationSelected: onSelected,
      labelType: NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: FloatingActionButton(
          elevation: 0,
          onPressed: onSearch,
          child: const Icon(Icons.search),
        ),
      ),
      trailing: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              iconSize: 28,
              tooltip: l10n.settings,
              onPressed: onSettings,
            ),
          ],
        ),
      ),
      destinations: destinations,
    );
    return SafeArea(
      right: false,
      minimum: const EdgeInsets.fromLTRB(12, 16, 0, 16),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: GlassCapsule(
          color: backgroundColor.withValues(alpha: 0.78),
          child: rail,
        ),
      ),
    );
  }
}
