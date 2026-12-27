import 'package:anime_flow/features/play/domain/player/player_kernel.dart';
import 'package:anime_flow/features/play/domain/playback_platform.dart';
import 'package:anime_flow/features/play/infrastructure/player/system_volume_synchronizer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:anime_flow/core/utils/system_util.dart';
import 'package:anime_flow/core/presence/presence_service.dart';

class NativePlaybackPlatform implements PlaybackPlatform {
  @override
  List<PlayerKernel> get availableKernels => [
        PlayerKernel.mediaKit,
        PlayerKernel.fvp,
        if (!kIsWeb &&
            const {
              TargetPlatform.android,
              TargetPlatform.iOS,
              TargetPlatform.macOS
            }.contains(defaultTargetPlatform))
          PlayerKernel.videoPlayer,
      ];
  @override
  bool get supportsSystemVolumeSync => SystemUtil.supportsSystemVolumeSync;
  @override
  PlaybackVolume createVolume(void Function(double) onChange) =>
      SystemVolumeSynchronizer(onSystemVolumeChanged: onChange);
  @override
  void vibrate() => HapticFeedback.heavyImpact();
  @override
  void updatePresence({
    required PlaybackPresenceOwner owner,
    required int subjectId,
  }) =>
      PresenceService.instance.setPlaybackSubject(owner, subjectId);
  @override
  void clearPresence(PlaybackPresenceOwner owner) =>
      PresenceService.instance.clearPlaybackSubject(owner);
}
