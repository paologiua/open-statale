import 'dart:async';

import 'package:open_statale/canvas/clock.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_exam_alerts_store.dart';
import 'data.dart';
import 'scene.dart';

class _Never extends CanvasSource {
  @override
  Future<StudentData> fetchStudentData() => Completer<StudentData>().future;
}

void main() {
  scene('home-main', (s) async {
    await s.open(CanvasSource());
    await s.shot('HomeOggi');
    await s.scroll(560);
    await s.shot('HomeScorrimento', isTall: false);
    await s.scroll(-2000);
    await s.tab('Appelli');
    await s.shot('HomeAppelli');
    await s.tap(find.text('Mostra'));
    await s.shot('HomeAppelliNonAperti');
    await s.tap(find.text('Nascondi'));
    await s.tab('Avvisi');
    await s.shot('HomeAvvisi');
    await s.tab('Laboratori');
    await s.shot('HomeLaboratori');
  });
  scene('home-new', (s) async {
    await s.open(
      CanvasSource(
        res: resultsNew,
        who: student(pending: const [], fee: feesPaid),
      ),
    );
    await s.shot('HomeEsitoNuovo');
  });
  scene('home-failed', (s) async {
    await s.open(
      CanvasSource(
        res: resultsFailed,
        who: student(pending: const [], fee: feesPaid),
      ),
    );
    await s.shot('HomeEsitoRespinto');
  });
  scene('home-many', (s) async {
    await s.open(
      CanvasSource(
        res: resultsMany,
        who: student(fee: feesPaid),
      ),
    );
    await s.shot('HomeEsitiInsieme');
  });
  scene('home-opened', (s) async {
    await s.open(
      CanvasSource(who: student(pending: const [])),
      alerts: FakeExamAlertsStore({(code: 'F1A23', date: '09/02/2027')}),
    );
    await s.shot('HomeIscrizioniAperte');
  });
  scene('home-opened-many', (s) async {
    // In the shared data only one is open.
    const second = ExamSession(
      date: '04/02/2027',
      canRegister: true,
      closesOn: '28/01/2027',
      hasDetail: true,
    );
    final src = CanvasSource(
      who: student(pending: const [], booked: const []),
    );
    src.planExams = [
      for (final exam in src.planExams)
        exam.code == 'F1A22' ? exam.withSessions(const [second]) : exam,
    ];
    await s.open(
      src,
      alerts: FakeExamAlertsStore({
        (code: 'F1A22', date: '04/02/2027'),
        (code: 'F1A23', date: '09/02/2027'),
      }),
    );
    await s.shot('HomeIscrizioniAperteInsieme');
  });
  scene('home-no-fees', (s) async {
    await s.open(
      CanvasSource(
        who: student(pending: const [], fee: Fees.unavailable),
      ),
    );
    await s.shot('HomeTasseNonDisponibili');
  });
  scene('home-free', (s) async {
    exportNow = DateTime(2027, 1, 16, 9);
    addTearDown(() => exportNow = DateTime(2027, 1, 11, 9));
    await s.open(
      CanvasSource(
        who: student(pending: const [], fee: feesPaid),
      ),
    );
    await s.shot('HomeSenzaLezioni');
  });
  scene('home-empty', (s) async {
    final src =
        CanvasSource(
            res: (exams: const [], intermediate: const []),
            who: student(
              pending: const [],
              fee: Fees.empty,
              booked: const [],
              news: const [],
            ),
          )
          ..planExams = const []
          ..timetableCourses = const []
          ..events = const [];
    await s.open(src);
    await s.shot('HomeVuota');
    await s.tab('Appelli');
    await s.shot('HomeAppelliVuoto');
    await s.tab('Avvisi');
    await s.shot('HomeAvvisiVuoto');
    await s.tab('Laboratori');
    await s.shot('HomeLaboratoriVuoto');
  });
  scene('home-loading', (s) async {
    await s.open(_Never());
    await s.shot('HomeCaricamento', isTall: false);
  });
  scene('home-error', (s) async {
    await s.open(CanvasSource()..studentError = StateError('offline'));
    await s.shot('HomeErrore', isTall: false);
  });
}
