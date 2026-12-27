import 'package:anime_flow/core/presence/playback_presence_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('restores the previous playback page when the top page closes', () {
    final firstPage = Object();
    final secondPage = Object();
    final registry = PlaybackPresenceRegistry();

    registry
      ..update(firstPage, 10)
      ..update(secondPage, 20);
    expect(registry.currentSubjectId, 20);

    registry.update(firstPage, 11);
    expect(registry.currentSubjectId, 20);

    registry.clear(secondPage);
    expect(registry.currentSubjectId, 11);

    registry.clear(firstPage);
    expect(registry.currentSubjectId, isNull);
  });

  test('ignores invalid subjects without replacing the current snapshot', () {
    final page = Object();
    final registry = PlaybackPresenceRegistry()..update(page, 10);

    registry.update(page, 0);

    expect(registry.currentSubjectId, 10);
  });
}
