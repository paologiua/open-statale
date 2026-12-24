import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/transcript/widgets/grade_row.dart';
import 'package:open_statale/features/transcript/widgets/path_step.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/transcript.dart';

/// The "libretto" and the study plan as one path, from the first exam at the
/// top to the degree at the bottom: the recorded exams with the latest last,
/// where the student is, the courses still to pass. A section of Career.
class TranscriptSection extends StatelessWidget {
  const TranscriptSection({super.key, required this.data});

  final StudentData data;

  @override
  Widget build(BuildContext context) {
    final exams = data.transcript.exams;
    if (exams.isEmpty && data.curriculum.isEmpty) {
      return const EmptyState(
        title: 'Libretto vuoto',
        message: 'Non ci sono ancora esami registrati.',
      );
    }

    // As in the plan, with the final exam next to the degree.
    final left = coursesLeft(data.curriculum, exams);
    final toPass = [
      ...left.where((c) => !isFinalExam(c.course)),
      ...left.where((c) => isFinalExam(c.course)),
    ];
    final passed = [
      ...exams.where((e) => e.day == null),
      ...exams.where((e) => e.day != null).toList()
        ..sort((a, b) => a.day!.compareTo(b.day!)),
    ];
    final planned = plannedCfu(data.curriculum);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // unimia counts some, but the page that lists them came without.
        if (exams.isEmpty && data.career.recordedExamsNumber > 0)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.xl),
            child: AppText(
              'Gli esami registrati ora non sono disponibili: qui c\'è tutto '
              'il piano, anche ciò che hai già superato.',
              tone: AppTextTone.muted,
            ),
          ),
        if (passed.isNotEmpty)
          Appear(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, exam) in passed.indexed)
                  PathStep(
                    above: i > 0 ? PathLine.done : null,
                    below: PathLine.done,
                    child: _passedRow(context, exam),
                  ),
              ],
            ),
          ),
        Appear(
          index: passed.isEmpty ? 0 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PathStep(
                above: passed.isNotEmpty ? PathLine.done : null,
                below: data.curriculum.isNotEmpty ? PathLine.toDo : null,
                wide: true,
                child: _Here(data: data),
              ),
              for (final course in toPass)
                PathStep(
                  above: PathLine.toDo,
                  below: PathLine.toDo,
                  child: _CourseLeft(course: course),
                ),
              if (data.curriculum.isNotEmpty)
                PathStep(
                  above: PathLine.toDo,
                  child: _Degree(cfu: planned),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _passedRow(BuildContext context, RecordedExam exam) {
    final day = exam.day;
    return GradeRow(
      course: exam.course,
      vote: exam.vote,
      details: [
        day == null
            ? exam.date
            // Always with the year: nothing else on the path says it.
            : '${formatMonthDay(day, now: day)} ${day.year}',
        '${formatCfu(exam.cfu)} CFU',
      ],
      onPress: () => Navigator.of(context).pushNamed(
        '/course-info',
        arguments: CourseInfoArgs(
          CourseRef(name: exam.course, takenOn: exam.day),
        ),
      ),
    );
  }
}

/// Where the path ends.
class _Degree extends StatelessWidget {
  const _Degree({required this.cfu});

  final double cfu;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        Container(
          width: ValueTile.size,
          height: ValueTile.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.primary,
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            AppIcons.career,
            size: 28,
            color: context.colors.onPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText.title('Laurea'),
              AppText(
                '${formatCfu(cfu)} CFU',
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// How far the student is: the credits and the average.
class _Here extends StatelessWidget {
  const _Here({required this.data});

  final StudentData data;

  @override
  Widget build(BuildContext context) {
    final tint = context.colors.mint;
    final average = data.transcript.weightedAverage;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: tint.background,
          borderRadius: AppRadii.mdAll,
        ),
        // On two lines when the text is large.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.lg,
          children: [
            const AppText('Sei qui', variant: AppTextVariant.bodyStrong),
            AppText(
              '${formatCfu(data.earnedCfu)} CFU'
              '${average > 0 ? ', media ${formatAverage(average)}' : ''}',
              variant: AppTextVariant.bodySmall,
              color: tint.foreground,
            ),
          ],
        ),
      ),
    );
  }
}

/// A course of the plan still to pass: the place of its grade is empty.
class _CourseLeft extends StatelessWidget {
  const _CourseLeft({required this.course});

  final CurriculumData course;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: () => Navigator.of(context).pushNamed(
      '/course-info',
      arguments: CourseInfoArgs(
        CourseRef(name: course.course, code: course.code),
        look: CourseLook.row(context, course.course, course.code),
      ),
    ),
    child: MergeSemantics(
      child: Semantics(
        label: 'Da superare',
        child: Row(
          children: [
            EmptyGradeTile(course: course.course),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    courseTitle(course.course),
                    variant: AppTextVariant.bodyStrong,
                  ),
                  AppText(
                    [
                      '${formatCfu(cfuOf(course))} CFU',
                      if (course.code.isNotEmpty) course.code,
                    ].join(', '),
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
