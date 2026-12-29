import 'dart:async';

import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:anime_flow/core/video_source/infrastructure/webview_video_source_session.dart';
import 'package:anime_flow/core/webview/video/video_webview_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _Controller extends VideoWebviewController<Object> {
  Completer<void>? loading;
  final initialized = Completer<void>();
  final loads = <VideoSourceResolveRequest>[];
  var unloads = 0;
  var disposals = 0;

  @override
  Future<void> init() async {
    initialized.complete();
  }

  @override
  Future<void> loadUrl(String url, bool legacy, {int offset = 0}) async {
    loads.add(VideoSourceResolveRequest(
      episodeUrl: url,
      useLegacyParser: legacy,
      offset: offset,
    ));
    await loading?.future;
  }

  @override
  Future<void> unloadPage() async {
    unloads++;
  }

  @override
  Future<void> dispose() async {
    disposals++;
    disposeEventControllers();
  }
}

void main() {
  test('adapts WebView loading, capture and page lifecycle', () async {
    final controller = _Controller()..loading = Completer<void>();
    final session = WebViewVideoSourceSession(
      controllerFactory: () => controller,
    );
    await session.initialize();
    expect(controller.initialized.isCompleted, isTrue);

    const request = VideoSourceResolveRequest(
      episodeUrl: 'https://example.com/episode/1',
      useLegacyParser: true,
      offset: 42,
    );
    final load = session.load(request);
    await Future<void>.delayed(Duration.zero);
    expect(controller.loads.single.useLegacyParser, isTrue);
    expect(controller.loads.single.offset, 42);

    final capture = session.captures.first;
    controller.videoParserEventController.add((
      url: 'https://cdn.example.com/playlist.m3u8',
      offset: 42,
      method: 'GET',
      responseBody: null,
    ));
    final result = await session.materialize(await capture);
    expect(result.url, 'https://cdn.example.com/playlist.m3u8');
    expect(result.offset, 42);
    expect(result.location, VideoSourceLocation.network);

    controller.loading!.complete();
    await load;
    await session.unload();
    expect(controller.unloads, 1);
    await session.dispose();
    expect(controller.disposals, 1);
  });

  test('dispose waits for a pending native load before releasing the WebView', () async {
    final controller = _Controller()..loading = Completer<void>();
    final session = WebViewVideoSourceSession(
      controllerFactory: () => controller,
    );
    await session.initialize();
    final load = session.load(
      const VideoSourceResolveRequest(episodeUrl: 'pending'),
    );
    await Future<void>.delayed(Duration.zero);
    expect(controller.loads, hasLength(1));

    final disposal = session.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(controller.disposals, 0);
    controller.loading!.complete();
    await load;
    await disposal;
    expect(controller.disposals, 1);
  });
}
