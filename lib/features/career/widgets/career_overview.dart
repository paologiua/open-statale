import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/career/widgets/career_average.dart';
import 'package:open_statale/features/career/widgets/grade_blocks.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/student_data.dart';

/// The career at a glance: the average and where it can go, and the
/// grades. A section of Career.
class CareerOverview extends StatelessWidget {
  const CareerOverview({
    super.key,
    required this.data,
    required this.onOpenTranscript,
  });

  final StudentData data;
  final VoidCallback onOpenTranscript;

  @override
  Widget build(BuildContext context) {
    final grades = CareerStatistics(data.transcript).grades;
    final last = data.career.lastRecordedExam;
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Appear(
          child: inset(
            data.average <= 0
                ? AppCard(
                    child: const AppText(
                      "Ancora nessun voto. Il primo è dietro l'angolo!",
                      variant: AppTextVariant.subtitle,
                    ),
                  )
                : CareerAverage(data: data),
          ),
        ),
        if (grades.isNotEmpty || last.course.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 1,
            child: inset(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader('I tuoi voti', onPress: onOpenTranscript),
                  const SizedBox(height: AppSpacing.sm),
                  GradeBlocks(
                    grades: grades,
                    last: last,
                    change: lastExamChange(data.transcript, last.course),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
