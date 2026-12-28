import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/exam_session.dart';

import '../fakes/fake_exam_alerts_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

const _open = ExamSession(
  date: '08/01/2099',
  canRegister: true,
  closesOn: '01/01/2099',
  hasDetail: true,
);
const _later = ExamSession(
  date: '29/03/2099',
  opensOn: '01/03/2099',
  closesOn: '20/03/2099',
  hasDetail: true,
);
const _alert = (code: 'F1X01', date: '29/03/2099');
const _name = 'ARCHITETTURA DEGLI ELABORATORI E SISTEMI OPERATIVI';
const _title = 'Architettura degli elaboratori e sistemi operativi';

void main() {
  Future<void> open(
    WidgetTester tester, {
    List<ExamSession> sessions = const [_open, _later],
    List<PlanExam>? plan,
    FakeExamAlertsStore? alerts,
    String name = _name,
  }) async {
    final exam = PlanExam(
      code: 'F1X01',
      name: name,
      credits: '6',
      sessions: sessions,
    );
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..planExams = plan ?? [exam];
    await tester.pumpWidget(app(source, alerts: alerts));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .pushNamed('/exam-sessions', arguments: ExamSessionsArgs(exam));
    await tester.pumpAndSettle();
  }

  testWidgets('the alert of a session is set and removed', (tester) async {
    final store = FakeExamAlertsStore();
    await open(tester, alerts: store);
    // Not on the one that is open.
    expect(find.byType(AppSwitch), findsOneWidget);

    await tester.tap(find.text('Avvisami quando aprono'));
    await tester.pumpAndSettle();
    expect(find.text('Ti avviso il 01/03/2099'), findsOneWidget);
    expect(store.saved, {_alert});

    await tester.tap(find.text('Ti avviso il 01/03/2099'));
    await tester.pumpAndSettle();
    expect(find.text('Avvisami quando aprono'), findsOneWidget);
    expect(store.saved, isEmpty);
  });

  testWidgets('once open, the switch stays until the page is left', (
    tester,
  ) async {
    const alert = (code: 'F1X01', date: '08/01/2099');
    final store = FakeExamAlertsStore({alert});
    await open(tester, sessions: const [_open], alerts: store);
    bool on() => tester.widget<AppSwitch>(find.byType(AppSwitch)).value;
    final toggle = find.text('Avviso in Home');

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(on(), isFalse);
    expect(store.saved, isEmpty);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(on(), isTrue);
    expect(store.saved, {alert});

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last)
      ..pop();
    await tester.pumpAndSettle();
    navigator.pushNamed(
      '/exam-sessions',
      arguments: const ExamSessionsArgs(
        PlanExam(code: 'F1X01', name: _name, sessions: [_open]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsOneWidget);
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets('Home shows the open one until the alert is removed', (
    tester,
  ) async {
    const exam = PlanExam(code: 'F1X01', name: _name, sessions: [_open]);
    final store = FakeExamAlertsStore({(code: 'F1X01', date: '08/01/2099')});
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)..planExams = const [exam],
        alerts: store,
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byType(BookmarkCard);
    expect(
      find.descendant(of: card, matching: find.text(_title)),
      findsOneWidget,
    );
    // On the same row as the fees.
    expect(
      tester.getTopLeft(card).dy,
      tester.getTopLeft(find.byType(StubCard)).dy,
    );

    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsOneWidget);
    await tester.tap(find.text('Avviso in Home'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsNothing);
    expect(card, findsNothing);
    expect(find.byType(StubCard), findsOneWidget);
  });

  test('the card goes once the student has registered', () {
    const session = ExamSession(
      date: '20/01/2027',
      canRegister: true,
      hasDetail: true,
    );
    const alerts = {(code: 'F1X01', date: '20/01/2027')};
    // Whether the sample student has booked it: only the name differs.
    for (final (name, shown) in [
      ('RETI DI CALCOLATORI', false),
      (_name, true),
    ]) {
      expect(
        openAlerts(
          [
            PlanExam(code: 'F1X01', name: name, sessions: const [session]),
          ],
          sampleStudent.bookings,
          alerts,
          now: DateTime(2027, 1, 11),
        ),
        shown ? hasLength(1) : isEmpty,
      );
    }
  });

  testWidgets('several open ones share a card, which opens the list', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)
          ..planExams = const [
            PlanExam(code: 'F1X01', name: _name, sessions: [_open]),
            PlanExam(code: 'F1X02', name: 'CRITTOGRAFIA', sessions: [_open]),
          ],
        alerts: FakeExamAlertsStore({
          (code: 'F1X01', date: '08/01/2099'),
          (code: 'F1X02', date: '08/01/2099'),
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Iscrizioni aperte per 2 esami'), findsOneWidget);
    final card = find.byType(BookmarkCard);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsNothing);
    expect(find.text('Cerca un altro esame'), findsOneWidget);
  });

  testWidgets('the switch opens and closes smoothly', (tester) async {
    const alert = (code: 'F1X01', date: '08/01/2099');
    final store = FakeExamAlertsStore({alert});
    await open(tester, sessions: const [_open], alerts: store);
    final alerts = ProviderScope.containerOf(
      tester.element(find.byType(SubjectPage)),
    ).read(examAlertsProvider.notifier);
    double height() => tester.getSize(find.byType(AppCard)).height;
    final whole = height();
    // Not from the page, which would keep the switch.
    await alerts.set(alert, on: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final closing = height();
    await tester.pumpAndSettle();
    final without = height();
    expect(closing, allOf(lessThan(whole), greaterThan(without)));

    await alerts.set(alert, on: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(height(), allOf(lessThan(whole), greaterThan(without)));
    await tester.pumpAndSettle();
    expect(height(), whole);
  });

  testWidgets('no switch when nothing may open', (tester) async {
    await open(
      tester,
      sessions: const [
        ExamSession(date: '10/01/2020', hasDetail: true),
        ExamSession(
          date: '08/01/2099',
          closesOn: '01/02/2020',
          hasDetail: true,
        ),
      ],
    );
    expect(find.byType(AppSwitch), findsNothing);
    expect(find.text('Iscriviti sul sito'), findsNothing);
  });

  testWidgets('no switch for an exam that Home does not follow', (
    tester,
  ) async {
    await open(tester, plan: const []);
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets('no switch for a session the student is registered for', (
    tester,
  ) async {
    await open(
      tester,
      name: 'RETI DI CALCOLATORI',
      sessions: const [ExamSession(date: '20/01/2027', hasDetail: true)],
    );
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets('scrolling, the bar takes the name and the button shrinks', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    final bar = find.byType(PinnedHeaderSliver).last;
    Finder inBar(String text) =>
        find.descendant(of: bar, matching: find.text(text));
    expect(inBar('Info corso'), findsOneWidget);
    expect(inBar(_title), findsNothing);

    final page = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SubjectPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(inBar('Info corso'), findsNothing);
    expect(inBar(_title), findsOneWidget);
    expect(inBar('Appelli'), findsOneWidget);
    expect(
      tester.getSize(find.byType(HeroPill)),
      const Size.square(HeroButton.size),
    );
    // The footer hasn't moved.
    expect(find.text('Iscriviti sul sito').hitTestable(), findsOneWidget);

    await tester.tap(find.byType(HeroPill));
    await tester.pumpAndSettle();
    expect(find.byType(CourseInfoScreen), findsOneWidget);
  });

  for (final scale in [1.0, 1.6, 2.0]) {
    testWidgets('the page fits at 320, text $scale', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await open(tester, alerts: FakeExamAlertsStore({_alert}));
      // Only now: it is about this page, not Home.
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final page = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SubjectPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      page.position.jumpTo(page.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Above the footer.
      expect(
        tester.getRect(find.byType(AppSwitch)).bottom,
        lessThan(tester.getRect(find.byType(AppButton)).top),
      );
    });
  }

  testWidgets('the alerts are gone after a logout', (tester) async {
    final store = FakeExamAlertsStore({_alert}, 'mario');
    await open(tester, alerts: store);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SubjectPage)),
    );
    expect(await container.read(examAlertsProvider.future), {_alert});
    await container.read(authControllerProvider.notifier).logout();
    await tester.pumpAndSettle();
    expect(store.saved, isEmpty);
    expect(store.owner, isNull);
  });

  test('says when it will tell', () {
    final today = DateTime(2099, 2, 1);
    expect(
      alertLabel(_later, on: true, today: today),
      'Ti avviso il 01/03/2099',
    );
    expect(
      alertLabel(const ExamSession(date: '29/03/2099'), on: true, today: today),
      'Ti avviso quando aprono',
    );
  });
}
