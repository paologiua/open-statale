import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/curriculum/widgets/course_tile.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Piano di studi'),
    body: StudentDataView(
      loading: (_) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          0,
        ),
        children: const [
          AppSkeleton(height: 72, radius: AppRadii.lg),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 360, radius: AppRadii.lg),
        ],
      ),
      builder: (context, student) => _content(context, student.curriculum),
    ),
  );

  Widget _content(BuildContext context, List<CurriculumData> courses) {
    if (courses.isEmpty) {
      return const EmptyState(
        icon: AppIcons.curriculum,
        title: 'Piano di studi vuoto',
        message: 'Non ci sono ancora insegnamenti nel tuo piano.',
      );
    }

    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      children: [
        Appear(
          child: AppCard(
            tint: colors.violet,
            child: Row(
              children: [
                AppIcon(AppIcons.curriculum, color: colors.violet.foreground),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppText(
                    '${courses.length} insegnamenti · ${formatCfu(plannedCfu(courses))} CFU',
                    variant: AppTextVariant.bodyStrong,
                    color: colors.violet.foreground,
                  ),
                ),
              ],
            ),
          ),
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
                    arguments: CourseRef(
                      name: course.course,
                      code: course.code,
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
