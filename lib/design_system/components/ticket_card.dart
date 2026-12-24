import 'package:flutter/widgets.dart';

import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// A ticket or a receipt: [top] and [bottom] with a line to tear between.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.tint,
    required this.top,
    required this.bottom,
    this.onPress,
    this.semanticLabel,
    this.compact = false,
  });

  final AppTint tint;
  final Widget top;
  final Widget bottom;
  final VoidCallback? onPress;
  final String? semanticLabel;

  /// With the padding of a card, for a ticket of a few words.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final side = compact ? AppSpacing.lg : AppSpacing.xl;
    final card = ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: ColoredBox(
        color: tint.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                side,
                side,
                compact ? AppSpacing.sm : AppSpacing.md,
              ),
              child: top,
            ),
            CustomPaint(
              size: const Size(double.infinity, 20),
              painter: _TearLine(
                line: Color.lerp(tint.background, tint.foreground, 0.3)!,
                notch: context.colors.background,
                inset: side,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, AppSpacing.sm, side, side),
              child: bottom,
            ),
          ],
        ),
      ),
    );
    if (onPress == null) return card;
    return AppPressable(
      onPress: onPress,
      semanticLabel: semanticLabel,
      child: card,
    );
  }
}

class _TearLine extends CustomPainter {
  const _TearLine({
    required this.line,
    required this.notch,
    required this.inset,
  });

  final Color line;
  final Color notch;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final hole = Paint()..color = notch;
    canvas
      ..drawCircle(Offset(0, y), y, hole)
      ..drawCircle(Offset(size.width, y), y, hole);
    final dash = Paint()
      ..color = line
      ..strokeWidth = 2;
    for (var x = inset; x < size.width - inset; x += 10) {
      final end = (x + 6).clamp(0.0, size.width - inset);
      canvas.drawLine(Offset(x, y), Offset(end, y), dash);
    }
  }

  @override
  bool shouldRepaint(_TearLine old) =>
      old.line != line || old.notch != notch || old.inset != inset;
}

/// A line of a [TicketCard]: what it is, and its value at the end.
class TicketRow extends StatelessWidget {
  const TicketRow(this.label, this.value, {super.key, required this.tint});

  final String label;
  final String value;
  final AppTint tint;

  @override
  Widget build(BuildContext context) {
    final name = AppText(
      label,
      variant: AppTextVariant.bodySmall,
      color: tint.foreground,
    );
    final stacked = context.largeText;
    final text = AppText(
      value,
      variant: AppTextVariant.bodyStrong,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [name, text],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  name,
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: text),
                ],
              ),
      ),
    );
  }
}

/// The big line of a [TicketCard], such as a code or a total, on one line.
class TicketTotal extends StatelessWidget {
  const TicketTotal(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final name = AppText(label, variant: AppTextVariant.bodyStrong);
    final number = AppText(
      value,
      variant: AppTextVariant.metric,
      textAlign: TextAlign.end,
      maxLines: 1,
    );
    return MergeSemantics(
      child: context.largeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                FittedBox(fit: BoxFit.scaleDown, child: number),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                name,
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: number),
              ],
            ),
    );
  }
}
