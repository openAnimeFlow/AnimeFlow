import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:flutter/widgets.dart';

({Rect videoRect, List<Rect> faces})? projectVideoFaces(
  DanmakuFaceAnalysisResult result,
  BoxFit fit,
  Size viewport,
) {
  final frame = Size(result.width.toDouble(), result.height.toDouble());
  if (frame.isEmpty || viewport.isEmpty || !viewport.isFinite) return null;

  final fitted = applyBoxFit(fit, frame, viewport);
  final source = Alignment.center.inscribe(fitted.source, Offset.zero & frame);
  final videoRect =
      Alignment.center.inscribe(fitted.destination, Offset.zero & viewport);
  final scaleX = videoRect.width / source.width;
  final scaleY = videoRect.height / source.height;
  double x(double fraction) =>
      videoRect.left + (fraction * frame.width - source.left) * scaleX;
  double y(double fraction) =>
      videoRect.top + (fraction * frame.height - source.top) * scaleY;

  return (
    videoRect: videoRect,
    faces: [
      for (final face in result.faces)
        Rect.fromLTRB(x(face.left), y(face.top), x(face.right), y(face.bottom)),
    ],
  );
}
