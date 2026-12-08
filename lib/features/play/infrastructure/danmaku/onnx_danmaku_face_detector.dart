import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show RootIsolateToken;

import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart'
    show BackgroundIsolateBinaryMessenger, rootBundle;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Runs the pinned DeepGHS detector on one background isolate per session.
final class OnnxDanmakuFaceDetector implements DanmakuFaceDetector {
  OnnxDanmakuFaceDetector._(
      this._isolate, this._port, this._replies, this._requests);

  final Isolate _isolate;
  final ReceivePort _port;
  final StreamIterator<Object?> _replies;
  final SendPort _requests;
  Future<List<DanmakuFaceBox>>? _pending;
  Future<void>? _disposal;

  static Future<OnnxDanmakuFaceDetector> openBundled() async {
    if (Platform.isAndroid) {
      // ORT opens a file path. The bundled asset lives inside the APK.
      final data = await rootBundle.load(_modelAsset);
      final cache = await getTemporaryDirectory();
      final directory = await cache.createTemp('anime-face-');
      final model = File(p.join(directory.path, p.basename(_modelAsset)));
      try {
        await model.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        return await open(model.path);
      } finally {
        try {
          if (await model.exists()) await model.delete();
          await directory.delete();
        } on FileSystemException {
          // Cache eviction may have removed the temporary files already.
        }
      }
    }
    // The Windows runner installs its Flutter assets beside the executable.
    final modelPath = p.join(
      p.dirname(Platform.resolvedExecutable),
      'data',
      'flutter_assets',
      _modelAsset,
    );
    return open(modelPath);
  }

  /// Opens a local model compatible with this detector's input and output.
  static Future<OnnxDanmakuFaceDetector> open(
    String modelPath, {
    String expectedSha256 = _modelSha256,
  }) async {
    final rootToken = RootIsolateToken.instance;
    if (rootToken == null) {
      throw StateError('Face detection must be opened on the root isolate');
    }
    final port = ReceivePort();
    final replies = StreamIterator<Object?>(port);
    Isolate? worker;
    try {
      worker = await Isolate.spawn(
          _worker, (port.sendPort, modelPath, expectedSha256, rootToken),
          onExit: port.sendPort, onError: port.sendPort);
      final requests = await _receive<SendPort>(replies);
      return OnnxDanmakuFaceDetector._(worker, port, replies, requests);
    } catch (_) {
      worker?.kill();
      await replies.cancel();
      port.close();
      rethrow;
    }
  }

  @override
  Future<List<DanmakuFaceBox>> detect(VideoAnalysisFrame frame) async {
    if (_disposal != null) throw StateError('Face detector is disposed');
    if (_pending != null) throw StateError('Face detector is busy');
    _requests.send((
      TransferableTypedData.fromList([frame.bytes]),
      frame.format,
      frame.width,
      frame.height
    ));
    final result = _pending = _receive<List<DanmakuFaceBox>>(_replies);
    try {
      return await result;
    } finally {
      _pending = null;
    }
  }

  @override
  Future<void> dispose() => _disposal ??= _close();

  Future<void> _close() async {
    try {
      await _pending?.then<void>((_) {}, onError: (Object _) {});
      _requests.send(null);
      await _replies.moveNext();
    } finally {
      _isolate.kill();
      await _replies.cancel();
      _port.close();
    }
  }

  static Future<T> _receive<T>(StreamIterator<Object?> replies) async {
    if (await replies.moveNext()) {
      final message = replies.current;
      if (message is T) return message;
      if (message == null) await replies.cancel();
      throw StateError('Face detector worker failed: $message');
    }
    throw StateError('Face detector worker exited');
  }
}

const _modelAsset = 'assets/models/deepghs-face-detect-v1.4-n.onnx';
const _modelSha256 = 'fd860b650a4377046842c3cd80d01b0b408bdfbdb4acee5759630f82c6ef04a9';
const _inputSize = 640;
const _candidates = 8400;
const _confidence = 0.25;
const _nmsIou = 0.7;

Future<void> _worker(
    (SendPort, String, String, RootIsolateToken) startup) async {
  final (reply, modelPath, expectedSha256, rootToken) = startup;
  BackgroundIsolateBinaryMessenger.ensureInitialized(rootToken);
  final digest = await sha256.bind(File(modelPath).openRead()).first;
  if (digest.toString() != expectedSha256) {
    throw StateError('Unexpected SHA-256 for the anime face model');
  }

  final session = await OnnxRuntime().createSession(
    File(modelPath).absolute.path,
    options: OrtSessionOptions(
      providers: const [OrtProvider.CPU],
      sessionConfigs: const {'session.intra_op.allow_spinning': '0'},
    ),
  );
  final mailbox = ReceivePort();
  try {
    reply.send(mailbox.sendPort);
    await for (final message in mailbox) {
      if (message == null) break;
      try {
        final (data, format, width, height) = message as (
          TransferableTypedData,
          VideoAnalysisPixelFormat,
          int,
          int
        );
        final bytes = data.materialize().asUint8List();
        reply.send(await _detect(session, bytes, format, width, height));
      } catch (error) {
        reply.send(error.toString());
      }
    }
  } finally {
    mailbox.close();
    await session.close();
    // The background binary messenger can keep the isolate alive after close.
    reply.send(null);
  }
}

