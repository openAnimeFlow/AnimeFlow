import 'package:anime_flow/core/video_source/application/chapter_collection_service.dart';
import 'package:anime_flow/core/video_source/domain/video_chapter.dart';
import 'package:flutter_test/flutter_test.dart';

ChapterCandidate _candidate(String name, String link) {
  return ChapterCandidate(name: name, link: link, matchRatio: 0.5);
}

List<VideoChapterLine> _chapters(String lineName, String url) {
  return [
    VideoChapterLine(
      lineName: lineName,
      episodes: [VideoEpisode(episodeSort: 1, url: url)],
    ),
  ];
}

class _InterruptingFailure implements Exception {}

void main() {
  group('ChapterCollectionService', () {
    test('汇总所有候选的线路', () async {
      final service = ChapterCollectionService(
        fetcher: (link) async => _chapters('线路$link', link),
      );

      final result = await service.collect(
        candidates: [_candidate('A', '/a'), _candidate('B', '/b')],
      );

      expect(result.chapters.map((item) => item.lineName).toList(), [
        '线路/a',
        '线路/b',
      ]);
      expect(result.chapters.map((item) => item.subjectsTitle).toList(), [
        'A',
        'B',
      ]);
      expect(result.failedCount, 0);
      expect(result.allFailed, isFalse);
    });

    test('单个候选失败不影响其它候选', () async {
      final failures = <String>[];
      final service = ChapterCollectionService(
        fetcher: (link) async {
          if (link == '/bad') throw const FormatException('bad chapters');
          return _chapters('线路$link', link);
        },
        onCandidateFailure: (candidate, error) {
          failures.add(candidate.name);
        },
      );

      final result = await service.collect(
        candidates: [
          _candidate('A', '/a'),
          _candidate('B', '/bad'),
          _candidate('C', '/c'),
        ],
      );

      expect(result.chapters.map((item) => item.subjectsTitle).toList(), [
        'A',
        'C',
      ]);
      expect(result.failedCount, 1);
      expect(result.allFailed, isFalse);
      expect(failures, ['B']);
    });

    test('全部候选失败时把错误交回调用方', () async {
      final service = ChapterCollectionService(
        fetcher: (link) async => throw const FormatException('bad chapters'),
      );

      final result = await service.collect(
        candidates: [_candidate('A', '/a'), _candidate('B', '/b')],
      );

      expect(result.chapters, isEmpty);
      expect(result.failedCount, 2);
      expect(result.allFailed, isTrue);
      expect(result.lastError, isA<FormatException>());
    });

    test('中断策略命中的异常直接上抛，不当作单条失败', () async {
      var calls = 0;
      final service = ChapterCollectionService(
        fetcher: (link) async {
          calls++;
          throw _InterruptingFailure();
        },
        shouldRethrow: (error) => error is _InterruptingFailure,
      );

      await expectLater(
        service.collect(
          candidates: [_candidate('A', '/a'), _candidate('B', '/b')],
        ),
        throwsA(isA<_InterruptingFailure>()),
      );
      expect(calls, 1);
    });

    test('isActive 变 false 后停止抓取并丢弃失效结果', () async {
      var calls = 0;
      final service = ChapterCollectionService(
        fetcher: (link) async {
          calls++;
          return _chapters('线路', link);
        },
      );

      final result = await service.collect(
        candidates: [
          _candidate('A', '/a'),
          _candidate('B', '/b'),
          _candidate('C', '/c'),
        ],
        // 抓完第 2 个候选后会话已失效。
        isActive: () => calls < 2,
      );

      // 第 3 个候选不再请求；第 2 个的结果因为已失效被丢弃。
      expect(calls, 2);
      expect(result.chapters, hasLength(1));
    });

    test('一开始就失效时不发起任何请求', () async {
      var calls = 0;
      final service = ChapterCollectionService(
        fetcher: (link) async {
          calls++;
          return _chapters('线路', link);
        },
      );

      final result = await service.collect(
        candidates: [_candidate('A', '/a')],
        isActive: () => false,
      );

      expect(calls, 0);
      expect(result.chapters, isEmpty);
      expect(result.failedCount, 0);
    });

    test('没有候选时返回空结果而不是全部失败', () async {
      final service = ChapterCollectionService(
        fetcher: (link) async => const [],
      );

      final result = await service.collect(candidates: const []);

      expect(result.chapters, isEmpty);
      expect(result.failedCount, 0);
      expect(result.allFailed, isFalse);
    });
  });
}
