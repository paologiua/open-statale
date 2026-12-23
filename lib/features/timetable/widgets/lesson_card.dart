import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// A lesson in a list: time, course, type, room and teacher, with the icon
/// and colour of its course on the side. Opens the lesson.
class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = courseTint(context, lesson.courseCode);
    final place = lessonPlace(lesson);
    final time = formatTimeRange(lesson.start, lesson.end);
    final name = courseTitle(lesson.courseName);

    return AppCard(
      semanticLabel: [
        time,
        name,
        if (lesson.cancelled) 'annullata',
        if (place.isNotEmpty) place,
      ].join(', '),
      onPress: () =>
          Navigator.of(context).pushNamed('/lesson', arguments: lesson),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppDuotoneTile(
            courseIcon(lesson.courseName),
            tint: tint,
            boxSize: 56,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        time,
                        variant: AppTextVariant.label,
                        tone: lesson.cancelled
                            ? AppTextTone.muted
                            : AppTextTone.primary,
                      ),
                    ),
                    if (lesson.cancelled)
                      AppBadge(label: 'Annullata', tint: colors.sun)
                    else if (lesson.type.isNotEmpty)
                      AppBadge(label: lesson.type, tint: tint),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  name,
                  variant: AppTextVariant.bodyStrong,
                  tone: lesson.cancelled ? AppTextTone.muted : null,
                ),
                if (place.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _Fact(icon: AppIcons.place, text: place),
                ],
                if (lesson.teacher.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _Fact(icon: AppIcons.teacher, text: lesson.teacher),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIcon(icon, size: 14, color: context.colors.mutedForeground),
      const SizedBox(width: AppSpacing.xs),
      Expanded(
        child: AppText(
          text,
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
