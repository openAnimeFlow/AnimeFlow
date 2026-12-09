import 'package:anime_flow/features/play/application/play_session.dart';
import 'package:anime_flow/core/constants/assets_path_constants.dart';
import 'package:anime_flow/features/play/presentation/widgets/danmaku/canvas_danmaku_adapter.dart';
import 'package:anime_flow/features/play/presentation/widgets/player_settings_sheet.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_face_model_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/domain/danmaku_chinese_mode.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/danmaku_state_provider.dart';
import 'package:anime_flow/shared/widgets/jelly_menu.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/shared/navigation/settings_destination.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

/// 弹幕设置弹窗
@Dependencies([playSession, VideoUiNotifier, PlayStateNotifier])
class DanmakuSettingDialog extends ConsumerStatefulWidget {
  const DanmakuSettingDialog({super.key});

  @override
  ConsumerState<DanmakuSettingDialog> createState() => _DanmakuSettingState();
}

/// 独立管理滑块状态，避免拖动时重建整个弹幕设置弹窗。
class _DanmakuOptionSlider extends StatefulWidget {
  const _DanmakuOptionSlider({
    required this.initialValue,
    required this.min,
    required this.max,
    required this.labelBuilder,
    required this.onChanged,
    this.divisions,
  });

  final double initialValue;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double value) labelBuilder;
  final ValueChanged<double> onChanged;

  @override
  State<_DanmakuOptionSlider> createState() => _DanmakuOptionSliderState();
}

class _DanmakuOptionSliderState extends State<_DanmakuOptionSlider> {
  late double _value =
      widget.initialValue.clamp(widget.min, widget.max).toDouble();

  @override
  Widget build(BuildContext context) {
    final label = widget.labelBuilder(_value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 15),
          child: Slider(
            padding: EdgeInsets.zero,
            value: _value,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            label: label,
            onChanged: (value) {
              setState(() => _value = value);
              widget.onChanged(value);
            },
          ),
        ),
      ],
    );
  }
}

class _DanmakuTypeButton extends StatelessWidget {
  const _DanmakuTypeButton({
    required this.label,
    required this.asset,
    required this.selected,
    required this.onTap,
    this.quarterTurns = 0,
  });

