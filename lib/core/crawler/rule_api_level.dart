/// 规则文件与当前客户端的兼容性判定结果。
enum RuleCompatibility {
  /// 可以正常加载。
  compatible,

  /// 规则要求的客户端版本高于当前客户端。
  requiresNewerClient,

  /// `api` 字段非法（非正整数）。
  invalid,
}

/// 规则 API 级别。
///
/// 规则通过 `api` 声明所需的最低客户端规则级别。每一级都兼容此前的能力。
/// 导入、下载或加载时，应拒绝或标记声明级别高于 [current] 的规则。
///
/// - **API 1**（[legacyXpath]）使用 XPath 从 HTML 提取搜索结果、线路和剧集，
///   由 WebView 解析播放页。未声明 `api` 的旧规则默认使用此级别。
/// - **API 2**（[apiMode]）支持通过 HTTP 接口获取 JSON 并用 JSONPath 提取数据。
///   搜索和章节可通过 `searchMode`、`chapterMode` 分别选择 API 或 XPath。
/// - **API 3**（[sourceTemplate]）支持用 `searchApiConfig.sourceTemplate`
///   将搜索结果中的 `{source}` 拼成章节入口地址。
/// - **API 4** 支持 WebView 捕获非 GET 响应中的 HLS 播放列表，
///   保存到本地供播放或下载。此能力无法从配置推导，依赖它的规则需显式声明至少 4 级。
/// - **API 5** 支持通过 `playbackMode` 选择播放方式。选集时，`api` 按
///   `playbackApiConfig` 请求媒体地址，`direct` 直接使用章节中的媒体地址。
///   两者均跳过 WebView，`webview` 沿用播放页解析流程。
///
/// 新增客户端必须理解的能力时，先在 [requiredFor] 中保留已有能力的最低级别，
/// 再递增 [current]。仅添加向下兼容的可选字段无需升级。
class RuleApiLevel {
  /// 纯 XPath 规则所需的级别。
  ///
  /// 注意：不要直接沿用其它项目的规则级别编号，数值相同不代表能力相同。
  static const int legacyXpath = 1;

  /// 使用 API 模式的规则所需的级别。
  static const int apiMode = 2;

  /// API 搜索地址使用来源模板所需的级别。
  static const int sourceTemplate = 3;

  /// 当前级别支持播放 API 和章节直链。
  static const int current = 5;

  /// 规则未声明 `api` 字段时的默认级别（老规则视作 1）。
  static const String defaultApi = '1';

  /// 规则自身内容所需的最低级别。
  static int requiredFor({
    bool usesApiSearch = false,
    bool usesApiChapter = false,
    bool usesSourceTemplate = false,
    bool usesPlaybackApi = false,
  }) {
    if (usesPlaybackApi) return current;
    if (usesApiSearch && usesSourceTemplate) return sourceTemplate;
    return (usesApiSearch || usesApiChapter) ? apiMode : legacyXpath;
  }

  /// 保存规则时应写入的 `api` 值。
  ///
  /// 取「规则内容所需级别」与「原有声明」中较高者：API 模式规则至少声明
  /// [apiMode]，同时不会把导入时已有的更高声明降级。
  static String declarationFor({
    required bool usesApiSearch,
    required bool usesApiChapter,
    String? declared,
    bool usesSourceTemplate = false,
    bool usesPlaybackApi = false,
  }) {
    final required = requiredFor(
      usesApiSearch: usesApiSearch,
      usesApiChapter: usesApiChapter,
      usesSourceTemplate: usesSourceTemplate,
      usesPlaybackApi: usesPlaybackApi,
    );
    final parsed = int.tryParse(declared?.trim() ?? '');
    final value = (parsed != null && parsed > required) ? parsed : required;
    return value.toString();
  }

  /// 导入时保留旧规则的缺省值及非法声明，以便兼容性检查能报告原始错误。
  static String normalize(String? declared, {required bool usesPlaybackApi}) {
    final raw = declared?.trim() ?? '';
    final value = raw.isEmpty ? defaultApi : raw;
    final level = int.tryParse(value);
    final minimum = requiredFor(usesPlaybackApi: usesPlaybackApi);
    if (level != null && level > 0 && level < minimum) return minimum.toString();
    return value;
  }

  static RuleCompatibility check(Object? rawApi) {
    final raw = rawApi?.toString().trim() ?? '';
    // 缺省按 [defaultApi] 处理：老规则没有 api 字段也要能正常加载。
    if (raw.isEmpty) return RuleCompatibility.compatible;

    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 1) return RuleCompatibility.invalid;
    if (parsed > current) return RuleCompatibility.requiresNewerClient;
    return RuleCompatibility.compatible;
  }

  static bool isCompatible(Object? rawApi) =>
      check(rawApi) == RuleCompatibility.compatible;

  static bool requiresNewerClient(Object? rawApi) =>
      check(rawApi) == RuleCompatibility.requiresNewerClient;

  /// 供日志与 UI 使用的可读描述。
  static String describe(Object? rawApi, {String? ruleName}) {
    final name = ruleName == null || ruleName.isEmpty ? '' : '「$ruleName」';
    return switch (check(rawApi)) {
      RuleCompatibility.compatible => '$name规则与当前客户端兼容',
      RuleCompatibility.requiresNewerClient => '$name规则需要更高版本的 AnimeFlow'
          '（规则 API ${rawApi?.toString() ?? defaultApi}，'
          '当前 $current），请升级客户端后重试',
      RuleCompatibility.invalid =>
        '$name规则的 API 版本号非法：${rawApi?.toString() ?? ''}',
    };
  }
}
