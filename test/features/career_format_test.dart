import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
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

CurriculumData planned(String course, String cfu) =>
    CurriculumData(code: '', course: course, cfu: cfu);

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
  group('careerPath', () {
    test('has the passed exams by date, then the courses left', () {
      final path = careerPath(
        student(
          earned: 15,
          exams: [
            passed('LOGICA', 6, '10-02-2026'),
            passed('BASI DI DATI', 9, '20-01-2026'),
          ],
          plan: [
            planned('Basi di dati', '9'),
            planned('Logica', '6'),
            planned('Reti', '12'),
            planned('Prova finale', '3'),
          ],
        ),
      );
      expect(path.done, [9, 6]);
      expect(path.left, [12, 3]);
    });

    test('knows a name cut by unimia', () {
      const whole =
          'SUSTAINABLE MANAGEMENT OF SUPPLY CHAIN AND ENVIRONMENTAL IMPACT';
      final path = careerPath(
        student(
          earned: 6,
          exams: [passed(whole, 6, '10-02-2026')],
          plan: [planned(whole.substring(0, 58), '6'), planned('Reti', '6')],
        ),
      );
      expect(path.left, [6]);
    });

    test('sums up what does not add up', () {
      final path = careerPath(
        student(
          earned: 42,
          exams: [passed('LOGICA', 6, '10-02-2026')],
          plan: [planned('Reti', '6'), planned('Prova finale', '39')],
        ),
      );
      expect(path.done, [6, 36]);
      expect(path.left, [3]);
    });

    test('has nothing left at the end, nor without a plan', () {
      expect(
        careerPath(student(earned: 6, plan: [planned('Reti', '6')])).left,
        isEmpty,
      );
      expect(careerPath(student(earned: 6)).left, isEmpty);
    });
  });

  group('averageAfter', () {
    const exam = PlanExam(code: 'A', name: 'RETI', credits: '12');

    test('weighs the graded exams only', () {
      final data = student(
        earned: 15,
        average: 27,
        exams: [
          passed('LOGICA', 12, '10-02-2026', vote: '27'),
          passed('INGLESE', 3, '10-02-2026', vote: 'APPR'),
        ],
      );
      expect(averageAfter(data, const [exam], 30), 28.5);
    });

    test('is null without an average or credits', () {
      expect(
        averageAfter(student(earned: 0, average: 0), const [exam], 30),
        null,
      );
      final data = student(
        earned: 6,
        exams: [passed('LOGICA', 6, '10-02-2026')],
      );
      expect(averageAfter(data, const [], 30), null);
      expect(
        averageAfter(data, const [PlanExam(code: 'B', name: 'X')], 30),
        null,
      );
    });
  });

  test('nextExams puts the nearest first, by booking or session', () {
    const exams = [
      PlanExam(code: 'A', name: 'SENZA APPELLI'),
      PlanExam(
        code: 'B',
        name: 'RETI',
        sessions: [ExamSession(date: '10/01/2027')],
      ),
      PlanExam(
        code: 'C',
        name: 'LOGICA',
        sessions: [ExamSession(date: '05/01/2027')],
      ),
    ];
    const bookings = [
      ExamBooking(course: 'Logica', date: '20/02/2027', time: '', place: ''),
    ];
    final now = DateTime(2026, 12, 23);
    expect(nextExams(exams, bookings, now: now).map((e) => e.code), [
      'B',
      'C',
      'A',
    ]);
  });
}
