import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';

void main() {
  final now = DateTime(2027, 1, 11, 9);

  test('closingIn says how long is left to register', () {
    final now = DateTime(2027, 1, 11, 23, 30);
    String left(int month, int day) =>
        closingIn(DateTime(2027, month, day), now: now);
    expect(left(1, 11), 'Ultimo giorno');
    expect(left(1, 12), 'Fino a domani');
    expect(left(1, 28), 'Ancora 17 giorni');
    // Over the change of the clocks, on 28 March.
    expect(left(4, 11), 'Ancora 90 giorni');
  });

  test('openingLine says only a day to come', () {
    String line(int day) => openingLine(DateTime(2027, 1, day), now: now);
    expect(line(18), 'Iscrizioni dal 18 gennaio');
    expect(
      openingLine(DateTime(2027, 2, 8), now: now),
      "Iscrizioni dall'8 febbraio",
    );
    expect(line(11), '');
    expect(openingLine(null, now: now), '');
  });

  group('examsToCome', () {
    const plan = [
      PlanExam(
        code: 'A',
        name: 'ALGORITMI',
        sessions: [
          ExamSession(date: '09/01/2027', kind: 'SCRITTO'),
          ExamSession(
            date: '09/02/2027',
            kind: 'SCRITTO',
            opensOn: '25/01/2027',
          ),
          ExamSession(date: '09/03/2027', kind: 'SCRITTO'),
        ],
      ),
      PlanExam(
        code: 'B',
        name: 'BASI DI DATI',
        sessions: [
          ExamSession(date: '20/01/2027', kind: 'SCRITTO'),
          ExamSession(date: '22/02/2027', kind: 'ORALE'),
        ],
      ),
      PlanExam(code: 'C', name: 'CRITTOGRAFIA'),
    ];
    const bookings = [
      ExamBooking(
        course: 'BASI DI DATI',
        date: '20/01/2027',
        time: '09:30',
        place: 'AULA ALFA',
      ),
      ExamBooking(course: 'BASI DI DATI', date: '22/02/2027'),
      ExamBooking(course: 'RETI', date: '11/01/2027'),
      ExamBooking(course: 'ALGORITMI', date: '10/01/2027'),
    ];

    test('has every booking and one session per exam, farthest first', () {
      final steps = examsToCome(plan, bookings, now: now);
      expect(
        [for (final s in steps) (s.name, s.day?.day, s.booking != null)],
        [
          ('BASI DI DATI', 22, true),
          ('ALGORITMI', 9, false),
          ('BASI DI DATI', 20, true),
          ('RETI', 11, true),
        ],
      );
      expect(toComeLines(steps[1], now: now), [
        '9 febbraio, scritto, 3 appelli',
        'Iscrizioni dal 25 gennaio',
      ]);
      expect(toComeLines(steps[2], now: now), [
        '20 gennaio, ore 09:30, scritto',
        'Iscritto, Aula Alfa, 2 appelli',
      ]);
      expect(toComeLines(steps[3], now: now), ['11 gennaio', 'Iscritto']);
    });

    test('says how the registrations are', () {
      String lines(ExamSession session) => toComeLines(
        examsToCome(
          [
            PlanExam(code: 'A', name: 'A', sessions: [session]),
          ],
          const [],
          now: now,
        ).single,
        now: now,
      ).join('\n');
      expect(
        lines(const ExamSession(date: '09/02/2027', canRegister: true)),
        '9 febbraio\nIscriviti',
      );
      expect(
        lines(
          const ExamSession(
            date: '09/02/2027',
            canRegister: true,
            closesOn: '08/02/2027',
          ),
        ),
        "9 febbraio\nIscriviti entro l'8 febbraio",
      );
      expect(
        lines(const ExamSession(date: '12/01/2027', closesOn: '10/01/2027')),
        '12 gennaio\nIscrizioni chiuse',
      );
      expect(lines(const ExamSession(date: '12/01/2027')), '12 gennaio');
    });

    test('folds only the exams the student can\'t register for', () {
      final steps = examsToCome(plan, bookings, now: now);
      expect(
        [for (final s in steps) isNotOpen(s)],
        [false, true, false, false],
      );
      expect(
        notOpenLabel([steps[1]], now: now),
        'Algoritmi, 9 febbraio, non ancora aperto',
      );
      final closed = examsToCome(
        const [
          PlanExam(
            code: 'A',
            name: 'ALGORITMI',
            sessions: [ExamSession(date: '12/01/2027', closesOn: '10/01/2027')],
          ),
        ],
        const [],
        now: now,
      ).single;
      expect(
        notOpenLabel([closed], now: now),
        'Algoritmi, 12 gennaio, iscrizioni chiuse',
      );
      final open = examsToCome(
        const [
          PlanExam(
            code: 'A',
            name: 'A',
            sessions: [ExamSession(date: '09/02/2027', canRegister: true)],
          ),
        ],
        const [],
        now: now,
      ).single;
      expect(isNotOpen(open), isFalse);
    });

    test('groups the exams not yet open that come one after the other', () {
      ExamToCome step(String name, {bool open = false}) => (
        name: name,
        day: DateTime(2027, 2, 9),
        booking: null,
        exam: null,
        session: ExamSession(date: '09/02/2027', canRegister: open),
      );
      final groups = notOpenGroups([
        step('A'),
        step('B'),
        step('C', open: true),
        step('D'),
        step('E', open: true),
        step('F', open: true),
      ]);
      expect(
        [for (final g in groups) g.map((s) => s.name).join()],
        ['AB', 'C', 'D', 'E', 'F'],
      );
      expect(
        notOpenLabel(groups.first, now: now),
        'A, 9 febbraio, non ancora aperto; B, 9 febbraio, non ancora aperto',
      );
    });

    test('keeps an exam whose day is unknown, at the top', () {
      final steps = examsToCome(plan, const [
        ExamBooking(course: 'RETI'),
      ], now: now);
      expect(steps.first.name, 'RETI');
      expect(toComeLines(steps.first, now: now), [
        'Data non disponibile',
        'Iscritto',
      ]);
    });
  });

  test('examsWithoutSessions has every exam that is not on the line', () {
    const exams = [
      PlanExam(code: 'A', name: 'A'),
      PlanExam(
        code: 'B',
        name: 'B',
        sessions: [ExamSession(date: '10/01/2027')],
      ),
      PlanExam(
        code: 'C',
        name: 'C',
        sessions: [ExamSession(date: '12/01/2027')],
      ),
      PlanExam(code: 'D', name: 'D'),
    ];
    const bookings = [ExamBooking(course: 'D', date: '20/01/2027')];
    expect(
      [for (final e in examsWithoutSessions(exams, bookings, now: now)) e.code],
      ['A', 'B'],
    );
  });

  group('examsTaken', () {
    ExamResult result(
      String course,
      String grade,
      String date, {
      String published = '',
      String status = '',
    }) => ExamResult(
      code: course,
      course: course,
      grade: grade,
      date: date,
      publishedOn: published,
      status: status,
    );

    test('mixes finals and intermediate tests, the last taken first', () {
      final taken = examsTaken(
        (
          exams: [result('A', '30', '10/12/2026'), result('B', '24', '')],
          intermediate: [result('C', '27', '18/12/2026')],
        ),
        const [],
        now: now,
      );
      expect([for (final t in taken) t.result.course], ['C', 'A', 'B']);
      expect(
        takenLine(taken.first, now: now),
        '18 dicembre 2026, prova in itinere',
      );
    });

    test('says by when to accept, once per result', () {
      final taken = examsTaken(
        (
          exams: [
            result('ANALISI', '28', '07/01/2027', published: '08/01/2027'),
            result('ANALISI', '19', '07/09/2026', published: '08/09/2026'),
          ],
          intermediate: const [],
        ),
        const [(course: 'Analisi', grade: '28')],
        now: now,
      );
      expect([for (final t in taken) t.pending], [true, false]);
      expect(
        takenLine(taken.first, now: now),
        '7 gennaio, accetta o rifiuta entro il 17 gennaio',
      );
    });

    test('shows a result to accept also when the others are missing', () {
      final taken = examsTaken(null, const [
        (course: 'Analisi', grade: '28'),
      ], now: now);
      expect(taken.single.pending, isTrue);
      expect(
        takenLine(taken.single, now: now),
        'Accetta o rifiuta entro 10 giorni dalla pubblicazione',
      );
    });

    test('tells everything the portal says of a result', () {
      const accepted = ExamResult(
        code: 'A',
        course: 'A',
        credits: '6',
        date: '07/01/2027',
        grade: '28',
        president: 'NERI GIULIA',
        status: 'Accettato il 11/01/2027 18:30',
        publishedOn: '08/01/2027',
      );
      expect(
        takenLine((
          result: accepted,
          pending: false,
          intermediate: false,
        ), now: now),
        "7 gennaio, accettato l'11 gennaio alle 18:30",
      );
      expect(
        takenDetails(accepted, now: now),
        "6 CFU, presidente Neri Giulia, pubblicato l'8 gennaio",
      );
      expect(
        takenLine((
          result: result('A', 'ASSENTE', '07/01/2027'),
          pending: false,
          intermediate: false,
        ), now: now),
        '7 gennaio, assente',
      );
    });
  });

  test('otherExamsLine counts what the search adds', () {
    expect(
      otherExamsLine(withoutSessions: 3, outside: 12),
      '3 senza appelli, 12 fuori dal tuo piano',
    );
    expect(
      otherExamsLine(withoutSessions: 3, outside: null),
      '3 senza appelli',
    );
    expect(
      otherExamsLine(withoutSessions: 0, outside: null),
      'Anche fuori dal tuo piano di studi',
    );
  });

  test('notOpenToggleLine says how many are folded, and the action them', () {
    expect(notOpenToggleLine(2), '2 appelli aprono più avanti');
    expect(notOpenToggleLine(1), '1 appello apre più avanti');
    expect(notOpenToggleAction(shown: false), 'Mostra');
    expect(notOpenToggleAction(shown: true), 'Nascondi');
  });
}
