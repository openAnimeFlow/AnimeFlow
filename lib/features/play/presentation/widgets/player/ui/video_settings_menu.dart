import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/core/utils/format_time_util.dart';
import 'package:anime_flow/core/utils/utils.dart';
import 'package:anime_flow/features/play/domain/player/playback_phase.dart';
import 'package:anime_flow/features/play/domain/player/player_kernel.dart';
import 'package:anime_flow/features/play/presentation/extensions/player_kernel_localization.dart';
import 'package:anime_flow/features/play/presentation/providers/play_dependencies.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/playback_info_provider.dart';
import 'package:anime_flow/shared/widgets/notification_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

enum _SettingsPage { main, timer, kernel, playbackInfo }

@Dependencies([playSession, PlayStateNotifier, PlaybackInfo])
class VideoSettingsMenu extends ConsumerStatefulWidget {
  const VideoSettingsMenu({
    super.key,
    this.onBack,
  });

  final VoidCallback? onBack;

  @override
  ConsumerState<VideoSettingsMenu> createState() => _VideoSettingsMenuState();
}

class _VideoSettingsMenuState extends ConsumerState<VideoSettingsMenu> {
  _SettingsPage _page = _SettingsPage.main;
  bool _savingDecoder = false;

  void _showPage(_SettingsPage page) => setState(() => _page = page);

  Future<void> _setHardwareDecoder(bool enabled) async {
    final l10n = AppLocalizations.of(context);
    final player = ref.read(playSessionProvider);
    setState(() => _savingDecoder = true);
    try {
      final applied = await player.setHardwareDecoder(enabled);
      if (mounted && !applied) {
        NotificationToast.show(l10n.hardwareDecodingFailed);
      }
    } catch (_) {
      if (mounted) NotificationToast.show(l10n.hardwareDecodingFailed);
    } finally {
      if (mounted) setState(() => _savingDecoder = false);
    }
  }

  Future<void> _switchKernel(PlayerKernel target) async {
    final l10n = AppLocalizations.of(context);
    final switched = await ref.read(playSessionProvider).switchKernel(target);
    if (!mounted) return;
    if (switched) {
      if (_page == _SettingsPage.kernel) _showPage(_SettingsPage.main);
    } else {
      NotificationToast.show(l10n.playerKernelSwitchFailed);
    }
  }

