import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/shared/formatters.dart';

/// The average along the credits: a line up to today, then a dashed one for
/// each [ForecastPath] to the end of the study plan.
class AverageForecastChart extends StatelessWidget {
  const AverageForecastChart({
    super.key,
    required this.forecast,
    required this.colorOf,
  });

  final AverageForecast forecast;
  final Color Function(ForecastPath) colorOf;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label:
          'Grafico della media: oggi '
          '${formatAverage(forecast.history.last.average)}',
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(
          builder: (context) => CustomPaint(
            size: const Size(double.infinity, 200),
            painter: _Painter(
              forecast: forecast,
              pathColors: [for (final p in forecast.paths) colorOf(p)],
              line: colors.primary,
              fan: colors.primarySoft,
              grid: colors.border,
              surface: colors.background,
              strong: colors.foreground,
              muted: colors.mutedForeground,
              scaler: MediaQuery.textScalerOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter({
    required this.forecast,
    required this.pathColors,
    required this.line,
    required this.fan,
    required this.grid,
    required this.surface,
    required this.strong,
    required this.muted,
    required this.scaler,
  });

  final AverageForecast forecast;
  final List<Color> pathColors;
  final Color line;
  final Color fan;
  final Color grid;
  final Color surface;
  final Color strong;
  final Color muted;
  final TextScaler scaler;

  TextPainter _text(String text, Color color, {bool bold = false}) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: (bold ? AppTypography.label : AppTypography.caption).copyWith(
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final paths = forecast.paths;
    final history = forecast.history;
    final today = history.last;
    final lowest = [
      for (final p in history) p.average,
      for (final p in paths) p.average,
    ].reduce(math.min);
    // Not from zero: grades go from 18 to 30.
    final low = lowest >= 22 ? (lowest / 2).floor() * 2 : 18;
    final step = lowest >= 22 ? 2 : 4;
    const high = 30;
    final from = math.min(low, high - step);

    final names = [
      for (final p in paths) _text('Tutti ${p.grade}', strong, bold: true),
    ];
    final ticks = {
      for (var v = from; v <= high; v += step) v: _text('$v', muted),
    };
    final left = ticks.values.map((t) => t.width).reduce(math.max) + 8;
    final right = names.isEmpty
        ? 8.0
        : names.map((t) => t.width).reduce(math.max) + 12;
    final bottomLabel = ticks.values.first.height + 8;
    final plot = Rect.fromLTRB(
      left,
      ticks.values.first.height / 2,
      size.width - right,
      size.height - bottomLabel,
    );
    final end = today.cfu + forecast.missing;
    double x(double cfu) => plot.left + plot.width * cfu / end;
    double y(double average) =>
        plot.bottom -
        plot.height * ((average - from) / (high - from)).clamp(0.0, 1.0);
    Offset at(AveragePoint p) => Offset(x(p.cfu), y(p.average));

    final thin = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final MapEntry(key: value, value: label) in ticks.entries) {
      final dy = y(value.toDouble());
      canvas.drawLine(Offset(plot.left, dy), Offset(plot.right, dy), thin);
      label.paint(canvas, Offset(0, dy - label.height / 2));
    }

    if (paths.isNotEmpty) {
      final area = Path()
        ..addPolygon([
          for (final p in paths.first.points) at(p),
          for (final p in paths.last.points.reversed) at(p),
        ], true);
      canvas.drawPath(area, Paint()..color = fan.withValues(alpha: 0.6));
      canvas.drawLine(
        Offset(x(today.cfu), plot.top),
        Offset(x(today.cfu), plot.bottom),
        Paint()
          ..color = muted.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void dot(Offset center, double radius, Color color) {
      canvas
        ..drawCircle(center, radius + 2, Paint()..color = surface)
        ..drawCircle(center, radius, Paint()..color = color);
    }

    // The best is drawn last, on top.
    for (var i = paths.length - 1; i >= 0; i--) {
      final curve = Path()
        ..addPolygon([for (final p in paths[i].points) at(p)], false);
      for (final metric in curve.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 7) {
          canvas.drawPath(
            metric.extractPath(d, math.min(d + 2, metric.length)),
            stroke(pathColors[i], 2.5),
          );
        }
      }
    }
    canvas.drawPath(
      Path()..addPolygon([for (final p in history) at(p)], false),
      stroke(line, 3),
    );
    for (var i = paths.length - 1; i >= 0; i--) {
      dot(at(paths[i].points.last), 4, pathColors[i]);
    }
    dot(at(today), 5, line);

    // The names keep apart where the lines end close.
    var free = double.negativeInfinity;
    for (final (i, name) in names.indexed) {
      final wanted = at(paths[i].points.last).dy - name.height / 2;
      final top = math.max(wanted, free);
      name.paint(canvas, Offset(plot.right + 10, top));
      free = top + name.height;
    }

    // Today, then the end of the exams where there is room.
    final now = _text(
      '${paths.isEmpty ? '' : 'Oggi, '}${formatCfu(today.cfu)} CFU',
      strong,
      bold: true,
    );
    final axisTop = plot.bottom + 8;
    final nowLeft = math.max(
      plot.left,
      math.min(x(today.cfu) - now.width / 2, size.width - now.width),
    );
    now.paint(canvas, Offset(nowLeft, axisTop));
    if (paths.isNotEmpty) {
      final last = _text('Fine esami', muted);
      final edge = size.width - last.width;
      final free = nowLeft + now.width + 8;
      // Under the end of the lines, or pushed aside by today.
      final lastLeft = math.max(
        math.min(plot.right - last.width / 2, edge),
        free,
      );
      // On the same baseline as today.
      double baseline(TextPainter text) =>
          text.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      final top = axisTop + baseline(now) - baseline(last);
      if (lastLeft <= edge) last.paint(canvas, Offset(lastLeft, top));
    }
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.forecast != forecast ||
      old.line != line ||
      old.surface != surface ||
      old.scaler != scaler;
}
