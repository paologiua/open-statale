import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';

const _size = Size(35, 24);
const _tilt = 8 * math.pi / 180;

/// The ticket of the fees in miniature, a little turned. Decorative.
class MiniTicket extends StatelessWidget {
  const MiniTicket({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 38,
      child: Center(
        child: Transform.rotate(
          angle: -_tilt,
          child: CustomPaint(
            size: _size,
            painter: _TicketPainter(context.colors.sun),
          ),
        ),
      ),
    ),
  );
}

/// The sheet of a result in miniature, a little turned. With [behind] another
/// one of that tint shows below it. Decorative.
class MiniSheet extends StatelessWidget {
  const MiniSheet({super.key, required this.tint, this.behind});

  final AppTint tint;
  final AppTint? behind;

  @override
  Widget build(BuildContext context) {
    final under = behind;
    Widget sheet(AppTint tint, double angle, {Color? edge}) => Transform.rotate(
      angle: angle,
      child: CustomPaint(
        size: _size,
        painter: _SheetPainter(tint, edge: edge),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: under == null ? 38 : 52,
        height: 38,
        child: under == null
            ? Center(child: sheet(tint, -_tilt))
            : Stack(
                children: [
                  Positioned(left: 13.5, top: 4, child: sheet(under, _tilt)),
                  Positioned(
                    left: 2.5,
                    top: 10,
                    child: sheet(tint, -_tilt, edge: context.colors.background),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Two lines of writing.
void _write(Canvas canvas, Color color) {
  final words = Paint()
    ..color = color
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.9;
  canvas
    ..drawLine(const Offset(6.4, 8.8), const Offset(17.6, 8.8), words)
    ..drawLine(const Offset(6.4, 15.2), const Offset(13.6, 15.2), words);
}

class _TicketPainter extends CustomPainter {
  const _TicketPainter(this.tint);

  final AppTint tint;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width - 10.5;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(5)),
        ),
        Path()
          ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 2.4))
          ..addOval(
            Rect.fromCircle(center: Offset(x, size.height), radius: 2.4),
          ),
      ),
      Paint()..color = tint.background,
    );
    final dash = Paint()
      ..color = tint.foreground
      ..strokeWidth = 1.1;
    for (var y = 4.4; y < size.height - 4; y += 4) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 2), dash);
    }
    _write(canvas, tint.foreground);
  }

  @override
  bool shouldRepaint(_TicketPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground;
}

class _SheetPainter extends CustomPainter {
  const _SheetPainter(this.tint, {this.edge});

  final AppTint tint;

  /// Around it, to part it from the sheet below.
  final Color? edge;

  static const _fold = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    const round = Radius.circular(5);
    final w = size.width;
    final h = size.height;
    final sheet = Path()
      ..moveTo(5, 0)
      ..lineTo(w - _fold, 0)
      ..lineTo(w, _fold)
      ..lineTo(w, h - 5)
      ..arcToPoint(Offset(w - 5, h), radius: round)
      ..lineTo(5, h)
      ..arcToPoint(Offset(0, h - 5), radius: round)
      ..lineTo(0, 5)
      ..arcToPoint(const Offset(5, 0), radius: round)
      ..close();
    if (edge case final edge?) {
      canvas.drawPath(
        sheet,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    canvas
      ..drawPath(sheet, Paint()..color = tint.background)
      ..drawPath(
        Path()
          ..moveTo(w - _fold, 0)
          ..lineTo(w, _fold)
          ..lineTo(w - _fold + 3, _fold)
          ..arcToPoint(
            Offset(w - _fold, _fold - 3),
            radius: const Radius.circular(3),
          )
          ..close(),
        Paint()..color = Color.lerp(tint.background, tint.foreground, 0.35)!,
      );
    _write(canvas, tint.foreground);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground ||
      old.edge != edge;
}
