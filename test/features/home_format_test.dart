import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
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

  group('examsToTake with alerts', () {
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
      exam('E', [session('01/02/2027')]),
      exam('F', [session('02/02/2027')]),
    ];
    final all = {
      for (final e in exams)
        for (final s in e.sessions) (code: e.code, date: s.date),
    };
    List<String> found(
      Set<ExamAlert> alerts, [
      List<ExamBooking> bookings = const [],
    ]) => [
      for (final e in examsToTake(
        exams,
        bookings,
        alerts: {for (final a in alerts) a: unknownAlertDetail},
        now: now,
      ).exams)
        '${e.exam.name} ${e.session.date}${e.alerted ? ' *' : ''}',
    ];

    test('those asked for come first, with the session that closes first', () {
      expect(
        found({
          (code: 'B', date: '10/02/2027'),
          (code: 'B', date: '28/02/2027'),
          (code: 'C', date: '11/02/2027'),
        }),
        ['C 11/02/2027 *', 'B 28/02/2027 *', 'E 01/02/2027'],
      );
      // Not the first session of its exam.
      expect(
        found({(code: 'B', date: '28/02/2027')}).first,
        startsWith('B 28'),
      );
    });

    test('all of them, also when they are more than the others may be', () {
      expect(found(all), [
        'C 11/02/2027 *',
        'B 28/02/2027 *',
        'A 20/02/2027 *',
        'E 01/02/2027 *',
        'F 02/02/2027 *',
      ]);
    });

    test('not one still closed', () {
      expect(found({(code: 'D', date: '12/02/2027')}), [
        'E 01/02/2027',
        'F 02/02/2027',
        'B 10/02/2027',
      ]);
    });

    test('not the session booked, still the others of its exam', () {
      const booked = [ExamBooking(course: 'B', date: '28/02/2027')];
      expect(found(all, booked), contains('B 10/02/2027 *'));
      expect(
        found({(code: 'B', date: '28/02/2027')}, booked).join(),
        isNot(contains('B')),
      );
    });
  });

  test('examsToTake has those outside the plan with a bell, while open', () {
    const alert = (code: 'X', date: '20/02/2027');
    List<String> found(
      DateTime now, {
      bool outsidePlan = true,
      List<PlanExam> plan = const [],
      List<ExamBooking> bookings = const [],
    }) => [
      for (final e in examsToTake(
        plan,
        bookings,
        alerts: {
          alert: (
            name: 'VISION',
            opensOn: '01/02/2027',
            closesOn: '10/02/2027',
            outsidePlan: outsidePlan,
          ),
        },
        now: now,
      ).exams)
        '${e.exam.name} ${e.session.date}${e.alerted ? ' *' : ''}',
    ];
    const shown = ['VISION 20/02/2027 *'];
    expect(found(DateTime(2027, 1, 31, 23)), isEmpty);
    expect(found(DateTime(2027, 2, 1, 8)), shown);
    expect(found(DateTime(2027, 2, 10, 23)), shown);
    expect(found(DateTime(2027, 2, 11)), isEmpty);
    final open = DateTime(2027, 2, 5);
    // Of the plan until it was passed.
    expect(found(open, outsidePlan: false), isEmpty);
    // In the plan by now, which knows better.
    expect(
      found(
        open,
        plan: const [PlanExam(code: 'X', name: 'VISION')],
      ),
      isEmpty,
    );
    expect(
      found(
        open,
        bookings: const [ExamBooking(course: 'VISION', date: '20/02/2027')],
      ),
      isEmpty,
    );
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
      expect(resultsLabel(results), '2 esiti, uno da accettare');
      expect(resultsLine(results, now: now), 'Entro il 20 gennaio');
    });

    test('those to accept, the first to expire first', () {
      const status = StudentStatus(
        pendingResults: ['ALFA · 28', 'BETA · 26', 'GAMMA · 30L'],
      );
      List<HomeResult> of({String alfa = '', String beta = '08/01/2027'}) =>
          resultsToShow(status, (
            exams: [
              result('ALFA', '28', alfa),
              result('BETA', '26', beta),
              result('GAMMA', '30L', '04/01/2027'),
            ],
            intermediate: const [],
          ), now: now);
      String line(List<HomeResult> results) => resultsLine(results, now: now);

      final some = of();
      expect([for (final r in some) r.course], ['Gamma', 'Beta', 'Alfa']);
      expect(some.map((r) => r.deadline), [
        DateTime(2027, 1, 13),
        DateTime(2027, 1, 17),
        null,
      ]);
      expect(resultsLabel(some), '3 esiti da accettare');
      // Alfa could expire before: no day is given.
      expect(line(some), "Entro 10 giorni dall'uscita");

      final all = of(alfa: '10/01/2027');
      expect(all.first.course, 'Gamma');
      expect(line(all), 'Il primo entro il 13 gennaio');
      expect(line([all.first]), 'Entro il 13 gennaio');
      final same = of(alfa: '04/01/2027', beta: '04/01/2027');
      expect(line(same), 'Tutti entro il 13 gennaio');
      expect(line(same.take(2).toList()), 'Entrambi entro il 13 gennaio');

      expect(resultsLines(all), [
        (text: 'Gamma', end: ', 30L'),
        (text: 'e altri 2', end: ''),
      ]);
      expect(resultsLines(all.take(2).toList()), [
        (text: 'Gamma', end: ', 30L'),
        (text: 'Beta', end: ', 26'),
      ]);
    });

    test('the last day to answer is today, then it is being recorded', () {
      HomeResult on(int day) => resultsToShow(pending, (
        exams: [result('ALGORITMI AVANZATI', '28', '02/01/2027')],
        intermediate: const [],
      ), now: DateTime(2027, 1, day, 9)).single;
      String line(int day) =>
          resultsLine([on(day)], now: DateTime(2027, 1, day, 9));
      expect(line(9), "Entro l'11 gennaio");
      expect(line(10), 'Entro domani');
      expect(line(11), 'Entro oggi');
      expect(line(12), 'Entro oggi');
      expect(resultsLabel([on(12)]), 'Accetta o rifiuta');
      expect(on(13).pending, isFalse);
      expect(resultsLabel([on(13)]), 'Esito in registrazione');
      expect(line(13), 'I 10 giorni sono passati');
      const fees = Fees(
        items: [Fee(reason: 'A', installment: '1', due: 1, paid: 0, toPay: 1)],
      );
      expect(feesFirst([on(12)], fees, now: now), isFalse);
      expect(feesFirst([on(13)], fees, now: now), isTrue);
    });

    test('feesFirst puts first what is due first', () {
      Fees due(String day) => Fees(
        items: const [
          Fee(reason: 'A', installment: '1', due: 1, paid: 0, toPay: 1),
        ],
        messages: [if (day.isNotEmpty) 'Rata in scadenza $day'],
      );
      HomeResult waiting(DateTime? deadline) => (
        course: 'A',
        grade: '28',
        pending: true,
        failed: false,
        recording: false,
        publishedDay: null,
        deadline: deadline,
      );
      bool first(DateTime? deadline, Fees fees) =>
          feesFirst([waiting(deadline)], fees, now: now);

      final day = DateTime(2027, 1, 15);
      expect(first(day, due('14/01/2027')), isTrue);
      expect(first(day, due('15/01/2027')), isFalse);
      expect(first(day, due('16/01/2027')), isFalse);
      expect(first(day, due('')), isFalse);
      // The day of the result isn't known.
      expect(first(null, due('14/01/2027')), isTrue);
      expect(first(null, due('15/01/2027')), isFalse);
      expect(first(null, due('')), isFalse);

      // Nothing to accept.
      final read = [
        (
          course: 'A',
          grade: '28',
          pending: false,
          failed: false,
          recording: false,
          publishedDay: now,
          deadline: null,
        ),
      ];
      expect(feesFirst(read, due(''), now: now), isTrue);
      expect(feesFirst(read, Fees.empty, now: now), isFalse);
      expect(feesFirst(read, Fees.unavailable, now: now), isFalse);
      expect(feesFirst(const [], Fees.unavailable, now: now), isTrue);
    });

    test('while they load, those to accept', () {
      expect(resultsToShow(pending, null, now: now), hasLength(1));
      expect(resultsToShow(StudentStatus.empty, null, now: now), isEmpty);
    });
  });
}
