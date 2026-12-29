enum VideoSourceType { online, cached }

enum VideoSourceLocation { network, localFile }

class VideoSource {
  const VideoSource({
    required this.url,
    required this.offset,
    required this.type,
    this.location = VideoSourceLocation.network,
  });
  final String url;
  final int offset;
  final VideoSourceType type;
  final VideoSourceLocation location;
  @override
  String toString() => 'VideoSource(url: $url, offset: $offset, type: $type, location: $location)';
}

class VideoSourceNotFoundException implements Exception {
  const VideoSourceNotFoundException([this.message = 'Video source not found']);
  final String message;
  @override
  String toString() => 'VideoSourceNotFoundException: $message';
}

class VideoSourceTimeoutException implements Exception {
  const VideoSourceTimeoutException(this.timeout);
  final Duration timeout;
  @override
  String toString() => 'VideoSourceTimeoutException: Timed out after ${timeout.inSeconds}s';
}

class VideoSourceCancelledException implements Exception {
  const VideoSourceCancelledException();
  @override
  String toString() => 'VideoSourceCancelledException: Resolution was cancelled';
}
