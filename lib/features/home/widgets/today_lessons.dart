import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// The lessons still to come today, or the next one, on Home. Hidden when
/// the timetable has no lessons or can't be loaded.
class TodayLessons extends ConsumerWidget {
  const TodayLessons({super.key, this.onOpen, required this.now});

  /// Opens the timetable tab.
  final VoidCallback? onOpen;
  final DateTime now;

  /// Lessons listed at most.
  static const _max = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(lessonsProvider);
    if (value.isLoading && !value.hasValue) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xl),
        child: AppSkeleton(height: 120, radius: AppRadii.lg),
      );
    }
    final all = value.value ?? const <Lesson>[];
    if (all.isEmpty) return const SizedBox.shrink();

    final today = lessonsLeft(all, now);
    final next = all
        .where((l) => !l.cancelled && l.end.isAfter(now) && !l.isOn(now))
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader('Oggi a lezione', onPress: onOpen),
          const SizedBox(height: AppSpacing.sm),
          if (today.isEmpty)
            _LessonRow(
              leading: const ValueTile.icon(AppIcons.timetable),
              title: "Nessun'altra lezione oggi",
              lines: [
                if (next != null)
                  'Prossima: ${formatShortDay(next.start)} '
                      '${formatTime(next.start)}, '
                      '${courseTitle(next.courseName)}',
              ],
              onPress: onOpen,
            )
          else
            for (final (i, lesson) in today.take(_max).indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              _LessonRow(
                leading: AppDuotoneTile(
                  courseIcon(lesson.courseName),
                  tint: courseTint(context, lesson.courseCode),
                  boxSize: 80,
                ),
                title: courseTitle(lesson.courseName),
                lines: [
                  formatTimeRange(lesson.start, lesson.end),
                  lessonPlace(lesson),
                ],
                onPress: () => Navigator.of(context).pushNamed(
                  '/lesson',
                  arguments: LessonArgs(
                    lesson,
                    look: CourseLook.row(
                      context,
                      lesson.courseName,
                      lesson.courseCode,
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.leading,
    required this.title,
    required this.lines,
    required this.onPress,
  });

  final Widget leading;
  final String title;
  final List<String> lines;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: onPress,
    child: Row(
      children: [
        leading,
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(title, variant: AppTextVariant.bodyStrong),
              for (final line in lines)
                if (line.isNotEmpty)
                  AppText(
                    line,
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
