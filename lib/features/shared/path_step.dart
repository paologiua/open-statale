import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/timetable/course_icon.dart';

/// The line between two steps: solid where the student has been, dashed
/// where they still have to go.
enum PathLine { done, toDo }

/// Grey enough to be seen, not to be read.
Color _faint(BuildContext context) => Color.lerp(
  context.colors.background,
  context.colors.mutedForeground,
  0.36,
)!;

/// A step of a path, such as the one to the degree or the exams over time,
/// with the lines to the ones [above] and [below], through the middle of the
/// tile that opens the row.
class PathStep extends StatelessWidget {
  const PathStep({
    super.key,
    this.above,
    this.below,
    this.wide = false,
    required this.child,
  });

  final PathLine? above;
  final PathLine? below;

  /// Whether the [child] is a box as wide as the page, not a row with a tile.
  final bool wide;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gap = below == null ? 0.0 : AppSpacing.lg;
    return CustomPaint(
      painter: _Lines(
        above: above,
        below: below,
        gap: gap,
        wide: wide,
        done: Color.lerp(
          context.colors.background,
          context.colors.primary,
          0.4,
        )!,
        toDo: _faint(context),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: child,
      ),
    );
  }
}

class _Lines extends CustomPainter {
  const _Lines({
    required this.above,
    required this.below,
    required this.gap,
    required this.wide,
    required this.done,
    required this.toDo,
  });

  final PathLine? above;
  final PathLine? below;
  final double gap;
  final bool wide;
  final Color done;
  final Color toDo;

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height - gap;
    // With a long name the row is taller than its tile; a folded row is
    // shorter, and the lines touch it.
    final half = (wide ? height : math.min(ValueTile.size, height)) / 2;
    _line(canvas, above, 0, height / 2 - half);
    _line(canvas, below, height / 2 + half, size.height);
  }

  void _line(Canvas canvas, PathLine? line, double from, double to) {
    if (line == null || to <= from) return;
    const x = ValueTile.size / 2;
    final paint = Paint()
      ..color = line == PathLine.done ? done : toDo
      ..strokeWidth = 2;
    if (line == PathLine.done) {
      canvas.drawLine(Offset(x, from), Offset(x, to), paint);
      return;
    }
    for (var y = from; y < to; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 5, to)), paint);
    }
  }

  @override
  bool shouldRepaint(_Lines old) =>
      old.above != above ||
      old.below != below ||
      old.gap != gap ||
      old.wide != wide ||
      old.done != done ||
      old.toDo != toDo;
}

/// Exams to come folded on the line: a short stroke across it, where their
/// tiles would be.
class PathTick extends StatelessWidget {
  const PathTick({super.key, required this.semanticLabel});

  /// As tall as the stroke, so that the line reaches it.
  static const double height = 2;
  static const double width = 24;

  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: true,
    // Under the line, wherever the row is as wide as the page.
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: ValueTile.size,
        height: height,
        child: Center(
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Color.lerp(
                context.colors.background,
                context.colors.mutedForeground,
                0.78,
              ),
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Where the grade of a [course] will be: its icon, in a dashed outline. In
/// the brand colour and with a whole outline when it is [open] to registration.
class EmptyGradeTile extends StatelessWidget {
  const EmptyGradeTile({super.key, required this.course, this.open = false});

  final String course;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = open ? colors.primary : colors.mutedForeground;
    return CustomPaint(
      painter: AppOutline(
        color: open ? colors.primary : _faint(context),
        dashed: !open,
      ),
      child: SizedBox.square(
        dimension: ValueTile.size,
        child: Center(
          child: AppDuotoneGlyph(
            courseIcon(course),
            tint: AppTint(background: colors.muted, foreground: ink),
            size: 28,
            color: ink,
          ),
        ),
      ),
    );
  }
}
