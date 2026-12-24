import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// The registration of the student for [exam], unless it is over.
ExamBooking? bookingOf(
  PlanExam exam,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final name = normalizeName(exam.name);
  final today = DateTime(now.year, now.month, now.day);
  return bookings
      .where(
        (b) =>
            normalizeName(b.course) == name &&
            !(b.day?.isBefore(today) ?? false),
      )
      .firstOrNull;
}
