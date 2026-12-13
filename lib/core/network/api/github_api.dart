import 'dart:convert';

import 'package:anime_flow/core/network/api_path.dart';
import 'package:anime_flow/core/network/clients/app_update_client.dart';
import 'package:anime_flow/core/network/clients/rules_repo_client.dart';
import 'package:anime_flow/core/settings/rules_mirror.dart';
import 'package:anime_flow/shared/models/font_item.dart';
import 'package:dio/dio.dart';

class GithubApi {
  static final _client = RulesRepoClient.instance;

  /// 获取仓库字体列表
  static Future<List<FontItem>> getRepoFonts({
    required RulesMirror mirror,
    CancelToken? cancelToken,
  }) async {
    final list = await fetchFile<List<dynamic>>(
      '${CommonApi.fontRepo}/index.json',
      mirror: mirror,
      cancelToken: cancelToken,
    );

    return list
        .map((item) => FontItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// 读取 GitHub 文件。支持字节、文本或解码后的 JSON 类型。
  static Future<T> fetchFile<T extends Object>(
    String url, {
    required RulesMirror mirror,
    CancelToken? cancelToken,
  }) async {
    if (T == List<int>) {
      return await _client.getBytes(
        url,
        mirror: mirror,
        cancelToken: cancelToken,
      ) as T;
    }
    final text = await _client.getText(
      url,
      mirror: mirror,
      cancelToken: cancelToken,
    );
    if (T == String) return text as T;
    final data = jsonDecode(text);
    if (data is T) return data;
    throw FormatException('Unexpected GitHub file format, expected $T');
  }

  static Stream<List<int>> streamFontPreview(
    String url, {
    required RulesMirror mirror,
    CancelToken? cancelToken,
  }) =>
      _client.streamBytes(url, mirror: mirror, cancelToken: cancelToken);

  /// 下载字体文件到指定路径
  static Future<void> downloadFontToFile(
    String fontUrl,
    String savePath, {
    required RulesMirror mirror,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) =>
      AppUpdateClient.instance.download(
        RulesRepoClient.resolveUrl(fontUrl, mirror),
        savePath,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
}
