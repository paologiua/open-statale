import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// A sheet of paper with a folded corner, for a result: its [figure] or its
/// [icon] large on the left, or above the words when the text is large. With
/// [behind] another sheet of that tint shows below it.
class SheetCard extends StatelessWidget {
  const SheetCard({
    super.key,
    required this.label,
    required this.title,
    required this.line,
    required this.tint,
    required this.onPress,
    this.figure,
    this.icon,
    this.behind,
  }) : assert((figure == null) != (icon == null));

  final String label;
  final String title;
  final String line;
  final AppTint tint;
  final VoidCallback onPress;

  /// Short: it shrinks rather than wrap.
  final String? figure;
  final AppDuotoneIcon? icon;
  final AppTint? behind;

  /// The height it shares with [StubCard]. Taller if the text needs it.
  static const minHeight = 148.0;

  /// How much of the sheet [behind] shows.
  static const _step = AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    final mark = figure == null
        ? AppDuotoneGlyph(icon!, tint: tint, size: 64, color: tint.foreground)
        : FittedBox(
            fit: BoxFit.scaleDown,
            // One line, or the card gets the height of the wrapped word.
            child: AppText(
              figure!,
              variant: AppTextVariant.metricLarge,
              maxLines: 1,
            ),
          );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: _SheetPainter.fold / 2),
          child: AppText.caption(label, color: tint.foreground),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: AppText(title, variant: AppTextVariant.bodyStrong),
        ),
        AppText(
          line,
          variant: AppTextVariant.bodySmall,
          color: tint.foreground,
        ),
      ],
    );
    final shown = behind == null ? 0.0 : _step;
    return AppPressable(
      onPress: onPress,
      child: CustomPaint(
        painter: _SheetPainter(tint: tint, behind: behind, step: shown),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg)
                .add(EdgeInsets.only(top: shown, right: shown)),
            child: context.largeText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      mark,
                      const SizedBox(height: AppSpacing.sm),
                      words,
                    ],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 80,
                            maxWidth: 104,
                          ),
                          child: Center(widthFactor: 1, child: mark),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: words),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  const _SheetPainter({
    required this.tint,
    required this.behind,
    required this.step,
  });

  /// The side of the folded corner.
  static const fold = 30.0;

  final AppTint tint;
  final AppTint? behind;
  final double step;

  static Path _sheet(Rect r) => Path.combine(
    PathOperation.difference,
    Path()..addRRect(
      RRect.fromRectAndCorners(
        r,
        topLeft: const Radius.circular(AppRadii.lg),
        bottomLeft: const Radius.circular(AppRadii.lg),
        bottomRight: const Radius.circular(AppRadii.lg),
      ),
    ),
    Path()..addPolygon([
      r.topRight - const Offset(fold, 0),
      r.topRight,
      r.topRight + const Offset(0, fold),
    ], true),
  );

  static Color _shade(AppTint t, double amount) =>
      Color.lerp(t.background, t.foreground, amount)!;

  @override
  void paint(Canvas canvas, Size size) {
    final under = behind;
    if (under != null) {
      canvas.drawPath(
        _sheet(Rect.fromLTRB(step, 0, size.width, size.height - step)),
        Paint()..color = _shade(under, 0.17),
      );
    }
    final front = Rect.fromLTRB(0, step, size.width - step, size.height);
    final corner = front.topRight;
    const round = 10.0;
    canvas
      ..drawPath(_sheet(front), Paint()..color = tint.background)
      ..drawPath(
        Path()
          ..moveTo(corner.dx - fold, corner.dy)
          ..lineTo(corner.dx, corner.dy + fold)
          ..lineTo(corner.dx - fold + round, corner.dy + fold)
          ..arcTo(
            Rect.fromLTWH(
              corner.dx - fold,
              corner.dy + fold - round * 2,
              round * 2,
              round * 2,
            ),
            math.pi / 2,
            math.pi / 2,
            false,
          )
          ..close(),
        Paint()..color = _shade(tint, 0.3),
      );
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground ||
      old.behind?.background != behind?.background ||
      old.behind?.foreground != behind?.foreground ||
      old.step != step;
}
