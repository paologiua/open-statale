import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/transcript.dart';

/// How far the degree is, in a few words.
String careerTitle({required double earned, required double planned}) {
  if (earned <= 0) return 'Si parte!';
  if (planned <= 0) return 'Avanti così!';
  return switch (earned / planned) {
    < 0.25 => 'Buon inizio!',
    <= 0.5 => 'Avanti così!',
    < 0.8 => 'Più di metà strada!',
    < 1 => 'Ci sei quasi!',
    _ => "Ce l'hai fatta!",
  };
}

/// The credits earned and those left, in a sentence.
String careerMessage({required double earned, required double planned}) {
  if (planned <= 0) return 'Hai ${formatCfu(earned)} CFU.';
  final missing = planned - earned;
  final done = 'Hai ${formatCfu(earned)} CFU su ${formatCfu(planned)}';
  if (missing <= 0) return '$done, il piano è completo.';
  return missing == 1
      ? '$done, ne manca 1.'
      : '$done, ne mancano ${formatCfu(missing)}.';
}

double _sum(List<double> values) => values.fold(0, (sum, v) => sum + v);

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

/// The weighted average with [cfu] more credits, all passed with [grade].
/// Null when it can't be said: no weighted average yet, or no credits.
double? averageWith(
  StudentData data, {
  required double cfu,
  required int grade,
}) {
  final graded = _sum([
    for (final e in data.transcript.exams)
      if (e.grade != null) e.cfu,
  ]);
  if (!data.hasWeightedAverage || graded <= 0 || cfu <= 0) return null;
  return (data.average * graded + grade * cfu) / (graded + cfu);
}

/// "+1,20", "−0,05", or "=" when the two averages read the same.
String formatChange({required double from, required double to}) {
  final cents = (to * 100).round() - (from * 100).round();
  if (cents == 0) return '=';
  return '${cents > 0 ? '+' : '−'}${formatAverage(cents.abs() / 100)}';
}

/// What the last recorded exam, [course], did to the weighted average: "+0,39
/// sulla media". Empty when it can't be said, as with the first one.
String lastExamChange(Transcript transcript, String course) {
  final steps = CareerStatistics(transcript).averages;
  if (steps.length < 2) return '';
  if (normalizeName(steps.last.exam.course) != normalizeName(course)) return '';
  final change = formatChange(
    from: steps[steps.length - 2].average,
    to: steps.last.average,
  );
  return change == '=' ? 'La media non cambia' : '$change sulla media';
}

/// A grade as unimia writes it: "28", "30L", "APPR".
typedef ExamVote = ({int? grade, bool honours, String label});

/// The parts of [vote]. The grade is null for a pass without one; the label
/// is as people say it: "28", "30 e lode", "approvato".
ExamVote parseVote(String vote) {
  final exam = RecordedExam(
    course: '',
    sector: '',
    vote: vote,
    date: '',
    cfu: 0,
  );
  return (
    grade: exam.grade,
    honours: exam.cumLaude,
    label: exam.cumLaude
        ? '30 e lode'
        : exam.grade != null
        ? '${exam.grade}'
        : vote.trim().toLowerCase(),
  );
}

/// "15-02-2026", as unimia writes days, or null.
DateTime? parseDay(String date) =>
    RecordedExam(course: '', sector: '', vote: '', date: date, cfu: 0).day;

/// Whether [course] is the final exam of the degree: it has no grade out of
/// 30, so it doesn't count for the average.
bool isFinalExam(String course) =>
    RegExp(r'\b(PROVA|ESAME|ELABORATO) FINALE\b|\bTESI\b')
        .hasMatch(normalizeName(course));

/// The average once [cfu] credits were earned.
typedef AveragePoint = ({double cfu, double average});

/// The average up to the end of the plan with the same [grade] in every
/// exam left.
class ForecastPath {
  const ForecastPath({required this.grade, required this.points});

  final int grade;

  /// From today to the end.
  final List<AveragePoint> points;

  double get average => points.last.average;
}

/// How the weighted average came to be, and where it can go.
class AverageForecast {
  AverageForecast(StudentData data) {
    if (!data.hasWeightedAverage) return;
    final earned = data.career.totalCfu;
    var cfu = 0.0;
    final averages = {
      for (final step in CareerStatistics(data.transcript).averages)
        step.exam: step.average,
    };
    final dated = data.transcript.exams.where((e) => e.day != null).toList()
      ..sort((a, b) => a.day!.compareTo(b.day!));
    for (final exam in dated) {
      cfu += exam.cfu;
      final average = averages[exam];
      if (average != null && cfu < earned) {
        history.add((cfu: cfu, average: average));
      }
    }
    // Today has the official average, which may include extra points.
    history.add((cfu: earned, average: data.average));

    var left = plannedCfu(data.curriculum) - earned;
    if (!data.transcript.exams.any((e) => isFinalExam(e.course))) {
      final finalCfu = _sum([
        for (final c in data.curriculum)
          if (isFinalExam(c.course)) cfuOf(c),
      ]);
      withoutFinalExam = finalCfu > 0;
      left -= finalCfu;
    }
    if (left <= 0) return;

    const steps = 24;
    for (final grade in {30, data.average.round().clamp(18, 30), 18}) {
      final points = <AveragePoint>[history.last];
      for (var i = 1; i <= steps; i++) {
        final added = left * i / steps;
        final average = averageWith(data, cfu: added, grade: grade);
        if (average == null) return;
        points.add((cfu: earned + added, average: average));
      }
      paths.add(ForecastPath(grade: grade, points: points));
    }
    missing = left;
  }

  /// After each exam with a grade, up to today. Empty without an average.
  final List<AveragePoint> history = [];

  /// The best first. Empty when there are no exams left.
  final List<ForecastPath> paths = [];

  /// CFU of the exams left, 0 when there are no [paths].
  double missing = 0;

  /// Whether the plan also has a final exam still to take, left out.
  bool withoutFinalExam = false;
}
