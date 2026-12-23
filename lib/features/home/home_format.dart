import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/timetable.dart';

/// The bookings by day, nearest first, those without a readable day last.
List<ExamBooking> byDay(List<ExamBooking> bookings) {
  final dated = bookings.where((b) => b.day != null).toList()
    ..sort((a, b) => a.day!.compareTo(b.day!));
  return [...dated, ...bookings.where((b) => b.day == null)];
}

/// The sentence under the greeting: the next exam, else today's lessons.
String homeMessage({
  required List<ExamBooking> bookings,
  required List<Lesson> lessons,
  required DateTime now,
}) {
  for (final booking in byDay(bookings)) {
    final day = booking.day;
    if (day == null) break;
    final when = daysUntil(day, today: now);
    if (when.isNotEmpty) {
      return "$when hai l'esame di ${courseTitle(booking.course)}.";
    }
  }
  final left = lessonsLeft(lessons, now).length;
  return switch (left) {
    0 => 'Nessun esame in vista.',
    1 => 'Oggi hai ancora una lezione.',
    _ => 'Oggi hai ancora $left lezioni.',
  };
}

/// The lessons of today that are not over nor cancelled.
List<Lesson> lessonsLeft(List<Lesson> lessons, DateTime now) => [
  for (final l in lessons)
    if (!l.cancelled && l.end.isAfter(now) && l.isOn(now)) l,
];

/// The drawing of an exam by how near it is: calm when far, studying when
/// near, running at the last moment.
AppDrawing examDrawing(DateTime? day, {required DateTime now}) {
  if (day == null) return AppDrawing.reading;
  final days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (days) {
    < 0 => AppDrawing.reading,
    <= 2 => AppDrawing.running,
    <= 14 => AppDrawing.reading,
    _ => AppDrawing.meditating,
  };
}

/// "ALGORITMI AVANZATI · 28", as the portal's list is read, in its parts.
/// The grade is "" when the line doesn't end with one, or with "Idoneo".
({String course, String grade}) pendingResultParts(String line) {
  final match = RegExp(
    r'^(.+?) · (\d{1,2}\s*L?|idone[oa]|approvat[oa])$',
    caseSensitive: false,
  ).firstMatch(line.trim());
  if (match == null) return (course: courseTitle(line), grade: '');
  final grade = match[2]!.toUpperCase();
  return (
    course: courseTitle(match[1]!),
    // "30L" stays as it is, "IDONEO" doesn't.
    grade: grade.startsWith(RegExp(r'\d')) ? grade : sentenceCase(grade),
  );
}

/// "28", "28 e 25", "28, 25 e 30".
String joinWords(List<String> words) => words.length < 2
    ? words.join()
    : '${words.sublist(0, words.length - 1).join(', ')} e ${words.last}';
