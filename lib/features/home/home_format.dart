import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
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

/// The lessons to show on Home: those left today, else those of the next day
/// with any. In order of time.
List<Lesson> nextLessons(List<Lesson> lessons, DateTime now) {
  final today = lessonsLeft(lessons, now);
  if (today.isNotEmpty) return today;
  final later = [
    for (final l in lessons)
      if (!l.cancelled && l.start.isAfter(now)) l,
  ]..sort((a, b) => a.start.compareTo(b.start));
  return [
    for (final l in later)
      if (l.isOn(later.first.start)) l,
  ];
}

/// An exam to register for, with the session meant.
typedef ExamToTake = ({PlanExam exam, ExamSession session});

/// The exams to suggest on Home, nearest first and at most [max]: those open
/// to registration, else those with a session to come. Not the exams the
/// student has already registered for.
({bool open, List<ExamToTake> exams}) examsToTake(
  List<PlanExam> exams,
  List<ExamBooking> bookings, {
  required DateTime now,
  int max = 3,
}) {
  final open = <ExamToTake>[];
  final upcoming = <ExamToTake>[];
  for (final exam in exams) {
    if (bookingOf(exam, bookings, now: now) != null) continue;
    final sessions = exam.upcoming(today: now);
    final first = sessions.where((s) => s.canRegister).firstOrNull;
    if (first != null) {
      open.add((exam: exam, session: first));
    } else if (sessions.isNotEmpty) {
      upcoming.add((exam: exam, session: sessions.first));
    }
  }
  final shown = open.isNotEmpty ? open : upcoming
    ..sort((a, b) => a.session.day!.compareTo(b.session.day!));
  return (open: open.isNotEmpty, exams: shown.take(max).toList());
}

/// "Iscrizioni fino al 18 gennaio", "" if the day isn't known.
String closingLine(DateTime? day, {required DateTime now}) =>
    day == null ? '' : 'Iscrizioni fino ${_withArticle('al', day, now: now)}';

/// "Iscrizioni dal 7 gennaio", "" if the day isn't known or isn't to come.
String openingLine(DateTime? day, {required DateTime now}) =>
    day == null || !day.isAfter(now)
    ? ''
    : 'Iscrizioni ${_withArticle('dal', day, now: now)}';

/// "al 18 gennaio", "all'11 gennaio".
String _withArticle(String article, DateTime day, {required DateTime now}) {
  final elided = day.day == 8 || day.day == 11;
  return "$article${elided ? "l'" : ' '}${formatMonthDay(day, now: now)}";
}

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
