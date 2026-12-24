import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/last_exam.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/transcript.dart';

import '../fakes/fake_unimi_data_source.dart';

RecordedExam passed(
  String course,
  double cfu,
  String date, {
  String vote = '28',
}) =>
    RecordedExam(course: course, sector: '', vote: vote, date: date, cfu: cfu);

StudentData student({
  required double earned,
  List<RecordedExam> exams = const [],
  List<CurriculumData> plan = const [],
  double average = 28,
}) => StudentData(
  profile: sampleStudent.profile,
  curriculum: plan,
  career: CareerData(
    recordedExamsNumber: exams.length,
    votesAverage: 0,
    lastRecordedExam: LastRecordedExam(course: '', date: '', vote: ''),
    totalCfu: earned,
  ),
  transcript: Transcript(
    exams: exams,
    weightedAverage: average,
    totalCfu: earned,
  ),
);

void main() {
  test('the band says how far the degree is', () {
    String title(double earned) => careerTitle(earned: earned, planned: 120);
    expect(title(0), 'Si parte!');
    expect(title(18), 'Buon inizio!');
    expect(title(60), 'Avanti così!');
    expect(title(66), 'Più di metà strada!');
    expect(title(96), 'Ci sei quasi!');
    expect(title(120), "Ce l'hai fatta!");
    expect(careerTitle(earned: 18, planned: 0), 'Avanti così!');

    String message(double earned, double planned) =>
        careerMessage(earned: earned, planned: planned);
    expect(message(18, 120), 'Hai 18 CFU su 120, ne mancano 102.');
    expect(message(119, 120), 'Hai 119 CFU su 120, ne manca 1.');
    expect(message(120, 120), 'Hai 120 CFU su 120, il piano è completo.');
    expect(message(18, 0), 'Hai 18 CFU.');
  });

  final some = [
    passed('LOGICA', 12, '10-02-2026', vote: '27'),
    passed('INGLESE', 3, '12-02-2026', vote: 'APPR'),
  ];

  test('averageWith weighs the graded exams only', () {
    final data = student(earned: 15, average: 27, exams: some);
    expect(averageWith(data, cfu: 12, grade: 30), 28.5);
    expect(averageWith(data, cfu: 0, grade: 30), null);
    expect(
      averageWith(student(earned: 0, average: 0), cfu: 12, grade: 30),
      null,
    );
  });

  test('parseVote reads grades, honours and passes', () {
    expect(parseVote('28'), (grade: 28, honours: false, label: '28'));
    expect(parseVote('30L'), (grade: 30, honours: true, label: '30 e lode'));
    expect(parseVote('APPR'), (grade: null, honours: false, label: 'appr'));
  });

  test('formatChange compares what is shown', () {
    expect(formatChange(from: 27, to: 28.2), '+1,20');
    expect(formatChange(from: 27, to: 22.5), '−4,50');
    expect(formatChange(from: 27, to: 27.001), '=');
  });

  group('AverageForecast', () {
    CurriculumData planned(String course, String cfu) =>
        CurriculumData(code: '', course: course, cfu: cfu);

    test('goes to the end of the plan, without the final exam', () {
      final forecast = AverageForecast(
        student(
          earned: 15,
          average: 27.4,
          exams: some,
          plan: [
            planned('Logica', '12'),
            planned('Inglese', '3'),
            planned('Reti', '12'),
            planned('Prova finale', '6'),
          ],
        ),
      );
      expect(forecast.missing, 12);
      expect(forecast.withoutFinalExam, isTrue);
      expect(forecast.history, [
        (cfu: 12.0, average: 27.0),
        (cfu: 15.0, average: 27.4),
      ]);
      expect(forecast.paths.map((p) => p.grade), [30, 27, 18]);
      expect(forecast.paths.first.average, closeTo(28.7, 0.001));
      expect(forecast.paths.last.points.last.cfu, 27);
    });

    test('has a path once when the average is already the best', () {
      final forecast = AverageForecast(
        student(
          earned: 15,
          average: 29.8,
          exams: some,
          plan: [planned('Reti', '30')],
        ),
      );
      expect(forecast.paths.map((p) => p.grade), [30, 18]);
    });

    test('has no paths at the end, and nothing without an average', () {
      final done = AverageForecast(
        student(earned: 15, exams: some, plan: [planned('Logica', '15')]),
      );
      expect(done.paths, isEmpty);
      expect(done.history, isNotEmpty);
      final fresh = AverageForecast(student(earned: 0, average: 0));
      expect(fresh.history, isEmpty);
    });
  });

  test('says what the last exam did to the average', () {
    RecordedExam exam(String course, String vote, String date) => RecordedExam(
      course: course,
      sector: '',
      vote: vote,
      date: date,
      cfu: 6,
    );
    String change(List<RecordedExam> exams, String course) => lastExamChange(
      Transcript(exams: exams, weightedAverage: 0, totalCfu: 0),
      course,
    );
    final first = exam('RETI', '26', '10-01-2026');
    expect(
      change([first, exam('BASI', '30L', '10-02-2026')], 'Basi'),
      '+2,00 sulla media',
    );
    expect(
      change([first, exam('BASI', '26', '10-02-2026')], 'BASI'),
      'La media non cambia',
    );
    expect(change([first], 'RETI'), '');
    // A pass without a grade came after.
    expect(
      change([
        first,
        exam('BASI', '30', '10-02-2026'),
        exam('INGLESE', 'APPR', '10-03-2026'),
      ], 'INGLESE'),
      '',
    );
  });

  test('credits outside the plan do not complete it', () {
    final data = StudentData(
      profile: sampleStudent.profile,
      curriculum: [CurriculumData(code: 'X', course: 'RETI', cfu: '120')],
      career: CareerData(
        recordedExamsNumber: 0,
        votesAverage: 0,
        lastRecordedExam: LastRecordedExam(course: '', date: '', vote: ''),
        totalCfu: 120,
      ),
      transcript: Transcript(
        exams: [passed('LOGICA', 108, '10-02-2026')],
        weightedAverage: 28,
        totalCfu: 108,
      ),
    );
    expect(data.earnedCfu, 108);
    expect(AverageForecast(data).missing, 12);
  });

  test('missing recorded exams count as unimia says, none count as 0', () {
    StudentData data({required int recorded}) => StudentData(
      profile: sampleStudent.profile,
      curriculum: [CurriculumData(code: 'X', course: 'RETI', cfu: '120')],
      career: CareerData(
        recordedExamsNumber: recorded,
        votesAverage: 0,
        lastRecordedExam: LastRecordedExam(course: '', date: '', vote: ''),
        totalCfu: 12,
      ),
    );
    expect(data(recorded: 2).earnedCfu, 12);
    // Credits outside the plan only.
    expect(data(recorded: 0).earnedCfu, 0);
  });
}
