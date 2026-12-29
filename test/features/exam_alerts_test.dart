import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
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

/// The bells of the sessions, filled or not.
final _bells = _inCards(
  (icon) => icon == AppIcons.alert || icon == AppIcons.alertActive,
);
final _onBells = _inCards((icon) => icon == AppIcons.alertActive);

Finder _inCards(bool Function(IconData) test) => find.descendant(
  of: find.byType(AppCard),
  matching: find.byWidgetPredicate((w) => w is AppIcon && test(w.icon)),
);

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

  testWidgets('the bell of a session is lit and put out', (tester) async {
    final store = FakeExamAlertsStore();
    await open(tester, alerts: store);
    // Both on the open one and on the one to come.
    expect(_bells, findsNWidgets(2));
    expect(_onBells, findsNothing);
    expect(find.textContaining('Tra '), findsNothing);

    final later = find.bySemanticsLabel(
      'Avvisami in Home quando aprono le iscrizioni per il 29/03/2099',
    );
    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(_onBells, findsOneWidget);
    expect(store.saved, {_alert});

    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(_onBells, findsNothing);
    expect(store.saved, isEmpty);
  });

  testWidgets('says where the session will be, for a while', (tester) async {
    final store = FakeExamAlertsStore();
    await open(tester, alerts: store);
    final later = find.bySemanticsLabel(
      'Avvisami in Home quando aprono le iscrizioni per il 29/03/2099',
    );
    final toast = find.text('Lo troverai in Home appena apre');

    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(toast, findsOneWidget);
    // Above the footer.
    expect(
      tester.getRect(toast).bottom,
      lessThan(tester.getRect(find.byType(AppButton)).top),
    );
    await tester.pump(AppToast.duration);
    await tester.pumpAndSettle();
    expect(toast, findsNothing);
    expect(store.saved, {_alert});

    // Not when it is put out.
    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(toast, findsNothing);

    expect(store.saved, isEmpty);
  });

  testWidgets('the bell of an open session puts it on Home', (tester) async {
    final store = FakeExamAlertsStore();
    await open(tester, sessions: const [_open], alerts: store);
    await tester.tap(
      find.bySemanticsLabel(
        'Mostra in Home le iscrizioni aperte per il 08/01/2099',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lo trovi in Home'), findsOneWidget);
    expect(store.saved, {(code: 'F1X01', date: '08/01/2099')});
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    expect(find.byType(BellCard), findsOneWidget);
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
    final card = find.byType(BellCard);
    expect(
      find.descendant(of: card, matching: find.text(_title)),
      findsOneWidget,
    );
    // One of the two is the card, the other the row below it.
    expect(find.byType(MoreRow), findsOneWidget);

    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsOneWidget);
    await tester.tap(_onBells);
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

  testWidgets('a card for each exam, doubled with more open sessions', (
    tester,
  ) async {
    const other = ExamSession(
      date: '09/02/2099',
      canRegister: true,
      closesOn: '02/02/2099',
      hasDetail: true,
    );
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)
          ..planExams = const [
            PlanExam(code: 'F1X01', name: _name, sessions: [_open, other]),
            PlanExam(code: 'F1X02', name: 'CRITTOGRAFIA', sessions: [_open]),
          ],
        alerts: FakeExamAlertsStore({
          (code: 'F1X01', date: _open.date),
          (code: 'F1X01', date: other.date),
          (code: 'F1X02', date: _open.date),
        }),
      ),
    );
    await tester.pumpAndSettle();
    BellCard card(String title) =>
        tester.widget(find.widgetWithText(BellCard, title));
    Future<void> showOthers() async {
      await tester.ensureVisible(find.byType(MoreRow));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MoreRow));
      await tester.pumpAndSettle();
    }

    await showOthers();
    expect(card('Crittografia').stacked, isFalse);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(card(_title).stacked, isTrue);
    expect(card(_title).label, '2 appelli aperti');

    // Also the doubled one opens its exam.
    final doubled = find.widgetWithText(BellCard, _title);
    await tester.ensureVisible(doubled);
    await tester.pumpAndSettle();
    await tester.tap(doubled);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SubjectPage, _title), findsOneWidget);
    // One is put out: the card is a single one again.
    await tester.tap(_onBells.first);
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    // What is left of it closes later: it is among the others.
    await showOthers();
    expect(card(_title).stacked, isFalse);
    expect(card(_title).label, 'Iscrizioni aperte');
  });

  testWidgets('no bell when nothing may open', (tester) async {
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
    expect(_bells, findsNothing);
    expect(find.text('Iscriviti sul sito'), findsNothing);
  });

  testWidgets('no bell for an exam that Home does not follow', (tester) async {
    await open(tester, plan: const []);
    expect(_bells, findsNothing);
  });

  testWidgets('no bell for a session the student is registered for', (
    tester,
  ) async {
    await open(
      tester,
      name: 'RETI DI CALCOLATORI',
      sessions: const [ExamSession(date: '20/01/2027', hasDetail: true)],
    );
    expect(_bells, findsNothing);
  });

  testWidgets('scrolling, the bar takes the name and keeps the info', (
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
    final info = find.bySemanticsLabel('Info corso');
    expect(info.hitTestable(), findsOneWidget);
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
    expect(inBar(_title), findsOneWidget);
    expect(inBar('Appelli'), findsOneWidget);
    // The footer hasn't moved.
    expect(find.text('Iscriviti sul sito').hitTestable(), findsOneWidget);

    await tester.tap(info);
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
        tester.getRect(_bells.last).bottom,
        lessThan(tester.getRect(find.byType(AppButton)).top),
      );

      // Large text makes the card taller than the page: the bell to its middle.
      final bell = tester.getCenter(_bells.last).dy;
      page.position.jumpTo(page.position.pixels + bell - 250);
      await tester.pumpAndSettle();
      await tester.tap(_onBells);
      await tester.pumpAndSettle();
      await tester.tap(_bells.last);
      await tester.pumpAndSettle();
      expect(
        find.text('Lo troverai in Home appena apre').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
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
}
