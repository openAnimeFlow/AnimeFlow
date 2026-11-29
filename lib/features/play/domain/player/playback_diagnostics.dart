/// 播放器信息快照
final class PlaybackDiagnostics {
  const PlaybackDiagnostics({
    this.width,
    this.height,
    this.framesPerSecond,
    this.videoCodec,
    this.audioCodec,
    this.videoBitsPerSecond,
    this.audioBitsPerSecond,
    this.audioSampleRateHz,
    this.audioChannels,
    this.hardwareDecoder,
    this.inputBytesPerSecond,
  });

  final int? width;
  final int? height;
  final double? framesPerSecond;
  final String? videoCodec;
  final String? audioCodec;
  final double? videoBitsPerSecond;
  final double? audioBitsPerSecond;
  final int? audioSampleRateHz;
  final int? audioChannels;
  final String? hardwareDecoder;
  final double? inputBytesPerSecond;
}

/// 播放内核可选的诊断读取能力。
abstract interface class PlaybackDiagnosticsReader {
  Future<PlaybackDiagnostics?> readDiagnostics();
}
