import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// One point of a [TrendChart].
class TrendPoint {
  const TrendPoint({
    required this.x,
    required this.value,
    required this.description,
    this.mark,
  });

  /// Position along the axis, in any unit; points go in increasing order.
  final double x;
  final double value;

  /// A value shown as a grey dot next to the line, on the same axis.
  final double? mark;

  /// What screen readers say when the point is selected.
  final String description;
}

/// A line of values over time. Tapping or dragging along it selects the
/// nearest point: the page shows its details, so nothing hides under the
/// finger.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.points,
    required this.selected,
    required this.onSelect,
    required this.ticks,
    required this.startLabel,
    required this.endLabel,
    required this.semanticLabel,
    this.max,
    this.reference,
    this.referenceLabel = '',
    this.stepped = false,
    this.height = 168,
  }) : assert(points.length > 0),
       assert(ticks.length > 1);

  final List<TrendPoint> points;

  /// Index of the highlighted point.
  final int selected;
  final ValueChanged<int> onSelect;

  /// Values of the gridlines, in increasing order. The first one is the
  /// bottom of the chart.
  final List<double> ticks;

  /// Top of the chart, the last tick by default.
  final double? max;

  /// Labels under the first and the last point.
  final String startLabel;
  final String endLabel;
  final String semanticLabel;

  /// A target, drawn as a dashed line with [referenceLabel] on it.
  final double? reference;
  final String referenceLabel;

  /// Whether the value holds until the next point, as totals do, instead of
  /// moving towards it. The area below is filled.
  final bool stepped;

  /// Height of the plot, without the labels below.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = AppTypography.caption.copyWith(
      color: colors.mutedForeground,
    );
    TextPainter label(String text) => TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();

    final tickLabels = [for (final tick in ticks) label('${tick.round()}')];
    final gutter =
        tickLabels.map((t) => t.width).reduce(math.max) + AppSpacing.sm;
    final lineHeight = tickLabels.first.height;

    final index = selected.clamp(0, points.length - 1);
    final hasNext = index < points.length - 1;
    return Semantics(
      container: true,
      slider: true,
      label: semanticLabel,
      value: points[index].description,
      increasedValue: hasNext ? points[index + 1].description : null,
      decreasedValue: index > 0 ? points[index - 1].description : null,
      onIncrease: hasNext ? () => onSelect(index + 1) : null,
      onDecrease: index > 0 ? () => onSelect(index - 1) : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final plot = Rect.fromLTRB(
            gutter,
            lineHeight / 2,
            constraints.maxWidth - _inset,
            lineHeight / 2 + height,
          );
          final xs = _positions(plot);
          void select(Offset position) {
            var nearest = 0;
            for (final (i, x) in xs.indexed) {
              if ((x - position.dx).abs() < (xs[nearest] - position.dx).abs()) {
                nearest = i;
              }
            }
            if (nearest != selected) onSelect(nearest);
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (details) => select(details.localPosition),
            onHorizontalDragStart: (details) => select(details.localPosition),
            onHorizontalDragUpdate: (details) => select(details.localPosition),
            child: CustomPaint(
              size: Size(
                constraints.maxWidth,
                plot.bottom + AppSpacing.sm + lineHeight,
              ),
              painter: _TrendPainter(
                chart: this,
                index: index,
                colors: colors,
                plot: plot,
                xs: xs,
                tickLabels: tickLabels,
                start: label(startLabel),
                end: label(endLabel),
                reference: label(referenceLabel),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Keeps the dots at the ends inside the chart.
  static const double _inset = 8;

  List<double> _positions(Rect plot) {
    final first = points.first.x;
    final span = points.last.x - first;
    final left = plot.left + _inset;
    return [
      for (final point in points)
        span <= 0
            ? plot.center.dx
            : left + (point.x - first) / span * (plot.right - left),
    ];
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.chart,
    required this.index,
    required this.colors,
    required this.plot,
    required this.xs,
    required this.tickLabels,
    required this.start,
    required this.end,
    required this.reference,
  });

  final TrendChart chart;
  final int index;
  final AppColors colors;
  final Rect plot;
  final List<double> xs;
  final List<TextPainter> tickLabels;
  final TextPainter start;
  final TextPainter end;
  final TextPainter reference;

  double _y(double value) {
    final min = chart.ticks.first;
    final max = chart.max ?? chart.ticks.last;
    return plot.bottom - (value - min) / (max - min) * plot.height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final points = chart.points;
    final hairline = Paint()
      ..color = colors.border
      ..strokeWidth = 1;

    for (final (i, tick) in chart.ticks.indexed) {
      final y = _y(tick);
      canvas.drawLine(Offset(plot.left, y), Offset(size.width, y), hairline);
      final text = tickLabels[i];
      text.paint(
        canvas,
        Offset(plot.left - AppSpacing.sm - text.width, y - text.height / 2),
      );
    }

    final labelsTop = plot.bottom + AppSpacing.sm;
    if (points.length == 1) {
      start.paint(canvas, Offset(xs.first - start.width / 2, labelsTop));
    } else {
      start.paint(canvas, Offset(plot.left, labelsTop));
      end.paint(canvas, Offset(size.width - end.width, labelsTop));
    }

    if (chart.reference case final value?) {
      final y = _y(value);
      final dash = Paint()
        ..color = colors.mutedForeground
        ..strokeWidth = 1.5;
      for (var x = plot.left; x < size.width; x += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 6, size.width), y),
          dash,
        );
      }
      reference.paint(canvas, Offset(plot.left, y - reference.height - 2));
    }

    canvas.drawLine(
      Offset(xs[index], plot.top),
      Offset(xs[index], plot.bottom),
      Paint()
        ..color = colors.mutedForeground.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );

    final line = Path()..moveTo(xs.first, _y(points.first.value));
    for (var i = 1; i < points.length; i++) {
      if (chart.stepped) line.lineTo(xs[i], _y(points[i - 1].value));
      line.lineTo(xs[i], _y(points[i].value));
    }
    if (chart.stepped && points.length > 1) {
      canvas.drawPath(
        Path.from(line)
          ..lineTo(xs.last, plot.bottom)
          ..lineTo(xs.first, plot.bottom)
          ..close(),
        Paint()..color = colors.primary.withValues(alpha: 0.1),
      );
    }

    for (final (i, point) in points.indexed) {
      if (point.mark case final mark?) {
        _dot(canvas, Offset(xs[i], _y(mark)), 4, colors.mutedForeground);
      }
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = colors.primary,
    );
    _dot(canvas, Offset(xs[index], _y(points[index].value)), 5, colors.primary);
  }

  /// A dot with a ring of the card's colour, to stand out from the line.
  void _dot(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius + 2, Paint()..color = colors.card);
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => true;
}
