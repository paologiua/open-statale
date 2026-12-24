import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/features/web/unimi_web_screen.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/features/timetable/timetable_screen.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/recaptcha_solver.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';

import '../fakes/fake_credential_store.dart';
import '../fakes/fake_timetable_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

Future<void> _logIn(WidgetTester tester, String password) async {
  await tester.enterText(
    find.byType(EditableText).at(0),
    FakeUnimiDataSource.validUsername,
  );
  await tester.enterText(find.byType(EditableText).at(1), password);
  await tester.ensureVisible(find.text('Accedi'));
  await tester.tap(find.text('Accedi'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an expired session closes the pages over the login', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    expect(find.text('Matricola'), findsOneWidget);

    ProviderScope.containerOf(tester.element(find.text('Matricola')))
        .read(authControllerProvider.notifier)
        .sessionExpired();
    await tester.pumpAndSettle();

    expect(find.text('Matricola'), findsNothing);
    expect(find.text('Accedi'), findsOneWidget);
  });

  testWidgets('offline at startup one can retry', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..restoreError = StateError('offline');
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    expect(find.text('Non riesco a collegarmi'), findsOneWidget);
    expect(find.text('Accedi'), findsNothing);

    source.restoreError = null;
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(find.text('Ciao,\nMario!'), findsOneWidget);
  });

  testWidgets('offline at startup one can log in, and sees what is wrong', (
    tester,
  ) async {
    final source = FakeUnimiDataSource()..restoreError = StateError('offline');
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vai al login'));
    await tester.pumpAndSettle();

    await _logIn(tester, 'wrong-password');
    expect(find.text('Credenziali non valide'), findsOneWidget);
    // Only the name: the domain is fixed beside it.
    expect(find.text('mario.rossi'), findsOneWidget);
  });

  testWidgets(
    'without the student the courses cannot be changed, but retried',
    (tester) async {
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..studentError = StateError('down');
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lezioni').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Corsi'));
      await tester.pumpAndSettle();
      expect(find.text('Corsi non disponibili'), findsOneWidget);
      expect(find.text('Dal piano di studi'), findsNothing);

      source.studentError = null;
      await tester.ensureVisible(find.text('Riprova'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Riprova'));
      await tester.pumpAndSettle();
      expect(find.text('Corsi non disponibili'), findsNothing);
      expect(find.text('Dal piano di studi'), findsOneWidget);
    },
  );

  testWidgets('a web page is not opened if its cookies cannot be cleared', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    // There is no web view in the tests: clearing its cookies fails.
    Navigator.of(tester.element(find.bySemanticsLabel('Profilo'))).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            UnimiWebScreen(page: UnimiWebPage.values.first),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pagina non disponibile'), findsOneWidget);
    expect(find.text('Riprova'), findsOneWidget);
  });

  testWidgets('says when the password could not be kept', (tester) async {
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(),
        credentials: FakeCredentialStore()..broken = true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Resta connesso'));
    await tester.tap(find.text('Resta connesso'));
    await tester.pumpAndSettle();
    await _logIn(tester, FakeUnimiDataSource.validPassword);

    expect(find.text('Password non salvata'), findsOneWidget);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(find.text('Ciao,\nMario!'), findsOneWidget);
  });

  testWidgets('an exam outside the plan can be registered for', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    // Those exams reach the page without their sessions.
    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .pushNamed(
          '/exam-sessions',
          arguments: const ExamSessionsArgs(
            PlanExam(code: 'F1X01', name: 'ALGORITMI', credits: '6'),
          ),
        );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Iscriviti sul sito'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Iscriviti sul sito'), findsOneWidget);
  });

  testWidgets('an exam with only past sessions can still be opened', (
    tester,
  ) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..planExams = const [
        PlanExam(
          code: 'F1X20',
          name: 'PROGRAMMAZIONE AVANZATA',
          sessions: [ExamSession(date: '10/01/2020', kind: 'SCRITTO')],
        ),
        PlanExam(code: 'F1X21', name: 'RETI'),
      ];
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appelli'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerca un altro esame'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 senza appelli'), findsOneWidget);
    await tester.tap(find.text('Cerca un altro esame'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Programmazione avanzata'));
    await tester.pumpAndSettle();
    expect(find.text('10/01/2020'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reti'));
    await tester.pumpAndSettle();
    expect(find.text('Nessun appello disponibile.'), findsOneWidget);
    expect(find.text('Informazioni sul corso'), findsOneWidget);
  });

  group('the sessions of an exam', () {
    const whole = ExamSession(
      date: '08/01/2099',
      kind: 'ORALE',
      time: '14:30',
      hasDetail: true,
    );
    const partial = ExamSession(date: '29/03/2099', kind: 'ORALE');

    Future<void> open(WidgetTester tester, List<ExamSession> sessions) async {
      tester
          .state<NavigatorState>(find.byType(Navigator).last)
          .pushNamed(
            '/exam-sessions',
            arguments: ExamSessionsArgs(
              PlanExam(code: 'F1X01', name: 'ALGORITMI', sessions: sessions),
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('are not loaded again when whole, unless asked', (
      tester,
    ) async {
      final source = FakeUnimiDataSource(hasSavedSession: true);
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await open(tester, const [whole]);
      expect(find.text('Orale · ore 14:30'), findsOneWidget);
      expect(source.fetchedSessions, isEmpty);

      await tester.drag(find.text('08/01/2099'), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(source.fetchedSessions, ['F1X01']);
      expect(find.text('Orale · ore 14:30 · Aula Magna'), findsNWidgets(2));
    });

    testWidgets('wait in the card that lacks its details, only once', (
      tester,
    ) async {
      final gate = Completer<void>();
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..sessionsGate = gate.future;
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await open(tester, const [whole, partial]);
      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(find.byType(AppSpinner), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AppSkeleton), findsNothing);
      expect(find.text('Orale · ore 14:30 · Aula Magna'), findsNWidgets(2));

      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await tester.pumpAndSettle();
      await open(tester, const [whole, partial]);
      expect(find.byType(AppSkeleton), findsNothing);
      expect(find.text('Orale · ore 14:30 · Aula Magna'), findsNWidgets(2));
      expect(source.fetchedSessions, ['F1X01']);

      // The next student must not find them.
      final container = ProviderScope.containerOf(
        tester.element(find.text('08/01/2099')),
      );
      container.read(authControllerProvider.notifier).sessionExpired();
      await tester.pumpAndSettle();
      // ignore: deprecated_member_use
      expect(container.exists(examSessionsProvider('F1X01')), isFalse);
    });
  });

  testWidgets('Lezioni loads again after the catalog failed', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..timetableOffline = true;
    await tester.pumpWidget(app(source, timetable: FakeTimetableStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lezioni').last);
    await tester.pumpAndSettle();
    expect(find.text('Riprova'), findsOneWidget);

    source.timetableOffline = false;
    await tester.ensureVisible(find.text('Riprova'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(find.text('Riprova'), findsNothing);
  });

  testWidgets('Lezioni moves to the new day when the app comes back', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    final now = ValueNotifier(DateTime(2026, 12, 20, 22)); // a Sunday
    addTearDown(now.dispose);
    navigator.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => ValueListenableBuilder(
          valueListenable: now,
          builder: (_, value, __) => TimetableScreen(now: value),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(formatWeek(DateTime(2026, 12, 14))), findsOneWidget);

    now.value = DateTime(2026, 12, 21, 8);
    await tester.pump();
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(formatWeek(DateTime(2026, 12, 21))), findsOneWidget);
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(375, 667), 1.0),
    (Size(375, 667), 2.0),
    (Size(390, 844), 1.0),
  ]) {
    testWidgets('the security check fits $size, text $scale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      showAppPanel<String>(
        context: tester.element(find.byType(MainShell)),
        title: 'Verifica di sicurezza',
        message: 'Il portale delle biblioteche chiede una verifica di Google.',
        builder: (_, __) => SizedBox(height: captchaHeight(size.height)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final cancel = tester.getRect(find.text('Annulla'));
      expect(cancel.bottom, lessThan(size.height));
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(find.text('Verifica di sicurezza'), findsNothing);
    });
  }
}
