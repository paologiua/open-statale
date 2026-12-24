import 'package:flutter/widgets.dart';

import '../tokens/app_radii.dart';

/// The outline of a tile, 2 wide. Dashed, it is the place of something that
/// isn't there yet.
class AppOutline extends CustomPainter {
  const AppOutline({required this.color, this.dashed = false});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outline = Path()
      ..addRRect(AppRadii.mdAll.toRRect(Offset.zero & size).deflate(1));
    if (!dashed) {
      canvas.drawPath(outline, paint);
      return;
    }
    for (final metric in outline.computeMetrics()) {
      // A whole number of dashes, so that they meet where they start.
      final step = metric.length / (metric.length / 10).round();
      for (var at = 0.0; at < metric.length - 1; at += step) {
        canvas.drawPath(metric.extractPath(at, at + step * 0.6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(AppOutline old) =>
      old.color != color || old.dashed != dashed;
}
