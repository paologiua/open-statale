import 'transcript.dart';

/// The weighted average right after one graded exam.
class AverageStep {
  const AverageStep({required this.exam, required this.average});

  final RecordedExam exam;

  /// Weighted by CFU over the exams up to and including [exam].
  final double average;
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

/// The series behind the charts of Career, from a [Transcript].
class CareerStatistics {
  CareerStatistics(Transcript transcript)
    : averages = _averages(transcript.exams),
      grades = _grades(transcript.exams);

  /// Oldest first. Exams without a grade, a date or CFU are left out.
  /// Honours count as 30, so the last one can differ from the official
  /// average, which may include the extra points of the course rules.
  final List<AverageStep> averages;

  /// Every grade from 24, or the lowest one if below, to 30 with honours.
  /// Empty without graded exams.
  final List<GradeCount> grades;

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
}
