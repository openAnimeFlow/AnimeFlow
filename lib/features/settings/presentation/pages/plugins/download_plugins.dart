import 'package:anime_flow/features/source/source_ui.dart';
import 'dart:math' as math;

import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/utils/system_util.dart';
import 'package:anime_flow/features/settings/presentation/widgets/settings_page_builder.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DownloadPluginsPage extends StatefulWidget {
  const DownloadPluginsPage({super.key});

  @override
  State<DownloadPluginsPage> createState() => _DownloadPluginsPageState();
}

class _DownloadPluginsPageState extends State<DownloadPluginsPage> {
  bool _hasChanged = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: !_hasChanged,
      onPopInvokedWithResult: (didPop, result) {
        if (_hasChanged && !didPop) context.pop(true);
      },
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        child: SettingsPageBuilder(
          builder: (context) => Scaffold(
            extendBodyBehindAppBar: true,
            appBar: SettingsAppBar(title: Text(l10n.downloadConfig)),
            body: LayoutBuilder(builder: (context, constraints) {
              final horizontal = math.max(10.0, (constraints.maxWidth - 1500.0) / 2);
              return PluginDownloadList(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  SettingsPageBuilder.topInsetOf(context),
                  horizontal,
                  bottom,
                ),
                onChanged: () => setState(() => _hasChanged = true),
                headerBuilder: (refresh) => Column(children: [
                  ListTile(
                    title: Text(l10n.downloadSources,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    subtitle: Text(l10n.downloadSourcesSubtitle),
                    trailing: SystemUtil.isDesktop
                        ? IconButton(onPressed: refresh, icon: const Icon(Icons.refresh))
                        : null,
                  ),
                  ListTile(
                    title: Text(l10n.rulesMirrorLabel),
                    subtitle: Text(l10n.rulesMirrorSubtitle),
                    trailing: const RulesMirrorSelector(),
                  ),
                ]),
              );
            }),
          ),
        ),
      ),
    );
  }
}
