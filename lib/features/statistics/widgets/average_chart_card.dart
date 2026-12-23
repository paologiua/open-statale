import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/statistics/widgets/chart_readout.dart';
import 'package:open_statale/models/career_statistics.dart';

/// How the weighted average moved, exam after exam, with each grade.
class AverageChartCard extends StatefulWidget {
  const AverageChartCard({
    super.key,
    required this.steps,
    required this.officialAverage,
  });

  final List<AverageStep> steps;

  /// From unimia, 0 if unknown.
  final double officialAverage;

  @override
  State<AverageChartCard> createState() => _AverageChartCardState();
}

class _AverageChartCardState extends State<AverageChartCard> {
  /// Null for the latest exam.
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final last = steps.length - 1;
    final index = (_selected ?? last).clamp(0, last);
    final step = steps[index];

    final lowest = steps.fold(
      24,
      (low, s) => s.exam.grade! < low ? s.exam.grade! : low,
    );
    // Every three grades up to 30, from the first one that fits them all.
    final bottom = 30 - ((30 - lowest) / 3).ceil() * 3;

    final official = widget.officialAverage;
    final differs =
        official > 0 &&
        formatAverage(official) != formatAverage(steps.last.average);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Andamento della media'),
          ChartReadout(
            value: formatAverage(step.average),
            title: titleCase(step.exam.course),
            detail: 'Voto ${_grade(step)} · ${step.exam.date}',
          ),
          const SizedBox(height: AppSpacing.lg),
          TrendChart(
            semanticLabel: 'Andamento della media ponderata',
            points: [
              for (final (i, s) in steps.indexed)
                TrendPoint(
                  x: i.toDouble(),
                  value: s.average,
                  mark: s.exam.grade!.toDouble(),
                  description:
                      'Media ${formatAverage(s.average)} dopo '
                      '${titleCase(s.exam.course)}, voto ${_grade(s)}, '
                      '${s.exam.date}',
                ),
            ],
            selected: index,
            onSelect: (i) => setState(() => _selected = i),
            ticks: [
              for (var tick = bottom; tick <= 30; tick += 3) tick.toDouble(),
            ],
            startLabel: formatMonth(steps.first.exam.day!),
            endLabel: formatMonth(steps.last.exam.day!),
          ),
          const SizedBox(height: AppSpacing.md),
          const Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _LegendEntry(label: 'Media ponderata', line: true),
              _LegendEntry(label: 'Voto dell’esame', line: false),
            ],
          ),
          if (differs) ...[
            const SizedBox(height: AppSpacing.md),
            AppText.caption(
              'Calcolata dai voti, con la lode che vale 30. La media '
              'ufficiale è ${formatAverage(official)}.',
            ),
          ],
        ],
      ),
    );
  }

  static String _grade(AverageStep step) =>
      step.exam.cumLaude ? '30 e lode' : '${step.exam.grade}';
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({required this.label, required this.line});

  final String label;

  /// A line key, or a dot.
  final bool line;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: line ? 16 : 8,
          height: line ? 2 : 8,
          decoration: BoxDecoration(
            color: line ? colors.primary : colors.mutedForeground,
            borderRadius: AppRadii.pillAll,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: AppText.caption(label)),
      ],
    );
  }
}
