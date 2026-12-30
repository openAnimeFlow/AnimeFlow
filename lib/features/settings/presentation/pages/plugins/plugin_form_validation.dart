import 'dart:convert';

import 'package:anime_flow/core/crawler/item/anti_crawler_config.dart';
import 'package:anime_flow/core/crawler/item/api_rule_config.dart';
import 'package:flutter/widgets.dart';

import 'plugin_form_controller.dart';

/// 表单校验：只校验当前启用模式所需的字段，并把问题写进 controller 的错误集合。
///
/// 单独成文件是因为校验规则会随 schema 增长，与「输入状态 + 规则构建」是两件事。
extension PluginFormValidation on PluginFormController {
  /// 校验当前启用模式所需的字段，返回是否可以保存。
  bool validate() {
    clearErrors();
    if (playbackMode == RuleMode.api) {
      _validateRequest(playbackRequest, 'playback');
      _requireApi(playbackUrlPath, 'playbackUrlPath');
      if (supportsPlaybackVariables) {
        _validateJsonField(playbackRoadVariables, 'playbackRoadVariables', paths: true);
        _validateJsonField(playbackEpisodeVariables, 'playbackEpisodeVariables', paths: true);
      }
    }

    _requireXPath(PluginFormIndex.basic);
    if (searchMode == RuleMode.xpath) {
      _requireXPath(PluginFormIndex.xpathSearch);
    } else {
      _validateApiSearch();
    }
    if (chapterMode == RuleMode.xpath) {
      _requireXPath(PluginFormIndex.xpathChapter);
    } else {
      _validateApiChapter();
    }
    if (antiEnabled) {
      _validateAntiCrawler();
    }
    return !hasErrors;
  }

  void _validateAntiCrawler() {
    if (captchaType == CaptchaType.imageCaptcha) {
      if (captchaImage.text.trim().isEmpty) {
        antiErrors.add('captchaImage');
      }
      if (captchaInput.text.trim().isEmpty) {
        antiErrors.add('captchaInput');
      }
      if (captchaButton.text.trim().isEmpty) {
        antiErrors.add('captchaButton');
      }
    } else if (captchaButton.text.trim().isEmpty) {
      antiErrors.add('captchaButton');
    }
  }

  void _validateApiSearch() {
    _validateRequest(searchRequest, 'search');
    _requireApi(apiListPath, 'searchListPath');
    _requireApi(apiNamePath, 'searchNamePath');
    _requireApi(apiSourcePath, 'searchSourcePath');
  }

  void _validateRequest(ApiRequestControllers request, String prefix) {
    _requireApi(request.url, '${prefix}Url');
    _validateJsonField(request.headers, '${prefix}Headers');
    _validateJsonField(request.query, '${prefix}Query');
    _validateJsonField(request.body, '${prefix}Body');
  }

  void _validateApiChapter() {
    _validateRequest(chapterRequest, 'chapter');
    if (chapterFormat == ApiChapterFormat.delimited) {
      _requireApi(apiRoadNamesPath, 'roadNamesPath');
      _requireApi(apiRoadEpisodesPath, 'roadEpisodesPath');
      _requireApi(apiRoadSeparator, 'roadSeparator');
      _requireApi(apiEpisodeSeparator, 'episodeSeparator');
      _requireApi(apiFieldSeparator, 'fieldSeparator');
    } else {
      _requireApi(apiEpisodesPath, 'episodesPath');
      if (playbackMode != RuleMode.api && episodePageEnabled) {
        _requireApi(episodePageUrl, 'episodePageUrl');
      } else if (playbackMode != RuleMode.api) {
        _requireApi(apiEpisodeUrlPath, 'episodeUrlPath');
      }
    }
    _validateJsonField(apiVariables, 'chapterVariables');
    if (playbackMode != RuleMode.api && episodePageEnabled) {
      _validateJsonField(episodePageQuery, 'episodePageQuery');
    }
  }

  void _requireXPath(List<int> indexes) {
    for (final index in indexes) {
      if (xpathControllers[index].text.trim().isEmpty) {
        xpathErrors.add(index);
      }
    }
  }

  void _requireApi(TextEditingController controller, String key) {
    if (controller.text.trim().isEmpty) {
      apiErrors.add(key);
    }
  }

  void _validateJsonField(TextEditingController controller, String key, {bool paths = false}) {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    try {
      final value = jsonDecode(text);
      if (paths && (value is! Map || value.values.any((path) => path is! String))) {
        apiErrors.add('${PluginFormController.jsonErrorPrefix}$key');
      }
    } catch (_) {
      apiErrors.add('${PluginFormController.jsonErrorPrefix}$key');
    }
  }
}
