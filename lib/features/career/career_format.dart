import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/timetable.dart';

/// The way to the degree in blocks, each an exam as wide as its CFU: those
/// passed, oldest first, and those left. Without the single courses, or when
/// they don't add up to the credits unimia says, one block has the rest.
({List<double> done, List<double> left}) careerPath(StudentData data) {
  final exams = [...data.transcript.exams]
    ..sort(
      (a, b) => (a.day ?? DateTime(9999)).compareTo(b.day ?? DateTime(9999)),
    );
  final earned = data.career.totalCfu;
  final done = [
    for (final e in exams)
      if (e.cfu > 0) e.cfu,
  ];
  final unlisted = earned - _sum(done);
  if (unlisted > 0) done.add(unlisted);

  final missing = plannedCfu(data.curriculum) - earned;
  if (missing <= 0) return (done: done, left: const []);
  final passed = [for (final e in exams) normalizeName(e.course)];
  final left = <double>[];
  for (final course in data.curriculum) {
    final name = normalizeName(course.course);
    final i = passed.indexWhere(
      (p) =>
          p == name ||
          // unimia cuts the long names of the plan.
          (course.course.length >= cutNameLength && p.startsWith(name)),
    );
    if (i >= 0) {
      passed.removeAt(i);
    } else if (cfuOf(course) > 0) {
      left.add(cfuOf(course));
    }
  }
  return (
    done: done,
    left: (_sum(left) - missing).abs() < 0.5 ? left : [missing],
  );
}

double _sum(List<double> values) => values.fold(0, (sum, v) => sum + v);

/// CFU of an exam still to take, 0 if unreadable.
double planExamCfu(PlanExam exam) =>
    double.tryParse(exam.credits.replaceAll(',', '.').trim()) ?? 0;

/// The booking of [exam], if the student has registered for a session.
ExamBooking? bookingOf(PlanExam exam, List<ExamBooking> bookings) {
  final name = normalizeName(exam.name);
  return bookings.where((b) => normalizeName(b.course) == name).firstOrNull;
}

/// The day of the session the student has registered for, else of the next
/// one.
DateTime? examDay(
  PlanExam exam,
  List<ExamBooking> bookings, {
  required DateTime now,
}) => bookingOf(exam, bookings)?.day ?? exam.nextSession(today: now)?.day;

/// The exams still to take by day, nearest first, those without a session
/// last.
List<PlanExam> nextExams(
  List<PlanExam> exams,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final days =
      [
        for (final (i, e) in exams.indexed)
          (
            i: i,
            exam: e,
            day: examDay(e, bookings, now: now) ?? DateTime(9999),
          ),
      ]..sort((a, b) {
        final byDay = a.day.compareTo(b.day);
        return byDay != 0 ? byDay : a.i.compareTo(b.i);
      });
  return [for (final d in days) d.exam];
}

/// The weighted average after passing [exams] with [grade]. Null when it
/// can't be said: no weighted average yet, or no credits.
double? averageAfter(StudentData data, List<PlanExam> exams, int grade) {
  if (!data.hasWeightedAverage) return null;
  final graded = _sum([
    for (final e in data.transcript.exams)
      if (e.grade != null) e.cfu,
  ]);
  final added = _sum([for (final e in exams) planExamCfu(e)]);
  if (graded <= 0 || added <= 0) return null;
  return (data.average * graded + grade * added) / (graded + added);
}
