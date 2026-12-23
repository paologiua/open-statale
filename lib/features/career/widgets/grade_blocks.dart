import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/last_exam.dart';

/// The graded exams as blocks piled over their grade, yellow with honours,
/// then the [last] one: its block has the colour of its box.
class GradeBlocks extends StatelessWidget {
  const GradeBlocks({
    super.key,
    required this.grades,
    required this.last,
    this.change = '',
  });

  /// From [CareerStatistics.grades]; without them only [last] is shown.
  final List<GradeCount> grades;

  /// Its course is empty when there is none.
  final LastRecordedExam last;

  /// From [lastExamChange].
  final String change;

  static const _gap = 4.0;

  /// Of the highest pile.
  static const _maxHeight = 150.0;

  /// With more exams for a grade the piles become bars: the blocks would be
  /// too thin to count.
  static const _maxBlocks = 10;

  @override
  Widget build(BuildContext context) {
    final latest = parseVote(last.vote);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grades.isNotEmpty) _piles(context, latest),
        if (last.course.isNotEmpty && grades.isNotEmpty)
          const SizedBox(height: AppSpacing.xl),
        if (last.course.isNotEmpty) _lastExam(context, latest),
      ],
    );
  }

  /// On yellow with honours, else on the green of what is done.
  Widget _lastExam(BuildContext context, ExamVote latest) {
    final colors = context.colors;
    final grade = latest.grade;
    final tint = latest.honours ? colors.sun : colors.mint;
    final day = parseDay(last.date);
    final date = day == null ? last.date : formatMonthDay(day);
    Widget note(String text) => AppText(
      text,
      variant: AppTextVariant.bodySmall,
      color: tint.foreground,
    );
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 96),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl - 4,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: tint.background,
          borderRadius: AppRadii.lgAll,
        ),
        child: Row(
          children: [
            if (grade == null)
              AppIcon(AppIcons.certificate, size: 40, color: tint.foreground)
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText('$grade', variant: AppTextVariant.metricMedium),
                  if (latest.honours)
                    const AppText('e lode', variant: AppTextVariant.label),
                ],
              ),
            const SizedBox(width: AppSpacing.xl - 4),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  note(
                    [
                      grade == null ? 'Ultimo esame' : 'Ultimo voto',
                      if (date.isNotEmpty) date,
                    ].join(', '),
                  ),
                  AppText(
                    courseTitle(last.course),
                    variant: AppTextVariant.subtitle,
                  ),
                  if (grade == null && latest.label.isNotEmpty)
                    note(latest.label)
                  else if (change.isNotEmpty)
                    note(change),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _piles(BuildContext context, ExamVote latest) {
    final colors = context.colors;
    Color full(bool honours) => honours ? colors.hero : colors.primary;
    final highest = grades.fold(1, (max, g) => math.max(max, g.count));
    final asBars = highest > _maxBlocks;
    final unit = asBars
        ? _maxHeight / highest
        : math.min(30.0, _maxHeight / highest - _gap);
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (g.count > 1) _label('${g.count}', AppTextTone.muted),
                  if (g.count > 0)
                    ..._pile(
                      count: g.count,
                      unit: unit,
                      asBar: asBars,
                      hasLatest:
                          g.grade == latest.grade &&
                          g.cumLaude == latest.honours,
                      latest: g.cumLaude ? colors.hero : colors.mintStrong,
                      pale: Color.lerp(
                        full(g.cumLaude),
                        colors.background,
                        0.5,
                      )!,
                    ),
                  _label(
                    g.cumLaude ? '30L' : '${g.grade}',
                    g.count > 0 ? AppTextTone.normal : AppTextTone.muted,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static List<Widget> _pile({
    required int count,
    required double unit,
    required bool asBar,
    required bool hasLatest,
    required Color latest,
    required Color pale,
  }) => [
    const SizedBox(height: _gap),
    // The latest exam is on top.
    if (asBar) ...[
      if (hasLatest) _Block(height: math.max(unit, 8), color: latest),
      if (hasLatest && count > 1) const SizedBox(height: 2),
      if (!hasLatest || count > 1)
        _Block(height: unit * (hasLatest ? count - 1 : count), color: pale),
      const SizedBox(height: _gap),
    ] else
      for (var n = 0; n < count; n++) ...[
        _Block(height: unit, color: hasLatest && n == 0 ? latest : pale),
        const SizedBox(height: _gap),
      ],
  ];

  static Widget _label(String text, AppTextTone tone) => FittedBox(
    fit: BoxFit.scaleDown,
    child: AppText(text, variant: AppTextVariant.label, tone: tone),
  );
}

class _Block extends StatelessWidget {
  const _Block({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(math.min(8, height / 3)),
    ),
  );
}
