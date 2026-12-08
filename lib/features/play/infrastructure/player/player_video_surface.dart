import 'package:anime_flow/features/play/domain/player/player_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Rendering adapter, consumed only by the presentation layer.
/// Playback control remains on the independent PlayerEngine contract.
final class PlayerVideoSurface implements PlayerSurface {
  const PlayerVideoSurface(this.buildVideoSurface);

  final Widget Function({required BoxFit fit}) buildVideoSurface;
}
