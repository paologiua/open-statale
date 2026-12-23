import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/models/curriculum_data.dart';

/// One course of the study plan, with its CFU in a tinted badge. Tapping it
/// opens its course page.
class CourseTile extends AppTile {
  CourseTile({
    super.key,
    required CurriculumData course,
    required AppTint tint,
    VoidCallback? onPress,
  }) : super(
         leading: AppDuotoneTile(courseIcon(course.course), tint: tint),
         title: courseTitle(course.course),
         subtitle: course.code,
         trailing: AppBadge(
           label: '${formatCfu(cfuOf(course))} CFU',
           tint: tint,
         ),
         onPress: onPress,
       );
}
