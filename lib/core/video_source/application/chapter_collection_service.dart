import 'package:anime_flow/core/video_source/domain/video_chapter.dart';

/// 一次章节抓取要用的规则。
typedef ChapterFetcher = Future<List<VideoChapterLine>> Function(
  String sourceUrl,
);

/// 单个候选抓取失败时通知调用方记录日志。
typedef ChapterFailureHandler = void Function(
  ChapterCandidate candidate,
  Object error,
);

/// 哪些异常必须中断整个抓取流程。
typedef ChapterRethrowPolicy = bool Function(Object error);

/// 搜索命中的一个候选条目。
class ChapterCandidate {
  const ChapterCandidate({
    required this.name,
    required this.link,
    required this.matchRatio,
  });

  final String name;
  final String link;
  final double matchRatio;
}

/// 候选下的单条线路，可映射为各个 feature 自己的展示模型。
class CollectedChapterSource {
  const CollectedChapterSource({
    required this.subjectsTitle,
    required this.lineName,
    required this.episodes,
    required this.matchRatio,
  });

  final String subjectsTitle;
  final String lineName;
  final List<VideoEpisode> episodes;
  final double matchRatio;
}

/// 候选条目的抓取结果。
class ChapterCollectionResult {
  const ChapterCollectionResult({
    required this.chapters,
    required this.failedCount,
    this.lastError,
  });

  final List<CollectedChapterSource> chapters;

  /// 抓取失败的候选数量（不含中断流程的验证码异常）。
  final int failedCount;

  /// 最后一次失败的原因；全部失败时交给调用方报错。
  final Object? lastError;

  /// 所有候选都失败。
  ///
  /// 这种情况要报错，而不是静默展示成「没有结果」。
  bool get allFailed => chapters.isEmpty && failedCount > 0;
}

/// 逐条抓取候选条目的剧集资源。
///
/// 单个条目失败（详情接口报错、字段缺失导致解析失败等）只跳过该条目，
/// 不影响其它候选——否则一个异常条目会让整个数据源没有任何结果。
/// 需要中断链路的异常由 [ChapterRethrowPolicy] 判定后直接上抛。
class ChapterCollectionService {
  const ChapterCollectionService({
    required ChapterFetcher fetcher,
    ChapterRethrowPolicy? shouldRethrow,
    ChapterFailureHandler? onCandidateFailure,
  })  : _fetch = fetcher,
        _shouldRethrow = shouldRethrow,
        _onCandidateFailure = onCandidateFailure;

  final ChapterFetcher _fetch;
  final ChapterRethrowPolicy? _shouldRethrow;
  final ChapterFailureHandler? _onCandidateFailure;

  Future<ChapterCollectionResult> collect({
    required List<ChapterCandidate> candidates,
    bool Function()? isActive,
  }) async {
    final resources = <CollectedChapterSource>[];
    Object? lastError;
    var failedCount = 0;

    for (final candidate in candidates) {
      if (isActive != null && !isActive()) break;

      final List<VideoChapterLine> chapters;
      try {
        chapters = await _fetch(candidate.link);
      } catch (error) {
        if (_shouldRethrow?.call(error) ?? false) rethrow;
        failedCount++;
        lastError = error;
        _onCandidateFailure?.call(candidate, error);
        continue;
      }

      if (isActive != null && !isActive()) break;

      for (final chapter in chapters) {
        resources.add(
          CollectedChapterSource(
            subjectsTitle: candidate.name,
            lineName: chapter.lineName,
            episodes: chapter.episodes,
            matchRatio: candidate.matchRatio,
          ),
        );
      }
    }

    return ChapterCollectionResult(
      chapters: resources,
      failedCount: failedCount,
      lastError: lastError,
    );
  }
}
