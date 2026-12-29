import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';

/// The ticket of the fees in miniature, a little turned. Decorative.
class MiniTicket extends StatelessWidget {
  const MiniTicket({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 38,
      height: 38,
      child: Center(
        child: Transform.rotate(
          angle: -8 * math.pi / 180,
          child: CustomPaint(
            size: const Size(35, 24),
            painter: _TicketPainter(context.colors.sun),
          ),
        ),
      ),
    ),
  );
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
    final words = Paint()
      ..color = tint.foreground
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.9;
    canvas
      ..drawLine(const Offset(6.4, 8.8), const Offset(17.6, 8.8), words)
      ..drawLine(const Offset(6.4, 15.2), const Offset(13.6, 15.2), words);
  }

  @override
  bool shouldRepaint(_TicketPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground;
}
