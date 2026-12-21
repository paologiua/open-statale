import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/statistics/widgets/average_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/credits_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/grades_chart_card.dart';
import 'package:open_statale/features/statistics/widgets/sectors_card.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/student_data.dart';

/// Charts of the student's career, all drawn from the recorded exams.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Statistiche'),
    body: StudentDataView(
      loading: (_) => const ListSkeleton(),
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, StudentData student) {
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
        icon: AppIcons.average,
        title: 'Ancora nessun dato',
        message: 'I grafici compaiono con il primo esame registrato.',
      );
    }

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, i) => Appear(index: i, child: cards[i]),
      ),
    );
  }
}
