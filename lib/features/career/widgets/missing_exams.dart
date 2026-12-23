import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';

/// The exams still to take as a row of cards to swipe, the nearest first. A
/// card opens the sessions of its exam.
class MissingExams extends StatelessWidget {
  const MissingExams({
    super.key,
    required this.exams,
    required this.bookings,
    required this.now,
    this.onOpen,
  });

  /// In the order to show them; not empty.
  final List<PlanExam> exams;
  final List<ExamBooking> bookings;
  final DateTime now;

  /// Opens the study plan.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: SectionHeader(
          exams.length == 1
              ? 'Ti manca 1 esame'
              : 'Ti mancano ${exams.length} esami',
          onPress: onOpen,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, exam) in exams.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.md),
              SizedBox(width: 168, child: _card(context, exam)),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _card(BuildContext context, PlanExam exam) {
    final colors = context.colors;
    final tint = courseTint(context, exam.code);
    final status = bookingOf(exam, bookings) != null
        ? 'Iscritto'
        : exam.canRegister
        ? 'Iscrizioni aperte'
        : '';
    final day = examDay(exam, bookings, now: now);
    return AppPressable(
      onPress: () =>
          Navigator.of(context).pushNamed('/exam-sessions', arguments: exam),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140 + MediaQuery.textScalerOf(context).scale(24) - 24,
            width: double.infinity,
            decoration: BoxDecoration(
              color: tint.background,
              borderRadius: AppRadii.lgAll,
            ),
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, 0.6),
                  child: AppDuotoneTile(
                    courseIcon(exam.name),
                    tint: tint,
                    boxSize: 108,
                  ),
                ),
                if (status.isNotEmpty)
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    top: AppSpacing.md,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md - 2,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: AppRadii.pillAll,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AppText(
                            status,
                            variant: AppTextVariant.label,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(titleCase(exam.name), variant: AppTextVariant.bodyStrong),
          AppText(
            [
              if (exam.credits.isNotEmpty) '${exam.credits} CFU',
              day == null ? 'senza appelli' : formatMonthDay(day, now: now),
            ].join(', '),
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        ],
      ),
    );
  }
}
