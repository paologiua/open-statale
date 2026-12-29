import 'dart:async';
import 'dart:collection';

import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/transcript.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/features/library/library_screen.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/main.dart';

import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_screen.dart';
import 'package:open_statale/features/course_info/course_info_screen.dart';
import 'package:open_statale/features/home/home_screen.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/features/timetable/timetable_screen.dart';
import 'package:open_statale/features/timetable/widgets/lesson_block.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';
import 'package:open_statale/services/app_lock_store.dart';
import 'package:open_statale/services/calendar_adder.dart';
import 'package:open_statale/services/course_match_store.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/degree_course_store.dart';
import 'package:open_statale/services/device_unlocker.dart';
import 'package:open_statale/services/exam_alerts_store.dart';
import 'package:open_statale/services/exam_notifier.dart';
import 'package:open_statale/services/favorite_libraries_store.dart';
import 'package:open_statale/services/file_sharer.dart';
import 'package:open_statale/services/link_opener.dart';
import 'package:open_statale/services/recaptcha_solver.dart';
import 'package:open_statale/services/theme_mode_store.dart';
import 'package:open_statale/services/timetable_store.dart';
import 'package:open_statale/services/unimi_web_opener.dart';
import 'package:open_statale/models/unimi_web_page.dart';

import 'fakes/fake_app_lock.dart';
import 'fakes/fake_calendar_adder.dart';
import 'fakes/fake_course_match_store.dart';
import 'fakes/fake_credential_store.dart';
import 'fakes/fake_degree_course_store.dart';
import 'fakes/fake_exam_alerts_store.dart';
import 'fakes/fake_exam_notifier.dart';
import 'fakes/fake_favorite_libraries_store.dart';
import 'fakes/fake_file_sharer.dart';
import 'fakes/fake_link_opener.dart';
import 'fakes/fake_recaptcha_solver.dart';
import 'fakes/fake_theme_mode_store.dart';
import 'fakes/fake_timetable_store.dart';
import 'fakes/fake_unimi_data_source.dart';
import 'fakes/fake_unimi_web_opener.dart';

/// Lessons and exams to take wait for [gate].
class _SlowSource extends FakeUnimiDataSource {
  _SlowSource() : super(hasSavedSession: true);

  final gate = Completer<void>();

  @override
  Future<List<Lesson>> fetchLessons(List<String> courseIds) async {
    await gate.future;
    return super.fetchLessons(courseIds);
  }

  @override
  Future<List<PlanExam>> fetchPlanExams() async {
    await gate.future;
    return super.fetchPlanExams();
  }
}

Widget app(
  FakeUnimiDataSource source, {
  FakeLinkOpener? links,
  FakeFileSharer? sharer,
  FakeRecaptchaSolver? recaptcha,
  FakeCalendarAdder? calendar,
  FakeFavoriteLibrariesStore? favorites,
  FakeTimetableStore? timetable,
  FakeCourseMatchStore? matches,
  FakeDegreeCourseStore? degrees,
  FakeUnimiWebOpener? web,
  FakeCredentialStore? credentials,
  FakeThemeModeStore? theme,
  FakeDeviceUnlocker? unlocker,
  FakeAppLockStore? lock,
  FakeExamAlertsStore? alerts,
  FakeExamNotifier? notifier,
}) => ProviderScope(
  retry: noRetry,
  overrides: [
    unimiDataSourceProvider.overrideWithValue(source),
    linkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
    fileSharerProvider.overrideWithValue(sharer ?? FakeFileSharer()),
    recaptchaSolverProvider.overrideWithValue(
      recaptcha ?? FakeRecaptchaSolver(),
    ),
    calendarAdderProvider.overrideWithValue(calendar ?? FakeCalendarAdder()),
    favoriteLibrariesStoreProvider.overrideWithValue(
      favorites ?? FakeFavoriteLibrariesStore(),
    ),
    examAlertsStoreProvider.overrideWithValue(alerts ?? FakeExamAlertsStore()),
    examNotifierProvider.overrideWithValue(notifier ?? FakeExamNotifier()),
    timetableStoreProvider.overrideWithValue(timetable ?? FakeTimetableStore()),
    courseMatchStoreProvider.overrideWithValue(
      matches ?? FakeCourseMatchStore(),
    ),
    degreeCourseStoreProvider.overrideWithValue(
      degrees ?? FakeDegreeCourseStore(),
    ),
    unimiWebOpenerProvider.overrideWithValue(web ?? FakeUnimiWebOpener()),
    credentialStoreProvider.overrideWithValue(
      credentials ?? FakeCredentialStore(),
    ),
    themeModeStoreProvider.overrideWithValue(theme ?? FakeThemeModeStore()),
    deviceUnlockerProvider.overrideWithValue(unlocker ?? FakeDeviceUnlocker()),
    appLockStoreProvider.overrideWithValue(lock ?? FakeAppLockStore()),
  ],
  child: const OpenStataleApp(),
);

/// A lesson that lasts the whole [day]: whatever the time when the test runs,
/// it is not over.
Lesson wholeDayLesson(DateTime day) => Lesson(
  courseId: sampleAlgorithms.id,
  courseCode: 'F1X-01',
  courseName: 'ALGORITMI AVANZATI',
  start: DateTime(day.year, day.month, day.day),
  end: DateTime(day.year, day.month, day.day, 23, 59, 59),
);

