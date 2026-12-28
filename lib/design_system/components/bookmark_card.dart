import 'package:flutter/widgets.dart';

import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'sheet_card.dart';

/// A page with a bookmark, for something the student has marked. With
/// [stacked] another page shows below it. As tall as a [SheetCard].
class BookmarkCard extends StatelessWidget {
  const BookmarkCard({
    super.key,
    required this.label,
    required this.title,
    required this.line,
    required this.tint,
    required this.onPress,
    this.stacked = false,
  });

  final String label;
  final String title;
  final String line;
  final AppTint tint;
  final VoidCallback onPress;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final step = stacked ? AppSpacing.md : 0.0;
    return AppPressable(
      onPress: onPress,
      child: CustomPaint(
        painter: _BookmarkPainter(tint: tint, step: step),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SheetCard.minHeight),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg)
                .add(EdgeInsets.only(top: step, right: step)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // The bookmark stays beside the label: the title has the
                // whole width.
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _BookmarkPainter.length - AppSpacing.lg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right:
                          _BookmarkPainter.inset +
                          _BookmarkPainter.width -
                          AppSpacing.sm,
                    ),
                    child: AppText.caption(label, color: tint.foreground),
                  ),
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
            ),
          ),
        ),
      ),
    );
  }
}

class _BookmarkPainter extends CustomPainter {
  const _BookmarkPainter({required this.tint, required this.step});

  static const width = 38.0;
  static const length = 42.0;

  /// From the right side of the page.
  static const inset = 24.0;
  static const _notch = 11.0;

  final AppTint tint;

  /// How much of the page below shows, 0 without it.
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    if (step > 0) {
      canvas.drawRRect(
        AppRadii.lgAll.toRRect(
          Rect.fromLTRB(step, 0, size.width, size.height - step),
        ),
        Paint()..color = Color.lerp(tint.background, tint.foreground, 0.17)!,
      );
    }
    final page = Rect.fromLTRB(0, step, size.width - step, size.height);
    final right = page.right - inset;
    final end = page.top + length;
    canvas
      ..drawRRect(
        AppRadii.lgAll.toRRect(page),
        Paint()..color = tint.background,
      )
      ..drawPath(
        Path()..addPolygon([
          Offset(right - width, page.top),
          Offset(right, page.top),
          Offset(right, end),
          Offset(right - width / 2, end - _notch),
          Offset(right - width, end),
        ], true),
        Paint()..color = tint.foreground,
      );
  }

  @override
  bool shouldRepaint(_BookmarkPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground ||
      old.step != step;
}
