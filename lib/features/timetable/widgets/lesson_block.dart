import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// The lessons of a day from the first to the last, with the free time
/// between them. Two in a row never have the same colour.
class DayAgenda extends StatelessWidget {
  const DayAgenda({super.key, required this.lessons});

  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) {
    final tints = context.colors.tints;
    // The hours grow with the text of the system.
    final gutter = MediaQuery.textScalerOf(context)
        .scale(42)
        .clamp(42.0, 84.0)
        .toDouble();
    AppTint? last;
    final children = <Widget>[];
    for (final (i, lesson) in lessons.indexed) {
      if (i > 0) {
        final previous = lessons[i - 1];
        final free = previous.cancelled || lesson.cancelled
            ? ''
            : freeTime(lesson.start.difference(previous.end));
        children.add(
          free.isEmpty
              ? const SizedBox(height: AppSpacing.md)
              : Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter + AppSpacing.lg,
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                  ),
                  child: AppText(
                    free,
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ),
        );
      }
      var tint = courseTint(context, lesson.courseCode);
      if (tint == last) {
        tint = tints[(tints.indexOf(tint) + 1) % tints.length];
      }
      last = tint;
      children.add(
        Appear(
          index: i,
          child: _LessonBlock(lesson: lesson, tint: tint, gutter: gutter),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// A lesson with its hours on the side and the room in large, which is what
/// one looks for on the way there. Opens the lesson.
class _LessonBlock extends StatelessWidget {
  const _LessonBlock({
    required this.lesson,
    required this.tint,
    required this.gutter,
  });

  final Lesson lesson;
  final AppTint tint;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final off = lesson.cancelled;
    final name = courseTitle(lesson.courseName);
    final place = lessonPlace(lesson);
    final surface = off
        ? AppTint(background: colors.muted, foreground: colors.mutedForeground)
        : tint;
    final text = off ? colors.mutedForeground : colors.foreground;
    return AppPressable(
      semanticLabel: [
        formatTimeRange(lesson.start, lesson.end),
        name,
        if (off) 'annullata',
        if (place.isNotEmpty) place,
      ].join(', '),
      onPress: () => Navigator.of(context).pushNamed(
        '/lesson',
        arguments: LessonArgs(
          lesson,
          look: CourseLook(
            context,
            tint: tint,
            icon: courseIcon(lesson.courseName),
          ),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: gutter,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      formatTime(lesson.start),
                      variant: AppTextVariant.label,
                      color: text,
                    ),
                    AppText.caption(formatTime(lesson.end)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: AppCard(
                tint: surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (off)
                                AppBadge(label: 'Annullata', tint: colors.sun)
                              else
                                AppText(
                                  sentenceCase(lesson.type),
                                  variant: AppTextVariant.label,
                                  color: surface.foreground,
                                ),
                              const SizedBox(height: AppSpacing.xs),
                              AppText(
                                name,
                                variant: AppTextVariant.bodyStrong,
                                color: text,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        AppDuotoneGlyph(
                          courseIcon(lesson.courseName),
                          tint: surface,
                          size: 40,
                        ),
                      ],
                    ),
                    if (lesson.room.isNotEmpty)
                      AppText.title(placeName(lesson.room), color: text),
                    for (final line in [
                      placeName(lesson.site),
                      personName(lesson.teacher),
                    ])
                      if (line.isNotEmpty)
                        AppText(
                          line,
                          variant: AppTextVariant.bodySmall,
                          color: surface.foreground,
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