Future<List<DanmakuFaceBox>> _detect(OrtSession session, Uint8List bytes,
    VideoAnalysisPixelFormat format, int width, int height) async {
  if (format == VideoAnalysisPixelFormat.png) {
    final decoded = image.decodePng(bytes);
    if (decoded == null || decoded.width != width || decoded.height != height) {
      throw const FormatException('Invalid analysis PNG');
    }
    bytes = decoded.getBytes(order: image.ChannelOrder.bgra);
  }
  final values = _resizeBgrx(bytes, width, height);

  final input =
      await OrtValue.fromList(values, const [1, 3, _inputSize, _inputSize]);
  try {
    final outputs = await session.run({'images': input});
    try {
      final output = outputs['output0'];
      if (output == null ||
          output.dataType != OrtDataType.float32 ||
          output.shape.join(',') != '1,5,$_candidates') {
        throw StateError('Unexpected anime face model output');
      }
      return _decode((await output.asFlattenedList()).cast<double>());
    } finally {
      await Future.wait(outputs.values.map((tensor) => tensor.dispose()));
    }
  } finally {
    await input.dispose();
  }
}

Float32List _resizeBgrx(Uint8List bytes, int width, int height) {
  if (width <= 0 || height <= 0 || bytes.length != width * height * 4) {
    throw const FormatException('Invalid analysis pixel layout');
  }
  const plane = _inputSize * _inputSize;
  final values = Float32List(3 * plane);
  final column = List.generate(_inputSize, (x) => _sourceSample(x, width));
  for (var y = 0; y < _inputSize; y++) {
    final (firstRow, nextRow, wy) = _sourceSample(y, height);
    final rowA = firstRow * width * 4;
    final rowB = nextRow * width * 4;
    for (var x = 0; x < _inputSize; x++) {
      final (firstColumn, nextColumn, wx) = column[x];
      final colA = firstColumn * 4;
      final colB = nextColumn * 4;
      for (var channel = 0; channel < 3; channel++) {
        final bgr = 2 - channel;
        final a = bytes[rowA + colA + bgr];
        final b = bytes[rowA + colB + bgr];
        final c = bytes[rowB + colA + bgr];
        final d = bytes[rowB + colB + bgr];
        final top = a + (b - a) * wx;
        final bottom = c + (d - c) * wx;
        values[channel * plane + y * _inputSize + x] =
            (top + (bottom - top) * wy) / 255.0;
      }
    }
  }
  return values;
}

(int, int, double) _sourceSample(int index, int size) {
  final coordinate =
      ((index + 0.5) * size / _inputSize - 0.5).clamp(0.0, size - 1.0);
  final lower = coordinate.floor();
  return (lower, math.min(lower + 1, size - 1), coordinate - lower);
}

List<DanmakuFaceBox> _decode(List<double> output) {
  final candidates = <DanmakuFaceBox>[];
  for (var i = 0; i < _candidates; i++) {
    final score = output[4 * _candidates + i];
    if (score <= _confidence) continue;
    final x = output[i];
    final y = output[_candidates + i];
    final halfWidth = output[2 * _candidates + i] / 2;
    final halfHeight = output[3 * _candidates + i] / 2;
    candidates.add(DanmakuFaceBox(
        x - halfWidth, y - halfHeight, x + halfWidth, y + halfHeight, score));
  }

  candidates.sort((a, b) => b.score.compareTo(a.score));
  final selected = <DanmakuFaceBox>[];
  for (final candidate in candidates) {
    if (!selected.any((box) => _overlap(box, candidate) > _nmsIou)) {
      selected.add(candidate);
    }
  }
  double normalize(double coordinate) => (coordinate / _inputSize).clamp(0, 1);
  return [
    for (final box in selected)
      DanmakuFaceBox(normalize(box.left), normalize(box.top),
          normalize(box.right), normalize(box.bottom), box.score),
  ];
}

double _overlap(DanmakuFaceBox a, DanmakuFaceBox b) {
  double area(DanmakuFaceBox box) =>
      (box.right - box.left + 1) * (box.bottom - box.top + 1);
  final width =
      math.max(0, math.min(a.right, b.right) - math.max(a.left, b.left) + 1);
  final height =
      math.max(0, math.min(a.bottom, b.bottom) - math.max(a.top, b.top) + 1);
  final intersection = width * height;
  return intersection / (area(a) + area(b) - intersection);
}
