import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:flutter/widgets.dart';

import 'video_face_projection.dart';

/// 在视频显示区域绘制人脸检测结果的调试矩形框。
///
/// 弹幕避让的椭圆遮罩由 `DanmakuFaceClip` 绘制。
class FaceAnalysisOverlay extends StatelessWidget {
  const FaceAnalysisOverlay(
      {super.key, required this.analysis, required this.fit});

  final DanmakuFaceAnalysis analysis;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: StreamBuilder<DanmakuFaceAnalysisResult?>(
          stream: analysis.changes,
          initialData: analysis.latest,
          builder: (context, snapshot) => CustomPaint(
            painter: switch (snapshot.data) {
              final result? => _FaceBoxPainter(result, fit),
              null => null,
            },
          ),
        ),
      );
}

class _FaceBoxPainter extends CustomPainter {
  const _FaceBoxPainter(this.result, this.fit);

  final DanmakuFaceAnalysisResult result;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    final projection = projectVideoFaces(result, fit, size);
    if (projection == null) return;
    final paint = Paint()
      ..color = const Color(0xff55ff90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.save();
    canvas.clipRect(projection.videoRect);
    for (final face in projection.faces) {
      if (!face.isFinite || face.isEmpty) continue;
      canvas.drawRect(face, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FaceBoxPainter oldDelegate) =>
      result != oldDelegate.result || fit != oldDelegate.fit;
}
