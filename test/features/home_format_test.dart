import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/student_status.dart';
import 'package:open_statale/models/timetable.dart';

void main() {
  final now = DateTime(2027, 1, 11, 9);

  group('examsToTake', () {
    PlanExam exam(String name, String date, {bool open = false}) => PlanExam(
      code: name,
      name: name,
      sessions: [ExamSession(date: date, canRegister: open)],
    );
    List<String> names(
      List<PlanExam> exams, [
      List<ExamBooking> bookings = const [],
    ]) => [
      for (final e in examsToTake(exams, bookings, now: now).exams) e.exam.name,
    ];

    test('the open ones first by day, without those booked', () {
      final exams = [
        exam('A', '20/02/2027', open: true),
        exam('B', '10/02/2027', open: true),
        exam('C', '01/02/2027'),
        exam('D', '05/02/2027', open: true),
      ];
      expect(names(exams), ['D', 'B', 'A']);
      expect(
        names(exams, const [ExamBooking(course: 'D', date: '05/02/2027')]),
        ['B', 'A'],
      );
      expect(examsToTake(exams, const [], now: now).open, isTrue);
    });

    test('else the next three, never those over', () {
      final exams = [
        for (var day = 14; day > 9; day--) exam('$day', '$day/01/2027'),
      ];
      expect(names(exams), ['11', '12', '13']);
      expect(examsToTake(exams, const [], now: now).open, isFalse);
    });
  });

  group('openAlerts', () {
    ExamSession session(String date, {String closes = '', bool open = true}) =>
        ExamSession(date: date, canRegister: open, closesOn: closes);
    PlanExam exam(String name, List<ExamSession> sessions) =>
        PlanExam(code: name, name: name, sessions: sessions);
    final exams = [
      exam('A', [session('20/02/2027')]),
      exam('B', [
        session('10/02/2027', closes: '05/02/2027'),
        session('28/02/2027', closes: '02/02/2027'),
      ]),
      exam('C', [session('11/02/2027', closes: '01/02/2027')]),
      exam('D', [session('12/02/2027', open: false)]),
    ];
    final all = {
      for (final e in exams)
        for (final s in e.sessions) (code: e.code, date: s.date),
    };
    List<String> found(
      Set<ExamAlert> alerts, [
      List<ExamBooking> bookings = const [],
    ]) => [
      for (final o in openAlerts(exams, bookings, alerts, now: now))
        '${o.exam.name} ${[for (final s in o.sessions) s.date].join(' ')}',
    ];

    test('one for each exam with all its sessions, the first to close '
        'first', () {
      expect(found(all), [
        'C 11/02/2027',
        'B 28/02/2027 10/02/2027',
        'A 20/02/2027',
      ]);
      expect(found({(code: 'B', date: '10/02/2027')}), ['B 10/02/2027']);
      expect(found(const {}), isEmpty);
    });

    test('not the session booked, still the others of its exam', () {
      const booked = [ExamBooking(course: 'B', date: '28/02/2027')];
      expect(found(all, booked), contains('B 10/02/2027'));
      expect(found({(code: 'B', date: '28/02/2027')}, booked), isEmpty);
    });

    test('the fees go with what ends first, last without a deadline', () {
      final open = openAlerts(exams, const [], all, now: now);
      expect(feesPlace(open, DateTime(2027, 1, 20)), 0);
      expect(feesPlace(open, DateTime(2099)), lessThan(3));
      expect(feesPlace(const [], null), 0);
      final dated = [
        for (final o in open)
          if (o.sessions.first.closesDay != null) o,
      ];
      expect(feesPlace(dated, DateTime(2099)), dated.length);
      expect(feesPlace(open, null), dated.length);
    });

    test('tells what the others are', () {
      final open = openAlerts(exams, const [], all, now: now);
      expect(otherTodosLine(const [], fees: true), 'Tasse da pagare');
      expect(otherTodosLine([open.first], fees: false), 'Iscrizione a C');
      expect(otherTodosLine([open.first], fees: true), "Tasse e un'iscrizione");
      expect(otherTodosLine(open, fees: false), '3 iscrizioni');
      expect(otherTodosLine(open, fees: true), 'Tasse e 3 iscrizioni');
    });

    test('says until when and for how many', () {
      OpenExam one(String closes, [int count = 1]) => (
        exam: exams.first,
        sessions: List.filled(count, session('20/02/2027', closes: closes)),
      );
      String line(String closes, int count) =>
          openAlertsLine(one(closes, count), now: now);
      expect(line('02/02/2027', 1), 'Fino al 2 febbraio');
      expect(line('08/02/2027', 2), "Fino all'8 febbraio");
      expect(line('', 1), 'Vedi gli appelli');
      expect(openAlertsLabel(one('')), 'Iscrizioni aperte');
      expect(openAlertsLabel(one('', 2)), '2 appelli aperti');
    });
  });

  test('nextLessons are those left today, else those of the next day', () {
    Lesson lesson(int day, int hour, {bool cancelled = false}) => Lesson(
      courseId: '1',
      courseCode: 'X',
      courseName: '$day-$hour',
      start: DateTime(2027, 1, day, hour),
      end: DateTime(2027, 1, day, hour + 1),
      cancelled: cancelled,
    );
    List<String> names(List<Lesson> lessons) => [
      for (final l in nextLessons(lessons, now)) l.courseName,
    ];
    final later = [
      lesson(12, 10, cancelled: true),
      lesson(14, 14),
      lesson(13, 14),
      lesson(13, 9),
    ];
    expect(names([lesson(11, 15), ...later]), ['11-15']);
    expect(names([lesson(11, 7), ...later]), ['13-9', '13-14']);
    expect(names([lesson(11, 7)]), isEmpty);
  });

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

  group('resultsToShow', () {
    ExamResult result(String course, String grade, String day) => ExamResult(
      code: course,
      course: course,
      grade: grade,
      publishedOn: day,
    );
    const pending = StudentStatus(pendingResults: ['ALGORITMI AVANZATI · 28']);

    test('those of today and yesterday, latest first', () {
      final results = resultsToShow(StudentStatus.empty, (
        exams: [
          result('A', '24', '10/01/2027'),
          result('B', '30', '09/01/2027'),
          result('C', '30', '12/01/2027'),
          result('D', '30', ''),
        ],
        intermediate: [result('E', 'RESPINTO', '11/01/2027')],
      ), now: now);
      expect([for (final r in results) r.course], ['E', 'A']);
      expect([for (final r in results) r.failed], [true, false]);
      expect(resultsLabel(results), '2 nuovi esiti');
      expect(resultsLine(results, now: now), 'E un altro esito, 24');
      expect(
        resultsLine([results.first], now: now),
        'Respinto, pubblicato oggi',
      );
      expect(resultsLine([results.last], now: now), 'Pubblicato ieri');
    });

    test('one to accept comes first and is not repeated as new', () {
      final results = resultsToShow(pending, (
        exams: [
          result('ALGORITMI AVANZATI', '28', '11/01/2027'),
          result('CRITTOGRAFIA', '30', '11/01/2027'),
        ],
        intermediate: const [],
      ), now: now);
      expect(
        [for (final r in results) r.course],
        ['Algoritmi avanzati', 'Crittografia'],
      );
      expect(resultsLabel(results), 'Esito da accettare');
      expect(resultsLine(results, now: now), 'E un altro esito, 30');
    });

    test('while they load, those to accept', () {
      expect(resultsToShow(pending, null, now: now), hasLength(1));
      expect(resultsToShow(StudentStatus.empty, null, now: now), isEmpty);
    });
  });
}
