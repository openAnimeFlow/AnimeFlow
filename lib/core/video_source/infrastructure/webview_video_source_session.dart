import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anime_flow/core/logger/logger.dart';
import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:anime_flow/core/webview/video/video_webview_controller.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 将视频源 WebView 控制器适配为应用层解析编排所需的会话。
class WebViewVideoSourceSession implements VideoSourceResolverSession {
  WebViewVideoSourceSession({
    required this.controllerFactory,
  });

  final VideoWebviewController Function() controllerFactory;
  final _playlistStore = const _CapturedPlaylistStore();
  VideoWebviewController? _controller;
  Future<void> _nativeWork = Future<void>.value();
  Future<void>? _disposal;

  VideoWebviewController get _webview => _controller ??= controllerFactory();

  Future<void> _runNative(Future<void> Function() action) {
    final work = Future<void>.sync(action);
    _nativeWork = work;
    return work;
  }

  @override
  Future<void> initialize() => _runNative(_webview.init);

  @override
  Stream<VideoSourceCapture> get captures =>
      _webview.onVideoURLParser.map((event) => VideoSourceCapture(
            url: event.url,
            offset: event.offset,
            method: event.method,
            responseBody: event.responseBody,
          ));

  @override
  Future<void> load(VideoSourceResolveRequest request) => _runNative(
        () => _webview.loadUrl(
          request.episodeUrl,
          request.useLegacyParser,
          offset: request.offset,
        ),
      );

  @override
  Future<VideoSource> materialize(VideoSourceCapture capture) async {
    if (capture.url.trim().isEmpty) {
      throw const VideoSourceNotFoundException();
    }
    final method = capture.method?.trim().toUpperCase();
    final responseBody = capture.responseBody;
    if (responseBody != null && method != null && method != 'GET') {
      final path = await _playlistStore.save(
        url: capture.url,
        content: responseBody,
      );
      return VideoSource(
        url: path,
        offset: capture.offset,
        type: VideoSourceType.online,
        location: VideoSourceLocation.localFile,
      );
    }
    return VideoSource(
      url: capture.url,
      offset: capture.offset,
      type: VideoSourceType.online,
    );
  }

  @override
  Future<void> unload() => _runNative(_webview.unloadPage);

  @override
  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> _dispose() async {
    // 原生插件不能在初始化或加载尚未结束时释放。
    try {
      await _nativeWork;
    } catch (_) {}
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.dispose();
    } catch (error) {
      LiggLogger().w('释放视频解析 WebView 失败 (${error.runtimeType})');
    }
  }
}

/// 将嗅探到的播放列表保存到应用临时目录，内容摘要保证重复解析复用文件。
final class _CapturedPlaylistStore {
  const _CapturedPlaylistStore();
  static final _uriAttribute = RegExp(r'URI="([^"]*)"');

  Future<String> save({required String url, required String content}) async {
    final playlist = _absolutize(content, url);
    final digest = sha256.convert(utf8.encode(playlist));
    final temporary = await getTemporaryDirectory();
    final directory = Directory(
      p.join(temporary.path, 'anime_flow', 'sniffed_playlists'),
    );
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, 'playlist_$digest.m3u8'));
    if (!await file.exists()) {
      await file.writeAsString(playlist, flush: true);
    }
    return file.path;
  }

  static String _absolutize(String content, String baseUrl) {
    final base = Uri.tryParse(baseUrl);
    if (base == null || !base.hasScheme) return content;

    String resolve(String reference) {
      if (reference.isEmpty) return reference;
      final uri = Uri.tryParse(reference);
      if (uri == null || uri.hasScheme) return reference;
      return base.resolveUri(uri).toString();
    }

    return content.split('\n').map((line) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) return line;
      if (!trimmed.startsWith('#')) {
        final start = line.indexOf(trimmed);
        return '${line.substring(0, start)}${resolve(trimmed)}'
            '${line.substring(start + trimmed.length)}';
      }
      return line.replaceAllMapped(
        _uriAttribute,
        (match) => 'URI="${resolve(match[1]!)}"',
      );
    }).join('\n');
  }
}
