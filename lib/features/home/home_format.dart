import 'dart:math' as math;

import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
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
typedef ExamToTake = ({
  PlanExam exam,
  ExamSession session,

  /// The student asked to be told about it.
  bool alerted,
});

/// The exams to suggest on Home: those open to registration, else those with a
/// session to come. Not the exams the student has already registered for.
///
/// The open ones with a session in [alerts] come first, all of them, from the
/// first to close; each with that session, unless it is the one booked. The
/// others follow, nearest first, until they are [max] in all.
///
/// Of the exams outside the plan only those in [alerts] are there, open by the
/// days saved with them.
({bool open, List<ExamToTake> exams}) examsToTake(
  List<PlanExam> exams,
  List<ExamBooking> bookings, {
  required DateTime now,
  ExamAlertDetails alerts = const {},
  int max = 3,
}) {
  final alerted = <ExamToTake>[];
  final open = <ExamToTake>[];
  final upcoming = <ExamToTake>[];
  for (final exam in exams) {
    final sessions = exam.upcoming(today: now);
    final asked = [
      for (final session in sessions)
        if (alerts[(code: exam.code, date: session.date)] case final detail?
            when session.canRegister && !isBookedFor(exam, session, bookings))
          // The list of the plan has the days of the first session only.
          session.closesOn.isEmpty
              ? session.withDetail(closesOn: detail.closesOn)
              : session,
    ]..sort(_byClosing);
    if (asked.isNotEmpty) {
      alerted.add((exam: exam, session: asked.first, alerted: true));
      continue;
    }
    if (bookingOf(exam, bookings, now: now) != null) continue;
    final first = sessions.where((s) => s.canRegister).firstOrNull;
    if (first != null) {
      open.add((exam: exam, session: first, alerted: false));
    } else if (sessions.isNotEmpty) {
      upcoming.add((exam: exam, session: sessions.first, alerted: false));
    }
  }
  for (final exam in _askedOutsidePlan(exams, alerts, now)) {
    final asked = [
      for (final session in exam.sessions)
        if (!isBookedFor(exam, session, bookings)) session,
    ]..sort(_byClosing);
    if (asked.isNotEmpty) {
      alerted.add((exam: exam, session: asked.first, alerted: true));
    }
  }
  alerted.sort((a, b) => _byClosing(a.session, b.session));
  final anyOpen = alerted.isNotEmpty || open.isNotEmpty;
  final others = anyOpen ? open : upcoming
    ..sort((a, b) => a.session.day!.compareTo(b.session.day!));
  return (
    open: anyOpen,
    exams: [...alerted, ...others.take(math.max(0, max - alerted.length))],
  );
}

/// The exams outside the plan with a bell on a session open now, each with
/// those sessions. Not those that are in the [plan] by now.
List<PlanExam> _askedOutsidePlan(
  List<PlanExam> plan,
  ExamAlertDetails alerts,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final inPlan = {for (final exam in plan) exam.code};
  final found = <String, PlanExam>{};
  for (final MapEntry(key: alert, value: detail) in alerts.entries) {
    final day = parseExamDate(alert.date);
    if (!detail.outsidePlan ||
        inPlan.contains(alert.code) ||
        day == null ||
        day.isBefore(today) ||
        !isOpenBySavedDays(detail, now: now)) {
      continue;
    }
    final exam =
        found[alert.code] ?? PlanExam(code: alert.code, name: detail.name);
    found[alert.code] = exam.withSessions([
      ...exam.sessions,
      ExamSession(
        date: alert.date,
        canRegister: true,
        opensOn: detail.opensOn,
        closesOn: detail.closesOn,
      ),
    ]);
  }
  return found.values.toList();
}

/// Those that don't say when they close come last.
int _byClosing(ExamSession a, ExamSession b) {
  final (dayA, dayB) = (a.closesDay, b.closesDay);
  if (dayA == null || dayB == null) {
    return (dayA == null ? 1 : 0) - (dayB == null ? 1 : 0);
  }
  return dayA.compareTo(dayB);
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

  /// Null when it isn't known.
  DateTime? publishedDay,

  /// The time to answer is over: it is accepted, and not in the career yet.
  bool recording,

  /// The last day to accept or reject it, for the [pending] ones. Null when it
  /// isn't known.
  DateTime? deadline,
});

