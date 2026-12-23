import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/career/widgets/career_average.dart';
import 'package:open_statale/features/career/widgets/grade_blocks.dart';
import 'package:open_statale/features/career/widgets/missing_exams.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/student_data.dart';

/// The career at a glance: the average and where it can go, the grades and
/// the exams still to take. A section of Career.
class CareerOverview extends ConsumerWidget {
  const CareerOverview({
    super.key,
    required this.data,
    required this.onOpenTranscript,
    required this.onOpenExams,
    required this.now,
  });

  final StudentData data;
  final VoidCallback onOpenTranscript;
  final VoidCallback onOpenExams;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // From another service than the rest: it may come later, or not at all.
    final value = ref.watch(planExamsProvider);
    final missing = switch (value) {
      AsyncValue(value: final exams?) => nextExams(
        exams,
        data.bookings,
        now: now,
      ),
      AsyncValue(hasError: true) => const <Never>[],
      _ => null,
    };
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
        if (missing == null) ...[
          const SizedBox(height: AppSpacing.xl),
          inset(const AppSkeleton(height: 300, radius: AppRadii.lg)),
        ] else if (missing.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 2,
            child: MissingExams(
              exams: missing,
              bookings: data.bookings,
              now: now,
              onOpen: onOpenExams,
            ),
          ),
        ] else if (value.hasError) ...[
          const SizedBox(height: AppSpacing.xl),
          inset(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Impossibile caricare gli esami che ti mancano.',
                  tone: AppTextTone.muted,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Riprova',
                  icon: AppIcons.refresh,
                  variant: AppButtonVariant.outline,
                  expand: false,
                  onPress: () => ref.invalidate(planExamsProvider),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
