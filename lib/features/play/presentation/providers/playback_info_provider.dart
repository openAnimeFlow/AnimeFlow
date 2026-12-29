import 'dart:async';

import 'package:anime_flow/features/play/domain/play_state.dart';
import 'package:anime_flow/features/play/domain/player/playback_diagnostics.dart';
import 'package:anime_flow/features/play/presentation/providers/episodes_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_provider.dart';
import 'package:anime_flow/features/play/presentation/providers/play_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playback_info_provider.g.dart';

final class PlaybackInfoState {
  const PlaybackInfoState({
    required this.playback,
    required this.subjectTitle,
    required this.episodeTitle,
    required this.episodeNumber,
    required this.videoUrl,
    required this.userAgent,
    required this.diagnostics,
  });

  final PlayState playback;
  final String subjectTitle;
  final String? episodeTitle;
  final double? episodeNumber;
  final String? videoUrl;
  final String? userAgent;
  final PlaybackDiagnostics? diagnostics;
}

@Riverpod(dependencies: [playExtra, PlayStateNotifier, Episodes, playSession])
class PlaybackInfo extends _$PlaybackInfo {
  @override
  PlaybackInfoState build() {
    final session = ref.watch(playSessionProvider);
    final coordinator = session.playbackCoordinator;
    final subjectTitle = ref.watch(
      playExtraProvider.select((extra) => extra.playExtra.subjectName),
    );
    final episodeProvider = episodesProvider.select((value) {
      final episode = value.value;
      return (episode?.episodeId, episode?.episodeTitle, episode?.episodeSort);
    });
    var episode = ref.read(episodeProvider);
    var playback = ref.read(playStateProvider);
    PlaybackDiagnostics? diagnostics;
    var sampling = false;
    var disposed = false;

    PlaybackInfoState snapshot() {
      return PlaybackInfoState(
        playback: playback,
        subjectTitle: subjectTitle,
        episodeTitle: episode.$2,
        episodeNumber: (episode.$1 ?? 0) > 0 ? episode.$3 : null,
        videoUrl: session.currentSource?.uri.toString(),
        userAgent: session.currentSource?.userAgent,
        diagnostics: diagnostics,
      );
    }

    bool canSample() {
      final media = coordinator.mediaState;
      return !disposed &&
          !playback.switchingKernel &&
          media.isReady &&
          session.episodeId == episode.$1;
    }

    Future<void> sample() async {
      if (sampling || !canSample()) return;
      sampling = true;
      final media = coordinator.mediaState;
      final episodeId = episode.$1;
      try {
        final next = await coordinator.readDiagnostics();
        if (canSample() &&
            episodeId == episode.$1 &&
            media == coordinator.mediaState) {
          diagnostics = next;
          if (next != null || state.diagnostics != null) state = snapshot();
        }
      } finally {
        sampling = false;
        if (media != coordinator.mediaState) unawaited(sample());
      }
    }

    void clearDiagnostics() {
      diagnostics = null;
      state = snapshot();
    }

    ref.listen(playStateProvider, (previous, next) {
      playback = next;
      if (previous?.switchingKernel != next.switchingKernel) {
        clearDiagnostics();
        unawaited(sample());
      } else {
        state = snapshot();
      }
    });
    ref.listen(
      episodeProvider,
      (previous, next) {
        episode = next;
        if (previous?.$1 != next.$1) {
          clearDiagnostics();
          unawaited(sample());
        } else {
          state = snapshot();
        }
      },
    );

    final mediaChanges = coordinator.mediaChanges.listen((media) {
      if (media != coordinator.mediaState) return;
      clearDiagnostics();
      if (media.isReady) unawaited(sample());
    });
    final timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(sample()),
    );
    ref.onDispose(() {
      disposed = true;
      timer.cancel();
      unawaited(mediaChanges.cancel());
    });
    scheduleMicrotask(() => unawaited(sample()));
    return snapshot();
  }
}
