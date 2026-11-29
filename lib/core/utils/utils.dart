import 'dart:io';
import 'dart:math';
import 'package:anime_flow/core/constants/constants.dart';
import 'package:anime_flow/core/network/api_path.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

class Utils {
  /// 将 bit/s 按十进制单位格式化。
  static String? formatBitrate(
    num? bitsPerSecond, {
    String? locale,
    int maximumFractionDigits = 2,
  }) {
    if (bitsPerSecond == null || !bitsPerSecond.isFinite || bitsPerSecond < 0) {
      return null;
    }

    const units = ['bps', 'kbps', 'Mbps', 'Gbps', 'Tbps'];
    var value = bitsPerSecond.toDouble();
    var unit = 0;
    while (value >= 1000 && unit < units.length - 1) {
      value /= 1000;
      unit++;
    }

    final formatter = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: maximumFractionDigits,
    )..minimumFractionDigits = 0;
    return '${formatter.format(value)} ${units[unit]}';
  }

  // 从URL参数中解析 m3u8/mp4
  static String decodeVideoSource(String iframeUrl) {
    var decodedUrl = Uri.decodeFull(iframeUrl);
    RegExp regExp = RegExp(r'(http[s]?://.*?\.m3u8)|(http[s]?://.*?\.mp4)',
        caseSensitive: false);

    Uri uri = Uri.parse(decodedUrl);
    Map<String, String> params = uri.queryParameters;

    String matchedUrl = iframeUrl;
    params.forEach((key, value) {
      if (regExp.hasMatch(value)) {
        matchedUrl = value;
        return;
      }
    });

    return Uri.encodeFull(matchedUrl);
  }

  /// 获取随机UA
  static String getRandomUA() {
    final random = Random();
    return userAgentList[random.nextInt(userAgentList.length)];
  }

  /// 获取随机Accept-Language
  static String getRandomAcceptedLanguage() {
    final random = Random();
    return acceptLanguageList[random.nextInt(acceptLanguageList.length)];
  }

  /// 获取当前平台 [user-agent]
  static Future<String> getCurrentUserAgent() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final deviceInfo = DeviceInfoPlugin();

    String runtimeArchitecture() {
      final match = RegExp(r' on ([A-Za-z0-9_]+)').firstMatch(Platform.version);
      return match?.group(1) ?? 'unknown';
    }

    String escapeUserAgentComment(String value) {
      return value
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)')
          .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
          .replaceAll(RegExp(r'[^\x20-\x7E]', unicode: true), '?')
          .trim();
    }

    Future<String> platformDescription(DeviceInfoPlugin deviceInfo) async {
      if (Platform.isAndroid) {
        final info = await deviceInfo.androidInfo;
        final abi = info.supportedAbis.isNotEmpty
            ? info.supportedAbis.first
            : runtimeArchitecture();
        return 'Android ${info.version.release}; SDK ${info.version.sdkInt}; '
            '${info.manufacturer} ${info.model}; $abi';
      }
      if (Platform.isIOS) {
        final info = await deviceInfo.iosInfo;
        return 'iOS ${info.systemVersion}; build ${info.utsname.release}; '
            '${info.utsname.machine}; ${info.name}';
      }
      if (Platform.isWindows) {
        final info = await deviceInfo.windowsInfo;
        return 'Windows ${info.displayVersion}; build ${info.buildNumber}; '
            '${runtimeArchitecture()}; ${info.computerName}';
      }
      if (Platform.isMacOS) {
        final info = await deviceInfo.macOsInfo;
        return 'macOS ${info.osRelease}; kernel ${info.kernelVersion}; '
            '${runtimeArchitecture()}; ${info.computerName}';
      }
      if (Platform.isLinux) {
        final info = await deviceInfo.linuxInfo;
        return 'Linux ${info.versionId ?? info.version}; '
            'build ${info.buildId ?? 'unknown'}; ${runtimeArchitecture()}; '
            '${info.prettyName}';
      }
      return Platform.operatingSystem;
    }

    final platform = escapeUserAgentComment(
      await platformDescription(deviceInfo),
    );
    final locale = escapeUserAgentComment(
      Platform.localeName.replaceAll('_', '-'),
    );
    final userAgent = 'AnimeFlow/${packageInfo.version} ($platform; $locale)';
    if (RegExp(r'[^\x20-\x7E]').hasMatch(userAgent)) {
      throw const FormatException(
          'Device User-Agent contains invalid characters');
    }
    return userAgent;
  }

  static bool? _isDocumentStartScriptSupported;

  /// 检查 Android WebView 是否支持 DOCUMENT_START_SCRIPT 特性
  static Future<void> checkWebViewFeatureSupport() async {
    if (Platform.isAndroid) {
      _isDocumentStartScriptSupported = await PlatformWebViewFeature.static()
          .isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT);
    }
  }

  static bool get isDocumentStartScriptSupported =>
      _isDocumentStartScriptSupported ?? false;

  /// 比较两个版本号字符串
  /// 返回值: 1表示v1 > v2, -1表示v1 < v2, 0表示相等
  static int compareVersionNumbers(String v1, String v2) {
    List<int> parseVersion(String version) {
      return version.split('.').map((part) => int.tryParse(part) ?? 0).toList();
    }

    List<int> version1 = parseVersion(v1);
    List<int> version2 = parseVersion(v2);

    // 比较主版本号、次版本号、修订号
    for (int i = 0; i < 3; i++) {
      if (i < version1.length && i < version2.length) {
        if (version1[i] > version2[i]) return 1;
        if (version1[i] < version2[i]) return -1;
      } else if (i < version1.length) {
        return version1[i] > 0 ? 1 : -1;
      } else if (i < version2.length) {
        return version2[i] > 0 ? -1 : 1;
      }
    }
    return 0;
  }

  /// 将 GitHub 资源链接转换为 jsDelivr CDN 地址。
  ///
  /// 支持 `raw.githubusercontent.com` 与 `github.com/.../blob|raw/...` 格式；
  /// 已是 jsDelivr 链接或无法解析时原样返回。
  static String jsDelivrCdnUrl(String url) {
    var normalized = url;
    if (normalized.startsWith(CommonApi.jsDelivr)) {
      return normalized;
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null) return url;

    if (uri.host == 'raw.githubusercontent.com') {
      final segments = uri.pathSegments;
      if (segments.length < 3) return url;
      final user = segments[0];
      final repo = segments[1];
      final branch = segments[2];
      final filePath = segments.sublist(3).join('/');
      return '${CommonApi.jsDelivr}$user/$repo@$branch/$filePath';
    }

    if (uri.host == 'github.com' && uri.pathSegments.length >= 5) {
      final segments = uri.pathSegments;
      final type = segments[2];
      if (type == 'blob' || type == 'raw') {
        final user = segments[0];
        final repo = segments[1];
        final branch = segments[3];
        final filePath = segments.sublist(4).join('/');
        return '${CommonApi.jsDelivr}$user/$repo@$branch/$filePath';
      }
    }

    return url;
  }

  /// 格式化字节数
  static String formatBytes(int bytes, {int fractionDigits = 2}) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(fractionDigits)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(fractionDigits)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(fractionDigits)} GB';
    }
  }
}