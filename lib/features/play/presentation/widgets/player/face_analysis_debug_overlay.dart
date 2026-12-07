import 'package:anime_flow/features/play/application/danmaku_face_analysis.dart';
import 'package:flutter/widgets.dart';

class FaceAnalysisDebugOverlay extends StatelessWidget {
  const FaceAnalysisDebugOverlay(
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
    if (size.isEmpty) return;
    final sourceSize = Size(result.width.toDouble(), result.height.toDouble());
    final fitted = applyBoxFit(fit, sourceSize, size);
    final source =
        Alignment.center.inscribe(fitted.source, Offset.zero & sourceSize);
    final destination =
        Alignment.center.inscribe(fitted.destination, Offset.zero & size);
    double x(double normalized) =>
        destination.left +
        (normalized * sourceSize.width - source.left) *
            destination.width /
            source.width;
    double y(double normalized) =>
        destination.top +
        (normalized * sourceSize.height - source.top) *
            destination.height /
            source.height;
    final paint = Paint()
      ..color = const Color(0xff55ff90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final face in result.faces) {
      canvas.drawRect(
          Rect.fromLTRB(
              x(face.left), y(face.top), x(face.right), y(face.bottom)),
          paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FaceBoxPainter oldDelegate) =>
      result != oldDelegate.result || fit != oldDelegate.fit;
}
