import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/main.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_alerts_store.dart';
import 'package:open_statale/services/exam_notifier.dart';
import 'package:open_statale/services/timetable_store.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

import '../fakes/fake_credential_store.dart';
import '../fakes/fake_exam_alerts_store.dart';
import '../fakes/fake_exam_notifier.dart';
import '../fakes/fake_timetable_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../fakes/fake_unimi_web_opener.dart';

void main() {
  late FakeUnimiDataSource source;
  late ProviderContainer container;
  late FakeCredentialStore credentials;
  late FakeTimetableStore timetable;
  late FakeExamAlertsStore alerts;
  late FakeExamNotifier notifier;

  const remembered = (
    username: FakeUnimiDataSource.validUsername,
    password: FakeUnimiDataSource.validPassword,
  );

  ProviderContainer createContainer({
    bool hasSavedSession = false,
    Credentials? saved,
  }) {
    source = FakeUnimiDataSource(hasSavedSession: hasSavedSession);
    credentials = FakeCredentialStore(saved);
    timetable = FakeTimetableStore(lessons: <Lesson>[]);
    alerts = FakeExamAlertsStore();
    notifier = FakeExamNotifier();
    final c = ProviderContainer(
      retry: noRetry,
      overrides: [
        unimiDataSourceProvider.overrideWithValue(source),
        credentialStoreProvider.overrideWithValue(credentials),
        timetableStoreProvider.overrideWithValue(timetable),
        examAlertsStoreProvider.overrideWithValue(alerts),
        examNotifierProvider.overrideWithValue(notifier),
        unimiWebOpenerProvider.overrideWithValue(FakeUnimiWebOpener()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  AuthController auth() => container.read(authControllerProvider.notifier);

  test('starts logged out without a saved session', () async {
    container = createContainer();
    expect(
      await container.read(authControllerProvider.future),
      AuthStatus.loggedOut,
    );
  });

  test('restores a saved session and loads the student data', () async {
    container = createContainer(hasSavedSession: true);
    expect(
      await container.read(authControllerProvider.future),
      AuthStatus.loggedIn,
    );
    final student = await container.read(studentControllerProvider.future);
    expect(student.profile.name, 'Mario Rossi');
  });

  test('logs in with valid credentials', () async {
    container = createContainer();
    await container.read(authControllerProvider.future);

    await auth().login(
      FakeUnimiDataSource.validUsername,
      FakeUnimiDataSource.validPassword,
    );

    expect(container.read(authControllerProvider).value, AuthStatus.loggedIn);
    expect(
      (await container.read(studentControllerProvider.future)).curriculum,
      hasLength(2),
    );
  });

  test('wrong credentials give an error but stay logged out', () async {
    container = createContainer();
    await container.read(authControllerProvider.future);

    await auth().login(FakeUnimiDataSource.validUsername, 'wrong');

    final state = container.read(authControllerProvider);
    expect(state.error, isA<InvalidCredentialsException>());
    expect(state.value, AuthStatus.loggedOut);
  });

  test('an expired session logs the user out', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);
    source.sessionExpired = true;

    // Like the UI: someone watches the student data while it loads.
    final student = container.listen(studentControllerProvider, (_, __) {});
    await pumpEventQueue();

    expect(container.read(authControllerProvider).value, AuthStatus.loggedOut);
    expect(student.read().error, isA<SessionExpiredException>());
    expect(source.fetchCount, 1); // no retry loop after logging out
  });

  group('Resta connesso', () {
    test('keeps the credentials only when asked', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);

      await auth().login(
        remembered.username,
        remembered.password,
        remember: true,
      );
      expect(credentials.saved, remembered);

      await auth().login(remembered.username, remembered.password);
      expect(credentials.saved, isNull);
    });

    test('logs in by itself when the saved session is gone', () async {
      container = createContainer(saved: remembered);
      expect(
        await container.read(authControllerProvider.future),
        AuthStatus.loggedIn,
      );
      expect(source.loginCount, 1);
    });

    test('renews an expired session and loads the data anyway', () async {
      container = createContainer(hasSavedSession: true, saved: remembered);
      await container.read(authControllerProvider.future);
      source.sessionExpired = true;

      final student = await container.read(studentControllerProvider.future);

      expect(student.profile.name, 'Mario Rossi');
      expect(source.loginCount, 1);
      expect(container.read(authControllerProvider).value, AuthStatus.loggedIn);
    });

    test('forgets rejected credentials and tries only once', () async {
      container = createContainer(
        hasSavedSession: true,
        saved: (username: remembered.username, password: 'changed'),
      );
      await container.read(authControllerProvider.future);
      source.sessionExpired = true;

      container.listen(studentControllerProvider, (_, __) {});
      await pumpEventQueue();

      expect(source.loginCount, 1);
      expect(credentials.saved, isNull);
      expect(
        container.read(authControllerProvider).value,
        AuthStatus.loggedOut,
      );
    });

    test('gives up the credentials after any refusal by CAS', () async {
      container = createContainer(saved: remembered);
      source.loginError = const UnexpectedLoginException();

      expect(
        await container.read(authControllerProvider.future),
        AuthStatus.loggedOut,
      );
      expect(credentials.saved, isNull);
      expect(await auth().renewSession(), isFalse);
      expect(source.loginCount, 1);
    });

    test('without network keeps the credentials and the session', () async {
      container = createContainer(hasSavedSession: true, saved: remembered);
      await container.read(authControllerProvider.future);
      source
        ..sessionExpired = true
        ..loginError = StateError('offline');

      final student = container.listen(studentControllerProvider, (_, __) {});
      await pumpEventQueue();

      expect(student.read().error, isA<StateError>());
      expect(credentials.saved, remembered);
      expect(container.read(authControllerProvider).value, AuthStatus.loggedIn);
    });

    test('logs in even if the credentials cannot be kept', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);
      credentials.broken = true;

      await auth().login(
        remembered.username,
        remembered.password,
        remember: true,
      );

      expect(container.read(authControllerProvider).value, AuthStatus.loggedIn);
      expect(auth().credentialsNotSaved, isTrue);
    });

    test('logout forgets the credentials', () async {
      container = createContainer(hasSavedSession: true, saved: remembered);
      await container.read(authControllerProvider.future);

      await auth().logout();

      expect(credentials.saved, isNull);
    });
  });

  test('the saved lessons are deleted by a logout and a new login', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);
    await auth().logout();
    expect(timetable.lessons, isNull);

    timetable.lessons = [];
    await auth().login(remembered.username, 'wrong');
    expect(timetable.lessons, isNotNull);
    await auth().login(remembered.username, remembered.password);
    expect(timetable.lessons, isNull);
  });

  group('the exam alerts', () {
    const alert = (code: 'F1X01', date: '29/03/2099');
    const past = (code: 'F1X09', date: '10/01/2020');
    const detail = (
      name: 'RETI',
      opensOn: '01/03/2099',
      closesOn: '20/03/2099',
      outsidePlan: false,
    );

    test('stay when who set them logs in again', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);
      alerts
        ..saved = {alert: unknownAlertDetail}
        ..owner = remembered.username;
      await auth().login(remembered.username, remembered.password);
      expect(await container.read(examAlertsProvider.future), {
        alert: unknownAlertDetail,
      });
    });

    test('are not shown to another student', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);
      alerts
        ..saved = {alert: unknownAlertDetail}
        ..owner = 'someone.else@studenti.unimi.it';
      await auth().login(remembered.username, remembered.password);
      expect(await container.read(examAlertsProvider.future), isEmpty);
    });

    test('of past sessions go when another changes', () async {
      container = createContainer(hasSavedSession: true);
      alerts.saved = {past: unknownAlertDetail};
      await container.read(examAlertsProvider.future);
      await container.read(examAlertsProvider.notifier).add(alert, detail);
      expect(alerts.saved, {alert: detail});
    });

    test('learn the days of their sessions, and keep them', () async {
      container = createContainer(hasSavedSession: true);
      alerts.saved = {alert: unknownAlertDetail};
      final notifier = container.read(examAlertsProvider.notifier);
      PlanExam exam(ExamSession session) =>
          PlanExam(code: alert.code, name: 'RETI', sessions: [session]);
      await notifier.learn([
        exam(
          ExamSession(
            date: alert.date,
            opensOn: '01/03/2099',
            closesOn: '20/03/2099',
          ),
        ),
        const PlanExam(
          code: 'OTHER',
          name: 'ALTRO',
          sessions: [ExamSession(date: '29/03/2099')],
        ),
      ]);
      expect(alerts.saved, {alert: detail});
      await notifier.learn([exam(ExamSession(date: alert.date))]);
      expect(alerts.saved, {alert: detail});
      // Moved by the university.
      await notifier.learn([
        exam(ExamSession(date: alert.date, closesOn: '22/03/2099')),
      ]);
      expect(alerts.saved[alert]!.closesOn, '22/03/2099');
      expect(alerts.saved[alert]!.opensOn, '01/03/2099');
    });

    test('of another student take their notifications away', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);
      alerts
        ..saved = {alert: detail}
        ..owner = remembered.username;
      await auth().login(remembered.username, remembered.password);
      expect(notifier.clearCount, 0);
      await auth().logout();
      expect(notifier.clearCount, 1);

      alerts
        ..saved = {alert: detail}
        ..owner = 'someone.else@studenti.unimi.it';
      await auth().login(remembered.username, remembered.password);
      expect(notifier.clearCount, 2);
    });

    test('stay with their notifications when the session expires', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      alerts.saved = {alert: detail};
      auth().sessionExpired();
      expect(notifier.clearCount, 0);
      expect(alerts.saved, isNotEmpty);
    });
  });

  test('refresh downloads the data again', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);
    container.listen(studentControllerProvider, (_, __) {});
    await container.read(studentControllerProvider.future);

    await container.read(studentControllerProvider.notifier).refresh();

    expect(source.fetchCount, 2);
  });

  test('logout clears the session', () async {
    container = createContainer(hasSavedSession: true);
    await container.read(authControllerProvider.future);

    await auth().logout();

    expect(container.read(authControllerProvider).value, AuthStatus.loggedOut);
    expect(source.hasSavedSession, isFalse);
  });

  group('problem reports', () {
    test('a login keeps the name of the address, not its domain', () async {
      container = createContainer();
      await container.read(authControllerProvider.future);
      DiagnosticsLog.shared.forget();

      await auth().login(remembered.username, remembered.password);

      final personal = DiagnosticsLog.shared.personal;
      expect(personal, containsAll(['mario.rossi', 'mario', 'rossi']));
      expect(personal, isNot(contains('unimi')));
      expect(personal, isNot(contains('studenti')));
    });

    test('a logout forgets what was noted, also without a name', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      final error = StateError('of the student before');
      DiagnosticsLog.shared.record(
        DiagnosticKind.parse,
        where: 'parseStudentData',
        error: error,
      );

      await auth().logout();

      expect(DiagnosticsLog.shared.events, isEmpty);
      expect(DiagnosticsLog.shared.personal, isEmpty);
      // An error still on screen doesn't bring its event back.
      expect(DiagnosticsLog.shared.eventFor(error), isNull);
    });

    test('the data of the student name the user of the address', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      final student = await container.read(studentControllerProvider.future);
      final user = student.profile.email.split('@').first;

      expect(personalStrings(student.profile), contains(user));
      expect(personalStrings(student.profile), isNot(contains('unimi')));
    });

    test('a restored session knows the name of the saved address', () async {
      DiagnosticsLog.shared.forget();
      container = createContainer(hasSavedSession: true, saved: remembered);

      await container.read(authControllerProvider.future);

      expect(DiagnosticsLog.shared.personal, contains('rossi'));
    });

    test('an expired session forgets what was noted', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      DiagnosticsLog.shared.record(
        DiagnosticKind.provider,
        where: 'p',
        error: StateError('of this student'),
      );

      auth().sessionExpired();

      expect(DiagnosticsLog.shared.events, isEmpty);
    });

    test('a renewal of the session keeps what was noted', () async {
      container = createContainer(saved: remembered);
      DiagnosticsLog.shared.forget();
      DiagnosticsLog.shared.record(
        DiagnosticKind.provider,
        where: 'p',
        error: StateError('before the renewal'),
      );

      await container.read(authControllerProvider.future);

      expect(DiagnosticsLog.shared.events, hasLength(1));
      expect(DiagnosticsLog.shared.personal, contains('rossi'));
    });
  });

  group('libraries', () {
    test('a booking refreshes the list of bookings', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      container.listen(libraryReservationsProvider, (_, __) {});
      expect(
        await container.read(libraryReservationsProvider.future),
        hasLength(1),
      );

      final room = sampleLibraryCatalog.libraries.first.rooms.first;
      final day = DateTime(2027, 1, 11);
      final slot = (await source.fetchLibrarySlots(
        room,
        day,
        room.durations.first,
      )).first;
      await container
          .read(libraryActionsProvider.notifier)
          .book(slot, recaptchaToken: 'token');

      final bookings = await container.read(libraryReservationsProvider.future);
      expect(bookings, hasLength(2));
      expect(source.recaptchaTokens, ['token']);

      await container
          .read(libraryActionsProvider.notifier)
          .cancel(bookings.first);
      expect(
        await container.read(libraryReservationsProvider.future),
        hasLength(1),
      );
    });

    test('an expired session while loading bookings logs out', () async {
      container = createContainer(hasSavedSession: true);
      await container.read(authControllerProvider.future);
      source.sessionExpired = true;

      final bookings = container.listen(
        libraryReservationsProvider,
        (_, __) {},
      );
      await pumpEventQueue();

      expect(
        container.read(authControllerProvider).value,
        AuthStatus.loggedOut,
      );
      expect(bookings.read().error, isA<SessionExpiredException>());
    });
  });
}