void main() {
  testWidgets('shows the login form without a saved session', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pumpAndSettle();

    expect(find.text('Accedi'), findsOneWidget);
    expect(find.text('Email di Ateneo'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('shows the splash even when the check is instant', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Email di Ateneo'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('Email di Ateneo'), findsOneWidget);
  });

  testWidgets('shows an error dialog for wrong credentials', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(EditableText).at(0),
      FakeUnimiDataSource.validUsername,
    );
    await tester.enterText(find.byType(EditableText).at(1), 'wrong-password');
    await tester.ensureVisible(find.text('Accedi'));
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();

    expect(find.text('Credenziali non valide'), findsOneWidget);
  });

  testWidgets('keeps the credentials with "Resta connesso"', (tester) async {
    final credentials = FakeCredentialStore();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(), credentials: credentials),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(EditableText).at(0),
      FakeUnimiDataSource.validUsername,
    );
    await tester.enterText(
      find.byType(EditableText).at(1),
      FakeUnimiDataSource.validPassword,
    );
    // The label toggles too, not only the switch.
    await tester.ensureVisible(find.text('Resta connesso'));
    await tester.tap(find.text('Resta connesso'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Accedi'));
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();

    expect(credentials.saved, (
      username: FakeUnimiDataSource.validUsername,
      password: FakeUnimiDataSource.validPassword,
    ));
  });

  testWidgets('opens the home page with a saved session', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..allLessons = [wholeDayLesson(DateTime.now())];
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();

    expect(find.text('Ciao,\nMario!'), findsOneWidget);
    // The average is only in Career.
    expect(find.text('28,20'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Oggi a lezione'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // The items built by scrolling wait for their turn to appear.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Oggi a lezione'), findsOneWidget);
    expect(find.text('La tua carriera'), findsNothing);
  });

  testWidgets('switches tabs and logs out from the profile on Home', (
    tester,
  ) async {
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), web: web),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.text('Hai 15 CFU su 45, ne mancano 30.'), findsOneWidget);
    expect(find.text('Media ponderata'), findsOneWidget);
    expect(find.text('103,40/110'), findsOneWidget);

    // The profile opens from the avatar on Home.
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    expect(find.text('Matricola'), findsOneWidget);
    expect(find.text('Informatica\nMagistrale\n2° anno'), findsOneWidget);
    await tester.ensureVisible(find.text('Esci'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();

    expect(find.text('Accedi'), findsOneWidget);
    // The web view forgets the session too.
    expect(web.cleared, 1);
  });

  testWidgets('opens the transcript, from the first exam to the degree', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libretto'));
    await tester.pumpAndSettle();

    expect(find.text('15 CFU, media 28,20'), findsOneWidget);
    expect(find.text('15 febbraio 2026, 6 CFU'), findsOneWidget);
    expect(find.text('30L'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    final latest = tester.getTopLeft(find.text('Algoritmi avanzati')).dy;
    final older = tester.getTopLeft(find.text('Basi di dati')).dy;
    expect(older, lessThan(latest));
    // The plan is below, down to the degree, without what is passed.
    final here = tester.getTopLeft(find.text('Sei qui')).dy;
    final left = tester.getTopLeft(find.text('Prova finale')).dy;
    expect(latest, lessThan(here));
    expect(here, lessThan(left));
    expect(left, lessThan(tester.getTopLeft(find.text('Laurea')).dy));
    expect(find.text('Algoritmi avanzati'), findsOneWidget);
  });

  /// Scrolls the Home list until [finder] is built and on screen.
  Future<void> scrollHomeTo(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  /// Like [scrollHomeTo], then taps [finder].
  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await scrollHomeTo(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows upcoming exams and the fees on the home page', (
    tester,
  ) async {
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), web: web),
    );
    await tester.pumpAndSettle();

    await scrollHomeTo(tester, find.text('I tuoi prossimi esami'));
    expect(find.text('I tuoi prossimi esami'), findsOneWidget);
    expect(find.text('Reti di calcolatori'), findsOneWidget);
    expect(
      find.text('${formatLongDay(DateTime(2027, 1, 20))}, ore 09:30'),
      findsOneWidget,
    );
    expect(find.text('Aula 201'), findsOneWidget);
    expect(find.textContaining('da accettare'), findsNothing);

    // The fees are above, near the top.
    await tester.scrollUntilVisible(
      find.text('Tasse da pagare'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await scrollAndTap(tester, find.text('Tasse da pagare'));
    expect(find.text('Tasse'), findsOneWidget);
    expect(find.text('Scadenza'), findsOneWidget);
    expect(find.text('02/02/2027'), findsOneWidget);
    expect(find.text('Anno accademico 2026 - 2027'), findsOneWidget);
    expect(find.text('Rata 1 · Pagata il 01-10-2026'), findsOneWidget);
    expect(find.text('Rata 2 · Da pagare'), findsOneWidget);

    // The total of the receipt.
    expect(find.text('Prossima rata'), findsOneWidget);
    expect(find.text('Totale'), findsOneWidget);
    expect(find.text('200\u00a0€'), findsWidgets);
    await tester.ensureVisible(find.text('Paga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paga'));
    await tester.pumpAndSettle();
    expect(web.opened, [UnimiWebPage.payments]);
  });

  testWidgets('without fees due, the payments are a secondary action', (
    tester,
  ) async {
    final web = FakeUnimiWebOpener();
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      fees: const Fees(
        items: [
          Fee(
            reason: 'CONTR.2 RATA',
            installment: '2',
            due: 200,
            paid: 200,
            toPay: 0,
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true, student: student),
        web: web,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Tasse da pagare'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    expect(find.text('Tasse in regola'), findsNothing);
    await tester.tap(find.text('Tasse'));
    await tester.pumpAndSettle();
    expect(find.text('Tutto pagato'), findsOneWidget);
    expect(find.text('Paga'), findsNothing);
    await tester.ensureVisible(find.text('Vedi i pagamenti'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vedi i pagamenti'));
    await tester.pumpAndSettle();
    expect(web.opened, [UnimiWebPage.payments]);
  });

  testWidgets('warns about exam results to accept', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      status: const StudentStatus(pendingResults: ['ALGORITMI AVANZATI · 28']),
    );
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true, student: student)
          ..examResults = (exams: const [], intermediate: const []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accetta o rifiuta'), findsOneWidget);
    // The course is also the last recorded exam, below.
    expect(find.text('Algoritmi avanzati'), findsWidgets);
    expect(find.widgetWithText(SheetCard, '28'), findsOneWidget);
    expect(find.text('10 giorni dalla pubblicazione'), findsOneWidget);
    expect(find.text('I tuoi prossimi esami'), findsNothing);

    // The exams open at the results.
    await tester.tap(find.text('Accetta o rifiuta'));
    await tester.pumpAndSettle();
    final bar = tester.getBottomLeft(find.byType(SectionTabs)).dy;
    expect(bar, lessThan(100));
    expect(tester.getTopLeft(find.text('Oggi').last).dy, greaterThan(bar));
    expect(find.textContaining('ccetta').hitTestable(), findsWidgets);
  });

  /// "24/12/2026", [days] ago.
  String daysAgo(int days) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day - days);
    String two(int n) => '$n'.padLeft(2, '0');
    return '${two(day.day)}/${two(day.month)}/${day.year}';
  }

  testWidgets('shows the results just published', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..examResults = (
        exams: [
          ExamResult(
            code: 'F1X01',
            course: 'ALGORITMI AVANZATI',
            grade: '30',
            publishedOn: daysAgo(4),
          ),
        ],
        intermediate: [
          ExamResult(
            code: 'F1X02',
            course: 'CRITTOGRAFIA',
            grade: 'Respinto',
            publishedOn: daysAgo(1),
          ),
        ],
      );
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();

    expect(find.text('Nuovo esito'), findsOneWidget);
    // Nothing to accept: the fees come first.
    expect(find.widgetWithText(StubCard, 'Tasse da pagare'), findsOneWidget);
    expect(find.byType(SheetCard), findsNothing);
    expect(find.widgetWithText(MoreRow, 'Crittografia'), findsOneWidget);

    await scrollAndTap(tester, find.text('Nuovo esito'));
    expect(find.text('Cerca un altro esame'), findsOneWidget);
  });

  testWidgets('Home works without the results service', (tester) async {
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true)
          ..examResultsError = StateError('offline'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tasse da pagare'), findsOneWidget);
    expect(find.byType(SheetCard), findsNothing);
  });

  testWidgets('puts the fees below the results to accept', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      bookings: sampleStudent.bookings,
      // Without a day, or they would come first when it is near.
      fees: Fees(items: sampleStudent.fees.items),
      status: const StudentStatus(
        pendingResults: ['ALGORITMI AVANZATI · 28', 'CRITTOGRAFIA · 30L'],
      ),
    );
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true, student: student)
          ..examResults = (exams: const [], intermediate: const []),
      ),
    );
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final results = tester.getTopLeft(find.byType(SheetCard));
    final fees = tester.getTopLeft(find.byType(MoreRow));
    expect(results.dx, fees.dx);
    expect(results.dy, lessThan(fees.dy));
    expect(find.text('2 esiti da accettare'), findsOneWidget);
    expect(find.text('10 giorni dalla pubblicazione'), findsOneWidget);
    expect(fees.dy, lessThan(top('I tuoi prossimi esami')));

    // Only on Home, not on the other tabs.
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tasse da pagare'), findsNothing);
  });

  /// A student with nothing due, booked or to accept.
  final idleStudent = StudentData(
    profile: sampleStudent.profile,
    curriculum: const [],
    career: CareerData.fromMap(const {}),
  );

  testWidgets('Home without lessons today shows what comes next', (
    tester,
  ) async {
    final now = DateTime.now();
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..allLessons = [
        for (final l in sampleLessons())
          if (!l.isOn(now)) l,
      ];
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    double top(String text) =>
        tester.getTopLeft(find.text(text, skipOffstage: false)).dy;

    // Open to registration, with the day it closes. The other exam of the
    // plan with a session isn't open: it is not shown.
    await scrollHomeTo(tester, find.text('Iscrizioni aperte'));
    expect(
      find.textContaining(
        RegExp(r'^(Ultimo giorno|Fino a domani|Ancora \d+ giorni)$'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(top('Iscrizioni aperte'), lessThan(top('Prossime lezioni')));
    expect(top('Prossime lezioni'), lessThan(top('Ultimi avvisi')));
    // Each section comes in with the same animation.
    for (final title in ['Prossime lezioni', 'Ultimi avvisi']) {
      expect(
        find.ancestor(of: find.text(title), matching: find.byType(Appear)),
        findsOneWidget,
      );
    }
    expect(find.text('Oggi a lezione', skipOffstage: false), findsNothing);

    // A card opens its sessions.
    await scrollAndTap(tester, find.text('Algoritmi avanzati').first);
    expect(find.text('6 CFU · F1X01'), findsOneWidget);
    expect(source.fetchedSessions, ['F1X01']);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // The notices are whole. One with nothing more to read isn't a button.
    await scrollHomeTo(
      tester,
      find.text('Le biblioteche resteranno chiuse il 24 dicembre.'),
    );
    await tester.tap(find.text('Chiusura biblioteche'));
    await tester.pumpAndSettle();
    expect(find.text('Ultimi avvisi'), findsOneWidget);
    await scrollAndTap(tester, find.text('Graduatoria borse'));
    expect(source.fetchedNotices, hasLength(1));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // The heading opens all the notices.
    await scrollAndTap(tester, find.text('Ultimi avvisi'));
    expect(find.text('Ultimi avvisi'), findsNothing);
  });

  for (final today in [true, false]) {
    testWidgets('Home keeps its order while loading, lessons today: $today', (
      tester,
    ) async {
      final now = DateTime.now();
      final lessons = [
        wholeDayLesson(
          DateTime(now.year, now.month, now.day + (today ? 0 : 1)),
        ),
      ];
      final source = _SlowSource()..allLessons = lessons;
      await tester.pumpWidget(
        app(source, timetable: FakeTimetableStore(lessons: lessons)),
      );
      // The skeletons never settle.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      double skeleton(double height) => tester
          .getTopLeft(
            find.byWidgetPredicate(
              (w) => w is AppSkeleton && w.height == height,
              skipOffstage: false,
            ),
          )
          .dy;
      expect(skeleton(120) < skeleton(280), today);

      source.gate.complete();
      await tester.pumpAndSettle();
      double top(String text) =>
          tester.getTopLeft(find.text(text, skipOffstage: false)).dy;
      expect(
        top(today ? 'Oggi a lezione' : 'Prossime lezioni') <
            top('Iscrizioni aperte'),
        today,
      );
    });
  }

  testWidgets('Home shows the next sessions when no exam is open', (
    tester,
  ) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..planExams = [
        for (final e in samplePlanExams)
          if (!e.canRegister) e,
      ]
      ..opensOn = '01/03/2099';
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await scrollHomeTo(tester, find.text('Prossimi appelli'));
    expect(find.text('Sistemi distribuiti'), findsWidgets);
    expect(
      find.text('Iscrizioni dal 1 marzo 2099', skipOffstage: false),
      findsOneWidget,
    );
    // They come with the list of the exams.
    expect(source.fetchedSessions, isEmpty);
  });

  testWidgets('Home says when nothing is planned and leads to the sessions', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true, student: idleStudent)
          ..allLessons = []
          ..planExams = [],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Niente in programma'), findsOneWidget);
    expect(find.text('I tuoi prossimi esami'), findsNothing);
    expect(find.textContaining('Tasse da pagare'), findsNothing);
    await scrollAndTap(tester, find.text('Vedi gli appelli'));
    expect(find.text('Cerca un altro esame'), findsOneWidget);
    await tester.pump(AppMotion.medium);
  });

  testWidgets('shows the published exam results', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Appelli'));
    expect(find.text('Esiti'), findsNothing);
    final now = DateTime.now();
    String day(int month, int day) =>
        formatMonthDay(DateTime(2026, month, day), now: now);
    await scrollHomeTo(tester, find.text('28'));
    expect(
      find.text('${day(2, 10)}, accettato il ${day(2, 13)} alle 18:30'),
      findsOneWidget,
    );
    expect(
      find.text('6 CFU, presidente Neri Giulia, pubblicato il ${day(2, 12)}'),
      findsOneWidget,
    );
    expect(
      find.text('${day(5, 5)}, prova in itinere, respinto'),
      findsOneWidget,
    );
    expect(find.text("Pubblicato l'${day(5, 8)}"), findsOneWidget);
  });

  testWidgets('the exams show without the results, which can be retried', (
    tester,
  ) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..examResultsError = StateError('offline');
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Appelli'));
    expect(find.text('Algoritmi avanzati'), findsOneWidget);

    source.examResultsError = null;
    await scrollAndTap(tester, find.text('Esiti non disponibili, riprova'));
    expect(find.text('28'), findsOneWidget);
  });

  testWidgets('keeps the sections bar on screen and switches in place', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    double barTop() => tester.getTopLeft(find.byType(SectionTabs)).dy;
    expect(barTop(), greaterThan(200));

    await tester.drag(
      find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(barTop(), 0);

    // Every section starts below the bar, also the short ones.
    for (final (tab, content) in [
      ('Avvisi', 'Chiusura biblioteche'),
      ('Laboratori', 'Iscriviti sul sito'),
      // The exams not yet open are folded under it.
      ('Appelli', '1 appello apre più avanti'),
    ]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(barTop(), 0, reason: tab);
      if (tab == 'Appelli') {
        // As far from the bar as the other sections.
        expect(
          tester.getTopLeft(find.text(content)).dy -
              tester.getBottomLeft(find.byType(SectionTabs)).dy,
          AppSpacing.xl,
        );
      }
      expect(find.text('I tuoi prossimi esami'), findsNothing);
      final top = tester.getTopLeft(find.text(content)).dy;
      final bar = tester.getBottomLeft(find.byType(SectionTabs)).dy;
      expect(top, greaterThan(bar), reason: tab);
      expect(top, lessThan(bar + 120), reason: tab);
      expect(find.byIcon(AppIcons.back), findsNothing);
    }

    await tester.tap(find.text('Oggi').first);
    await tester.pumpAndSettle();
    expect(find.text('I tuoi prossimi esami'), findsOneWidget);
  });

  testWidgets('opens notices and events from the home page', (tester) async {
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), web: web),
    );
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    expect(find.text('Chiusura biblioteche'), findsOneWidget);
    // Notices open when they have a page or links.
    expect(find.text('Leggi tutto'), findsOneWidget);
    expect(find.text('2 link'), findsOneWidget);
    expect(find.text('15/09/2026'), findsOneWidget);

    await scrollAndTap(tester, find.text('Laboratori'));
    expect(find.text('Laboratorio di Robotica'), findsOneWidget);
    expect(find.text('07/01/2027 14:30'), findsOneWidget);
    // Events of other degree courses are apart, without a status.
    expect(find.text('Non disponibili per te'), findsOneWidget);
    expect(find.text('Esercitazione di Chimica'), findsOneWidget);
    expect(find.text('Iscrizioni chiuse'), findsNWidgets(1));

    await tester.tap(find.text('Iscriviti sul sito'));
    await tester.pumpAndSettle();
    expect(web.opened, [UnimiWebPage.events]);
  });

  testWidgets('opens the full text of a notice', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    await tester.tap(find.text('Graduatoria borse'));
    await tester.pumpAndSettle();

    expect(source.fetchedNotices, [
      'https://www.unimi.it/it/archivio-avvisi/graduatoria',
    ]);
    expect(find.text('Avviso'), findsOneWidget);
    expect(find.text('Venerdì, 4 Dicembre, 2026'), findsOneWidget);
    expect(find.text('Graduatoria borse di studio'), findsOneWidget);
    expect(
      find.text('Sono state pubblicate le graduatorie definitive.'),
      findsOneWidget,
    );
  });

  testWidgets('opens the links and attachments of a notice', (tester) async {
    final links = FakeLinkOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), links: links),
    );
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Avvisi'));
    await tester.tap(find.text('Proroga immatricolazioni'));
    await tester.pumpAndSettle();

    expect(find.text('Link e allegati'), findsOneWidget);
    expect(find.text('Documento PDF'), findsOneWidget);
    await tester.tap(find.text('Avviso proroga'));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://www.unimi.it/files/avviso-proroga.pdf']);

    links.succeeds = false;
    await tester.tap(find.text('Scopri di più'));
    await tester.pumpAndSettle();
    expect(find.text('Impossibile aprire il link'), findsOneWidget);
  });

  testWidgets('lists the exams to take and their sessions', (tester) async {
    final links = FakeLinkOpener();
    final source = FakeUnimiDataSource(hasSavedSession: true);
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(app(source, links: links, web: web));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Appelli'));

    expect(find.textContaining('Iscriviti entro il 1 gennaio'), findsOneWidget);
    expect(find.text('8 gennaio 2099, orale, 2 appelli'), findsOneWidget);
    // Folded while it isn't open.
    expect(find.text('Sistemi distribuiti'), findsNothing);
    await scrollAndTap(tester, find.text('Mostra'));
    // In the line only when it has a session.
    expect(find.text('Sistemi distribuiti'), findsOneWidget);
    expect(find.text('Crittografia'), findsOneWidget);

    await scrollAndTap(tester, find.text('Algoritmi avanzati').first);

    expect(source.fetchedSessions, ['F1X01']);
    expect(find.text('6 CFU · F1X01'), findsOneWidget);
    expect(find.text('Iscrizioni aperte fino al 01/01/2027'), findsOneWidget);
    expect(find.text('Orale · ore 14:30 · Aula Magna'), findsNWidgets(2));
    expect(find.text('Presidente: Bianchi Luca'), findsNWidgets(2));

    await tester.ensureVisible(find.text('Iscriviti sul sito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iscriviti sul sito'));
    await tester.pumpAndSettle();
    expect(web.opened, [UnimiWebPage.examRegistration]);
    expect(links.opened, isEmpty);
    // The student may have registered there: unimia says it.
    expect(source.fetchCount, 2);
  });

  testWidgets('opens the confirmed registrations from the home page', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Reti di calcolatori'));

    expect(find.text('Iscrizioni confermate'), findsOneWidget);
    expect(find.text('Basi di dati'), findsOneWidget);
    expect(find.text('20/01/2099 · ore 09:30'), findsOneWidget);
    expect(find.text('Scritto · Aula Omega'), findsOneWidget);
    expect(find.text('Presidente: Neri Giulia'), findsOneWidget);
    expect(find.text('Iscrizione n. 3'), findsOneWidget);
    expect(find.text('1A23BCDEF4-56GH'), findsOneWidget);
  });

  testWidgets('opens the receipt of a registration', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    final sharer = FakeFileSharer();
    await tester.pumpWidget(app(source, sharer: sharer));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('Reti di calcolatori'));
    await tester.tap(find.text('Ricevuta'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(source.fetchedReceipts, [('F1X04', '20/01/2099')]);
    expect(find.byType(PdfViewer), findsOneWidget);

    await tester.tap(find.text('Salva o condividi'));
    await tester.pump();
    expect(sharer.shared.map((s) => s.$1), [
      'Ricevuta Basi di dati 20-01-2099.pdf',
    ]);
    expect(String.fromCharCodes(sharer.shared.single.$2), startsWith('%PDF'));

    // Let the viewer's timers finish once it is gone.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Career says where the average can go', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: [
        CurriculumData(code: 'X1', course: 'BASI DI DATI', cfu: '9'),
        CurriculumData(code: 'X2', course: 'ALGORITMI AVANZATI', cfu: '6'),
        CurriculumData(code: 'X3', course: 'RETI', cfu: '15'),
        CurriculumData(code: 'X4', course: 'PROVA FINALE', cfu: '6'),
      ],
      career: CareerData(
        recordedExamsNumber: 2,
        votesAverage: 28.5,
        lastRecordedExam: sampleStudent.career.lastRecordedExam,
        totalCfu: 15,
      ),
      transcript: sampleStudent.transcript,
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Ti mancano 15 CFU di esami, prova finale esclusa.'),
      findsOneWidget,
    );
    // (28,2 × 15 + 30 × 15) / 30, and so on with 28 and 18.
    for (final text in ['29,10', '106,70', '28,10', '23,10', '+0,90']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('Career has no forecast without exams to take', (tester) async {
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true)..planExams = const []),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.text('Media ponderata'), findsOneWidget);
    expect(find.text('Dove puoi arrivare'), findsNothing);
  });

  testWidgets('Career welcomes a student without exams', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: CareerData.fromMap(const {}),
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    final career = find.byType(CareerScreen);
    expect(find.text('Si parte!'), findsOneWidget);
    expect(
      find.descendant(
        of: career,
        matching: find.textContaining('Ancora nessun voto'),
      ),
      findsOneWidget,
    );
    expect(find.text('Media ponderata'), findsNothing);
    expect(find.text('I tuoi voti'), findsNothing);
    expect(find.textContaining('Ti mancano'), findsNothing);

    await tester.tap(find.text('Libretto'));
    await tester.pumpAndSettle();
    // The new content comes in after a frame.
    await tester.pump(AppMotion.stagger);
    await tester.pumpAndSettle();
    expect(find.text('0 CFU'), findsOneWidget);
    expect(find.text('Algoritmi avanzati'), findsOneWidget);
    expect(find.textContaining('ora non sono disponibili'), findsNothing);
  });

  testWidgets('says when the recorded exams are missing', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libretto'));
    await tester.pumpAndSettle();
    await tester.pump(AppMotion.stagger);
    await tester.pumpAndSettle();
    expect(find.textContaining('ora non sono disponibili'), findsOneWidget);
    expect(find.text('Algoritmi avanzati'), findsOneWidget);
  });

  testWidgets('Career has no exams to take: they are in Home', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carriera').last);
    await tester.pumpAndSettle();
    expect(find.text('Libretto'), findsOneWidget);
    expect(find.text('Esami'), findsNothing);
  });

  testWidgets('opens and searches the exams outside the plan', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true);
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Appelli'));

    expect(find.text('Computer vision'), findsNothing);
    expect(
      find.text('1 senza appelli, 2 fuori dal tuo piano', skipOffstage: false),
      findsOneWidget,
    );
    await scrollAndTap(tester, find.text('Cerca un altro esame'));
    expect(find.text('Altri esami'), findsOneWidget);
    expect(find.text('Senza appelli'), findsOneWidget);
    expect(find.text('Nessun appello disponibile'), findsOneWidget);
    expect(find.text('Fuori dal tuo piano'), findsOneWidget);
    expect(find.text('Computer vision'), findsOneWidget);

    // An exam already on the line too, then a code outside the plan.
    final field = find.byType(EditableText);
    await tester.enterText(field, 'algoritmi');
    await tester.pumpAndSettle();
    expect(find.text('Nel tuo piano di studi (1)'), findsOneWidget);
    expect(find.textContaining('Iscriviti entro'), findsOneWidget);
    expect(find.textContaining('Fuori dal tuo piano'), findsNothing);

    await tester.enterText(field, 'nessuno così');
    await tester.pumpAndSettle();
    expect(find.text('Nessun esame trovato'), findsOneWidget);

    await tester.enterText(field, 'f1x09');
    await tester.pumpAndSettle();
    expect(find.text('Fuori dal tuo piano (1)'), findsOneWidget);
    expect(find.textContaining('Nel tuo piano'), findsNothing);
    await tester.tap(find.text('Computer vision'));
    await tester.pumpAndSettle();
    expect(source.fetchedSessions, ['F1X09']);
    expect(find.text('Nessun appello disponibile.'), findsOneWidget);

    // Back to the search, as it was.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.text('Fuori dal tuo piano (1)'), findsOneWidget);
  });

  testWidgets('marks the exams the student has registered for', (tester) async {
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      bookings: const [
        ExamBooking(course: 'Algoritmi avanzati', date: '29/03/2099'),
        // Over: it doesn't count.
        ExamBooking(course: 'Sistemi distribuiti', date: '10/01/2020'),
      ],
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Appelli'));

    expect(find.textContaining('Iscritto, 2 appelli'), findsOneWidget);
    expect(find.textContaining('Iscriviti'), findsNothing);
    // The day of the registration, not of the next session.
    expect(find.text('29 marzo 2099, orale'), findsOneWidget);
    await scrollAndTap(tester, find.text('Mostra'));
    expect(find.textContaining('30 marzo 2099'), findsOneWidget);
  });

  testWidgets('shows the plan when the other exams cannot be loaded', (
    tester,
  ) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..degreeExamsError = Exception('offline');
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Appelli'));

    await scrollAndTap(tester, find.text('Cerca un altro esame'));
    expect(find.text('Senza appelli'), findsOneWidget);
    source.degreeExamsError = null;
    await tester.tap(find.text('Altri esami non disponibili, riprova'));
    await tester.pumpAndSettle();
    expect(find.text('Fuori dal tuo piano'), findsOneWidget);
  });

  testWidgets('shows study regime and badge in the personal data', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dati'));
    await tester.pumpAndSettle();
    final regime = find.ancestor(
      of: find.text('Regime'),
      matching: find.byType(AppTile),
    );
    expect(
      find.descendant(of: regime, matching: find.text('Tempo pieno')),
      findsOneWidget,
    );
    expect(find.text('Attiva'), findsOneWidget);
  });

  testWidgets('copies the student number', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copia'));
    await tester.pump();
    expect(copied, [sampleStudent.profile.serialNumber]);
    expect(find.text('Copiata'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Copia'), findsOneWidget);
  });

  testWidgets('lists every payment due with one total', (tester) async {
    Fee fee(String reason, String installment, double toPay) => Fee(
      reason: reason,
      installment: installment,
      due: toPay,
      paid: 0,
      toPay: toPay,
    );
    final student = StudentData(
      profile: sampleStudent.profile,
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
      fees: Fees(
        items: [fee('CONTRIBUTO', '2', 200), fee('MORA', '', 30)],
        messages: const ['Seconda rata: scadenza 02/02/2027.'],
      ),
    );
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true, student: student)),
    );
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(HomeScreen))).pushNamed('/fees');
    await tester.pumpAndSettle();

    expect(find.text('Da pagare'), findsWidgets);
    expect(find.text('Contributo, rata 2'), findsOneWidget);
    expect(find.text('230\u00a0€'), findsOneWidget);
    expect(find.text('Seconda rata: scadenza 02/02/2027.'), findsOneWidget);
  });

  testWidgets('opens the mailbox from the profile', (tester) async {
    final links = FakeLinkOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), links: links),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Posta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Posta'));
    await tester.pumpAndSettle();
    expect(links.mailboxes, ['https://outlook.office.com/']);
  });

  testWidgets('opens the services from the profile', (tester) async {
    final links = FakeLinkOpener();
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), links: links, web: web),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Servizi'));
    await tester.pumpAndSettle();

    // Services to log in to open in the web view, the others outside.
    await tester.ensureVisible(find.text('Autocertificazioni'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autocertificazioni'));
    await tester.pumpAndSettle();
    expect(web.opened, [UnimiWebPage.selfCertifications]);
    expect(links.opened, isEmpty);

    await tester.ensureVisible(find.text('Sportello lavoro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sportello lavoro'));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://www.unimi.it/it/node/12695']);
  });

  testWidgets('asks before opening the page that blocks the card', (
    tester,
  ) async {
    final web = FakeUnimiWebOpener();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), web: web),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();

    Future<void> answer(String label) async {
      await tester.ensureVisible(find.text('Blocca la carta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blocca la carta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await answer('Annulla');
    expect(web.opened, isEmpty);
    await answer('Continua');
    expect(web.opened, [UnimiWebPage.blockCard]);
  });

  testWidgets('builds in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
    await tester.pumpAndSettle();

    expect(find.text('Ciao,\nMario!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chooses the theme from the profile', (tester) async {
    final semantics = tester.ensureSemantics();
    final theme = FakeThemeModeStore();
    await tester.pumpWidget(
      app(FakeUnimiDataSource(hasSavedSession: true), theme: theme),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();

    Color page() => tester.element(find.text('Tema')).colors.background;

    Future<void> choose(String current, String next) async {
      await tester.ensureVisible(find.text('Tema'));
      await tester.pumpAndSettle();
      expect(find.text(current), findsOneWidget);
      await tester.tap(find.text('Tema'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
      expect(find.text(next), findsOneWidget);
    }

    expect(page(), AppColors.light.background);
    await choose('Automatico', 'Scuro');
    expect(theme.saved, ThemeMode.dark);
    expect(page(), AppColors.dark.background);

    await choose('Scuro', 'Automatico');
    expect(theme.saved, ThemeMode.system);
    expect(page(), AppColors.light.background);
    semantics.dispose();
  });

  testWidgets('starts with the chosen theme, whatever the system has', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true),
        theme: FakeThemeModeStore(ThemeMode.light),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.element(find.text('Ciao,\nMario!')).colors.background,
      AppColors.light.background,
    );
  });

  group('libraries', () {
    /// Scrolls the page in front until [finder] shows, then taps it.
    /// [page] is a text of the page, to scroll its list and not another.
    Future<void> tapVisible(
      WidgetTester tester,
      Finder finder, {
      String? page,
    }) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          200,
          scrollable: page == null
              ? find.byType(Scrollable).last
              : find
                    .ancestor(
                      of: find.text(page),
                      matching: find.byType(Scrollable),
                    )
                    .first,
        );
      }
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.hitTestable().first);
      await tester.pumpAndSettle();
    }

    Future<FakeUnimiDataSource> openLibraries(
      WidgetTester tester, {
      FakeFileSharer? sharer,
      FakeRecaptchaSolver? recaptcha,
      FakeCalendarAdder? calendar,
      FakeFavoriteLibrariesStore? favorites,
      LibraryCatalog catalog = sampleLibraryCatalog,
    }) async {
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..libraryCatalog = catalog;
      await tester.pumpWidget(
        app(
          source,
          sharer: sharer,
          recaptcha: recaptcha,
          calendar: calendar,
          favorites: favorites,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Biblioteche').last);
      await tester.pumpAndSettle();
      return source;
    }

    testWidgets('lists the rooms by library and how to enter', (tester) async {
      await openLibraries(tester);

      expect(find.text('Nessuna prenotazione in programma.'), findsOneWidget);
      expect(find.text('Pass per oggi'), findsOneWidget);
      await tester.tap(find.text('Sale'));
      await tester.pumpAndSettle();
      expect(find.text(sampleFreeRoom.name), findsOneWidget);
      expect(find.text('Biblioteca di Egittologia'), findsOneWidget);
      expect(find.text('Su prenotazione'), findsOneWidget);
      expect(find.text('Accesso libero'), findsOneWidget);
    });

    testWidgets('books a seat and shows its QR code', (tester) async {
      final recaptcha = FakeRecaptchaSolver();
      final source = await openLibraries(tester, recaptcha: recaptcha);

      await tapVisible(tester, find.text('Sale'));
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      expect(find.text('Durata'), findsOneWidget);
      expect(find.text(formatLongDay(DateTime(2027, 1, 11))), findsOneWidget);
      // 10:00 is full: only the free times are offered.
      expect(find.text('10:00 – 11:00'), findsNothing);

      await tester.tap(find.text('mar 12'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 ore'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('09:00 – 11:00'));
      expect(find.text('Prenoti un posto?'), findsOneWidget);
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();

      expect(recaptcha.solved, 1);
      expect(source.recaptchaTokens, ['test-token']);
      final booking = source.libraryReservations.last;
      expect(booking.start, DateTime(2027, 1, 12, 9));
      expect(booking.end, DateTime(2027, 1, 12, 11));
      expect(find.text('PDF della prenotazione'), findsOneWidget);
      expect(find.text(booking.seat), findsWidgets);
      expect(find.text(booking.code), findsWidgets);
      expect(
        find.bySemanticsLabel('QR code della prenotazione'),
        findsOneWidget,
      );
    });

    testWidgets('one seat at a time can be booked', (tester) async {
      final source = await openLibraries(tester);
      final gate = Completer<void>();
      source.bookingGate = gate.future;
      await tapVisible(tester, find.text('Sale'));
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      await tapVisible(tester, find.text('09:00 – 10:00'));
      await tester.tap(find.text('Prenota'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.bySemanticsLabel(RegExp('Prenotazione in corso')),
        findsOneWidget,
      );
      await tester.tap(find.text('11:00 – 12:00'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Prenoti un posto?'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(source.recaptchaTokens, hasLength(1));
      expect(find.text('PDF della prenotazione'), findsOneWidget);
    });

    testWidgets('does not book when the reCAPTCHA is abandoned', (
      tester,
    ) async {
      final source = await openLibraries(
        tester,
        recaptcha: FakeRecaptchaSolver(token: null),
      );
      await tapVisible(tester, find.text('Sale'));
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      await tapVisible(tester, find.text('09:00 – 10:00'));
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();

      expect(source.recaptchaTokens, isEmpty);
      expect(find.text('Durata'), findsOneWidget);
    });

    testWidgets('explains free access and generates the QR pass', (
      tester,
    ) async {
      final source = await openLibraries(tester);
      await tapVisible(tester, find.text('Sale'));
      await tapVisible(tester, find.text(sampleFreeRoom.name));

      expect(find.textContaining("l'accesso alla Sala Centrale"), findsOne);
      expect(find.text('Durata'), findsNothing);
      await tapVisible(tester, find.text('Genera QR code'));

      expect(source.libraryReservations.last.code, 'QRPASS');
      expect(find.text('QRPASS'), findsWidgets);
      expect(find.text('Pass di accesso'), findsOneWidget);
      // Not a seat: nothing to cancel or put in the calendar.
      expect(find.text('Annulla prenotazione'), findsNothing);
      expect(find.text('Aggiungi al calendario'), findsNothing);

      // Back on the room, the pass of today is shown again, not made anew.
      await tester
          .state<NavigatorState>(find.byType(Navigator).last)
          .maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Genera QR code'), findsNothing);
      await tapVisible(tester, find.text('Mostra il QR code'));
      expect(find.text('Pass di accesso'), findsOneWidget);
      expect(source.recaptchaTokens, hasLength(1));
    });

    testWidgets('says why a room is closed, without times', (tester) async {
      const closed = LibraryRoom(
        id: 77,
        name: 'Matematica',
        libraryId: 9,
        libraryName: 'Biblioteca di Matematica',
        description: 'Chiusa per lavori.',
        access: RoomAccess.closed,
      );
      await openLibraries(
        tester,
        catalog: const LibraryCatalog(
          libraries: [
            Library(id: 9, name: 'Biblioteca di Matematica', rooms: [closed]),
          ],
        ),
      );
      await tapVisible(tester, find.text('Sale'));
      expect(find.text('Chiusa'), findsOneWidget);
      await tapVisible(tester, find.text('Matematica'));

      expect(find.text('Chiusa per lavori.'), findsOneWidget);
      expect(find.text('Durata'), findsNothing);
    });

    testWidgets('shows the next seat as a ticket on the band', (tester) async {
      final source = await openLibraries(tester);
      expect(find.text('Trova un posto'), findsOneWidget);
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day + 1, 10);
      source.libraryReservations.add(
        LibraryReservation(
          code: 'NEXT01',
          start: start,
          end: start.add(const Duration(hours: 1)),
          roomId: sampleBookableRoom.id,
          roomName: sampleBookableRoom.name,
          seat: 'Posto 5',
        ),
      );
      ProviderScope.containerOf(tester.element(find.byType(LibraryScreen)))
          .invalidate(libraryReservationsProvider);
      await tester.pumpAndSettle();

      expect(find.text('Hai un posto'), findsOneWidget);
      expect(find.text('Domani, dalle 10:00 alle 11:00.'), findsOneWidget);
      expect(find.text('NEXT01'), findsOneWidget);
      await tapVisible(tester, find.text('Mostra il QR code'));
      expect(find.text('Annulla prenotazione'), findsOneWidget);
    });

    testWidgets('shows the starred libraries first', (tester) async {
      // Tall enough for every library to be built at once.
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final favorites = FakeFavoriteLibrariesStore();
      await openLibraries(tester, favorites: favorites);
      await tapVisible(tester, find.text('Sale'));
      final [first, second] = [
        for (final l in sampleLibraryCatalog.libraries) l.name,
      ];
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      Future<void> star(String name) async {
        // The group's label merges its semantics: find the button itself.
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is AppPressable && w.semanticLabel == name,
          ),
        );
        await tester.pumpAndSettle();
      }

      expect(top(first), lessThan(top(second)));
      await star('Metti $second tra le preferite');
      expect(top(second), lessThan(top(first)));
      expect(favorites.saved, {sampleLibraryCatalog.libraries.last.id});

      await star('Togli $second dalle preferite');
      expect(top(first), lessThan(top(second)));
      expect(favorites.saved, isEmpty);
    });

    testWidgets('hides the QR pass when no room has free access', (
      tester,
    ) async {
      await openLibraries(
        tester,
        catalog: LibraryCatalog(
          libraries: [
            for (final library in sampleLibraryCatalog.libraries)
              if (library.rooms.every((r) => r.access != RoomAccess.free))
                library,
          ],
          accessPass: sampleLibraryCatalog.accessPass,
        ),
      );

      expect(find.text('Pass per oggi'), findsNothing);
      await tapVisible(tester, find.text('Sale'));
      expect(find.text(sampleBookableRoom.name), findsOneWidget);
    });

    testWidgets('adds a booking to the calendar and cancels it', (
      tester,
    ) async {
      final calendar = FakeCalendarAdder();
      final source = await openLibraries(tester, calendar: calendar);
      await tapVisible(tester, find.text('Sale'));
      await tapVisible(tester, find.text(sampleBookableRoom.name));
      await tapVisible(tester, find.text('09:00 – 10:00'));
      await tester.tap(find.text('Prenota'));
      await tester.pumpAndSettle();
      final code = source.libraryReservations.last.code;

      await tapVisible(tester, find.text('Aggiungi al calendario'));
      final event = calendar.events.single;
      final booking = source.libraryReservations.last;
      expect(event.title, sampleBookableRoom.name);
      expect((event.start, event.end), (booking.start, booking.end));
      expect(event.location, booking.libraryName);
      expect(event.notes, contains(code));

      await tester.ensureVisible(find.text('Annulla prenotazione'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla prenotazione'));
      // The button spins while the dialog is open: no pumpAndSettle.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Annulli la prenotazione?'), findsOneWidget);
      await tester.tap(find.text('Annulla prenotazione').last);
      await tester.pumpAndSettle();
      expect(source.cancelled, [code]);
      expect(find.text('Durata'), findsOneWidget);
    });

    testWidgets('points to the PDF when the QR code is not known', (
      tester,
    ) async {
      final source = await openLibraries(tester);
      source.qrKnown = false;
      await tapVisible(tester, find.text('BICF - 1° Piano'));

      expect(find.textContaining('è nel PDF'), findsOneWidget);
      expect(find.text('Apri il PDF con il QR code'), findsOneWidget);
    });

    testWidgets('lists past bookings', (tester) async {
      await openLibraries(tester);
      expect(find.text('Panoramica'), findsNothing);
      expect(find.text('Passate'), findsOneWidget);
      expect(find.text('BICF - 1° Piano'), findsOneWidget);
      expect(find.text('Nessuna prenotazione in programma.'), findsOneWidget);
    });
  });

  group('timetable', () {
    /// Scrolls the page on top until [finder] shows, then taps it.
    Future<void> scrollAndTapIn(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openTimetable(WidgetTester tester) async {
      await tester.tap(find.text('Lezioni').last);
      await tester.pumpAndSettle();
    }

    testWidgets('shows today\'s lessons of the plan courses', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      expect(find.text(formatLongDay(DateTime.now())), findsOneWidget);
      expect(find.text('Algoritmi avanzati'), findsNWidgets(2));
      expect(find.text('Algoritmi avanzati ediz: cognomi m-z'), findsNothing);
      expect(find.text('Annullata'), findsOneWidget);
      expect(find.text('Aula Magna'), findsOneWidget);
      expect(find.text('Settore didattico'), findsWidgets);
      // Not in the plan.
      expect(find.text('Computer vision'), findsNothing);
    });

    testWidgets('changes day and week', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      final now = DateTime.now();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      await tester.ensureVisible(find.text(formatLongDay(now)));
      await tester.pumpAndSettle();
      await tester.fling(
        find.text(formatLongDay(now)),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(tomorrow)), findsOneWidget);
      expect(find.text('Sistemi distribuiti'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Settimana successiva'));
      await tester.pumpAndSettle();
      expect(find.text('Nessuna lezione'), findsOneWidget);

      // "Oggi" is on the side of the arrow that leads back to today.
      final previous = find.bySemanticsLabel('Settimana precedente');
      final next = find.bySemanticsLabel('Settimana successiva');
      double x(Finder finder) => tester.getCenter(finder).dx;
      final middle = (x(previous) + x(next)) / 2;
      expect(x(find.text('Oggi')), inExclusiveRange(x(previous), middle));

      await tester.tap(find.text('Oggi'));
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(now)), findsOneWidget);
      expect(find.text('Oggi'), findsNothing);

      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(x(find.text('Oggi')), inExclusiveRange(middle, x(next)));
    });

    testWidgets('opens a lesson with its details and actions', (tester) async {
      final links = FakeLinkOpener();
      final calendar = FakeCalendarAdder();
      final source = FakeUnimiDataSource(hasSavedSession: true);
      await tester.pumpWidget(app(source, links: links, calendar: calendar));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      // A lesson still to come, whatever the time of the test.
      final lesson = sampleLessons(DateTime.now().add(const Duration(days: 2)))
          .first;
      Navigator.of(tester.element(find.byType(TimetableScreen)))
          .pushNamed('/lesson', arguments: LessonArgs(lesson));
      await tester.pumpAndSettle();

      expect(find.text('Algoritmi avanzati'), findsOneWidget);
      expect(find.text('Aula'), findsOneWidget);
      expect(find.text('Magna'), findsOneWidget);
      expect(find.text('300 posti'), findsOneWidget);
      expect(find.text('Via Celoria, 20, Milano'), findsOneWidget);
      expect(find.text('anna.bianchi@unimi.it'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Portare il portatile'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Portare il portatile'), findsOneWidget);

      await scrollAndTapIn(tester, find.text('Aggiungi al calendario'));
      expect(calendar.events.single.title, 'Algoritmi avanzati');
      expect(calendar.events.single.start, lesson.start);
      expect(calendar.events.single.location, contains('Aula Magna'));

      await scrollAndTapIn(tester, find.text('Settore didattico'));
      expect(links.maps.single, 'Settore didattico, Via Celoria, 20, Milano');

      await scrollAndTapIn(tester, find.text('Bianchi Anna'));
      expect(links.opened.last, startsWith('mailto:anna.bianchi@unimi.it'));
    });

    testWidgets('shows the week day by day', (tester) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      await openTimetable(tester);
      await tester.tap(find.text('Settimana'));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      expect(find.text(formatWeekDay(now, today: now)), findsOneWidget);
      expect(find.text('Annullata'), findsOneWidget);
      expect(find.textContaining('Aula Magna'), findsWidgets);
    });

    testWidgets('without courses, leads to their choice', (tester) async {
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..timetableCourses = const [];
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openTimetable(tester);

      expect(find.text('Il tuo orario'), findsOneWidget);
      expect(find.text('Nessun corso nell\'orario'), findsOneWidget);
      await tester.ensureVisible(find.text('Scegli i corsi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scegli i corsi'));
      await tester.pumpAndSettle();
      expect(find.text('Aggiungi un corso'), findsOneWidget);
    });

    testWidgets('a lesson has the colour of its card and its day in the bar', (
      tester,
    ) async {
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(HomeScreen));
      final lesson = sampleLessons().first;
      final look = CourseLook(
        context,
        tint: context.colors.sky,
        icon: SubjectIcons.algorithms,
      );
      Navigator.of(context)
          .pushNamed('/lesson', arguments: LessonArgs(lesson, look: look));
      await tester.pumpAndSettle();

      final page = tester.widget<SubjectPage>(find.byType(SubjectPage));
      expect(page.tint, same(context.colors.sky));
      expect(page.icon, same(SubjectIcons.algorithms));
      expect(find.text('Lezione'), findsOneWidget);
      final day = find.text(formatLongDay(lesson.start));
      expect(day, findsOneWidget);

      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SubjectPage),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Lezione'), findsNothing);
      expect(find.text('Algoritmi avanzati').hitTestable(), findsOneWidget);
      expect(day.hitTestable(), findsOneWidget);
    });

    for (final dark in [false, true]) {
      for (final scale in [1.0, 1.6, 2.0]) {
        testWidgets('a lesson fits at 320, text $scale, dark $dark', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(320, 568)
            ..devicePixelRatio = 1;
          tester.platformDispatcher
            ..textScaleFactorTestValue = scale
            ..platformBrightnessTestValue = dark
                ? Brightness.dark
                : Brightness.light;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(
            app(FakeUnimiDataSource(hasSavedSession: true)),
          );
          await tester.pumpAndSettle();
          final day = DateTime.now().add(const Duration(days: 2));
          Navigator.of(tester.element(find.byType(HomeScreen))).pushNamed(
            '/lesson',
            arguments: LessonArgs(
              Lesson(
                courseId: 'X',
                courseCode: 'F1X-01',
                courseName:
                    'Progettazione di sistemi operativi distribuiti e '
                    'laboratorio di programmazione concorrente avanzata',
                start: DateTime(day.year, day.month, day.day, 10, 30),
                end: DateTime(day.year, day.month, day.day, 12),
                type: 'Laboratorio',
                teacher: 'Bianchi Anna, Verdi Ugo',
                teacherEmails: const [
                  'anna.bianchi.docente@example.org',
                  'ugo.verdi.docente@example.org',
                ],
                room: 'Laboratorio Sigma del primo piano',
                roomCapacity: 40,
                site: 'Settore didattico',
                siteAddress: 'Via Celoria, 20, Milano',
                path: 'INFORMATICA MAGISTRALE [F1X] - 1 anno',
                notes: const ['Portare il portatile'],
                onlineLinks: const ['https://example.org/live'],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            find.text('F1X-01'),
            200,
            scrollable: find
                .descendant(
                  of: find.byType(SubjectPage),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a cancelled lesson with two teachers and a long room', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final links = FakeLinkOpener();
      await tester.pumpWidget(
        app(FakeUnimiDataSource(hasSavedSession: true), links: links),
      );
      await tester.pumpAndSettle();
      final day = DateTime.now().add(const Duration(days: 2));
      Navigator.of(tester.element(find.byType(HomeScreen))).pushNamed(
        '/lesson',
        arguments: LessonArgs(
          Lesson(
            courseId: 'X',
            courseCode: 'F1X-01',
            courseName: 'ALGORITMI AVANZATI',
            start: DateTime(day.year, day.month, day.day, 10),
            end: DateTime(day.year, day.month, day.day, 12),
            type: 'Lezione',
            teacher: 'Bianchi Anna, Verdi Ugo',
            teacherEmails: const ['a@example.org', 'b@example.org'],
            room: 'Laboratorio Sigma',
            onlineLinks: const ['https://example.org/live'],
            cancelled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Questa lezione è stata annullata.'), findsOneWidget);
      expect(find.text('Aggiungi al calendario'), findsNothing);
      expect(find.text('Laboratorio Sigma'), findsOneWidget);
      expect(find.text('Docenti'), findsOneWidget);
      expect(find.text('Bianchi Anna, Verdi Ugo'), findsOneWidget);
      await tester.tap(find.text('b@example.org'));
      await tester.pumpAndSettle();
      expect(links.opened.last, startsWith('mailto:b@example.org'));
      await tester.tap(find.text('Segui online'));
      await tester.pumpAndSettle();
      expect(links.opened.last, 'https://example.org/live');
    });

    testWidgets('hides a plan course and adds another one', (tester) async {
      final store = FakeTimetableStore();
      await tester.pumpWidget(
        app(FakeUnimiDataSource(hasSavedSession: true), timetable: store),
      );
      await tester.pumpAndSettle();
      await openTimetable(tester);

      await tester.tap(find.text('Corsi'));
      await tester.pumpAndSettle();
      expect(find.text('Dal piano di studi'), findsOneWidget);
      expect(find.text('Senza orario'), findsOneWidget);
      expect(find.text('Crittografia'), findsOneWidget);

      await tester.ensureVisible(find.text('Algoritmi avanzati').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Algoritmi avanzati').first);
      await tester.pumpAndSettle();
      expect(store.selection.hidden, {sampleAlgorithms.id});

      await tester.enterText(find.byType(EditableText), 'vision');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Computer vision'));
      await tester.pumpAndSettle();
      expect(store.selection.extra, [sampleVision]);

      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      expect(find.text('Altri corsi'), findsOneWidget);

      await tester.tap(find.text('Giorno'));
      await tester.pumpAndSettle();
      expect(find.text('Computer vision'), findsOneWidget);
      expect(find.text('Algoritmi avanzati'), findsNothing);
    });

    testWidgets('shows today\'s lessons on Home', (tester) async {
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..allLessons = [wholeDayLesson(DateTime.now())];
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();

      // The title leads to the timetable.
      await scrollHomeTo(tester, find.text('Oggi a lezione'));
      await tester.tap(find.text('Oggi a lezione'));
      await tester.pumpAndSettle();
      expect(find.text(formatLongDay(DateTime.now())), findsOneWidget);
    });
  });

  group('course info', () {
    /// A source whose catalog has the current year, not the one before, and
    /// the one before that, whenever the test runs. The student has still to
    /// pass "Algoritmi avanzati".
    FakeUnimiDataSource courseSource() {
      final current = academicEndYear(DateTime.now());
      final student = StudentData(
        profile: sampleStudent.profile,
        curriculum: sampleStudent.curriculum,
        career: sampleStudent.career,
        transcript: Transcript(
          exams: [sampleStudent.transcript.exams.first],
          weightedAverage: 27,
          totalCfu: 9,
        ),
      );
      return FakeUnimiDataSource(hasSavedSession: true, student: student)
        ..teachingYears = [current, current - 1, current - 2]
        ..teachingCatalog = {
          current: sampleTeachingCatalog[2027]!,
          current - 2: sampleTeachingCatalog[2025]!,
        };
    }

    /// The page's vertical list, not the years scrolling sideways.
    final pageScrollable = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;

    Future<void> scrollAndTapIn(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(finder, 200, scrollable: pageScrollable);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openStudyPlanCourse(WidgetTester tester) async {
      await tester.tap(find.text('Carriera').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libretto'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Algoritmi avanzati').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Algoritmi avanzati').last);
      await tester.pumpAndSettle();
    }

    /// The numbers of the sample course.
    void expectFacts() {
      for (final text in [
        'Crediti',
        '6 CFU',
        'INF/01',
        'Ore',
        '48',
        'Italiano',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    }

    /// Picks [year] from the panel the year of the page opens.
    Future<void> chooseYear(WidgetTester tester, int year) async {
      await tester.tap(find.bySemanticsLabel(RegExp(r'cambia$')).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(academicYearLabel(year)).last);
      await tester.pumpAndSettle();
    }

    Future<void> openTab(WidgetTester tester, String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(SectionTabs).last,
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      // The new content comes in after a frame.
      await tester.pump(AppMotion.stagger);
      await tester.pumpAndSettle();
    }

    ScrollPosition pagePosition(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(SubjectPage),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    SubjectPage subjectPage(WidgetTester tester) =>
        tester.widget(find.byType(SubjectPage));

    /// Opens the course page as a row without a colour does.
    Future<void> openPlain(
      WidgetTester tester, {
      String name = 'ALGORITMI AVANZATI',
      String code = '',
    }) async {
      Navigator.of(tester.element(find.byType(MainShell))).pushNamed(
        '/course-info',
        arguments: CourseInfoArgs(CourseRef(name: name, timetableCode: code)),
      );
      await tester.pumpAndSettle();
    }

    /// The source with only [info] for the current year.
    FakeUnimiDataSource sourceWith(CourseInfo info) {
      final current = academicEndYear(DateTime.now());
      return courseSource()
        ..teachingCatalog = {
          current: [TeachingHit(title: info.title, url: info.url)],
        }
        ..teachingPages = {info.url: info}
        ..teachingsByCode = {(current, 'X-1'): info};
    }

    testWidgets('opens a course page from the study plan', (tester) async {
      final links = FakeLinkOpener();
      final source = courseSource();
      await tester.pumpWidget(app(source, links: links));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.byType(CourseInfoScreen), findsOneWidget);
      expect(source.teachingSearches.single.$2, 'ALGORITMI AVANZATI');
      expect(find.text('Algoritmi avanzati'), findsOneWidget);
      expectFacts();
      // The program of a single edition starts open, the rest closed.
      await openTab(tester, 'Programma');
      await tester.scrollUntilVisible(
        find.text('Algoritmi di approssimazione'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Esame orale.'), findsNothing);
      await scrollAndTapIn(
        tester,
        find.text('Modalità di verifica dell’apprendimento'),
      );
      expect(find.text('Esame orale.'), findsOneWidget);
      await openTab(tester, 'Obiettivi');
      expect(find.text('Obiettivi del corso'), findsOneWidget);
      expect(
        find.text('Saper progettare algoritmi efficienti.'),
        findsOneWidget,
      );

      await openTab(tester, 'Panoramica');
      await scrollAndTapIn(tester, find.text('MyAriel'));
      expect(
        links.opened.last,
        'https://myariel.unimi.it/course/view.php?id=1',
      );
      await scrollAndTapIn(tester, find.text('Gruppo Telegram'));
      expect(links.opened.last, 'https://t.me/+algoritmi');
      // The university lists a MyAriel site: no older Ariel site.
      expect(find.text('Ariel'), findsNothing);
    });

    testWidgets('shows the course in earlier academic years', (tester) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource();
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      await chooseYear(tester, current - 1);
      expect(
        find.text('Non c’è nel ${academicYearLabel(current - 1)}'),
        findsOneWidget,
      );

      expect(find.byType(SectionTabs), findsNothing);

      await chooseYear(tester, current - 2);
      // Neither objectives nor outcomes that year.
      expect(find.text('Obiettivi'), findsNothing);
      await openTab(tester, 'Programma');
      expect(find.text('Grafi e flussi.'), findsOneWidget);
      await openTab(tester, 'Panoramica');
      // No site from the university that year: the one the students know.
      await tester.scrollUntilVisible(
        find.text('Ariel'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Ariel'), findsOneWidget);

      // Back to a year already seen: not downloaded again.
      await chooseYear(tester, current);
      expectFacts();
      expect(source.teachingSearches, hasLength(3));
    });

    testWidgets('offers the latest year that has the course', (tester) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource()
        ..teachingCatalog = {current - 2: sampleTeachingCatalog[2025]!};
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(
        find.text('Non c’è nel ${academicYearLabel(current)}'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.text('Apri il ${academicYearLabel(current - 2)}'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apri il ${academicYearLabel(current - 2)}'));
      await tester.pumpAndSettle();
      expect(
        find.text('Anno ${academicYearLabel(current - 2)}'),
        findsOneWidget,
      );
      await openTab(tester, 'Programma');
      expect(find.text('Grafi e flussi.'), findsOneWidget);
    });

    testWidgets('says when no year has the course, rather than showing '
        'another one', (tester) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource()
        ..teachingCatalog = {
          for (final year in [current, current - 1, current - 2])
            year: const [
              TeachingHit(
                title: 'Algoritmi avanzati per i servizi giuridici',
                url: 'https://www.unimi.it/law',
              ),
            ],
        };
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.text('Corso non trovato'), findsOneWidget);
      expect(source.teachingSearches, hasLength(3));
    });

    testWidgets('without a page, shows the sessions and the teacher', (
      tester,
    ) async {
      final links = FakeLinkOpener();
      final year = DateTime.now().year + 1;
      final source = courseSource()
        ..teachingCatalog = const {}
        ..planExams = [
          PlanExam(
            code: 'F1X01',
            name: 'ALGORITMI AVANZATI',
            sessions: [
              const ExamSession(date: '08/01/2020', president: 'NERI CARLO'),
              ExamSession(
                date: '08/01/$year',
                kind: 'Orale',
                president: 'NERI CARLO',
                canRegister: true,
                closesOn: '02/01/$year',
              ),
            ],
          ),
        ]
        ..teacherPages = const {
          'NERI CARLO': TeacherPage(
            name: 'Neri Carlo',
            url: 'https://www.unimi.it/it/ugov/person/carlo-neri',
          ),
        };
      await tester.pumpWidget(app(source, links: links));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.text('Corso non trovato'), findsOneWidget);
      expect(find.text('08/01/$year · Orale'), findsOneWidget);
      expect(
        find.text('Neri Carlo · Iscrizioni aperte fino al 02/01/$year'),
        findsOneWidget,
      );
      expect(find.textContaining('08/01/2020'), findsNothing);
      expect(source.fetchedPlanExams, ['X0001']);
      expect(find.text('Potrebbe essere'), findsNothing);
      await scrollAndTapIn(tester, find.text('Contatti e corsi su unimi.it'));
      expect(
        links.opened.single,
        'https://www.unimi.it/it/ugov/person/carlo-neri',
      );
    });

    testWidgets('finds the page of the degree course the code is of', (
      tester,
    ) async {
      final current = academicEndYear(DateTime.now());
      TeachingHit hit(String id, String degree) => TeachingHit(
        title: 'Algoritmi avanzati',
        url: 'https://www.unimi.it/$id',
        degreeCourses: [degree],
      );
      final law = hit('law', 'Giurisprudenza (Classe LMG/01)');
      final security = hit('security', 'Sicurezza informatica (Classe LM-66)');
      final source = courseSource()
        ..teachingCatalog = {
          current: [law, security],
        }
        ..teachingPages = {
          for (final h in [law, security])
            h.url: CourseInfo(
              title: h.title,
              url: h.url,
              degreeCourses: h.degreeCourses,
            ),
        }
        ..degreeCourses = const {'X00': 'Sicurezza informatica (Classe LM-66)'};
      final matches = FakeCourseMatchStore();
      final degrees = FakeDegreeCourseStore();
      await tester.pumpWidget(app(source, matches: matches, degrees: degrees));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(
        find.text('Da un altro corso di laurea: Sicurezza informatica'),
        findsOneWidget,
      );
      expect(matches.matches.values.single, security.url);
      expect(degrees.degrees, source.degreeCourses);
      expect(source.degreeCoursesFetches, 1);
    });

    testWidgets('finds it for a passed exam too, by its code in the plan', (
      tester,
    ) async {
      TeachingHit hit(String id, String degree) => TeachingHit(
        title: 'Algoritmi avanzati',
        url: 'https://www.unimi.it/$id',
        degreeCourses: [degree],
      );
      final law = hit('law', 'Giurisprudenza (Classe LMG/01)');
      final security = hit('security', 'Sicurezza informatica (Classe LM-66)');
      final source = FakeUnimiDataSource(hasSavedSession: true)
        ..teachingYears = [2026]
        ..teachingCatalog = {
          2026: [law, security],
        }
        ..teachingPages = {
          security.url: CourseInfo(
            title: security.title,
            url: security.url,
            degreeCourses: security.degreeCourses,
          ),
        }
        ..degreeCourses = const {'X00': 'Sicurezza informatica (Classe LM-66)'};
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carriera').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libretto'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Algoritmi avanzati').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Algoritmi avanzati').last);
      await tester.pumpAndSettle();

      expect(
        find.text('Da un altro corso di laurea: Sicurezza informatica'),
        findsOneWidget,
      );
    });

    testWidgets('without the degree courses, doesn’t remember the page', (
      tester,
    ) async {
      final matches = FakeCourseMatchStore();
      final source = courseSource()..degreeCourses = null;
      await tester.pumpWidget(app(source, matches: matches));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(find.text('Algoritmi avanzati'), findsOneWidget);
      expect(find.textContaining('Da un altro'), findsNothing);
      expect(matches.matches, isEmpty);
    });

    testWidgets('suggests what a course may be called now', (tester) async {
      final current = academicEndYear(DateTime.now());
      final goals = [for (var i = 0; i < 30; i++) 'obiettivo$i'].join(' ');
      const other = 'https://www.unimi.it/altro';
      const renamed = 'https://www.unimi.it/nuovo';
      final old = sampleTeachingCatalog[2025]!.first;
      final source = courseSource()
        ..teachingCatalog = {
          current - 2: [old],
        }
        ..teachingPages = {
          old.url: CourseInfo(
            title: old.title,
            url: old.url,
            objectives: [goals],
            teachers: const [CourseTeacher(name: 'Neri Carlo')],
          ),
          other: const CourseInfo(
            title: 'Altro corso',
            url: other,
            objectives: ['Tutto diverso.'],
          ),
          renamed: CourseInfo(
            title: 'Nuovo nome',
            url: renamed,
            objectives: ['$goals aggiunta'],
          ),
        }
        ..teacherPages = {
          'Neri Carlo': TeacherPage(
            name: 'Neri Carlo',
            url: 'https://www.unimi.it/it/ugov/person/carlo-neri',
            teachings: {
              current: const [
                CourseLink(label: 'Altro corso', url: other),
                CourseLink(label: 'Nuovo nome', url: renamed),
              ],
            },
          ),
        };
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expect(
        find.text('Apri il ${academicYearLabel(current - 2)}'),
        findsOneWidget,
      );
      expect(find.text('Potrebbe essere'), findsOneWidget);
      expect(find.text('Nuovo nome'), findsOneWidget);
      expect(find.text('Altro corso'), findsNothing);
    });

    testWidgets('remembers the page a course was matched to', (tester) async {
      final matches = FakeCourseMatchStore();
      await tester.pumpWidget(app(courseSource(), matches: matches));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);
      expect(matches.matches, hasLength(1));
      final key = matches.matches.keys.single;

      // Another launch of the app: no search.
      await tester.pumpWidget(const SizedBox());
      final second = courseSource();
      await tester.pumpWidget(app(second, matches: matches));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);
      expectFacts();
      expect(second.teachingSearches, isEmpty);

      // A page that is gone is looked for again.
      await tester.pumpWidget(const SizedBox());
      matches.matches[key] = 'https://www.unimi.it/gone';
      final third = courseSource();
      await tester.pumpWidget(app(third, matches: matches));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);
      expectFacts();
      expect(third.teachingSearches, hasLength(1));
      expect(matches.matches[key], isNot('https://www.unimi.it/gone'));
    });

    testWidgets('finds the course through the timetable when the catalog '
        'search has nothing', (tester) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource()
        ..teachingCatalog = const {}
        ..teachingsByCode = {
          (current, 'F1X-01'): sampleTeachingPages.values.first,
        };
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expectFacts();
    });

    testWidgets('works without the StudentiUniMi network', (tester) async {
      final source = courseSource()..studentsCoursesError = StateError('down');
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);

      expectFacts();
      await tester.scrollUntilVisible(
        find.text('Pagina su unimi.it'),
        200,
        scrollable: pageScrollable,
      );
      expect(find.text('Gruppo Telegram'), findsNothing);
    });

    testWidgets('opens the course of a lesson by its timetable code', (
      tester,
    ) async {
      final current = academicEndYear(DateTime.now());
      final source = courseSource()
        ..teachingsByCode = {
          (current, 'F1X-01'): sampleTeachingPages.values.first,
        };
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lezioni').last);
      await tester.pumpAndSettle();

      final lesson = sampleLessons(DateTime.now()).first;
      Navigator.of(tester.element(find.byType(TimetableScreen)))
          .pushNamed('/lesson', arguments: LessonArgs(lesson));
      await tester.pumpAndSettle();
      await scrollAndTapIn(tester, find.text('Informazioni sul corso'));

      expect(find.byType(CourseInfoScreen), findsOneWidget);
      expectFacts();
      expect(source.teachingSearches, isEmpty);
    });

    testWidgets('a lesson gives the page the colour and icon of its card', (
      tester,
    ) async {
      // Two in a row of the same course: the second card changes colour.
      final now = DateTime.now();
      final lesson = sampleLessons(now).first;
      final source = courseSource();
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(MainShell))).push(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => AppScaffold(
            body: SingleChildScrollView(
              child: DayAgenda(lessons: [lesson, lesson]),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cards = find.descendant(
        of: find.byType(DayAgenda),
        matching: find.byType(AppDuotoneGlyph),
      );
      final colors = tester.element(cards.last).colors;
      final glyph = tester.widget<AppDuotoneGlyph>(cards.last);
      final tint = colors.tints.firstWhere(
        (t) => t.foreground == glyph.tint.foreground,
      );
      expect(
        tint,
        isNot(same(courseTint(tester.element(cards.last), lesson.courseCode))),
      );

      await tester.tap(cards.last);
      await tester.pumpAndSettle();
      await scrollAndTapIn(tester, find.text('Informazioni sul corso'));
      expect(subjectPage(tester).tint, same(tint));
      expect(subjectPage(tester).icon, same(glyph.icon));
    });

    testWidgets('a row of the study plan gives its colour and icon', (
      tester,
    ) async {
      await tester.pumpWidget(app(courseSource()));
      await tester.pumpAndSettle();
      await openStudyPlanCourse(tester);
      expect(subjectPage(tester).icon, same(SubjectIcons.algorithms));
    });

    testWidgets('without a coloured card, the page has the default look', (
      tester,
    ) async {
      await tester.pumpWidget(app(courseSource()));
      await tester.pumpAndSettle();
      await openPlain(tester);
      expect(tester.takeException(), isNull);
      expect(subjectPage(tester).icon, same(SubjectIcons.generic));
      expect(
        subjectPage(tester).tint,
        same(
          courseTint(
            tester.element(find.byType(SubjectPage)),
            'ALGORITMI AVANZATI',
          ),
        ),
      );
    });

    testWidgets('the name goes in the bar and a new tab starts from its top', (
      tester,
    ) async {
      final current = academicEndYear(DateTime.now());
      await tester.pumpWidget(app(courseSource()));
      await tester.pumpAndSettle();
      await openPlain(tester);
      final bar = find.descendant(
        of: find.byType(SubjectPage),
        matching: find.byType(PinnedHeaderSliver),
      );
      Finder inBar(String text) =>
          find.descendant(of: bar.first, matching: find.text(text));
      expect(inBar('Corso'), findsOneWidget);

      final page = pagePosition(tester);
      page.jumpTo(page.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(inBar('Corso'), findsNothing);
      expect(inBar('Algoritmi avanzati'), findsOneWidget);
      expect(inBar(academicYearLabel(current)), findsOneWidget);

      await openTab(tester, 'Obiettivi');
      expect(inBar('Algoritmi avanzati'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Obiettivi del corso')).dy,
        moreOrLessEquals(
          tester.getBottomLeft(find.byType(SectionTabs).last).dy +
              AppSpacing.xl,
          epsilon: 1,
        ),
      );

      // The name and the year in the bar are one button. That year has no
      // objectives: the page goes back to the first tab.
      await tester.tap(inBar('Algoritmi avanzati'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(academicYearLabel(current - 2)).last);
      await tester.pumpAndSettle();
      expect(inBar(academicYearLabel(current - 2)), findsOneWidget);
      expect(find.text('Dettagli'), findsOneWidget);
    });

    testWidgets('has labels for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      final year = academicYearLabel(academicEndYear(DateTime.now()));
      await tester.pumpWidget(app(courseSource()));
      await tester.pumpAndSettle();
      await openPlain(tester);
      expect(find.bySemanticsLabel('Indietro'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Anno accademico $year, cambia'),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Panoramica')),
        isSemantics(isButton: true, isSelected: true),
      );
      await openTab(tester, 'Programma');
      expect(
        tester.getSemantics(find.bySemanticsLabel('Programma').last),
        isSemantics(isButton: true, isExpanded: true),
      );

      final page = pagePosition(tester);
      page.jumpTo(page.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(
          'Algoritmi avanzati, Anno accademico $year, cambia',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('several teachers and editions, no links but unimi.it', (
      tester,
    ) async {
      const info = CourseInfo(
        title: 'Analisi',
        url: 'https://www.unimi.it/analisi',
        teachers: [
          CourseTeacher(name: 'Rossi Ada', officeHours: ['lunedì']),
          CourseTeacher(name: 'Verdi Ugo', website: 'https://verdi.example'),
        ],
        editions: [
          CourseEdition(
            name: 'Turno A',
            coordinator: 'Rossi Ada',
            period: 'Primo semestre',
            sections: [
              CourseSection(title: 'Programma A', paragraphs: ['Limiti.']),
            ],
          ),
          CourseEdition(name: 'Turno B'),
        ],
      );
      await tester.pumpWidget(app(sourceWith(info)));
      await tester.pumpAndSettle();
      await openPlain(tester, name: 'ANALISI');

      expect(find.text('Pagina su unimi.it'), findsOneWidget);
      expect(find.text('MyAriel'), findsNothing);
      expect(find.text('Gruppo Telegram'), findsNothing);
      expect(find.text('Docenti'), findsOneWidget);
      expect(find.text('Ricevimento: lunedì'), findsOneWidget);
      expect(find.text('Sito di Verdi Ugo'), findsOneWidget);
      // Nothing to say: no empty rows.
      expect(find.text('Dettagli'), findsNothing);
      expect(find.text('Obiettivi'), findsNothing);

      await openTab(tester, 'Programma');
      expect(
        find.text('Responsabile: Rossi Ada · Primo semestre'),
        findsOneWidget,
      );
      expect(find.text('Limiti.'), findsNothing);
      expect(find.text('Turno B'), findsOneWidget);
      expect(
        find.text('Il programma non è ancora pubblicato.'),
        findsOneWidget,
      );
    });

    testWidgets('keeps the links when unimi.it can\'t be loaded', (
      tester,
    ) async {
      final source = courseSource()..teachingPages = _Unreachable();
      await tester.pumpWidget(app(source));
      await tester.pumpAndSettle();
      await openPlain(tester);
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('Riprova'), findsOneWidget);
      expect(find.byType(SectionTabs), findsNothing);
      expect(find.text('Gruppo Telegram'), findsOneWidget);
      expect(find.text('Pagina su unimi.it'), findsNothing);
    });

    for (final dark in [false, true]) {
      for (final scale in [1.0, 1.6, 2.0]) {
        testWidgets(
          'fits 320 points, text $scale, ${dark ? 'dark' : 'light'}',
          (tester) async {
            tester.view
              ..physicalSize = const Size(320, 640)
              ..devicePixelRatio = 1;
            tester.platformDispatcher
              ..textScaleFactorTestValue = scale
              ..platformBrightnessTestValue = dark
                  ? Brightness.dark
                  : Brightness.light;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            const name =
                'Architettura degli elaboratori sistemi operativi e '
                'fondamenti di programmazione concorrente e distribuita';
            final sample = sampleTeachingPages.values.first;
            await tester.pumpWidget(
              app(
                sourceWith(
                  CourseInfo(
                    title: name,
                    url: sample.url,
                    cfu: sample.cfu,
                    grading: sample.grading,
                    degreeCourses: const [
                      "Informatica (Classe LM-18)-immatricolati nell'a.a. "
                          '2025/26',
                    ],
                    editions: sample.editions,
                    objectives: sample.objectives,
                    teachers: sample.teachers,
                    teachingSites: sample.teachingSites,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            // Other pages are not what this test is about.
            tester.takeException();
            await openPlain(tester, name: name, code: 'X-1');
            expect(tester.takeException(), isNull);
            final title = find.text(name).first;
            expect(
              tester
                  .renderObject<RenderParagraph>(
                    find.descendant(of: title, matching: find.byType(RichText)),
                  )
                  .didExceedMaxLines,
              isFalse,
            );

            // The name may push the tabs below the screen.
            final page = pagePosition(tester);
            page.jumpTo(page.maxScrollExtent);
            await tester.pumpAndSettle();
            expect(find.byType(SectionTabs), findsOneWidget);
            expect(tester.takeException(), isNull);
            for (final tab in ['Programma', 'Obiettivi']) {
              await openTab(tester, tab);
              expect(tester.takeException(), isNull);
            }
            await tester.tap(find.bySemanticsLabel(RegExp(r'cambia$')).first);
            await tester.pumpAndSettle();
            expect(find.byIcon(AppIcons.check), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}

/// Teaching pages that fail to load.
class _Unreachable extends MapBase<String, CourseInfo> {
  @override
  CourseInfo? operator [](Object? key) => throw StateError('offline');
  @override
  void operator []=(String key, CourseInfo value) {}
  @override
  Iterable<String> get keys => const [];
  @override
  void clear() {}
  @override
  CourseInfo? remove(Object? key) => null;
}
