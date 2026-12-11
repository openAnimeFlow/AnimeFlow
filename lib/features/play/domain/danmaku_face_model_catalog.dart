import 'package:anime_flow/features/play/domain/danmaku_face_model_store.dart';

/// SHA-256 digest format published by the catalog and kept in the installation
/// receipt.
final sha256DigestPattern = RegExp(r'^sha256:[a-f0-9]{64}$');

/// The catalog document listing every downloadable face model revision.
final class DanmakuFaceModelCatalog {
  const DanmakuFaceModelCatalog(this.entries);

  /// Catalog schema this client understands.
  static const supportedSchemaVersion = 1;

  /// Parses a catalog document.
  ///
  /// Throws [FormatException] when the document is not a catalog of the
  /// supported schema, so the caller can report a broken catalog instead of
  /// "no models". A single unusable entry is skipped instead, because one bad
  /// model must not hide the others.
  factory DanmakuFaceModelCatalog.fromJson(Map<String, dynamic> json) {
    final models = json['models'];
    if (json['schemaVersion'] != supportedSchemaVersion || models is! List) {
      throw const FormatException('Unsupported face model catalog');
    }
    return DanmakuFaceModelCatalog(List.unmodifiable([
      for (final model in models)
        if (_parseEntry(model) case final entry?) entry,
    ]));
  }

  final List<DanmakuFaceModelCatalogEntry> entries;

  static DanmakuFaceModelCatalogEntry? _parseEntry(Object? model) {
    if (model is! Map) return null;
    try {
      return DanmakuFaceModelCatalogEntry.fromJson(
        Map<String, dynamic>.from(model),
      );
    } on FormatException {
      return null;
    }
  }
}

/// One model revision published in the catalog: where to download it, how to
/// verify the bytes and how to present it.
final class DanmakuFaceModelCatalogEntry {
  const DanmakuFaceModelCatalogEntry({
    required this.name,
    required this.size,
    required this.digest,
    required this.downloadUrl,
    required this.apiVersion,
    required this.displayName,
  });

  /// Parses one catalog entry.
  ///
  /// Throws [FormatException] when a field is missing or carries a value the
  /// download cannot verify.
  factory DanmakuFaceModelCatalogEntry.fromJson(Map<String, dynamic> json) {
    final name = json['assetName'];
    final size = json['size'];
    final digest = json['digest'];
    final url = json['downloadUrl'];
    if (name is! String || name.isEmpty) {
      throw const FormatException('Missing face model name');
    }
    if (size is! int || size <= 0) {
      throw const FormatException('Invalid face model size');
    }
    if (digest is! String || !sha256DigestPattern.hasMatch(digest)) {
      throw const FormatException('Invalid face model checksum');
    }
    if (url is! String || url.isEmpty) {
      throw const FormatException('Missing face model download address');
    }
    return DanmakuFaceModelCatalogEntry(
      name: name,
      size: size,
      digest: digest,
      downloadUrl: url,
      apiVersion: parseDanmakuModelApiVersion(json['apiVersion']),
      displayName: _localizedStrings(json['displayName']),
    );
  }

  final String name;
  final int size;
  final String digest;
  final String downloadUrl;
  final int? apiVersion;
  final Map<String, String> displayName;

  DanmakuFaceModelRelease toRelease() => (
        name: name,
        size: size,
        sha256Digest: digest,
        downloadUrl: downloadUrl,
        details: (apiVersion: apiVersion, displayName: displayName),
      );

  static Map<String, String> _localizedStrings(Object? value) {
    if (value is! Map) return const {};
    return Map.unmodifiable({
      for (final entry in value.entries)
        if (entry
            case MapEntry(key: final String locale, value: final String text)
            when locale.isNotEmpty && text.trim().isNotEmpty)
          locale: text.trim(),
    });
  }
}
