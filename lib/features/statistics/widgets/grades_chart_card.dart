import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/career_statistics.dart';

/// How many exams got each grade.
class GradesChartCard extends StatelessWidget {
  const GradesChartCard({super.key, required this.grades});

  final List<GradeCount> grades;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Distribuzione dei voti'),
        ColumnChart(
          columns: [
            for (final g in grades)
              (label: g.cumLaude ? '30L' : '${g.grade}', count: g.count),
          ],
          semanticLabel: [
            'Esami per voto',
            for (final g in grades)
              if (g.count > 0)
                '${g.cumLaude ? '30 e lode' : g.grade}: ${g.count}',
          ].join(', '),
        ),
      ],
    ),
  );
}
