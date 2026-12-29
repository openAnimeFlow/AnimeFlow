import 'package:anime_flow/core/webview/captcha/application/captcha_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 验证码 WebView 会话工厂，由应用组合根提供具体实现。
final captchaSessionFactoryProvider = Provider<CaptchaSession Function()>(
  (ref) => throw StateError('验证码会话工厂必须由应用组合根提供'),
);