/// The results for the top of Home: those to accept, the first to expire
/// first, then those published today or yesterday, latest first. The portal gives the day, not the hour.
///
/// [published] is null while it isn't loaded.
List<HomeResult> resultsToShow(
  StudentStatus status,
  ExamResults? published, {
  required DateTime now,
}) {
  final taken = examsTaken(published, [
    for (final line in status.pendingResults) pendingResultParts(line),
  ], now: now);
  final today = DateTime(now.year, now.month, now.day);
  final waiting = <HomeResult>[
    for (final (:result, :pending, intermediate: _) in taken)
      if (pending)
        if (lastDayToAccept(result.publishedDay, now: now) case final last)
          (
            course: courseTitle(result.course),
            grade: result.hasMark ? result.grade : sentenceCase(result.grade),
            pending: last == null || !last.isBefore(today),
            failed: false,
            recording: last != null && last.isBefore(today),
            publishedDay: result.publishedDay,
            deadline: last,
          ),
  ];
  final pending = waiting.where((r) => r.pending);
  final byDeadline = [
    ...pending.where((r) => r.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!)),
    ...pending.where((r) => r.deadline == null),
  ];
  final names = {for (final r in waiting) normalizeName(r.course)};
  final fresh = <HomeResult>[
    if (published != null)
      for (final r in [
        ...published.exams.where(
          (r) => !names.contains(normalizeName(courseTitle(r.course))),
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
            recording: false,
            publishedDay: day,
            deadline: null,
          ),
  ];
  return [
    ...byDeadline,
    for (final ago in [0, 1])
      ...fresh.where((r) => _daysAgo(r.publishedDay!, now) == ago),
    ...waiting.where((r) => r.recording),
  ];
}

int _daysAgo(DateTime day, DateTime now) => DateTime.utc(
  now.year,
  now.month,
  now.day,
).difference(DateTime.utc(day.year, day.month, day.day)).inDays;

/// How near the fees must be due to come before a result that is to accept by a
/// day the portal doesn't say.
const _nearFees = 3;

/// Whether the [fees] come before the [results]: what is due first does. At
/// the same day it is the results, which can't be accepted later. Those only to
/// read can wait.
bool feesFirst(List<HomeResult> results, Fees fees, {required DateTime now}) {
  if (results.isEmpty) return true;
  if (fees.toPay <= 0) return false;
  final due = parseExamDate(fees.nextDeadline);
  return results
      .where((r) => r.pending)
      .every(
        (r) =>
            due != null &&
            (r.deadline != null
                ? due.isBefore(r.deadline!)
                : -_daysAgo(due, now) <= _nearFees),
      );
}

/// What the [results] are: "Accetta o rifiuta", "2 nuovi esiti", "2 esiti, uno
/// da accettare".
String resultsLabel(List<HomeResult> results) {
  final all = results.length;
  final pending = results.where((r) => r.pending).length;
  if (all == 1) {
    if (pending == 1) return 'Accetta o rifiuta';
    return results.first.recording ? 'Esito in registrazione' : 'Nuovo esito';
  }
  if (pending == 0) {
    return results.any((r) => r.recording) ? '$all esiti' : '$all nuovi esiti';
  }
  if (pending == all) return '$all esiti da accettare';
  return '$all esiti, ${pending == 1 ? 'uno' : pending} da accettare';
}

/// Below the first of the [results]: by when to answer, else the others or when
/// it came out.
String resultsLine(List<HomeResult> results, {required DateTime now}) {
  final first = results.first;
  if (first.pending) return _answerBy(results, now: now);
  if (results.length > 2) return 'E altri ${results.length - 1} esiti';
  if (results.length == 2) return 'E un altro esito${_grade(results.last)}';
  if (first.recording) return 'I 10 giorni sono passati';
  final when = _daysAgo(first.publishedDay!, now) == 0 ? 'oggi' : 'ieri';
  return first.failed ? '${first.grade}, pubblicato $when' : 'Pubblicato $when';
}

/// "Entro il 17 gennaio", and whose day it is when more wait: "Il primo entro
/// il 17 gennaio", "Entrambi entro …". Only when all their days are known is the
/// first one shown surely the first to expire.
String _answerBy(List<HomeResult> results, {required DateTime now}) {
  final days = [
    for (final r in results)
      if (r.pending) r.deadline,
  ];
  if (days.contains(null)) return "Entro 10 giorni dall'uscita";
  final line = byDayLine(days.first!, now: now);
  if (days.length == 1) return line;
  final who = days.toSet().length > 1
      ? 'Il primo'
      : days.length == 2
      ? 'Entrambi'
      : 'Tutti';
  return '$who ${lowerFirst(line)}';
}

/// ", 28", ", respinto", or "" when it isn't known.
String _grade(HomeResult result) {
  final grade = result.grade;
  if (grade.isEmpty) return '';
  // "30L" stays as it is, "Respinto" doesn't.
  return ', ${grade.startsWith(RegExp(r'\d')) ? grade : grade.toLowerCase()}';
}

/// The [results] in few lines: each of two, or the first and how many more.
List<MoreLine> resultsLines(List<HomeResult> results) {
  final more = results.length - 1;
  return [
    for (final r in results.take(more > 1 ? 1 : 2))
      (text: r.course.isEmpty ? 'Esito' : r.course, end: _grade(r)),
    if (more > 1) (text: 'e altri $more', end: ''),
  ];
}
