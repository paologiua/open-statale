import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/features/exam_sessions/exam_reminders.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_notifier.dart';

import '../fakes/fake_exam_notifier.dart';

void main() {
  const alert = (code: 'F1X01', date: '09/02/2027');
  final now = DateTime(2027, 1, 11, 10);

  ExamAlertDetail detail({
    String name = 'SISTEMI OPERATIVI',
    String opensOn = '',
    String closesOn = '',
    bool outsidePlan = false,
  }) => (
    name: name,
    opensOn: opensOn,
    closesOn: closesOn,
    outsidePlan: outsidePlan,
  );

  List<ExamNotification> of(
    ExamAlertDetail detail, {
    List<ExamBooking> bookings = const [],
    DateTime? at,
  }) => examReminders({alert: detail}, bookings, now: at ?? now);

  group('examReminders', () {
    test('at nine, the day it opens and the one before it closes', () {
      final found = of(detail(opensOn: '20/01/2027', closesOn: '01/02/2027'));
      expect(found.map((n) => (n.at, n.text)), [
        (
          DateTime(2027, 1, 20, 9),
          'Oggi dovrebbero aprire le iscrizioni a Sistemi operativi',
        ),
        (
          DateTime(2027, 1, 31, 9),
          'Domani chiudono le iscrizioni a Sistemi operativi',
        ),
      ]);
      expect(found.first.exam, (code: 'F1X01', name: 'SISTEMI OPERATIVI'));
    });

    test('says "ad" before an a', () {
      expect(
        of(detail(name: 'ALGORITMI', closesOn: '01/02/2027')).single.text,
        'Domani chiudono le iscrizioni ad Algoritmi',
      );
    });

    test('only what is still to come', () {
      final all = detail(opensOn: '11/01/2027', closesOn: '13/01/2027');
      expect(of(all).map((n) => n.at), [DateTime(2027, 1, 12, 9)]);
      expect(of(all, at: DateTime(2027, 1, 11, 8, 59)), hasLength(2));
      expect(of(all, at: DateTime(2027, 1, 12, 9)), isEmpty);
    });

    test('nothing without the days or the name', () {
      expect(of(unknownAlertDetail), isEmpty);
      expect(of(detail()), isEmpty);
      expect(of(detail(opensOn: 'presto', closesOn: '-')), isEmpty);
      expect(of(detail(name: '', closesOn: '01/02/2027')), isEmpty);
    });

    test('once when it closes as soon as it opens', () {
      expect(
        of(detail(opensOn: '20/01/2027', closesOn: '21/01/2027')).single.at,
        DateTime(2027, 1, 20, 9),
      );
    });

    test('at nine also when the clocks change', () {
      // In Italy on 28 March 2027.
      final found = of(detail(opensOn: '28/03/2027', closesOn: '30/03/2027'));
      expect(found.map((n) => (n.at.day, n.at.hour)), [(28, 9), (29, 9)]);
    });

    test('nothing for who has registered', () {
      expect(
        of(
          detail(closesOn: '01/02/2027'),
          bookings: const [
            ExamBooking(
              course: 'SISTEMI OPERATIVI',
              date: '09/02/2027',
              time: '09:30',
              place: 'Aula',
            ),
          ],
        ),
        isEmpty,
      );
    });

    test('the nearest, not more than iOS keeps', () {
      final found = examReminders(
        {
          for (var i = 99; i >= 0; i--)
            (code: 'F$i', date: '09/02/2028'): detail(
              name: 'ESAME $i',
              closesOn: '${10 + i % 10}/0${2 + i ~/ 20}/2027',
            ),
        },
        const [],
        now: now,
      );
      expect(found.length, 60);
      expect(found.first.at, DateTime(2027, 2, 9, 9));
      expect(found.last.at.month, lessThanOrEqualTo(4));
    });
  });

  test('alertToast says the days for an exam outside the plan', () {
    String said(String opens, String closes, {bool allowed = true}) {
      final text = alertToast(
        detail(opensOn: opens, closesOn: closes, outsidePlan: true),
        open: false,
        allowed: allowed,
        now: now,
      );
      const why = '. Fuori piano, non seguo i cambi di data.';
      expect(text, endsWith(why));
      return text.substring(0, text.length - why.length);
    }

    expect(said('01/03/2027', '20/03/2027'), 'Ti avviso il 1° marzo');
    expect(said('08/03/2027', '20/03/2027'), "Ti avviso l'8 marzo");
    expect(
      said('02/01/2027', '20/03/2027'),
      'Ti avviso il 19 marzo, prima che chiuda',
    );
    expect(
      said('01/03/2027', '20/03/2027', allowed: false),
      'Lo troverai in Home dal 1° marzo',
    );
    expect(
      said('02/01/2027', '20/03/2027', allowed: false),
      'Lo trovi in Home fino al 20 marzo',
    );
    // Too late for the notification.
    expect(
      said('02/01/2027', '11/01/2027'),
      "Lo trovi in Home fino all'11 gennaio",
    );
  });

  test('alertToast says what will happen', () {
    String said({required bool open, bool allowed = true, bool days = true}) =>
        alertToast(
          days
              ? detail(
                  opensOn: open ? '02/01/2027' : '20/01/2027',
                  closesOn: '01/02/2027',
                )
              : unknownAlertDetail,
          open: open,
          allowed: allowed,
          now: now,
        );
    expect(said(open: false), 'Ti avviso quando apre');
    expect(said(open: true), 'Ti avviso prima che chiuda');
    for (final (allowed, days) in [(false, true), (true, false)]) {
      expect(
        said(open: false, allowed: allowed, days: days),
        'Lo troverai in Home appena apre',
      );
      expect(
        said(open: true, allowed: allowed, days: days),
        'Lo trovi in Home',
      );
    }
  });

  test('an error is noted without the name of the exam', () async {
    DiagnosticsLog.shared.clear();
    addTearDown(DiagnosticsLog.shared.clear);
    await setReminders(
      FakeExamNotifier(error: Exception('SISTEMI OPERATIVI')),
      const [],
    );
    final event = DiagnosticsLog.shared.events.single;
    expect('${event.where} ${event.message}', isNot(contains('SISTEMI')));
  });

  test('the exam goes with its notification', () {
    const exam = (code: 'F1X01', name: 'L\'ESAME "A"');
    expect(examOfPayload(payloadOf(exam)), exam);
    for (final other in [null, '', 'x', '[1,2]', '{}']) {
      expect(examOfPayload(other), isNull);
    }
  });
}
