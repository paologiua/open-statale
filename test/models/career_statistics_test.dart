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

  test('adds up the credits by day, pass marks included', () {
    expect(sample.credits.map((s) => s.day), [
      DateTime(2025, 12, 10),
      DateTime(2026, 1, 20),
      DateTime(2026, 2, 15),
    ]);
    expect(sample.credits.map((s) => s.earned), [6, 15, 6]);
    expect(sample.credits.map((s) => s.total), [6, 21, 27]);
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

  test('groups the credits by sector, the biggest first', () {
    expect(sample.sectors.map((s) => (s.sector, s.cfu, s.exams, s.average)), [
      ('INF/01', 18.0, 3, 24.0),
      ('MAT/09', 12.0, 1, 27.0),
      ('', 3.0, 1, null),
    ]);
  });

  test('is empty without exams', () {
    final empty = CareerStatistics(Transcript.empty);
    expect(empty.averages, isEmpty);
    expect(empty.credits, isEmpty);
    expect(empty.grades, isEmpty);
    expect(empty.sectors, isEmpty);
  });
}