  final String label;
  final String asset;
  final bool selected;
  final VoidCallback onTap;
  final int quarterTurns;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 70,
                height: 49,
                child: RotatedBox(
                  quarterTurns: quarterTurns,
                  child: SvgPicture.asset(
                    asset,
                    colorFilter: ColorFilter.mode(
                      selected ? colors.primary : colors.onSurfaceVariant,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DanmakuSettingState extends ConsumerState<DanmakuSettingDialog> {
  late final PlaySession playController;
  bool _savingFaceAnalysis = false;

  @override
  void initState() {
    super.initState();
    playController = ref.read(playSessionProvider);
  }

  Future<void> _setFaceAnalysis(bool enabled) async {
    if (_savingFaceAnalysis) return;
    setState(() => _savingFaceAnalysis = true);
    try {
      if (enabled &&
          ref.read(danmakuFaceModelProvider).value?.isReady != true) {
        await appNavigatorOf(context).openSettings<void>(
          destination: SettingsDestination.danmaku,
        );
        if (!mounted ||
            ref.read(danmakuFaceModelProvider).value?.isReady != true) {
          return;
        }
      }
      await playController.setFaceAnalysisEnabled(enabled);
    } catch (_) {
      if (mounted) {
        NotificationToast.show(AppLocalizations.of(context).saveFailed);
      }
    } finally {
      if (mounted) setState(() => _savingFaceAnalysis = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final danmakuController = playController.danmaku.controller;
    if (danmakuController == null) {
      return const SizedBox.shrink();
    }
    final hideScroll = danmakuController.option.hideScroll;
    final hideTop = danmakuController.option.hideTop;
    final hideBottom = danmakuController.option.hideBottom;
    final danmakuChineseMode = ref.watch(danmakuChineseModeProvider);
    final switchingKernel = ref.watch(
      playStateProvider.select((state) => state.switchingKernel),
    );
    final faceAnalysisAvailable = playController.faceAnalysis != null &&
        playController
            .playbackCoordinator.capabilities.supportsVideoFrameReadback;
    final preferences = ref.read(playPreferencesProvider);
    final speed = preferences.danmakuSpeed;
    final fixedValues = [0.1, 0.25, 0.5, 0.75, 1.0];
    int currentIndex = 0;
    for (int i = 0; i < fixedValues.length; i++) {
      if ((danmakuController.option.area - fixedValues[i]).abs() < 0.01) {
        currentIndex = i;
        break;
      }
    }
    return PlayerSheet(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.danmakuSettings,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              primary: true,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Consumer(builder: (context, ref, _) {
                    final model = ref.watch(danmakuFaceModelProvider);
                    final installed =
                        !model.isLoading && model.value?.isReady == true;
                    if (faceAnalysisAvailable && !installed) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.danmakuFaceAnalysis),
                        subtitle: model.value?.download != null
                            ? Text(l10n.downloading)
                            : null,
                        trailing: const Icon(Icons.download_outlined),
                        onTap: switchingKernel || _savingFaceAnalysis
                            ? null
                            : () => _setFaceAnalysis(true),
                      );
                    }
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.danmakuFaceAnalysis),
                      value: installed &&
                          faceAnalysisAvailable &&
                          playController.faceAnalysisEnabled,
                      onChanged: installed &&
                              faceAnalysisAvailable &&
                              !switchingKernel &&
                              !_savingFaceAnalysis
                          ? _setFaceAnalysis
                          : null,
                    );
                  }),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.danmakuChineseConversion,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20)),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 16),
                          child:
                              _buildChineseModeMenu(l10n, danmakuChineseMode),
                        ),
                      ),
                    ],
                  ),
                  // 弹幕显示类型
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      l10n.danmakuDisplayType,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                  ),
                  Wrap(
                    children: [
                      _DanmakuTypeButton(
                        label: l10n.scrollingDanmaku,
                        asset: AssetsPathConstants.danmakuScroll,
                        selected: !hideScroll,
                        onTap: () {
                          final hidden = !hideScroll;
                          setState(() {
                            danmakuController.updateOption(
                              danmakuController.option
                                  .copyWith(hideScroll: hidden),
                            );
                          });
                          ref
                              .read(playPreferencesProvider)
                              .setDanmakuHideScroll(hidden);
                        },
                      ),
                      _DanmakuTypeButton(
                        label: l10n.topDanmaku,
                        asset: AssetsPathConstants.danmakuTop,
                        selected: !hideTop,
                        onTap: () {
                          final hidden = !hideTop;
                          setState(() {
                            danmakuController.updateOption(
                              danmakuController.option
                                  .copyWith(hideTop: hidden),
                            );
                          });
                          ref
                              .read(playPreferencesProvider)
                              .setDanmakuHideTop(hidden);
                        },
                      ),
                      _DanmakuTypeButton(
                        label: l10n.bottomDanmaku,
                        asset: AssetsPathConstants.danmakuTop,
                        quarterTurns: 2,
                        selected: !hideBottom,
                        onTap: () {
                          final hidden = !hideBottom;
                          setState(() {
                            danmakuController.updateOption(
                              danmakuController.option
                                  .copyWith(hideBottom: hidden),
                            );
                          });
                          ref
                              .read(playPreferencesProvider)
                              .setDanmakuHideBottom(hidden);
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.massiveMode,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      Switch(
                        value: danmakuController.option.massiveMode,
                        onChanged: (value) {
                          setState(() {
                            danmakuController.updateOption(
                              danmakuController.option
                                  .copyWith(massiveMode: value),
                            );
                            ref
                                .read(playPreferencesProvider)
                                .setDanmakuMassiveMode(value);
                          });
                        },
                      )
                    ],
                  ),
                  _DanmakuOptionSlider(
                    initialValue: danmakuController.option.fontSize,
                    min: 12,
                    max: 30,
                    divisions: 18,
                    labelBuilder: (value) =>
                        '${l10n.fontSize}: ${value.toInt()}px',
                    onChanged: (value) {
                      danmakuController.updateOption(
                        danmakuController.option.copyWith(fontSize: value),
                      );
                      ref
                          .read(playPreferencesProvider)
                          .setDanmakuFontSize(value);
                    },
                  ),
                  const SizedBox(height: 8),
                  _DanmakuOptionSlider(
                    initialValue: danmakuController.option.strokeWidth,
                    min: 0,
                    max: 3,
                    divisions: 6,
                    labelBuilder: (value) =>
                        '${l10n.fontStroke}: ${value.toStringAsFixed(1)}px',
                    onChanged: (value) {
                      danmakuController.updateOption(
                        danmakuController.option.copyWith(strokeWidth: value),
                      );
                      ref.read(playPreferencesProvider).setDanmakuBorder(value);
                    },
                  ),
                  const SizedBox(height: 16),
                  _DanmakuOptionSlider(
                    initialValue: speed.percent,
                    min: speed.min,
                    max: speed.max,
                    divisions: speed.divisions,
                    labelBuilder: (value) => l10n.danmakuSpeed(value.round()),
                    onChanged: (value) {
                      final duration =
                          preferences.danmakuDurationForSpeed(value);
                      final rate = ref.read(playStateProvider).rate;
                      danmakuController.updateOption(
                        danmakuController.option.copyWith(
                          duration: duration / rate,
                        ),
                      );
                      preferences.setDanmakuDuration(duration);
                    },
                  ),
                  const SizedBox(height: 16),
                  _DanmakuOptionSlider(
                    initialValue: danmakuController.option.opacity,
                    min: 0.1,
                    max: 1,
                    labelBuilder: (value) =>
                        '${l10n.opacity}: ${(value * 100).round()}%',
                    onChanged: (value) {
                      danmakuController.updateOption(
                        danmakuController.option.copyWith(opacity: value),
                      );
                      ref
                          .read(playPreferencesProvider)
                          .setDanmakuOpacity(value);
                    },
                  ),
                  const SizedBox(height: 8),
                  _DanmakuOptionSlider(
                    initialValue:
                        danmakuController.option.fontWeight.toDouble(),
                    min: 0,
                    max: 8,
                    divisions: 8,
                    labelBuilder: (value) =>
                        '${l10n.fontWeight}: ${(value.round() + 1) * 100}',
                    onChanged: (value) {
                      final fontWeight = value.round();
                      danmakuController.updateOption(
                        danmakuController.option
                            .copyWith(fontWeight: fontWeight),
                      );
                      ref
                          .read(playPreferencesProvider)
                          .setDanmakuFontWeight(fontWeight);
                    },
                  ),
                  const SizedBox(height: 8),
                  _DanmakuOptionSlider(
                    initialValue: currentIndex.toDouble(),
                    min: 0,
                    max: 4,
                    divisions: 4,
                    labelBuilder: (value) =>
                        '${l10n.displayArea}: ${(fixedValues[value.round()] * 100).toInt()}%',
                    onChanged: (value) {
                      final index = value.round().clamp(0, 4);
                      danmakuController.updateOption(
                        danmakuController.option
                            .copyWith(area: fixedValues[index]),
                      );
                      ref
                          .read(playPreferencesProvider)
                          .setDanmakuArea(fixedValues[index]);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChineseModeMenu(
    AppLocalizations l10n,
    DanmakuChineseMode danmakuChineseMode,
  ) {
    final colors = Theme.of(context).colorScheme;
    return JellyMenu<DanmakuChineseMode>(
      tooltip: l10n.danmakuChineseConversion,
      triggerResizeDuration: const Duration(milliseconds: 220),
      triggerResizeAlignment: AlignmentDirectional.centerEnd,
      trigger: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _danmakuChineseModeLabel(danmakuChineseMode, l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: colors.primary),
          ],
        ),
      ),
      menuBuilder: (context, select) {
        final style = TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: colors.onSurface,
          padding: JellyMenu.itemPadding(context),
          minimumSize: const Size(0, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.all(6),
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final mode in DanmakuChineseMode.values)
                  TextButton(
                    style: style,
                    onPressed:
                        mode == danmakuChineseMode ? null : () => select(mode),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: mode == danmakuChineseMode
                              ? Icon(
                                  Icons.check,
                                  size: 18,
                                  color: colors.primary,
                                )
                              : null,
                        ),
                        Flexible(
                          child: Text(_danmakuChineseModeLabel(mode, l10n)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      onSelected: (mode) =>
          ref.read(danmakuChineseModeProvider.notifier).setMode(mode),
    );
  }

  String _danmakuChineseModeLabel(
    DanmakuChineseMode mode,
    AppLocalizations l10n,
  ) {
    return switch (mode) {
      DanmakuChineseMode.none => l10n.danmakuChineseNone,
      DanmakuChineseMode.s2t => l10n.danmakuChineseToTraditional,
      DanmakuChineseMode.t2s => l10n.danmakuChineseToSimplified,
    };
  }
}
