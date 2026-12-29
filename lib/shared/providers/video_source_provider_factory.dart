import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 视频源解析器工厂的共享注入契约。
///
/// 具体 WebView 实现由应用组合根装配，调用方只负责在自己的生命周期内
/// 创建解析器，并在退出时释放。
final videoSourceProviderFactoryProvider = Provider<VideoSourceProviderFactory>((ref) {
  throw StateError('视频源解析器工厂必须由应用组合根提供');
});
