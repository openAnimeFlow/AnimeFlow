import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../player/video_face_projection.dart';

class DanmakuFaceClip extends SingleChildRenderObjectWidget {
  const DanmakuFaceClip({
    super.key,
    required this.analysis,
    required this.fit,
    required Widget super.child,
  });

  final DanmakuFaceAnalysis analysis;
  final BoxFit fit;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDanmakuFaceClip(analysis, fit);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderDanmakuFaceClip).update(analysis, fit);
}

class _RenderDanmakuFaceClip extends RenderProxyBox {
  _RenderDanmakuFaceClip(this._analysis, this._fit);

  DanmakuFaceAnalysis _analysis;
  BoxFit _fit;
  StreamSubscription<DanmakuFaceAnalysisResult?>? _subscription;
  (DanmakuFaceAnalysisResult?, BoxFit, Size)? _maskInput;
  ({Rect bounds, ui.ImageShader shader})? _mask;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen();
    markNeedsPaint();
  }

  void _listen() {
    _subscription = _analysis.changes.listen((_) => markNeedsPaint());
  }

  @override
  void detach() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    super.detach();
  }

  void update(DanmakuFaceAnalysis analysis, BoxFit fit) {
    if (_analysis == analysis && _fit == fit) return;
    if (_analysis != analysis) {
      _analysis = analysis;
      unawaited(_subscription?.cancel());
      if (attached) _listen();
    }
    _fit = fit;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    final result = _analysis.latest;
    final input = (result, _fit, size);
    if (_maskInput != input) {
      final mask = buildDanmakuFaceMask(size, _fit, result);
      _mask?.shader.dispose();
      _mask = mask;
      _maskInput = input;
    }

    final mask = _mask;
    if (child == null || mask == null) {
      layer = null;
      super.paint(context, offset);
      return;
    }

    layer ??= ShaderMaskLayer();
    layer!
      ..shader = mask.shader
      ..maskRect = mask.bounds.shift(offset)
      ..blendMode = BlendMode.dstOut;
    context.pushLayer(layer!, super.paint, offset);
  }

  @override
  void dispose() {
    _mask?.shader.dispose();
    super.dispose();
  }
}

/// Composites all faces into one cached alpha mask for the danmaku layer.
({Rect bounds, ui.ImageShader shader})? buildDanmakuFaceMask(
  Size size,
  BoxFit fit,
  DanmakuFaceAnalysisResult? result,
) {
  if (result == null) return null;
  final projection = projectVideoFaces(result, fit, size);
  if (projection == null) return null;

  const ellipseScale = 1.2;
  const featherStart = 0.8;
  const featherEnd = 1.2;
  final videoRect = projection.videoRect.intersect(Offset.zero & size);
  final ovals = <Rect>[];
  Rect? maskBounds;
  for (final face in projection.faces) {
    if (!face.isFinite || face.isEmpty) continue;
    final oval = Rect.fromCenter(
      center: face.center,
      width: face.width * ellipseScale * featherEnd,
      height: face.height * ellipseScale * featherEnd,
    );
    if (!oval.overlaps(videoRect)) continue;
    ovals.add(oval);
    final visible = oval.intersect(videoRect);
    maskBounds = maskBounds?.expandToInclude(visible) ?? visible;
  }
  if (maskBounds == null) return null;

  // Only rasterize the covered region and bound the texture size on large views.
  const maxTextureSide = 512;
  final scale = math.min(1.0, maxTextureSide / maskBounds.longestSide);
  final width = (maskBounds.width * scale).ceil().clamp(1, maxTextureSide);
  final height = (maskBounds.height * scale).ceil().clamp(1, maxTextureSide);
  final scaleX = width / maskBounds.width;
  final scaleY = height / maskBounds.height;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(scaleX, scaleY)
    ..translate(-maskBounds.left, -maskBounds.top);
  final gradient = ui.Gradient.radial(
    Offset.zero,
    1,
    const [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
    const [0, featherStart / featherEnd, 1],
  );
  final paint = Paint()..shader = gradient;
  for (final oval in ovals) {
    canvas.save();
    canvas.translate(oval.center.dx, oval.center.dy);
    canvas.scale(oval.width / 2, oval.height / 2);
    canvas.drawRect(const Rect.fromLTRB(-1, -1, 1, 1), paint);
    canvas.restore();
  }

  final picture = recorder.endRecording();
  try {
    final image = picture.toImageSync(width, height);
    try {
      final transform = Matrix4.diagonal3Values(1 / scaleX, 1 / scaleY, 1);
      final shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        transform.storage,
        filterQuality: FilterQuality.low,
      );
      return (bounds: maskBounds, shader: shader);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
    gradient.dispose();
  }
}
