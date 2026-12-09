import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:anime_flow/features/play/domain/danmaku_face_detector.dart';
import 'package:anime_flow/features/play/presentation/widgets/danmaku/danmaku_face_clip.dart';
import 'package:anime_flow/features/play/presentation/widgets/player/video_face_projection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _viewport = Size(200, 200);

DanmakuFaceAnalysisResult _frame(List<DanmakuFaceBox> faces) =>
    DanmakuFaceAnalysisResult(
      width: 400,
      height: 200,
      position: Duration.zero,
      faces: faces,
    );

Future<ByteData> _paintMaskedDanmaku(
  DanmakuFaceAnalysisResult? frame,
  BoxFit fit, {
  Size viewport = _viewport,
}) async {
  final mask = buildDanmakuFaceMask(viewport, fit, frame);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
      Offset.zero & viewport, Paint()..color = const Color(0xFFFFFFFF));
  if (mask != null) {
    canvas.translate(mask.bounds.left, mask.bounds.top);
    canvas.drawRect(
      Offset.zero & mask.bounds.size,
      Paint()
        ..shader = mask.shader
        ..blendMode = BlendMode.dstOut,
    );
  }
  final picture = recorder.endRecording();
  try {
    final image =
        await picture.toImage(viewport.width.toInt(), viewport.height.toInt());
    try {
      return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
    mask?.shader.dispose();
  }
}

int _alpha(ByteData data, int x, int y, {int width = 200}) =>
    data.getUint8((y * width + x) * 4 + 3);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps the same face through contain, cover and fill', () {
    final frame = _frame(const [DanmakuFaceBox(0.25, 0.25, 0.5, 0.75, 1)]);
    for (final (fit, expected) in const [
      (BoxFit.contain, Rect.fromLTRB(50, 75, 100, 125)),
      (BoxFit.cover, Rect.fromLTRB(0, 50, 100, 150)),
      (BoxFit.fill, Rect.fromLTRB(50, 50, 100, 150)),
    ]) {
      expect(projectVideoFaces(frame, fit, _viewport)?.faces.single, expected);
    }
  });

  test('keeps both face centers and their overlap fully masked', () async {
    final result = await _paintMaskedDanmaku(
      _frame(const [
        DanmakuFaceBox(0.1, 0.3, 0.5, 0.7, 1),
        DanmakuFaceBox(0.4, 0.3, 0.8, 0.7, 1),
      ]),
      BoxFit.fill,
    );
    expect(_alpha(result, 60, 100), 0);
    expect(_alpha(result, 90, 100), 0);
    expect(_alpha(result, 120, 100), 0);
    expect(_alpha(result, 20, 50), 255);
  });

  test('fades at the same rate across the original ellipse boundary', () async {
    final result = await _paintMaskedDanmaku(
      _frame(const [DanmakuFaceBox(0.3, 0.3, 0.7, 0.7, 1)]),
      BoxFit.fill,
    );
    expect(_alpha(result, 136, 100), 0);
    expect(_alpha(result, 140, 100), inExclusiveRange(0, 255));
    expect(_alpha(result, 145, 100), greaterThan(_alpha(result, 140, 100)));
    expect(
      _alpha(result, 149, 100),
      closeTo((_alpha(result, 145, 100) + _alpha(result, 153, 100)) / 2, 3),
    );
    expect(_alpha(result, 154, 100), inExclusiveRange(128, 255));
    expect(_alpha(result, 159, 100), 255);
  });

  test('keeps a large mask aligned when the texture is downscaled', () async {
    const viewport = Size(1000, 400);
    final result = await _paintMaskedDanmaku(
      _frame(const [DanmakuFaceBox(0.2, 0.25, 0.8, 0.75, 1)]),
      BoxFit.fill,
      viewport: viewport,
    );
    expect(_alpha(result, 780, 200, width: 1000), 0);
    expect(_alpha(result, 825, 200, width: 1000), inExclusiveRange(0, 255));
    expect(_alpha(result, 865, 200, width: 1000), inExclusiveRange(128, 160));
    expect(_alpha(result, 940, 200, width: 1000), 255);
  });

  test('keeps black bars visible and restores opacity after clearing',
      () async {
    final result = await _paintMaskedDanmaku(
      _frame(const [DanmakuFaceBox(0.4, 0, 0.6, 0.3, 1)]),
      BoxFit.contain,
    );
    expect(_alpha(result, 100, 49), 255);
    expect(_alpha(result, 100, 51), 0);
    final cleared = await _paintMaskedDanmaku(null, BoxFit.contain);
    expect(_alpha(cleared, 100, 51), 255);
  });
}
