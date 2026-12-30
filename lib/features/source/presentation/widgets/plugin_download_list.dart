import 'package:anime_flow/features/source/presentation/providers/source_dependencies.dart';
import 'package:anime_flow/features/source/domain/plugin_catalog_item.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/utils/format_time_util.dart';
import 'package:anime_flow/features/source/presentation/providers/plugin_provider.dart';
import 'package:anime_flow/features/source/presentation/providers/source_configs_provider.dart';
import 'package:anime_flow/features/source/application/rule_installer.dart';
import 'package:anime_flow/features/source/presentation/plugin_install_message.dart';
import 'package:anime_flow/shared/widgets/animation_network_image.dart';
import 'package:anime_flow/shared/widgets/card_skeleton.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PluginDownloadList extends ConsumerStatefulWidget {
  const PluginDownloadList({
    super.key,
    this.padding = EdgeInsets.zero,
    this.headerBuilder,
    this.onChanged,
  });

  final EdgeInsets padding;
  final Widget Function(VoidCallback refresh)? headerBuilder;
  final VoidCallback? onChanged;

  @override
  ConsumerState<PluginDownloadList> createState() => _PluginDownloadListState();
}

class _PluginDownloadListState extends ConsumerState<PluginDownloadList> {
  final _busy = <String>{};

  Future<void> _refresh() async {
    if (ref.read(sourceConfigsProvider).hasError) ref.invalidate(sourceConfigsProvider);
    await ref.read(pluginCatalogProvider.notifier).reload();
  }

  Future<void> _install(PluginCatalogItem item, RuleAction action) async {
    if (_busy.contains(item.name)) return;
    setState(() => _busy.add(item.name));
    final l = AppLocalizations.of(context);
    try {
      final result = await ref.read(sourceServiceProvider).installRule(item);
      if (!mounted || result == null) return;
      widget.onChanged?.call();
      if (result == RuleAction.update) {
        NotificationToast.show(l.pluginUpdated(item.name, item.version), title: l.updateSuccess);
      } else {
        NotificationToast.show(l.pluginDownloaded(item.name), title: l.downloadSuccess);
      }
    } catch (error, stackTrace) {
      LiggLogger().e('DownloadPlugins: ${item.name}', error: error, stackTrace: stackTrace);
      if (!mounted) return;
      final update = action == RuleAction.update;
      NotificationToast.show(
        pluginInstallErrorMessage(l, item.name, error, isUpdate: update),
        title: update ? l.updateFailed : l.downloadFailed,
      );
    } finally {
      if (mounted) setState(() => _busy.remove(item.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalog = ref.watch(pluginCatalogProvider);
    final local = ref.watch(sourceConfigsProvider);
    final versions = <String, String>{};
    if (local.value case final configs?) {
      for (final config in configs) {
        versions[config.name] = config.version;
      }
    }
    final items = catalog.value;
    final error = catalog.error ?? local.error;
    final loading = catalog.isLoading || (!local.hasValue && local.isLoading);
    final showStatus = error != null || items == null || items.isEmpty;
    final itemCount = showStatus ? 1 : items.length;
    final header = widget.headerBuilder?.call(_refresh);
    final offset = header == null ? 0 : 1;

    return RefreshIndicator(
      edgeOffset: widget.padding.top,
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: offset + (loading ? 6 : itemCount),
        itemBuilder: (context, index) {
          if (header != null && index == 0) return header;
          if (loading) {
            return Semantics(
              label: index == offset ? l.loading : null,
              child: const _PluginCardSkeleton(),
            );
          }
          if (error != null || items == null || items.isEmpty) {
            return ListTile(
              title: Text(error?.toString() ?? l.noDataRefresh),
              trailing: IconButton(
                tooltip: l.retry,
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
              ),
            );
          }
          final item = items[index - offset];
          final action = ruleAction(item, versions[item.name]);
          return _PluginCard(
            item: item,
            action: action,
            busy: _busy.contains(item.name),
            onInstall: () => _install(item, action),
          );
        },
      ),
    );
  }
}

class _PluginCardSkeleton extends StatelessWidget {
  const _PluginCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Card(
      elevation: .2,
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Row(children: [
          SizedBox.square(dimension: 50, child: CardSkeleton(borderRadius: 10)),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 96, height: 16, child: CardSkeleton()),
                SizedBox(height: 8),
                SizedBox(width: 156, height: 12, child: CardSkeleton()),
              ],
            ),
          ),
          SizedBox(width: 12),
          SizedBox.square(dimension: 24, child: CardSkeleton()),
          SizedBox(width: 12),
        ]),
      ),
    );
  }
}

class _PluginCard extends StatelessWidget {
  const _PluginCard({
    required this.item,
    required this.action,
    required this.busy,
    required this.onInstall,
  });

  final PluginCatalogItem item;
  final RuleAction action;
  final bool busy;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final url = item.icon?.trim() ?? '';
    final timestamp = item.updateTime ?? '';
    final details = int.tryParse(timestamp) == null
        ? l.version(item.version)
        : l.pluginVersionDate(item.version, FormatTimeUtil.formatUpdateTime(timestamp));
    const fallback = Center(child: Icon(Icons.language));
    final enabled = !busy && (action == RuleAction.download || action == RuleAction.update);
    final button = switch (action) {
      RuleAction.download => IconButton(
          onPressed: enabled ? onInstall : null,
          tooltip: l.startDownload,
          icon: busy
              ? const SizedBox.square(
                  dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download),
        ),
      RuleAction.update => TextButton(
          onPressed: enabled ? onInstall : null,
          child: busy
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox.square(
                      dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 8),
                  Text(l.updating),
                ])
              : Text(l.update),
        ),
      RuleAction.installed => TextButton(onPressed: null, child: Text(l.downloaded)),
      RuleAction.incompatible => TextButton(onPressed: null, child: Text(l.pluginNeedsNewerClient)),
    };
    return Card(
      elevation: .2,
      child: InkWell(
        onTap: enabled ? onInstall : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            SizedBox.square(
              dimension: 50,
              child: url.isEmpty
                  ? fallback
                  : AnimationNetworkImage(
                      height: 50,
                      width: 50,
                      borderRadius: BorderRadius.circular(10),
                      url: url,
                      errorWidget: fallback,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(details),
                ],
              ),
            ),
            ConstrainedBox(constraints: const BoxConstraints(maxWidth: 120), child: button),
          ]),
        ),
      ),
    );
  }
}
