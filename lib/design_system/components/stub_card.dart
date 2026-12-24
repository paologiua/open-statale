import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'sheet_card.dart';

/// A ticket lying on its side: the [figure] large, then a line to tear and
/// the stub with the [icon]. As tall as a [SheetCard].
class StubCard extends StatelessWidget {
  const StubCard({
    super.key,
    required this.label,
    required this.figure,
    required this.icon,
    required this.tint,
    required this.onPress,
    this.line = '',
  });

  final String label;

  /// Short: it shrinks rather than wrap.
  final String figure;
  final IconData icon;
  final AppTint tint;
  final VoidCallback onPress;

  /// Left out when empty.
  final String line;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: onPress,
    child: CustomPaint(
      painter: _StubPainter(tint),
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
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AppText(
                            figure,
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
  const _StubPainter(this.tint);

  /// The width of the part to tear off.
  static const stub = 72.0;
  static const _notch = 9.0;

  final AppTint tint;

  @override
  void paint(Canvas canvas, Size size) {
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
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground;
}
