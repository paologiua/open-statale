import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'sheet_card.dart';

/// A ticket lying on its side: the [figure] large, then a line to tear and
/// the stub with the [icon]. As tall as a [SheetCard]. With [StubCard.torn] the
/// stub has come off: what it was for can't be read.
class StubCard extends StatelessWidget {
  const StubCard({
    super.key,
    required this.label,
    required String this.figure,
    required this.icon,
    required this.tint,
    required this.onPress,
    this.line = '',
  }) : title = null;

  const StubCard.torn({
    super.key,
    required this.label,
    required String this.title,
    required this.icon,
    required this.tint,
    required this.onPress,
    this.line = '',
  }) : figure = null;

  final String label;

  /// Short: it shrinks rather than wrap.
  final String? figure;

  /// In place of the [figure] when the ticket is torn.
  final String? title;
  final IconData icon;
  final AppTint tint;
  final VoidCallback onPress;

  /// Left out when empty.
  final String line;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: onPress,
    child: CustomPaint(
      painter: _StubPainter(tint, torn: figure == null),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SheetCard.minHeight),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.caption(label, color: tint.foreground),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: figure == null
                            ? AppText(title!, variant: AppTextVariant.title)
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AppText(
                                  figure!,
                                  variant: AppTextVariant.metricMedium,
                                  maxLines: 1,
                                ),
                              ),
                      ),
                      if (line.isNotEmpty)
                        AppText(
                          line,
                          variant: AppTextVariant.bodySmall,
                          color: tint.foreground,
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: _StubPainter.stub,
                child: Center(
                  child: AppIcon(icon, size: 28, color: tint.foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StubPainter extends CustomPainter {
  const _StubPainter(this.tint, {required this.torn});

  /// The width of the part to tear off.
  static const stub = 72.0;
  static const _notch = 9.0;

  final AppTint tint;
  final bool torn;

  /// How much the stub that came off hangs out at its ends.
  static const _hang = 5.0;

  /// The ticket up to a ragged edge, then the stub, a little turned.
  void _paintTorn(Canvas canvas, Size size) {
    final whole = Path()..addRRect(AppRadii.lgAll.toRRect(Offset.zero & size));
    // The points of the edge, alternately [out] to the right of [x].
    Path left(double x) {
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(x, 0);
      var out = false;
      for (var y = 8.0; y < size.height; y += 12) {
        path.lineTo(x + (out ? 6 : 0), y);
        out = !out;
      }
      return path
        ..lineTo(x, size.height)
        ..lineTo(0, size.height)
        ..close();
    }

    final x = size.width - stub;
    final paint = Paint()..color = tint.background;
    canvas
      ..drawPath(
        Path.combine(PathOperation.intersect, whole, left(x - 12)),
        paint,
      )
      ..save()
      ..translate(size.width - stub / 2, size.height / 2)
      // Less when it is tall, or it would go out of the page.
      ..rotate(math.min(0.07, _hang / (size.height / 2)))
      ..translate(stub / 2 - size.width, -size.height / 2)
      ..drawPath(Path.combine(PathOperation.difference, whole, left(x)), paint)
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (torn) return _paintTorn(canvas, size);
    final x = size.width - stub;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(AppRadii.lgAll.toRRect(Offset.zero & size)),
        Path()
          ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: _notch))
          ..addOval(
            Rect.fromCircle(center: Offset(x, size.height), radius: _notch),
          ),
      ),
      Paint()..color = tint.background,
    );
    final dash = Paint()
      ..color = Color.lerp(tint.background, tint.foreground, 0.3)!
      ..strokeWidth = 2;
    final end = size.height - AppSpacing.lg;
    for (var y = AppSpacing.lg; y < end; y += 10) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + 6).clamp(0, end)), dash);
    }
  }

  @override
  bool shouldRepaint(_StubPainter old) =>
      old.torn != torn ||
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground;
}
