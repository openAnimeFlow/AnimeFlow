import 'dart:async';

typedef VideoParserResult = ({
  String url,
  int offset,
  String? method,
  String? responseBody,
});

abstract class VideoWebviewController<T> {
  // Webview controller
  T? webviewController;

  // Retry count
  int count = 0;
  // Last watched position
  int offset = 0;
  bool isIframeLoaded = false;
  bool isVideoSourceLoaded = false;

  /// Webview initialization method
  Future<void> init();

  final StreamController<bool> initEventController =
      StreamController<bool>.broadcast();

  // Stream to notify when the webview is initialized
  Stream<bool> get onInitialized => initEventController.stream;

  final StreamController<String> logEventController =
      StreamController<String>.broadcast();

  // Stream to subscribe to webview logs
  Stream<String> get onLog => logEventController.stream;

  final StreamController<bool> videoLoadingEventController =
      StreamController<bool>.broadcast();

  // Stream to notify when the video source is loaded
  Stream<bool> get onVideoLoading => videoLoadingEventController.stream;

  /// A detected source and the response details when it was found in page code.
  final StreamController<VideoParserResult> videoParserEventController =
      StreamController<VideoParserResult>.broadcast();

  Stream<VideoParserResult> get onVideoURLParser =>
      videoParserEventController.stream;

  void notifyVideoSourceResolved(
    String url, {
    String? method,
    String? responseBody,
  }) {
    videoParserEventController.add((
      url: url,
      offset: offset,
      method: method,
      responseBody: responseBody,
    ));
  }

  /// Webview load URL method
  Future<void> loadUrl(String url, bool useLegacyParser, {int offset = 0});

  /// Webview unload page method
  Future<void> unloadPage();

  /// Webview dispose method
  Future<void> dispose();

  /// Close event streams after the native WebView has been disposed.
  void disposeEventControllers() {
    if (!initEventController.isClosed) initEventController.close();
    if (!logEventController.isClosed) logEventController.close();
    if (!videoLoadingEventController.isClosed) {
      videoLoadingEventController.close();
    }
    if (!videoParserEventController.isClosed) {
      videoParserEventController.close();
    }
  }
}
