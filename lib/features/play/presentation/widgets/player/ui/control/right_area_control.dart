import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/video_ui_provider.dart';
import 'package:anime_flow/features/play/presentation/utils/player_screenshot.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

@Dependencies([VideoUiNotifier, PlayStateNotifier, playSession])
class RightAreaControl extends ConsumerWidget {
  const RightAreaControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (locked, visible, fullscreen, wide) =
        ref.watch(videoUiProvider.select(
      (s) => (
        s.controlsLocked,
        s.isShowControlsUi,
        s.isFullscreen,
        s.isWideScreen
      ),
    ));
    final showScreenshot = !locked &&
        (fullscreen || wide) &&
        ref.watch(playStateProvider.select((s) => s.position > Duration.zero));
    if (!fullscreen && !showScreenshot) return const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: locked || visible
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  if (showScreenshot)
                    _button(
                      icon: Icons.camera_alt_outlined,
                      tooltip: l10n.playerShortcutScreenshot,
                      onPressed: () => capturePlayerScreenshot(context, ref),
                    ),
                  if (fullscreen)
                    _button(
                      icon:
                          locked ? Icons.lock_outline : Icons.lock_open_rounded,
                      tooltip: locked
                          ? l10n.unlockPlayerControls
                          : l10n.lockPlayerControls,
                      onPressed:
                          ref.read(videoUiProvider.notifier).toggleControlsLock,
                    ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _button({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: Colors.white10),
        padding: const EdgeInsets.all(5),
      ),
      iconSize: 30,
      icon: Icon(icon),
    );
  }
}
