import 'transcript.dart';

/// The weighted average right after one graded exam.
class AverageStep {
  const AverageStep({required this.exam, required this.average});

  final RecordedExam exam;

  /// Weighted by CFU over the exams up to and including [exam].
  final double average;
}

/// The credits earned up to the end of one exam day.
class CreditsStep {
  const CreditsStep({
    required this.day,
    required this.exams,
    required this.total,
  });

  final DateTime day;

  /// The exams recorded on [day].
  final List<RecordedExam> exams;
  final double total;

  double get earned => exams.fold(0, (sum, exam) => sum + exam.cfu);
}

/// How many exams got one grade: 18–30, or 30 with honours.
class GradeCount {
  const GradeCount({
    required this.grade,
    required this.count,
    this.cumLaude = false,
  });

  final int grade;
  final bool cumLaude;
  final int count;
}

/// The credits earned in one scientific-disciplinary sector.
class SectorCredits {
  const SectorCredits({
    required this.sector,
    required this.cfu,
    required this.exams,
    required this.average,
  });

  /// E.g. "INF/01", "" when unimia doesn't say.
  final String sector;
  final double cfu;
  final int exams;

  /// Weighted average of its graded exams, null if there are none.
  final double? average;
}

/// The series behind the charts of the Statistics page, from a [Transcript].
class CareerStatistics {
  CareerStatistics(Transcript transcript)
    : averages = _averages(transcript.exams),
      credits = _credits(transcript.exams),
      grades = _grades(transcript.exams),
      sectors = _sectors(transcript.exams);

  /// Oldest first. Exams without a grade, a date or CFU are left out.
  /// Honours count as 30, so the last one can differ from the official
  /// average, which may include the extra points of the course rules.
  final List<AverageStep> averages;

  /// One per exam day, oldest first. Exams without a date are left out.
  final List<CreditsStep> credits;

  /// Every grade from 24, or the lowest one if below, to 30 with honours.
  /// Empty without graded exams.
  final List<GradeCount> grades;

  /// Most credits first.
  final List<SectorCredits> sectors;

  /// The exams with a date, oldest first; same-day ones keep their order.
  static List<({RecordedExam exam, DateTime day})> _dated(
    List<RecordedExam> exams,
  ) {
    final dated = [
      for (final (i, exam) in exams.indexed)
        if (exam.day case final day?) (i: i, exam: exam, day: day),
    ];
    dated.sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      return byDay != 0 ? byDay : a.i.compareTo(b.i);
    });
    return [for (final d in dated) (exam: d.exam, day: d.day)];
  }

  static double? _average(Iterable<RecordedExam> exams) {
    var points = 0.0;
    var cfu = 0.0;
    for (final exam in exams) {
      final grade = exam.grade;
      if (grade == null) continue;
      points += grade * exam.cfu;
      cfu += exam.cfu;
    }
    return cfu > 0 ? points / cfu : null;
  }

  static List<AverageStep> _averages(List<RecordedExam> exams) {
    final graded = [
      for (final (:exam, day: _) in _dated(exams))
        if (exam.grade != null && exam.cfu > 0) exam,
    ];
    return [
      for (final (i, exam) in graded.indexed)
        AverageStep(exam: exam, average: _average(graded.take(i + 1))!),
    ];
  }

  static List<CreditsStep> _credits(List<RecordedExam> exams) {
    final byDay = <DateTime, List<RecordedExam>>{};
    for (final (:exam, :day) in _dated(exams)) {
      if (exam.cfu > 0) (byDay[day] ??= []).add(exam);
    }
    var total = 0.0;
    return [
      for (final MapEntry(key: day, value: exams) in byDay.entries)
        CreditsStep(
          day: day,
          exams: exams,
          total: total += exams.fold(0, (sum, exam) => sum + exam.cfu),
        ),
    ];
  }

  static List<GradeCount> _grades(List<RecordedExam> exams) {
    final graded = exams.where((exam) => exam.grade != null);
    if (graded.isEmpty) return const [];
    final lowest = graded.fold(
      24,
      (low, exam) => exam.grade! < low ? exam.grade! : low,
    );
    return [
      for (var grade = lowest; grade <= 30; grade++)
        GradeCount(
          grade: grade,
          count: graded.where((e) => e.grade == grade && !e.cumLaude).length,
        ),
      GradeCount(
        grade: 30,
        cumLaude: true,
        count: graded.where((e) => e.cumLaude).length,
      ),
    ];
  }

  static List<SectorCredits> _sectors(List<RecordedExam> exams) {
    final bySector = <String, List<RecordedExam>>{};
    for (final exam in exams) {
      if (exam.cfu > 0) (bySector[exam.sector.trim()] ??= []).add(exam);
    }
    return [
      for (final MapEntry(key: sector, value: exams) in bySector.entries)
        SectorCredits(
          sector: sector,
          cfu: exams.fold(0, (sum, exam) => sum + exam.cfu),
          exams: exams.length,
          average: _average(exams),
        ),
    ]..sort((a, b) {
      final byCfu = b.cfu.compareTo(a.cfu);
      return byCfu != 0 ? byCfu : a.sector.compareTo(b.sector);
    });
  }
}
