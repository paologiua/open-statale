import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_motion.dart';

/// A circular progress ring that fills up to [value] (0–1) with a short
/// animation, with [center] in the middle. Announces [semanticLabel].
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.semanticLabel,
    this.center,
    this.size = 96,
    this.stroke = 10,
    this.color,
    this.trackColor,
  });

  final double value;
  final String semanticLabel;
  final Widget? center;
  final double size;
  final double stroke;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: target),
          duration: AppMotion.reduced(context)
              ? Duration.zero
              : const Duration(milliseconds: 900),
          curve: AppMotion.enter,
          builder: (context, progress, child) => CustomPaint(
            painter: _RingPainter(
              progress: progress,
              stroke: stroke,
              color: color ?? colors.accent,
              track: trackColor ?? colors.muted,
            ),
            child: child,
          ),
          child: Center(
            child: ExcludeSemantics(child: center ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.stroke,
    required this.color,
    required this.track,
  });

  final double progress;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}