  void _applyTimer(Duration duration) {
    final player = ref.read(playSessionProvider);
    if (duration == Duration.zero) {
      player.cancelScheduledStop();
    } else {
      player.stopPlaying(duration: duration);
    }
    _showPage(_SettingsPage.main);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (kernel, switching) = ref.watch(playStateProvider.select(
      (state) => (state.kernel, state.switchingKernel),
    ));
    final busy = switching || _savingDecoder;
    final onBack = _page == _SettingsPage.main
        ? widget.onBack
        : () => _showPage(_SettingsPage.main);
    final items = switch (_page) {
      _SettingsPage.main => [
          Consumer(builder: (context, ref, _) {
            final (canSchedule, remaining) = ref.watch(
              playStateProvider.select(
                (state) => (
                  state.position > Duration.zero,
                  state.scheduledStopDuration
                ),
              ),
            );
            if (!canSchedule && remaining == 0) {
              return const SizedBox.shrink();
            }
            return MenuItemButton(
              closeOnActivate: false,
              overflowAxis: Axis.vertical,
              leadingIcon: const Icon(Icons.timer_outlined),
              trailingIcon: const Icon(Icons.chevron_right),
              onPressed: () => _showPage(_SettingsPage.timer),
              child: Text(
                remaining == 0
                    ? l10n.scheduledOff
                    : '${l10n.scheduledOff} · ${FormatTimeUtil.formatDuration(Duration(seconds: remaining))}',
              ),
            );
          }),
          MenuItemButton(
            closeOnActivate: false,
            overflowAxis: Axis.vertical,
            leadingIcon: const Icon(Icons.video_settings_outlined),
            trailingIcon: busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            onPressed: busy ? null : () => _showPage(_SettingsPage.kernel),
            child: Text('${l10n.playerKernel} · ${l10n.kernelLabel(kernel)}'),
          ),
          MenuItemButton(
            closeOnActivate: false,
            overflowAxis: Axis.vertical,
            leadingIcon: const Icon(Icons.analytics_outlined),
            trailingIcon: const Icon(Icons.chevron_right),
            onPressed: () => _showPage(_SettingsPage.playbackInfo),
            child: Text(l10n.playbackInfoTitle),
          ),
          SwitchListTile(
            title: Text(l10n.hardwareDecoding),
            value: ref.read(playPreferencesProvider).hardwareDecoder,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            onChanged: busy || kernel == PlayerKernel.videoPlayer
                ? null
                : _setHardwareDecoder,
          ),
        ],
      _SettingsPage.timer => [_ScheduledStopPicker(onConfirm: _applyTimer)],
      _SettingsPage.kernel => [
          for (final option
              in ref.read(playbackPlatformProvider).availableKernels)
            MenuItemButton(
              closeOnActivate: false,
              overflowAxis: Axis.vertical,
              trailingIcon: option == kernel ? const Icon(Icons.check) : null,
              onPressed:
                  busy || option == kernel ? null : () => _switchKernel(option),
              child: Text(l10n.kernelLabel(option)),
            ),
        ],
      _SettingsPage.playbackInfo => [const _PlaybackInfoPage()],
    };
    return SizedBox(
      width: _page == _SettingsPage.playbackInfo ? 360 : 256,
      child: PlayerMenuPageSwitcher(
        mainPageKey: const ValueKey(_SettingsPage.main),
        child: Column(
          key: ValueKey(_page),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onBack != null)
              MenuItemButton(
                closeOnActivate: false,
                overflowAxis: Axis.vertical,
                leadingIcon: const BackButtonIcon(),
                onPressed: onBack,
                child: Text(l10n.back),
              ),
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding:
                    EdgeInsets.only(top: onBack == null ? 6 : 0, bottom: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Dependencies([PlaybackInfo])
class _PlaybackInfoPage extends ConsumerWidget {
  const _PlaybackInfoPage();

  Future<void> _copyValue(
    BuildContext context,
    String value,
    AppLocalizations l10n,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) NotificationToast.show(l10n.copied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formatNumber = NumberFormat('0.##', l10n.localeName).format;

    final info = ref.watch(playbackInfoProvider);
    final playback = info.playback;
    final diagnostics = info.diagnostics;
    final status = switch ((
      playback.switchingKernel,
      playback.buffering,
      playback.phase,
    )) {
      (true, _, _) => l10n.playbackInfoSwitchingKernel,
      (_, _, PlaybackPhase.error) => l10n.error,
      (_, true, _) || (_, _, PlaybackPhase.buffering) => l10n.buffering,
      (_, _, PlaybackPhase.idle) => l10n.playbackInfoIdle,
      (
        _,
        _,
        PlaybackPhase.resolving ||
            PlaybackPhase.resolved ||
            PlaybackPhase.opening
      ) =>
        l10n.loading,
      (_, _, PlaybackPhase.playing) => l10n.playbackInfoPlaying,
      (_, _, PlaybackPhase.paused) => l10n.paused,
      (_, _, PlaybackPhase.completed) => l10n.playbackInfoCompleted,
    };
    final episodeTitle = info.episodeTitle?.trim();
    final episode = [
      if (info.episodeNumber case final number?) formatNumber(number),
      if (episodeTitle != null && episodeTitle.isNotEmpty) episodeTitle,
    ].join(' · ');
    final audioFormat = [
      if (diagnostics?.audioSampleRateHz case final rate?) '$rate Hz',
      if (diagnostics?.audioChannels case final channels?) '$channels ch',
    ].join(' / ');
    final position = FormatTimeUtil.formatDuration(playback.position);
    final progress = playback.duration > Duration.zero
        ? '$position / ${FormatTimeUtil.formatDuration(playback.duration)}'
        : playback.position > Duration.zero
            ? position
            : null;
    final width = diagnostics?.width;
    final height = diagnostics?.height;
    final fps = diagnostics?.framesPerSecond;
    final inputBytesPerSecond = diagnostics?.inputBytesPerSecond;
    final userAgent = info.userAgent?.trim();
    final rows = <({String label, String? value, String? copyValue})>[
      (
        label: l10n.playerKernel,
        value: l10n.kernelLabel(playback.kernel),
        copyValue: null,
      ),
      (label: l10n.playbackInfoStatus, value: status, copyValue: null),
      (
        label: l10n.playbackInfoMediaTitle,
        value: info.subjectTitle,
        copyValue: info.subjectTitle,
      ),
      (
        label: l10n.playbackInfoEpisode,
        value: episode,
        copyValue: episode,
      ),
      (
        label: l10n.playbackInfoVideoUrl,
        value: info.videoUrl,
        copyValue: info.videoUrl,
      ),
      (
        label: l10n.playbackInfoUserAgent,
        value: userAgent,
        copyValue: userAgent,
      ),
      (
        label: l10n.playbackInfoProgress,
        value: progress,
        copyValue: null,
      ),
      (
        label: l10n.playbackRate,
        value: '${formatNumber(playback.rate)}×',
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoResolution,
        value: width != null && height != null ? '$width × $height' : null,
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoFrameRate,
        value: fps == null ? null : '${formatNumber(fps)} fps',
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoVideoCodec,
        value: diagnostics?.videoCodec,
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoVideoBitrate,
        value: Utils.formatBitrate(
          diagnostics?.videoBitsPerSecond,
          locale: l10n.localeName,
        ),
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoAudioCodec,
        value: diagnostics?.audioCodec,
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoAudioBitrate,
        value: Utils.formatBitrate(
          diagnostics?.audioBitsPerSecond,
          locale: l10n.localeName,
        ),
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoAudioFormat,
        value: audioFormat,
        copyValue: null,
      ),
      (
        label: l10n.hardwareDecoding,
        value: diagnostics?.hardwareDecoder == 'no'
            ? l10n.playbackInfoSoftwareDecoding
            : diagnostics?.hardwareDecoder,
        copyValue: null,
      ),
      (
        label: l10n.playbackInfoInputRate,
        value: inputBytesPerSecond == null
            ? null
            : Utils.formatBitrate(
                inputBytesPerSecond * 8,
                locale: l10n.localeName,
              ),
        copyValue: null,
      ),
    ];
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          for (final row in rows)
            if (row.value case final value? when value.trim().isNotEmpty)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: switch (row.copyValue) {
                  final copyValue? when copyValue.trim().isNotEmpty => () =>
                      _copyValue(context, copyValue, l10n),
                  _ => null,
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        value,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class PlayerMenuPageSwitcher extends StatelessWidget {
  const PlayerMenuPageSwitcher({
    super.key,
    required this.mainPageKey,
    required this.child,
  });

  final LocalKey mainPageKey;
  final Widget child;

  static const duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return ClipRect(
      child: AnimatedSwitcher(
        duration:
            MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic.flipped,
        transitionBuilder: (child, animation) => SlideTransition(
          textDirection: textDirection,
          position: Tween<Offset>(
            begin: Offset(child.key == mainPageKey ? -1 : 1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            heightFactor: 1,
            child: child,
          ),
        ),
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final child in previousChildren)
              _stackPage(child, outgoing: true),
            if (currentChild != null) _stackPage(currentChild, outgoing: false),
          ],
        ),
        child: child,
      ),
    );
  }

  static Widget _stackPage(Widget child, {required bool outgoing}) {
    // Keep outgoing pages mounted without contributing to the menu size.
    final inset = outgoing ? 0.0 : null;
    return Positioned.fill(
      key: child.key,
      left: inset,
      top: inset,
      right: inset,
      bottom: inset,
      child: IgnorePointer(
        ignoring: outgoing,
        child: ExcludeFocus(
          excluding: outgoing,
          child: ExcludeSemantics(excluding: outgoing, child: child),
        ),
      ),
    );
  }
}

class _ScheduledStopPicker extends StatefulWidget {
  const _ScheduledStopPicker({required this.onConfirm});

  final ValueChanged<Duration> onConfirm;

  @override
  State<_ScheduledStopPicker> createState() => _ScheduledStopPickerState();
}

class _ScheduledStopPickerState extends State<_ScheduledStopPicker> {
  final _hoursController = FixedExtentScrollController();
  final _minutesController = FixedExtentScrollController();
  int _hours = 0;
  int _minutes = 0;

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final durationLabel = switch ((_hours, _minutes)) {
      (0, 0) => l10n.close,
      (0, final minutes) => l10n.minutesUnit(minutes),
      (final hours, 0) => l10n.hoursUnit(hours),
      (final hours, final minutes) => l10n.hoursMinutesUnit(hours, minutes),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: Row(
              children: [
                Expanded(
                  child: _buildWheel(
                    controller: _hoursController,
                    count: 24,
                    selected: _hours,
                    label: l10n.hoursUnit,
                    onChanged: (value) => setState(() => _hours = value),
                  ),
                ),
                Expanded(
                  child: _buildWheel(
                    controller: _minutesController,
                    count: 60,
                    selected: _minutes,
                    label: l10n.minutesUnit,
                    onChanged: (value) => setState(() => _minutes = value),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(durationLabel)),
              TextButton(
                onPressed: () => widget.onConfirm(
                  Duration(hours: _hours, minutes: _minutes),
                ),
                child: Text(l10n.confirm),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWheel({
    required FixedExtentScrollController controller,
    required int count,
    required int selected,
    required String Function(int) label,
    required ValueChanged<int> onChanged,
  }) {
    final theme = Theme.of(context);
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 40,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, index) => Center(
          child: Text(
            label(index),
            style: index == selected
                ? theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}
