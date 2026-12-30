import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/source/presentation/widgets/plugin_download_list.dart';
import 'package:anime_flow/features/source/presentation/widgets/rules_mirror_selector.dart';
import 'package:material_ui/material_ui.dart';

class RulePicker extends StatelessWidget {
  const RulePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(Icons.alt_route_rounded, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context).rulesMirrorLabel,
              style: theme.textTheme.titleSmall),
          const Spacer(),
          const RulesMirrorSelector(),
        ]),
      ),
      Divider(height: 1, color: theme.colorScheme.outlineVariant),
      const Expanded(child: PluginDownloadList()),
    ]);
  }
}
