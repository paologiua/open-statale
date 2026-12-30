import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
import 'package:open_statale/features/home/widgets/exams_to_take.dart';
import 'package:open_statale/features/home/widgets/today_lessons.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/exam_session.dart';

import '../fakes/fake_exam_alerts_store.dart';
import '../fakes/fake_exam_notifier.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app, wholeDayLesson;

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

/// On the cards of Home.
final _homeBell = find.bySemanticsLabel(RegExp('Avviso attivo'));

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
    FakeExamNotifier? notifier,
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
    await tester.pumpWidget(app(source, alerts: alerts, notifier: notifier));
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
      'Avvisami quando aprono le iscrizioni per il 29/03/2099',
    );
    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(_onBells, findsOneWidget);
    expect(store.saved.keys, {_alert});

    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(_onBells, findsNothing);
    expect(store.saved, isEmpty);
  });

  testWidgets('says where the session will be, for a while', (tester) async {
    final store = FakeExamAlertsStore();
    await open(tester, alerts: store);
    final later = find.bySemanticsLabel(
      'Avvisami quando aprono le iscrizioni per il 29/03/2099',
    );
    final toast = find.text('Ti avviso quando apre');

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
    expect(store.saved.keys, {_alert});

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
        'Avvisami prima che chiudano le iscrizioni per il 08/01/2099',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ti avviso prima che chiuda'), findsOneWidget);
    expect(store.saved.keys, {(code: 'F1X01', date: '08/01/2099')});
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();
    expect(_homeBell, findsOneWidget);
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
    expect(_homeBell, findsOneWidget);
    expect(find.textContaining(RegExp(r'^Ancora \d+ giorni$')), findsOneWidget);
    // Only there, not among the things to do.
    final card = find.text(_title);
    expect(card, findsOneWidget);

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
    // Still open to registration, no more marked.
    expect(card, findsOneWidget);
    expect(_homeBell, findsNothing);
  });

  testWidgets('those asked for come before the lessons of today', (
    tester,
  ) async {
    for (final asked in [true, false]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        app(
          FakeUnimiDataSource(hasSavedSession: true)
            ..allLessons = [wholeDayLesson(DateTime.now())]
            ..planExams = const [
              PlanExam(code: 'F1X01', name: _name, sessions: [_open]),
            ],
          alerts: FakeExamAlertsStore({
            if (asked) (code: 'F1X01', date: _open.date),
          }),
        ),
      );
      await tester.pumpAndSettle();
      final exams = tester.getTopLeft(find.byType(ExamsToTake)).dy;
      final lessons = tester.getTopLeft(find.byType(TodayLessons)).dy;
      expect(exams, asked ? lessThan(lessons) : greaterThan(lessons));
    }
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

  testWidgets('the bell of an exam outside the plan', (tester) async {
    final store = FakeExamAlertsStore();
    final notifier = FakeExamNotifier();
    await open(tester, plan: const [], alerts: store, notifier: notifier);
    // Not on the open one: it doesn't say since when.
    expect(_bells, findsOneWidget);
    await tester.tap(_bells.last);
    await tester.pumpAndSettle();
    expect(store.saved, {
      _alert: (
        name: _name,
        opensOn: _later.opensOn,
        closesOn: _later.closesOn,
        outsidePlan: true,
      ),
    });
    expect(notifier.pending, hasLength(2));
    final toast = find.text(
      'Ti avviso il 1° marzo 2099. Fuori piano, non seguo i cambi di data.',
    );
    expect(toast, findsOneWidget);
    await tester.pump(AppToast.duration);
    await tester.pumpAndSettle();
    expect(toast, findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(toast, findsNothing);
  });

  testWidgets('its toast fits at 320 with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, plan: const [], sessions: const [_later]);
    await tester.ensureVisible(_bells);
    await tester.pumpAndSettle();
    await tester.tap(_bells);
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    final toast = tester.getRect(find.textContaining('Fuori piano, non'));
    expect(toast.top, greaterThan(0));
    expect(toast.bottom, lessThan(640));
    expect(tester.takeException(), isNull);
  });

  testWidgets('no bell outside the plan without the days', (tester) async {
    await open(
      tester,
      plan: const [],
      sessions: const [
        ExamSession(date: '08/01/2099', canRegister: true, hasDetail: true),
      ],
    );
    expect(_bells, findsNothing);
  });

  testWidgets('Home shows one outside the plan with what is saved, and reads '
      'it again when refreshed', (tester) async {
    final store = FakeExamAlertsStore()
      ..saved = {
        _alert: (
          name: _name,
          opensOn: '01/01/2020',
          closesOn: '20/03/2099',
          outsidePlan: true,
        ),
      };
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..planExams = const []
      ..otherDegreeExams = const [
        PlanExam(code: 'F1X01', name: _name, sessions: [_later]),
      ]
      ..opensOn = '01/01/2020'
      ..closesOn = '22/03/2099';
    await tester.pumpWidget(app(source, alerts: store));
    await tester.pumpAndSettle();
    expect(_homeBell, findsOneWidget);
    expect(source.fetchedSessions, isEmpty);

    Future<void> refresh() async {
      final home = tester.widget<SectionedPage>(find.byType(SectionedPage));
      await tester.runAsync(home.onRefresh);
      await tester.pumpAndSettle();
    }

    source.sessionsError = Exception('down');
    await refresh();
    expect(source.fetchedSessions, contains('F1X01'));
    expect(store.saved[_alert]!.closesOn, '20/03/2099');
    expect(_homeBell, findsOneWidget);

    source.sessionsError = null;
    await refresh();
    expect(store.saved[_alert]!.closesOn, '22/03/2099');
    expect(store.saved[_alert]!.outsidePlan, isTrue);
    expect(tester.takeException(), isNull);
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
      expect(find.text('Ti avviso quando apre').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the bell sets the notifications and takes them away', (
    tester,
  ) async {
    final notifier = FakeExamNotifier();
    await open(tester, notifier: notifier);
    expect(notifier.askCount, 0);
    await tester.tap(_bells.last);
    await tester.pumpAndSettle();
    expect(notifier.askCount, 1);
    expect(notifier.pending.map((n) => n.at), [
      DateTime(2099, 3, 1, 9),
      DateTime(2099, 3, 19, 9),
    ]);
    await tester.tap(_bells.last);
    await tester.pumpAndSettle();
    expect(notifier.pending, isEmpty);
  });

  for (final (what, notifier) in [
    ('refused', FakeExamNotifier(allowed: false)),
    ('failing', FakeExamNotifier(error: Exception('no plugin'))),
  ]) {
    testWidgets('with the notifications $what the bell works', (tester) async {
      final store = FakeExamAlertsStore();
      await open(tester, alerts: store, notifier: notifier);
      await tester.tap(_bells.last);
      await tester.pumpAndSettle();
      expect(store.saved.keys, {_alert});
      expect(find.text('Lo troverai in Home appena apre'), findsOneWidget);
      expect(notifier.pending, isEmpty);
      await tester.tap(_bells.first);
      await tester.pumpAndSettle();
      expect(find.text('Lo trovi in Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the notifications are set again when the app opens', (
    tester,
  ) async {
    final notifier = FakeExamNotifier()..answered();
    // Saved by the first version, without the days.
    final store = FakeExamAlertsStore({_alert});
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)
          ..opensOn = _later.opensOn
          ..closesOn = _later.closesOn
          ..planExams = const [
            PlanExam(code: 'F1X01', name: _name, sessions: [_later]),
          ],
        alerts: store,
        notifier: notifier,
      ),
    );
    await tester.pumpAndSettle();
    expect(notifier.pending, hasLength(2));
    expect(notifier.askCount, 0);
    expect(store.saved[_alert]!.opensOn, _later.opensOn);
  });

  for (final loggedIn in [true, false]) {
    testWidgets('a notification that opens the app shows the exam, '
        '${loggedIn ? 'logged in' : 'not without a login'}', (tester) async {
      final notifier = FakeExamNotifier()
        ..tapped.add((code: 'F1X01', name: _name));
      await tester.pumpWidget(
        app(
          FakeUnimiDataSource(hasSavedSession: loggedIn)
            ..planExams = const [
              PlanExam(code: 'F1X01', name: _name, sessions: [_later]),
            ],
          notifier: notifier,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(SubjectPage),
        loggedIn ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('a notification tapped while the app is open shows the exam', (
    tester,
  ) async {
    final notifier = FakeExamNotifier();
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)
          ..planExams = const [
            PlanExam(code: 'F1X01', name: _name, sessions: [_later]),
          ],
        notifier: notifier,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsNothing);
    notifier.tapped.add((code: 'F1X01', name: _name));
    await tester.pumpAndSettle();
    expect(find.byType(SubjectPage), findsOneWidget);
    expect(find.text(_title), findsWidgets);
  });

  testWidgets('the alerts are gone after a logout', (tester) async {
    final store = FakeExamAlertsStore({_alert}, 'mario');
    await open(tester, alerts: store);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SubjectPage)),
    );
    expect((await container.read(examAlertsProvider.future)).keys, {_alert});
    await container.read(authControllerProvider.notifier).logout();
    await tester.pumpAndSettle();
    expect(store.saved, isEmpty);
    expect(store.owner, isNull);
  });
}
