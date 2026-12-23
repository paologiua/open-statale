import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// The colour and the icon a subject has where it was tapped, for the page
/// that opens to keep them. It holds the place of the tint rather than its
/// colours, which change with the theme.
class CourseLook {
  const CourseLook._(this._tint, this.icon);

  /// [tint] is one of the current theme's `tints`.
  factory CourseLook(
    BuildContext context, {
    required AppTint tint,
    required AppDuotoneIcon icon,
  }) {
    final place = context.colors.tints.indexOf(tint);
    return CourseLook._(place < 0 ? 0 : place, icon);
  }

  /// As the rows of lessons and exams show it.
  factory CourseLook.row(BuildContext context, String name, String code) =>
      CourseLook(
        context,
        tint: courseTint(context, code),
        icon: courseIcon(name),
      );

  /// For a subject opened from where it has no colour.
  factory CourseLook.plain(BuildContext context, String name) => CourseLook(
    context,
    tint: courseTint(context, name),
    icon: SubjectIcons.generic,
  );

  final int _tint;
  final AppDuotoneIcon icon;

  AppTint tintOf(BuildContext context) => context.colors.tints[_tint];
}

/// The argument of `/course-info`. The [look] stays out of [CourseRef],
/// which is the key of what is downloaded.
class CourseInfoArgs {
  const CourseInfoArgs(this.course, {this.look});

  final CourseRef course;
  final CourseLook? look;
}

/// The argument of `/lesson`.
class LessonArgs {
  const LessonArgs(this.lesson, {this.look});

  final Lesson lesson;

  /// For its page and the one of its course.
  final CourseLook? look;
}

/// The argument of `/exam-sessions`.
class ExamSessionsArgs {
  const ExamSessionsArgs(this.exam, {this.look});

  final PlanExam exam;

  /// For the page of its course.
  final CourseLook? look;
}
