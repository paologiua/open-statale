import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/career_statistics.dart';

/// The graded exams as blocks piled over their grade, yellow with honours.
class GradeBlocks extends StatelessWidget {
  const GradeBlocks({super.key, required this.grades});

  /// From [CareerStatistics.grades]: not empty.
  final List<GradeCount> grades;

  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final highest = grades.fold(1, (max, g) => math.max(max, g.count));
    // Few exams make big blocks; many must not take the screen.
    final height = math.min(30.0, (150 - _gap * highest) / highest);
    String name(GradeCount g) => g.cumLaude ? '30L' : '${g.grade}';
    return Semantics(
      label: [
        for (final g in grades)
          if (g.count > 0)
            '${g.cumLaude ? '30 e lode' : g.grade}: '
                '${g.count == 1 ? '1 esame' : '${g.count} esami'}',
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, g) in grades.indexed) ...[
            if (i > 0) const SizedBox(width: _gap),
            Expanded(
              child: Column(
                children: [
                  for (var n = 0; n < g.count; n++)
                    Container(
                      height: height,
                      margin: const EdgeInsets.only(bottom: _gap),
                      decoration: BoxDecoration(
                        color: g.cumLaude ? colors.hero : colors.primary,
                        borderRadius: BorderRadius.circular(
                          math.min(8, height / 2),
                        ),
                      ),
                    ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AppText(
                      name(g),
                      variant: AppTextVariant.label,
                      tone: g.count > 0
                          ? AppTextTone.normal
                          : AppTextTone.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
