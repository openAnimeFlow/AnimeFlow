import 'dart:convert';

import 'package:anime_flow/core/crawler/rule_exceptions.dart';

/// 跨播放、历史与下载传递选集参数。请求模板和认证头只从本地规则读取。
class PlaybackReference {
  static const scheme = 'animeflow-playback';
  final String rule;
  final Map<String, dynamic> variables;

  PlaybackReference(this.rule, this.variables);

  PlaybackReference.direct(this.rule, String url) : variables = {'mediaUrl': url};

  /// 保持历史记录和下载任务的地址不变。API 引用还包含 source、集数等参数，
  /// 即使规则自定义了 mediaUrl 变量也不能将其当作直链。
  String? get directUrl {
    if (variables.length != 1 || !variables.containsKey('mediaUrl')) return null;
    final value = variables['mediaUrl'];
    final uri = value is String ? Uri.tryParse(value) : null;
    if (uri == null || uri.host.isEmpty || !['http', 'https'].contains(uri.scheme)) {
      throw const ApiRuleFormatException('章节未返回有效媒体地址');
    }
    return value as String;
  }

  String encode() => Uri(
        scheme: scheme,
        host: 'episode',
        queryParameters: {'rule': rule, 'vars': jsonEncode(variables)},
      ).toString();

  /// 普通播放页返回 null，损坏的内部引用不能交给 WebView。
  static PlaybackReference? fromEpisodeUrl(String value) {
    if (!value.startsWith('$scheme:')) return null;
    final uri = Uri.parse(value);
    final params = uri.queryParameters;
    if (uri.scheme != scheme ||
        uri.host != 'episode' ||
        params['rule'] == null ||
        params['vars'] == null) {
      throw const FormatException('Invalid playback reference');
    }
    final variables = jsonDecode(params['vars']!);
    if (variables is! Map<String, dynamic>) {
      throw const FormatException('Invalid playback variables');
    }
    return PlaybackReference(params['rule']!, variables);
  }
}
