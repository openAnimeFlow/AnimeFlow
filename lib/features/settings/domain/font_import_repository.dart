abstract interface class FontImportRepository {
  /// 导入成功返回持久化的字体 ID，取消选择返回 null，格式无效抛出 FormatException。
  Future<String?> pickAndImport(String dialogTitle);
}

abstract final class LocalFontId {
  static const _prefix = 'local_sha256_';

  static String fromDigest(String digest) => '$_prefix$digest';

  static bool matches(String id) => id.startsWith(_prefix);
}
