import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/source/presentation/providers/source_dependencies.dart';
import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'package:anime_flow/features/source/presentation/providers/plugin_provider.dart';
import 'package:anime_flow/shared/widgets/download_mirror_menu.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RulesMirrorSelector extends ConsumerStatefulWidget {
  const RulesMirrorSelector({super.key});

  @override
  ConsumerState<RulesMirrorSelector> createState() => _RulesMirrorSelectorState();
}

class _RulesMirrorSelectorState extends ConsumerState<RulesMirrorSelector> {
  late RulesMirror _mirror;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _mirror = ref.read(rulesMirrorProvider).current;
  }

  Future<void> _select(RulesMirror mirror) async {
    if (_saving || mirror == _mirror) return;
    setState(() => _saving = true);
    try {
      await ref.read(rulesMirrorProvider).save(mirror);
      if (!mounted) return;
      setState(() => _mirror = mirror);
      await ref.read(pluginCatalogProvider.notifier).reload();
    } catch (error) {
      if (mounted) NotificationToast.show(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DownloadMirrorMenu(
      selectedMirror: _mirror,
      tooltip: AppLocalizations.of(context).rulesMirrorLabel,
      onSelected: _select,
      enabled: !_saving,
    );
  }
}
