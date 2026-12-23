import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/curriculum/widgets/course_tile.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';

/// The courses of the study plan. A section of Career.
class CurriculumSection extends StatelessWidget {
  const CurriculumSection({super.key, required this.courses});

  final List<CurriculumData> courses;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return const EmptyState(
        title: 'Piano di studi vuoto',
        message: 'Non ci sono ancora insegnamenti nel tuo piano.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          '${courses.length} insegnamenti · ${formatCfu(plannedCfu(courses))} CFU',
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
        ),
        const SizedBox(height: AppSpacing.xl),
        Appear(
          index: 1,
          child: AppTileGroup(
            label: 'Insegnamenti',
            children: [
              for (final (i, course) in courses.indexed)
                CourseTile(
                  course: course,
                  tint: tintFor(context, i),
                  onPress: () => Navigator.of(context).pushNamed(
                    '/course-info',
                    arguments: CourseInfoArgs(
                      CourseRef(name: course.course, code: course.code),
                      look: CourseLook(
                        context,
                        tint: tintFor(context, i),
                        icon: courseIcon(course.course),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
