import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/play/domain/player/player_capabilities.dart';
import 'package:anime_flow/features/play/domain/player/upscale_preset.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:material_ui/material_ui.dart';

List<MenuItemButton> buildUpscaleMenuItems(
  BuildContext context, {
  required UpscalePreset value,
  required PlayerCapabilities capabilities,
  required Future<void> Function(UpscalePreset) onChanged,
  bool closeOnActivate = true,
  Widget Function(String label, bool isSelected)? buildLabel,
  void Function(VoidCallback)? onActivate,
}) {
  final selected =
      capabilities.supportsUpscalePreset(value) ? value : UpscalePreset.off;
  final l10n = AppLocalizations.of(context);

  Future<void> select(UpscalePreset preset) async {
    try {
      await onChanged(preset);
    } catch (error) {
      if (!context.mounted) return;
      NotificationToast.show(
        error is UnsupportedError
            ? error.message ?? error.toString()
            : error.toString(),
        title: l10n.tip,
      );
    }
  }

  final labels = {
    UpscalePreset.off: l10n.off,
    if (capabilities.supportsUpscalePreset(UpscalePreset.lowPower))
      UpscalePreset.lowPower: l10n.upscaleLowPower,
    if (capabilities.supportsUpscalePreset(UpscalePreset.lightweight))
      UpscalePreset.lightweight: l10n.upscaleLightweight,
    UpscalePreset.efficiency: l10n.upscaleEfficiency,
    UpscalePreset.quality: l10n.upscaleQuality,
  };
  return labels.entries.map((entry) {
    final preset = entry.key;
    final isSelected = selected == preset;
    final label = entry.value;
    void apply() => select(preset);
    return MenuItemButton(
      closeOnActivate: closeOnActivate && onActivate == null,
      onPressed: capabilities.supportsUpscalePreset(preset)
          ? onActivate == null
              ? apply
              : () => onActivate(apply)
          : null,
      trailingIcon:
          buildLabel == null && isSelected ? const Icon(Icons.check) : null,
      child: buildLabel?.call(label, isSelected) ?? Text(label),
    );
  }).toList();
}

class UpscaleButton extends StatelessWidget {
  const UpscaleButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      child: Text('4K', semanticsLabel: AppLocalizations.of(context).upscaleTitle),
    );
  }
}
