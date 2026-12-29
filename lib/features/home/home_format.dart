import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/student_status.dart';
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

/// An exam with the sessions open to registration that the student asked to be
/// told about: at least one, the first to close first.
typedef OpenExam = ({PlanExam exam, List<ExamSession> sessions});

/// The exams with sessions in [alerts] that are open to registration. The first
/// to close comes first, those that don't say when last. Not the sessions the
/// student has registered for.
List<OpenExam> openAlerts(
  List<PlanExam> exams,
  List<ExamBooking> bookings,
  Set<ExamAlert> alerts, {
  required DateTime now,
}) {
  int byClosing(ExamSession a, ExamSession b) {
    final (dayA, dayB) = (a.closesDay, b.closesDay);
    if (dayA == null || dayB == null) {
      return (dayA == null ? 1 : 0) - (dayB == null ? 1 : 0);
    }
    return dayA.compareTo(dayB);
  }

  return [
    for (final exam in exams)
      if ([
            for (final session in exam.upcoming(today: now))
              if (session.canRegister &&
                  alerts.contains((code: exam.code, date: session.date)) &&
                  !isBookedFor(exam, session, bookings))
                session,
          ]..sort(byClosing)
          case final sessions when sessions.isNotEmpty)
        (exam: exam, sessions: sessions),
  ]..sort((a, b) => byClosing(a.sessions.first, b.sessions.first));
}

/// What [open] has: "Iscrizioni aperte", "2 appelli aperti".
String openAlertsLabel(OpenExam open) => open.sessions.length == 1
    ? 'Iscrizioni aperte'
    : '${open.sessions.length} appelli aperti';

/// Until when the student can register for the first of [open] to close.
String openAlertsLine(OpenExam open, {required DateTime now}) {
  final last = open.sessions.first.closesDay;
  if (last == null) return 'Vedi gli appelli';
  final line = untilDay(last, now: now);
  return line[0].toUpperCase() + line.substring(1);
}

/// Where the fees due by [deadline] go among [opened], which are in order: with
/// what ends first. Without a deadline, after those that have one.
int feesPlace(List<OpenExam> opened, DateTime? deadline) {
  final later = opened.indexWhere((open) {
    final closes = open.sessions.first.closesDay;
    return closes == null || (deadline != null && !closes.isBefore(deadline));
  });
  return later < 0 ? opened.length : later;
}

/// The things below the first one: "Tasse e un'iscrizione", "2 iscrizioni". One
/// alone by its whole name.
String otherTodosLine(List<OpenExam> opened, {required bool fees}) {
  if (opened.isEmpty) return 'Tasse da pagare';
  if (opened.length == 1 && !fees) {
    return 'Iscrizione a ${courseTitle(opened.single.exam.name)}';
  }
  return [
    if (fees) 'Tasse',
    opened.length == 1 ? "un'iscrizione" : '${opened.length} iscrizioni',
  ].join(' e ');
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

/// A result to show on top of Home.
typedef HomeResult = ({
  /// "" when the portal doesn't say which exam it is.
  String course,

  /// "" when it isn't known.
  String grade,

  /// It waits to be accepted or rejected.
  bool pending,

  /// Not passed, or not taken.
  bool failed,

  /// Null for the [pending] ones: the portal doesn't say it.
  DateTime? publishedDay,
});

/// The results for the top of Home: those to accept, then those published
/// today or yesterday, latest first. The portal gives the day, not the hour.
///
/// [published] is null while it isn't loaded.
List<HomeResult> resultsToShow(
  StudentStatus status,
  ExamResults? published, {
  required DateTime now,
}) {
  final pending = <HomeResult>[
    for (final line in status.pendingResults)
      if (pendingResultParts(line) case (:final course, :final grade))
        (
          course: course,
          grade: grade,
          pending: true,
          failed: false,
          publishedDay: null,
        ),
  ];
  final waiting = {for (final r in pending) normalizeName(r.course)};
  final fresh = <HomeResult>[
    if (published != null)
      for (final r in [
        ...published.exams.where(
          (r) => !waiting.contains(normalizeName(courseTitle(r.course))),
        ),
        ...published.intermediate,
      ])
        if (r.publishedDay case final day?
            when const {0, 1}.contains(_daysAgo(day, now)))
          (
            course: courseTitle(r.course),
            grade: r.hasMark ? r.grade : sentenceCase(r.grade),
            pending: false,
            failed: isFailed(r.grade),
            publishedDay: day,
          ),
  ];
  return [
    ...pending,
    for (final ago in [0, 1])
      ...fresh.where((r) => _daysAgo(r.publishedDay!, now) == ago),
  ];
}

int _daysAgo(DateTime day, DateTime now) => DateTime.utc(
  now.year,
  now.month,
  now.day,
).difference(DateTime.utc(day.year, day.month, day.day)).inDays;

/// What the [results] are: "Esito da accettare", "2 nuovi esiti".
String resultsLabel(List<HomeResult> results) {
  final pending = results.where((r) => r.pending).length;
  if (pending > 1) return '$pending esiti da accettare';
  if (pending == 1) return 'Esito da accettare';
  return results.length == 1 ? 'Nuovo esito' : '${results.length} nuovi esiti';
}

/// Below the first of the [results]: the others, else by when to accept it or
/// when it came out.
String resultsLine(List<HomeResult> results, {required DateTime now}) {
  final first = results.first;
  if (results.length > 2) return 'E altri ${results.length - 1} esiti';
  if (results.length == 2) {
    final grade = results.last.grade;
    return [
      'E un altro esito',
      // "30L" stays as it is, "Respinto" doesn't.
      if (grade.isNotEmpty)
        grade.startsWith(RegExp(r'\d')) ? grade : grade.toLowerCase(),
    ].join(', ');
  }
  if (first.pending) return 'Entro 10 giorni';
  final when = _daysAgo(first.publishedDay!, now) == 0 ? 'oggi' : 'ieri';
  return first.failed ? '${first.grade}, pubblicato $when' : 'Pubblicato $when';
}
