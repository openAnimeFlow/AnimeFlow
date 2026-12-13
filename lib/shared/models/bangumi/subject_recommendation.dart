import 'package:anime_flow/shared/models/bangumi/subject_item.dart';

sealed class SubjectRecommendation {
  const SubjectRecommendation();

  static List<SubjectRecommendation> fromList(List<dynamic> items) {
    final result = <SubjectRecommendation>[];
    for (final item in items.cast<Map<String, dynamic>>()) {
      final ad = item['ad'];
      if (ad == null) {
        result.add(RecommendedSubject(Subject.fromJson(item)));
      } else if (ad is Map<String, dynamic>) {
        final url = _webUri(ad['url']);
        if (url == null) continue;
        result.add(RecommendationAd(
          url: url,
          cover: _webUri(ad['cover'])?.toString() ?? '',
          title: _text(ad['title']),
          description: _text(ad['description']),
        ));
      }
    }
    return result;
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static Uri? _webUri(Object? value) {
    final uri = Uri.tryParse(_text(value));
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
    return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
  }
}

final class RecommendedSubject extends SubjectRecommendation {
  const RecommendedSubject(this.subject);
  final Subject subject;
}

final class RecommendationAd extends SubjectRecommendation {
  const RecommendationAd({
    required this.url,
    required this.cover,
    required this.title,
    required this.description,
  });

  final Uri url;
  final String cover;
  final String title;
  final String description;
}
