import 'package:anime_flow/features/play/domain/player/player_kernel.dart';

/// 播放会话对在线观看条目的归属标识。
final class PlaybackPresenceOwner {}

abstract interface class PlaybackPlatform {
  List<PlayerKernel> get availableKernels;
  bool get supportsSystemVolumeSync;
  PlaybackVolume createVolume(void Function(double) onChange);
  void vibrate();
  void updatePresence({
    required PlaybackPresenceOwner owner,
    required int subjectId,
  });
  void clearPresence(PlaybackPresenceOwner owner);
}

abstract interface class PlaybackVolume {
  Future<void> initialize();
  void scheduleSync(double normalizedVolume);
  void dispose();
}
