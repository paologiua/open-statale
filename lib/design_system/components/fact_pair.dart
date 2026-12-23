import 'package:flutter/widgets.dart';

import '../primitives/app_card.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// One half of a [FactPair].
class Fact {
  const Fact({required this.label, required this.value, this.note = ''});

  final String label;
  final String value;
  final String note;
}

/// The two facts one opens a page for, big and side by side in a white card
/// with a line between them; one above the other with large text. A value too
/// long for the big size takes two lines of a smaller one.
class FactPair extends StatelessWidget {
  const FactPair(this.first, this.second, {super.key});

  final Fact first;
  final Fact second;

  static const _padding = AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: context.colors.border);
    if (context.largeText) {
      return AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FactBox(first),
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: line)),
              child: _FactBox(second),
            ),
          ],
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / 2 - _padding * 2;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _FactBox(first, width: width)),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border(left: line)),
                    child: _FactBox(second, width: width),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FactBox extends StatelessWidget {
  const _FactBox(this.fact, {this.width});

  final Fact fact;

  /// What the value has, to choose its size. With large text null: always
  /// the smaller one.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final width = this.width;
    final big = width != null && _fits(context, fact.value, width);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(FactPair._padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.caption(fact.label),
            const SizedBox(height: AppSpacing.xs),
            AppText(
              fact.value,
              variant: big ? AppTextVariant.metric : AppTextVariant.title,
              maxLines: big ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (fact.note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                fact.note,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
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
