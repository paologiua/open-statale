import 'package:flutter/widgets.dart';

import '../primitives/app_card.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// One box of a [FactPair].
class Fact {
  const Fact({
    required this.label,
    required this.value,
    this.note = '',
    required this.tint,
  });

  final String label;
  final String value;
  final String note;
  final AppTint tint;
}

/// The two facts one opens a page for, big and side by side, on two
/// different tints. A value too long for the big size takes two lines of a
/// smaller one.
class FactPair extends StatelessWidget {
  const FactPair(this.first, this.second, {super.key});

  final Fact first;
  final Fact second;

  static const _gap = AppSpacing.md;
  static const _padding = AppSpacing.lg;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - _gap) / 2 - _padding * 2;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _box(context, first, width)),
            const SizedBox(width: _gap),
            Expanded(child: _box(context, second, width)),
          ],
        ),
      );
    },
  );

  Widget _box(BuildContext context, Fact fact, double width) {
    final big = _fits(context, fact.value, width);
    return MergeSemantics(
      child: AppCard(
        tint: fact.tint,
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.caption(fact.label, color: fact.tint.foreground),
            const SizedBox(height: AppSpacing.xs),
            AppText(
              fact.value,
              variant: big ? AppTextVariant.metric : AppTextVariant.title,
              color: context.colors.foreground,
              maxLines: big ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (fact.note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                fact.note,
                variant: AppTextVariant.bodySmall,
                color: fact.tint.foreground,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static bool _fits(BuildContext context, String value, double width) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: AppTypography.metric),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final fits = painter.width <= width;
    painter.dispose();
    return fits;
  }
}
