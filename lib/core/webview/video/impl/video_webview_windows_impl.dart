import 'dart:async';
import 'package:anime_flow/core/webview/video/video_webview_controller.dart';
import 'package:anime_flow/core/logger/logger.dart';
import 'package:webview_windows/webview_windows.dart';

class VideoWebviewWindowsImpl
    extends VideoWebviewController<WebviewController> {
  // webview_windows counts instances only after run() completes. Retiring the
  // last ready parser while another is being created destroys their shared
  // WebViewHost, leaving the native creation callback with a dangling pointer.
  // Share the lifecycle queue across playback and download parser instances;
  // page loading remains independent so cancellation can still return promptly.
  static Future<void> _lifecycleTail = Future<void>.value();

  static Future<void> _runLifecycle(Future<void> Function() operation) {
    final result = _lifecycleTail.then((_) => operation());
    _lifecycleTail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return result;
  }

  final List<StreamSubscription> subscriptions = [];

  HeadlessWebview? headlessWebview;

  @override
  Future<void> init() => _runLifecycle(() async {
        headlessWebview ??= HeadlessWebview();
        await headlessWebview!.run();
        await headlessWebview!
            .setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
        initEventController.add(true);
      });

  @override
  Future<void> loadUrl(String url, bool useLegacyParser,
      {int offset = 0}) async {
    await unloadPage();
    count = 0;
    this.offset = offset;
    isIframeLoaded = false;
    isVideoSourceLoaded = false;
    videoLoadingEventController.add(true);
    subscriptions.add(headlessWebview!.onM3USourceLoaded.listen((data) {
      if (headlessWebview == null) return;
      String url = data['url'] ?? '';
      if (url.isEmpty) {
        return;
      }
      unloadPage();
      isIframeLoaded = true;
      isVideoSourceLoaded = true;
      videoLoadingEventController.add(false);
      logEventController.add('Loading m3u8 source: $url');
      notifyVideoSourceResolved(
        url,
        method: data['method']?.toString(),
        responseBody: data['responseBody']?.toString(),
      );
    }));
    subscriptions.add(headlessWebview!.onVideoSourceLoaded.listen((data) {
      if (headlessWebview == null) return;
      String url = data['url'] ?? '';
      if (url.isEmpty) {
        return;
      }
      unloadPage();
      isIframeLoaded = true;
      isVideoSourceLoaded = true;
      videoLoadingEventController.add(false);
      logEventController.add('Loading video source: $url');
      notifyVideoSourceResolved(url);
    }));
    await headlessWebview!.loadUrl(url);
  }

  @override
  Future<void> unloadPage() async {
    for (var s in subscriptions) {
      try {
        s.cancel();
      } catch (_) {}
    }
    subscriptions.clear();
    await redirect2Blank();
  }

  @override
  Future<void> dispose() => _runLifecycle(() async {
        for (var s in subscriptions) {
          try {
            s.cancel();
          } catch (_) {}
        }
        subscriptions.clear();
        await headlessWebview?.dispose();
        headlessWebview = null;
        webviewController = null;
        disposeEventControllers();
      });

  // The webview_windows package does not have a method to unload the current page.
  // The loadUrl method opens a new tab, which can lead to memory leaks.
  // Directly disposing of the webview controller would require reinitialization when switching episodes, which is costly.
  // Therefore, this method is used to redirect to a blank page instead.
  Future<void> redirect2Blank() async {
    if (headlessWebview == null) return;
    try {
      await headlessWebview!.executeScript('''
        window.location.href = 'about:blank';
      ''');
    } catch (e) {
      LiggLogger().d('WebView: redirect2Blank skipped (likely disposed): $e');
    }
  }
}
