import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'sheet_card.dart';

/// A large bell that rings beside the words, or above them when the text is
/// large: something the student asked to be told about. With [stacked] another
/// card shows below it. As tall as a [SheetCard].
class BellCard extends StatelessWidget {
  const BellCard({
    super.key,
    required this.label,
    required this.title,
    required this.line,
    required this.tint,
    required this.onPress,
    this.stacked = false,
  });

  final String label;

  /// Cut after two lines, unless the text is large.
  final String title;
  final String line;
  final AppTint tint;
  final VoidCallback onPress;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final step = stacked ? AppSpacing.md : 0.0;
    final large = context.largeText;
    final bell = AppDuotoneGlyph(
      AppIcons.alertRinging,
      tint: tint,
      size: 88,
      color: tint.foreground,
      fillOpacity: 0.2,
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.caption(label, color: tint.foreground),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: AppText(
            title,
            variant: AppTextVariant.bodyStrong,
            maxLines: large ? null : 2,
            overflow: large ? null : TextOverflow.ellipsis,
          ),
        ),
        AppText(
          line,
          variant: AppTextVariant.bodySmall,
          color: tint.foreground,
        ),
      ],
    );
    return AppPressable(
      onPress: onPress,
      child: CustomPaint(
        painter: _BellPainter(tint: tint, step: step),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SheetCard.minHeight),
          child: Padding(
            // The bell has some room of its own around it.
            padding: EdgeInsets.fromLTRB(
              large ? AppSpacing.lg : AppSpacing.md,
              AppSpacing.lg + step,
              AppSpacing.lg + step,
              AppSpacing.lg,
            ),
            child: large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bell,
                      const SizedBox(height: AppSpacing.sm),
                      words,
                    ],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(widthFactor: 1, child: bell),
                        const SizedBox(width: AppSpacing.md),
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

class _BellPainter extends CustomPainter {
  const _BellPainter({required this.tint, required this.step});

  final AppTint tint;

  /// How much of the card below shows, 0 without it.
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
    canvas.drawRRect(
      AppRadii.lgAll.toRRect(
        Rect.fromLTRB(0, step, size.width - step, size.height),
      ),
      Paint()..color = tint.background,
    );
  }

  @override
  bool shouldRepaint(_BellPainter old) =>
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground ||
      old.step != step;
}
