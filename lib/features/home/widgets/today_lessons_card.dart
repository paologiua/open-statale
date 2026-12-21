import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// The lessons still to come today, or the next one, on Home. Hidden when
/// the timetable has no lessons or can't be loaded.
class TodayLessonsCard extends ConsumerWidget {
  const TodayLessonsCard({super.key, this.onOpen, this.now});

  /// Opens the timetable tab.
  final VoidCallback? onOpen;

  /// Overrides the current time, for tests.
  final DateTime? now;

  /// Lessons listed at most.
  static const _max = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(lessonsProvider);
    if (value.isLoading && !value.hasValue) {
      return const AppSkeleton(height: 120, radius: AppRadii.lg);
    }
    final all = value.value ?? const <Lesson>[];
    if (all.isEmpty) return const SizedBox.shrink();

    final now = this.now ?? DateTime.now();
    final active = all.where((l) => !l.cancelled && l.end.isAfter(now));
    final today = active.where((l) => l.isOn(now)).toList();
    final next = active.where((l) => !l.isOn(now)).firstOrNull;

    return AppTileGroup(
      label: 'Lezioni di oggi',
      labelTrailing: onOpen == null
          ? null
          : AppButton(
              label: 'Orario',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              expand: false,
              onPress: onOpen,
            ),
      children: [
        if (today.isEmpty)
          AppTile(
            leading: AppIcon(
              AppIcons.timetable,
              color: context.colors.mutedForeground,
            ),
            title: 'Nessun\'altra lezione oggi',
            subtitle: next == null
                ? null
                : 'Prossima: ${formatShortDay(next.start)} '
                      '${formatTime(next.start)}, '
                      '${courseTitle(next.courseName)}',
            onPress: onOpen,
          )
        else
          for (final lesson in today.take(_max))
            AppTile(
              leading: AppIcon.tinted(
                AppIcons.time,
                tint: courseTint(context, lesson.courseCode),
                size: 18,
                boxSize: 34,
              ),
              title: courseTitle(lesson.courseName),
              subtitle: [
                formatTimeRange(lesson.start, lesson.end),
                if (lessonPlace(lesson).isNotEmpty) lessonPlace(lesson),
              ].join(' · '),
              onPress: () =>
                  Navigator.of(context).pushNamed('/lesson', arguments: lesson),
            ),
      ],
    );
  }
}
