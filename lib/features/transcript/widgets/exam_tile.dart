import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/models/transcript.dart';

/// One recorded exam: name, date and CFU, with the grade in a tinted badge.
/// Tapping it opens its course page.
class ExamTile extends AppTile {
  ExamTile({
    super.key,
    required RecordedExam exam,
    required AppTint tint,
    VoidCallback? onPress,
  }) : super(
         leading: AppDuotoneTile(
           courseIcon(exam.course, sector: exam.sector),
           tint: tint,
         ),
         title: titleCase(exam.course),
         subtitle: [
           if (exam.date.isNotEmpty) exam.date,
           '${formatCfu(exam.cfu)} CFU',
           if (exam.sector.isNotEmpty) exam.sector,
         ].join(' · '),
         trailing: AppBadge(
           label: exam.cumLaude ? '30 e lode' : exam.vote,
           tint: tint,
         ),
         onPress: onPress,
       );
}
