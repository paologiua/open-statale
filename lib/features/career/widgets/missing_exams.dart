import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/exam_cards.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';

/// The exams still to take, the nearest first. A card opens the sessions of
/// its exam.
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

  /// Opens the exams of the degree course.
  final VoidCallback? onOpen;

  /// In turn: most exams are far or without a day, so the time left would
  /// give them all the same one.
  static const _drawings = [
    AppDrawing.reading,
    AppDrawing.sittingReading,
    AppDrawing.groovy,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surfaces = [colors.artMint, colors.artPeach, colors.hero];
    return ExamCards(
      title: exams.length == 1
          ? 'Ti manca 1 esame'
          : 'Ti mancano ${exams.length} esami',
      onOpen: onOpen,
      cards: [
        for (final (i, exam) in exams.indexed)
          _card(
            exam,
            drawing: _drawings[i % _drawings.length],
            surface: surfaces[i % surfaces.length],
            open: () => Navigator.of(context)
                .pushNamed('/exam-sessions', arguments: ExamSessionsArgs(exam)),
          ),
      ],
    );
  }

  ExamCardData _card(
    PlanExam exam, {
    required AppDrawing drawing,
    required Color surface,
    required VoidCallback open,
  }) {
    final booking = bookingOf(exam, bookings);
    final day = examDay(exam, bookings, now: now);
    final time = booking?.time ?? '';
    return (
      course: courseTitle(exam.name),
      countdown: day == null ? '' : daysUntil(day, today: now),
      lines: [
        day == null
            ? 'Nessun appello in programma'
            : [
                formatLongDay(day, now: now),
                if (time.isNotEmpty) 'ore $time',
              ].join(', '),
        [
          if (exam.credits.isNotEmpty) '${exam.credits} CFU',
          if (booking != null)
            'sei iscritto'
          else if (day != null)
            'non sei iscritto',
        ].join(', '),
      ],
      drawing: drawing,
      surface: surface,
      onPress: open,
    );
  }
}
