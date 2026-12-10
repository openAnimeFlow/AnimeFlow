import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/domain/player/video_analysis_frame.dart';
import 'package:flutter_litert/flutter_litert.dart';

/// Runs the pinned DeepGHS detector on one background isolate per session.
final class LiteRtDanmakuFaceDetector implements DanmakuFaceDetector {
  LiteRtDanmakuFaceDetector._(
      this._isolate, this._port, this._replies, this._requests);

  final Isolate _isolate;
  final ReceivePort _port;
  final StreamIterator<Object?> _replies;
  final SendPort _requests;
  Future<List<DanmakuFaceBox>>? _pending;
  Future<void>? _disposal;

  /// Opens the installed model file directly in the inference isolate.
  static Future<LiteRtDanmakuFaceDetector> open(String modelPath) async {
    final port = ReceivePort();
    final replies = StreamIterator<Object?>(port);
    Isolate? worker;
    try {
      worker = await Isolate.spawn(
        _worker,
        (port.sendPort, modelPath),
        onExit: port.sendPort,
        onError: port.sendPort,
        debugName: 'Anime face detection',
      );
      final requests = await _receive<SendPort>(replies);
      return LiteRtDanmakuFaceDetector._(worker, port, replies, requests);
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

const _inputSize = 640;
const _candidates = 8400;
const _confidence = 0.25;
const _nmsIou = 0.7;

Future<void> _worker((SendPort, String) startup) async {
  final (reply, modelPath) = startup;
  CompiledModel? model = _openModel(modelPath);
  final mailbox = ReceivePort();
  try {
    final input = Float32List(_inputSize * _inputSize * 3);
    reply.send(mailbox.sendPort);
    await for (final message in mailbox) {
      if (message == null) break;
      try {
        final (data, width, height) =
            message as (TransferableTypedData, int, int);
        final bytes = data.materialize().asUint8List();
        _writeRgbInput(input, bytes, width, height);

        final current = model!;
        List<Float32List> outputs;
        try {
          outputs = current.run([input]);
        } on StateError {
          if (!current.accelerators.contains(Accelerator.gpu)) rethrow;
          model = null;
          current.close();
          model = _openModel(
            modelPath,
            config: const CompiledModelConfig.cpu(),
          );
          outputs = model.run([input]);
        }
        if (outputs.length != 1 || outputs.single.length != 5 * _candidates) {
          throw const FormatException(
              'Unexpected anime detection model output');
        }
        reply.send(_decode(outputs.single));
      } catch (error) {
        reply.send(error.toString());
        if (model == null) break;
      }
    }
  } finally {
    mailbox.close();
    model?.close();
  }
}

CompiledModel _openModel(String path, {CompiledModelConfig? config}) {
  final model = config == null
      ? CompiledModel.fromFileWithConfig(path)
      : CompiledModel.fromFileWithConfig(path, config: config);
  final inputs = model.inputByteSizes;
  final outputs = model.outputByteSizes;
  if (inputs.length != 1 ||
      inputs.single !=
          _inputSize * _inputSize * 3 * Float32List.bytesPerElement ||
      outputs.length != 1 ||
      outputs.single != 5 * _candidates * Float32List.bytesPerElement) {
    model.close();
    throw const FormatException('Unexpected anime detection model tensors');
  }
  return model;
}

void _writeRgbInput(Float32List input, Uint8List bytes, int width, int height) {
  if (width <= 0 || height <= 0 || bytes.length != width * height * 4) {
    throw const FormatException('Invalid analysis pixel layout');
  }
  if (width == _inputSize) {
    _writeRgbInputAtNativeWidth(input, bytes, height);
    return;
  }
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
        input[(y * _inputSize + x) * 3 + channel] =
            (top + (bottom - top) * wy) / 255.0;
      }
    }
  }
}

void _writeRgbInputAtNativeWidth(
  Float32List input,
  Uint8List bytes,
  int height,
) {
  const rowStride = _inputSize * 4;
  var output = 0;
  for (var y = 0; y < _inputSize; y++) {
    final (firstRow, nextRow, weight) = _sourceSample(y, height);
    var topPixel = firstRow * rowStride;
    var bottomPixel = nextRow * rowStride;
    final rowEnd = topPixel + rowStride;
    while (topPixel < rowEnd) {
      for (var channel = 2; channel >= 0; channel--) {
        final top = bytes[topPixel + channel];
        final bottom = bytes[bottomPixel + channel];
        input[output++] = (top + (bottom - top) * weight) / 255.0;
      }
      topPixel += 4;
      bottomPixel += 4;
    }
  }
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
