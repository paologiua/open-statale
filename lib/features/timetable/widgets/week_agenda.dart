import 'package:flutter/widgets.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// The lessons of the week starting on [monday], day by day.
class WeekAgenda extends StatelessWidget {
  const WeekAgenda({
    super.key,
    required this.monday,
    required this.today,
    required this.lessons,
  });

  final DateTime monday;
  final DateTime today;
  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    final busy = [
      for (final day in days)
        if (lessonsOn(lessons, day) case final list when list.isNotEmpty)
          (day, list),
    ];
    if (busy.isEmpty) {
      return const EmptyState(
        title: 'Nessuna lezione',
        message: 'In questa settimana non hai lezioni.',
      );
    }
    final free = freeDays([
      for (final day in days)
        if (!lessons.any((l) => l.isOn(day))) day,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (day, list)) in busy.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          Appear(
            index: i,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(formatWeekDay(day, today: today)),
                for (final (j, lesson) in list.indexed) ...[
                  if (j > 0) const SizedBox(height: AppSpacing.lg),
                  _LessonRow(lesson: lesson),
                ],
              ],
            ),
          ),
        ],
        if (free.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          AppText(
            free,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        ],
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: () => Navigator.of(context).pushNamed(
      '/lesson',
      arguments: LessonArgs(
        lesson,
        look: CourseLook.row(context, lesson.courseName, lesson.courseCode),
      ),
    ),
    child: Row(
      children: [
        AppDuotoneTile(
          courseIcon(lesson.courseName),
          tint: courseTint(context, lesson.courseCode),
          boxSize: ValueTile.size,
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                courseTitle(lesson.courseName),
                variant: AppTextVariant.bodyStrong,
                tone: lesson.cancelled ? AppTextTone.muted : null,
              ),
              for (final line in [
                formatTimeRange(lesson.start, lesson.end),
                [
                  sentenceCase(lesson.type),
                  placeName(lesson.room),
                ].where((s) => s.isNotEmpty).join(', '),
              ])
                if (line.isNotEmpty)
                  AppText(
                    line,
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
            ],
          ),
        ),
        if (lesson.cancelled) ...[
          const SizedBox(width: AppSpacing.sm),
          AppBadge(label: 'Annullata', tint: context.colors.sun),
        ],
      ],
    ),
  );
}
