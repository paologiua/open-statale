import 'package:flutter/widgets.dart';

import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';

/// One label/value pair of [DetailRows].
class DetailRow {
  const DetailRow(this.label, this.value, {this.note = ''});

  final String label;
  final String value;

  /// Small below the value.
  final String note;
}

/// Facts to read, with a line between them: the label at the start and the
/// value at the end, one above the other with large text. Without a card,
/// because they can't be tapped.
class DetailRows extends StatelessWidget {
  const DetailRows({super.key, required this.rows});

  final List<DetailRow> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed)
        DecoratedBox(
          decoration: BoxDecoration(
            border: i == rows.length - 1
                ? null
                : Border(bottom: BorderSide(color: context.colors.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: MergeSemantics(child: _row(context, row)),
          ),
        ),
    ],
  );

  Widget _row(BuildContext context, DetailRow row) {
    final stacked = context.largeText;
    final align = stacked ? TextAlign.start : TextAlign.end;
    final label = AppText(row.label, tone: AppTextTone.muted);
    final value = Column(
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        AppText(row.value, textAlign: align),
        if (row.note.isNotEmpty)
          AppText(
            row.note,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
            textAlign: align,
          ),
      ],
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, value],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label,
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: value),
      ],
    );
  }
}
