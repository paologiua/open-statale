import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/statistics/widgets/average_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/credits_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/grades_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/sectors_card.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/student_data.dart';

/// Charts of the student's career, all drawn from the recorded exams. A
/// section of Career.
class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key, required this.student});

  final StudentData student;

  @override
  Widget build(BuildContext context) {
    final statistics = CareerStatistics(student.transcript);
    final cards = <Widget>[
      if (statistics.averages.isNotEmpty)
        AverageChartCard(
          steps: statistics.averages,
          officialAverage: student.transcript.weightedAverage,
        ),
      if (statistics.grades.isNotEmpty)
        GradesChartCard(grades: statistics.grades),
      if (statistics.credits.isNotEmpty)
        CreditsChartCard(
          steps: statistics.credits,
          planned: plannedCfu(student.curriculum),
        ),
      if (statistics.sectors.isNotEmpty)
        SectorsCard(sectors: statistics.sectors),
    ];
    if (cards.isEmpty) {
      return const EmptyState(
        title: 'Ancora nessun dato',
        message: 'I grafici compaiono con il primo esame registrato.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          Appear(index: i, child: card),
        ],
      ],
    );
  }
}
