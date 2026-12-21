import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/statistics/widgets/chart_readout.dart';
import 'package:open_statale/models/career_statistics.dart';

/// The credits earned over time, towards the total of the study plan.
class CreditsChartCard extends StatefulWidget {
  const CreditsChartCard({
    super.key,
    required this.steps,
    required this.planned,
  });

  final List<CreditsStep> steps;

  /// Sum of the study plan's CFU; 0 when the plan is empty.
  final double planned;

  @override
  State<CreditsChartCard> createState() => _CreditsChartCardState();
}

class _CreditsChartCardState extends State<CreditsChartCard> {
  /// Null for the latest day.
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final planned = widget.planned;
    final last = steps.length - 1;
    final index = (_selected ?? last).clamp(0, last);
    final step = steps[index];

    final top = planned > steps.last.total ? planned : steps.last.total;
    final interval = [
      5,
      10,
      15,
      20,
      30,
      60,
    ].firstWhere((i) => top / i <= 4, orElse: () => 100);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Crediti nel tempo'),
          ChartReadout(
            value: '${formatCfu(step.total)} CFU',
            title: _courses(step),
            detail: '+${formatCfu(step.earned)} CFU · ${formatDay(step.day)}',
          ),
          const SizedBox(height: AppSpacing.lg),
          TrendChart(
            semanticLabel: 'Crediti acquisiti nel tempo',
            stepped: true,
            points: [
              for (final s in steps)
                TrendPoint(
                  // In UTC, so that clock changes don't shift the days.
                  x: DateTime.utc(
                    s.day.year,
                    s.day.month,
                    s.day.day,
                  ).millisecondsSinceEpoch.toDouble(),
                  value: s.total,
                  description:
                      '${formatCfu(s.total)} CFU il ${formatDay(s.day)}, '
                      'con ${_courses(s)}',
                ),
            ],
            selected: index,
            onSelect: (i) => setState(() => _selected = i),
            ticks: [
              for (
                var tick = 0;
                tick <= top || tick == interval;
                tick += interval
              )
                tick.toDouble(),
            ],
            // Room for the label above the plan's line.
            max: (top < interval ? interval : top) * 1.15,
            reference: planned > 0 ? planned : null,
            referenceLabel: 'Piano di studi: ${formatCfu(planned)} CFU',
            startLabel: formatMonth(steps.first.day),
            endLabel: formatMonth(steps.last.day),
          ),
        ],
      ),
    );
  }

  static String _courses(CreditsStep step) =>
      step.exams.map((exam) => titleCase(exam.course)).join(', ');
}
