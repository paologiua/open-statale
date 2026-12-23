import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/timetable.dart';

void main() {
  final now = DateTime(2027, 1, 11, 9);

  group('homeMessage', () {
    String message(
      List<ExamBooking> bookings, [
      List<Lesson> lessons = const [],
    ]) => homeMessage(bookings: bookings, lessons: lessons, now: now);

    test('says the nearest exam, whatever the order', () {
      expect(
        message(const [
          ExamBooking(course: 'SISTEMI OPERATIVI', date: '04/02/2027'),
          ExamBooking(course: 'BASI DI DATI', date: '20/01/2027'),
        ]),
        "Tra 9 giorni hai l'esame di Basi di dati.",
      );
    });

    test('skips exams that are over or have no date', () {
      expect(
        message(const [
          ExamBooking(course: 'BASI DI DATI', date: '10/01/2027'),
          ExamBooking(course: 'RETI'),
        ]),
        'Nessun esame in vista.',
      );
    });

    test('without exams, counts the lessons still to come today', () {
      Lesson lesson(int hour, {bool cancelled = false}) => Lesson(
        courseId: '1',
        courseCode: 'X',
        courseName: 'Reti',
        start: DateTime(2027, 1, 11, hour),
        end: DateTime(2027, 1, 11, hour + 1),
        cancelled: cancelled,
      );
      expect(message([], [lesson(7), lesson(10)]), contains('una lezione'));
      expect(
        message([], [lesson(10), lesson(12), lesson(14, cancelled: true)]),
        contains('2 lezioni'),
      );
    });
  });

  test('the drawing of an exam follows the days left', () {
    AppDrawing after(int days) =>
        examDrawing(DateTime(2027, 1, 11 + days), now: now);
    expect(after(0), AppDrawing.running);
    expect(after(2), AppDrawing.running);
    expect(after(3), AppDrawing.reading);
    expect(after(14), AppDrawing.reading);
    expect(after(15), AppDrawing.meditating);
    expect(examDrawing(null, now: now), AppDrawing.reading);
  });

  test('splits the results waiting for an answer', () {
    expect(pendingResultParts('ALGORITMI AVANZATI · 30L'), (
      course: 'Algoritmi avanzati',
      grade: '30L',
    ));
    expect(pendingResultParts('CRITTOGRAFIA · IDONEO').grade, 'Idoneo');
    expect(pendingResultParts('CRITTOGRAFIA · Assente').grade, '');
  });
}
