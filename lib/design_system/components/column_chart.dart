import 'package:flutter/widgets.dart';

import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';

/// Counts side by side, e.g. how many exams got each grade. Each column has
/// its count on top, so there is no axis to read.
class ColumnChart extends StatelessWidget {
  const ColumnChart({
    super.key,
    required this.columns,
    required this.semanticLabel,
    this.height = 120,
  });

  final List<({String label, int count})> columns;

  /// Says the whole chart to screen readers.
  final String semanticLabel;

  /// Height of the tallest column.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final highest = columns.fold(0, (m, c) => c.count > m ? c.count : m);

    Widget cells(Widget Function(({String label, int count}) column) cell) =>
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final column in columns)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: cell(column),
                ),
              ),
          ],
        );

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          cells(
            (column) => column.count == 0
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText('${column.count}', variant: AppTextVariant.label),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        height: height * column.count / highest,
                        constraints: const BoxConstraints(maxWidth: 24),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Container(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.sm),
          cells(
            (column) => FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText.caption(column.label),
            ),
          ),
        ],
      ),
    );
  }
}
