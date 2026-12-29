import 'package:anime_flow/core/video_source/application/video_source_resolver.dart';
import 'package:anime_flow/core/video_source/domain/video_source.dart';
import 'package:anime_flow/features/download/presentation/providers/download_provider.dart';
import 'package:anime_flow/shared/providers/video_source_provider_factory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('后台任务池在每次解析后释放原生解析器', () async {
    final providers = <_Resolver>[];
    final container = ProviderContainer(overrides: [
      videoSourceProviderFactoryProvider.overrideWithValue(() {
        final provider = _Resolver();
        providers.add(provider);
        return provider;
      }),
    ]);
    addTearDown(container.dispose);

    final pool = container.read(videoSourceResolverPoolProvider);
    await pool.resolve(
      const VideoSourceResolveRequest(episodeUrl: 'https://example.com/episode'),
    );

    expect(providers, hasLength(1));
    expect(providers.single.disposeCount, 1);
    expect(
      container.read(videoSourceResolverPoolProvider),
      same(pool),
    );
  });

  test('下载资源弹窗解析池跟随监听生命周期释放', () async {
    final providers = <_Resolver>[];
    final container = ProviderContainer(overrides: [
      videoSourceProviderFactoryProvider.overrideWithValue(() {
        final provider = _Resolver();
        providers.add(provider);
        return provider;
      }),
    ]);
    addTearDown(container.dispose);

    final listener = container.listen(
      downloadResourceResolverPoolProvider,
      (_, __) {},
    );
    final pool = listener.read();
    await pool.resolve(
      const VideoSourceResolveRequest(episodeUrl: 'https://example.com/episode'),
    );

    expect(providers, hasLength(1));
    expect(providers.single.disposeCount, 0);

    listener.close();
    await container.pump();

    expect(providers.single.disposeCount, 1);
    expect(container.read(downloadResourceResolverPoolProvider.exists), isFalse);
  });
}

class _Resolver implements IVideoSourceProvider {
  int disposeCount = 0;

  @override
  void cancel() {}

  @override
  Future<VideoSource> resolve(VideoSourceResolveRequest request) async {
    return VideoSource(
      url: 'https://cdn.example.com/playlist.m3u8',
      offset: request.offset,
      type: VideoSourceType.online,
    );
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
  }
}
