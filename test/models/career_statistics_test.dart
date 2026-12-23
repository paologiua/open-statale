import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/transcript.dart';

RecordedExam exam(
  String course,
  String vote,
  String date, {
  double cfu = 6,
  String sector = 'INF/01',
}) => RecordedExam(
  course: course,
  sector: sector,
  vote: vote,
  date: date,
  cfu: cfu,
);

CareerStatistics statistics(List<RecordedExam> exams) =>
    CareerStatistics(Transcript(exams: exams, weightedAverage: 0, totalCfu: 0));

void main() {
  final sample = statistics([
    exam('C', '30L', '15-02-2026'),
    exam('B', '27', '20-01-2026', cfu: 12, sector: 'MAT/09'),
    exam('English', 'APPR', '20-01-2026', cfu: 3, sector: ''),
    exam('A', '24', '10-12-2025'),
    exam('Undated', '18', ''),
  ]);

  test('follows the weighted average of the graded exams by date', () {
    expect(sample.averages.map((s) => s.exam.course), ['A', 'B', 'C']);
    expect(sample.averages.map((s) => s.average), [24, 26, 27]);
  });

  test('counts the grades, with honours on their own', () {
    expect(sample.grades.first.grade, 18);
    expect(sample.grades, hasLength(14));
    expect(
      [
        for (final g in sample.grades)
          if (g.count > 0) (g.grade, g.cumLaude, g.count),
      ],
      [(18, false, 1), (24, false, 1), (27, false, 1), (30, true, 1)],
    );
  });

  test('starts the grades from 24 when there are none below', () {
    expect(statistics([exam('A', '29', '')]).grades.first.grade, 24);
  });

  test('is empty without exams', () {
    final empty = CareerStatistics(Transcript.empty);
    expect(empty.averages, isEmpty);
    expect(empty.grades, isEmpty);
  });
}
