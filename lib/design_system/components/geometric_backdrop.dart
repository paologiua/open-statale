import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Decorative rings and dots in translucent white, drawn on blue hero
/// surfaces. Purely decorative: hidden from accessibility.
class GeometricBackdrop extends StatelessWidget {
  const GeometricBackdrop({super.key, this.opacity = 1, this.dots = true});

  /// Scales the strength of the decoration.
  final double opacity;

  /// Whether to draw the small dot grid in the top-right corner. Turn it
  /// off when content sits there.
  final bool dots;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _BackdropPainter(opacity, dots),
        size: Size.infinite,
      ),
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.opacity, this.dots);

  final double opacity;
  final bool dots;

  @override
  void paint(Canvas canvas, Size size) {
    Color white(double a) =>
        const Color(0xFFFFFFFF).withValues(alpha: a * opacity);
    final r = math.max(size.width, size.height);

    // Two large concentric rings off the top-right corner.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..color = white(0.07);
    canvas.drawCircle(
      Offset(size.width * 1.02, -size.height * 0.05),
      r * 0.42,
      ring,
    );
    canvas.drawCircle(
      Offset(size.width * 1.02, -size.height * 0.05),
      r * 0.26,
      ring..color = white(0.06),
    );

    // A soft filled circle bottom-left.
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 1.05),
      r * 0.22,
      Paint()..color = white(0.05),
    );

    if (!dots) return;

    // A small grid of dots, top-right.
    final dot = Paint()..color = white(0.22);
    final start = Offset(size.width - 18 - 4 * 12, 18);
    for (var x = 0; x < 5; x++) {
      for (var y = 0; y < 3; y++) {
        canvas.drawCircle(start + Offset(x * 12.0, y * 12.0), 1.6, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.opacity != opacity || old.dots != dots;
}
