import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/scraping/unimi_html_parser.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/exam_session.dart';

import 'exam_sessions_fixtures.dart';

void main() {
  test('reads the exams of the plan and their links', () {
    final rows = UnimiHtmlParser.parsePlanExams(planExamsHtml);
    expect(rows.map((r) => [r.$1.code, r.$1.name, r.$1.credits]), [
      ['F1X01', 'ALGORITMI AVANZATI', '6'],
      ['F1X03', 'CRITTOGRAFIA', '3'],
    ]);
    expect(rows.first.$2, contains('rows-1-cells-4-cell-actionButton'));
  });

  test('reads the sessions and which ones are open', () {
    final (:sessions, :detailLinks) = UnimiHtmlParser.parseExamSessions(
      examSessionsHtml,
    );
    expect(sessions.map((s) => [s.date, s.kind, s.president, s.canRegister]), [
      ['08/01/2027', 'ORALE', 'BIANCHI LUCA', true],
      ['29/03/2027', 'SCRITTO E ORALE', 'BIANCHI LUCA', false],
    ]);
    expect(detailLinks, [
      '../esame/selezioneAppello?3-1.IBehaviorListener.0-form-appelli-0-detailLink',
      '../esame/selezioneAppello?3-1.IBehaviorListener.0-form-appelli-1-detailLink',
    ]);
  });

  test('returns no sessions when there are none', () {
    final parsed = UnimiHtmlParser.parseExamSessions(noSessionsHtml);
    expect(parsed.sessions, isEmpty);
    expect(parsed.detailLinks, isEmpty);
  });

  test('completes a session with its details', () {
    const base = ExamSession(date: '29/03/2027', kind: 'SCRITTO E ORALE');
    final closed = UnimiHtmlParser.parseExamSessionDetail(
      closedSessionDetailXml,
      base,
    );
    expect(
      [
        closed.opensOn,
        closed.closesOn,
        closed.time,
        closed.place,
        closed.kind,
        closed.type,
        closed.president,
        closed.closedReason,
      ],
      [
        '01/02/2027',
        '23/03/2027',
        '14:30',
        'Aula 201, via Celoria 18',
        'Scritto e orale',
        'Appello',
        'BIANCHI LUCA',
        "L'appello non è aperto alle iscrizioni in questo momento.",
      ],
    );

    final open = UnimiHtmlParser.parseExamSessionDetail(
      openSessionDetailXml,
      const ExamSession(date: '08/01/2027', canRegister: true),
    );
    expect([open.place, open.time, open.closedReason], ['', '09:30', '']);
    expect(open.canRegister, isTrue);
    expect(open.hasDetail, isTrue);

    // An answer without the box: still to be loaded.
    const session = ExamSession(date: '08/01/2027');
    expect(
      UnimiHtmlParser.parseExamSessionDetail('', session).hasDetail,
      isFalse,
    );
  });

  test('describes where registration stands', () {
    final today = DateTime(2026, 12, 17);
    expect(
      registrationStatus(
        const ExamSession(
          date: '08/01/2027',
          canRegister: true,
          closesOn: '01/01/2027',
        ),
        today: today,
      ),
      'Iscrizioni aperte fino al 01/01/2027',
    );
    expect(
      registrationStatus(
        const ExamSession(
          date: '30/03/2027',
          opensOn: '01/02/2027',
          closesOn: '23/03/2027',
          closedReason: 'Non aperto',
        ),
        today: today,
      ),
      'Iscrizioni dal 01/02/2027 al 23/03/2027',
    );
    expect(
      registrationStatus(
        const ExamSession(
          date: '20/12/2026',
          opensOn: '01/11/2026',
          closesOn: '15/12/2026',
        ),
        today: today,
      ),
      'Iscrizioni chiuse il 15/12/2026',
    );
    expect(
      registrationStatus(const ExamSession(date: '20/12/2026'), today: today),
      '',
    );
  });

  test('finds the next session from today', () {
    const exam = PlanExam(
      code: 'X',
      name: 'X',
      sessions: [
        ExamSession(date: '10/12/2026'),
        ExamSession(date: '08/01/2027'),
      ],
    );
    expect(exam.nextSession(today: DateTime(2026, 12, 17))?.date, '08/01/2027');
    expect(exam.nextSession(today: DateTime(2027, 2)), isNull);
  });

  test('reads the confirmed registrations and their links', () {
    final rows = UnimiHtmlParser.parseConfirmedRegistrations(
      confirmedRegistrationsHtml,
    );
    expect(rows.map((r) => [r.$1.code, r.$1.course, r.$1.date, r.$1.credits]), [
      ['F1X04', 'BASI DI DATI', '20/01/2027', '6'],
      ['F1X05', 'RETI', '11/02/2027', '9'],
    ]);
    expect(rows.first.$2, endsWith('firstActionPanel-actionButton'));
  });

  test('completes a registration with its summary', () {
    final r = UnimiHtmlParser.parseRegistrationSummary(
      registrationSummaryHtml,
      const ConfirmedRegistration(code: 'F1X04', course: 'BASI DI DATI'),
    );
    expect(
      [
        r.date,
        r.time,
        r.credits,
        r.kind,
        r.type,
        r.president,
        r.place,
        r.position,
        r.confirmationCode,
      ],
      [
        '20/01/2027',
        '09:30',
        '6',
        'Scritto',
        'Appello',
        'NERI GIULIA',
        'Aula Omega',
        '3',
        '1A23BCDEF4-56GH',
      ],
    );
  });

  test('finds the receipt link of a registration', () {
    expect(
      UnimiHtmlParser.receiptLink(registrationSummaryHtml),
      '../esame/iscrizioneAppelloRiepilogo?4-IResourceListener-form-print',
    );
    expect(UnimiHtmlParser.receiptLink(confirmedRegistrationsHtml), isNull);
  });

  test('finds the next page of a list', () {
    expect(
      UnimiHtmlParser.nextPageLink(degreeExamsPage1Html),
      '../wicket/page?5-1.ILinkListener-form-listEsamiPanel-pager-next',
    );
    expect(UnimiHtmlParser.nextPageLink(degreeExamsPage2Html), isNull);
  });
}
