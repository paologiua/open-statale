import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/main.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/degree_course_store.dart';
import 'package:open_statale/services/exam_alerts_store.dart';
import 'package:open_statale/services/exam_notifier.dart';
import 'package:open_statale/services/timetable_store.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

import '../fakes/fake_credential_store.dart';
import '../fakes/fake_degree_course_store.dart';
import '../fakes/fake_exam_alerts_store.dart';
import '../fakes/fake_exam_notifier.dart';
import '../fakes/fake_timetable_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../fakes/fake_unimi_web_opener.dart';

void main() {
  late FakeUnimiDataSource source;
  late FakeTimetableStore store;
  late FakeDegreeCourseStore degrees;

  ProviderContainer createContainer() {
    final c = ProviderContainer(
      retry: noRetry,
      overrides: [
        unimiDataSourceProvider.overrideWithValue(source),
        timetableStoreProvider.overrideWithValue(store),
        examAlertsStoreProvider.overrideWithValue(FakeExamAlertsStore()),
        examNotifierProvider.overrideWithValue(FakeExamNotifier()),
        credentialStoreProvider.overrideWithValue(FakeCredentialStore()),
        unimiWebOpenerProvider.overrideWithValue(FakeUnimiWebOpener()),
        degreeCourseStoreProvider.overrideWithValue(degrees),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    source = FakeUnimiDataSource(hasSavedSession: true);
    store = FakeTimetableStore();
    degrees = FakeDegreeCourseStore();
  });

  test('matches the plan exams to their courses', () async {
    final plan = await createContainer().read(planTimetableProvider.future);
    expect(plan.courses, [
      sampleAlgorithms,
      sampleAlgorithmsSecondEdition,
      sampleDistributed,
    ]);
    expect(plan.unmatched.map((e) => e.name), ['CRITTOGRAFIA']);
  });

  group('with a course of the same name in another degree course', () {
    const bachelor = TimetableCourse(
      id: 'F1X-1',
      code: 'F1X-1',
      name: 'ALGORITMI AVANZATI',
    );
    const master = TimetableCourse(
      id: 'F94-2',
      code: 'F94-2',
      name: 'ALGORITMI AVANZATI',
    );

    setUp(() {
      source
        ..timetableCourses = const [bachelor, master]
        ..planExams = const [
          PlanExam(code: 'F9401', name: 'ALGORITMI AVANZATI'),
        ]
        ..degreeCourses = const {
          'F1X': 'Informatica (Classe L-31)',
          'F94': 'Informatica (Classe LM-18)',
        };
    });

    test('keeps the one of the exam, reading the degrees once', () async {
      final plan = await createContainer().read(planTimetableProvider.future);
      expect(plan.courses, [master]);

      await createContainer().read(planTimetableProvider.future);
      expect(source.degreeCoursesFetches, 1);
    });

    test('keeps both if the degree courses can’t be read', () async {
      source.degreeCourses = null;
      final plan = await createContainer().read(planTimetableProvider.future);
      expect(plan.courses, [bachelor, master]);
    });
  });

  test('loads the lessons of the visible courses in one request', () async {
    final lessons = await createContainer().read(lessonsProvider.future);
    expect(source.fetchedLessons, [
      [
        sampleAlgorithms.id,
        sampleAlgorithmsSecondEdition.id,
        sampleDistributed.id,
      ],
    ]);
    expect(lessons.map((l) => l.courseId), isNot(contains(sampleVision.id)));
    expect(
      lessons.map((l) => l.start),
      orderedEquals([...lessons.map((l) => l.start)]..sort()),
    );
    expect(store.lessons, lessons);
  });

  test('hides plan courses and adds others', () async {
    final container = createContainer();
    final courses = container.read(timetableCoursesProvider.notifier);
    await container.read(timetableCoursesProvider.future);

    await courses.setVisible(sampleAlgorithmsSecondEdition, false);
    await courses.add(sampleVision);
    final lessons = await container.read(lessonsProvider.future);

    expect(lessons.map((l) => l.courseId).toSet(), {
      sampleAlgorithms.id,
      sampleDistributed.id,
      sampleVision.id,
    });
    expect(store.selection.hidden, {sampleAlgorithmsSecondEdition.id});
    expect(store.selection.extra, [sampleVision]);

    await courses.setVisible(sampleAlgorithmsSecondEdition, true);
    await courses.remove(sampleVision);
    expect(store.selection.hidden, isEmpty);
    expect(store.selection.extra, isEmpty);
  });

  test('each student has their own courses', () async {
    StudentData student(String number) => StudentData(
      profile: ProfileData.fromMap({'serialNumber': number}),
      curriculum: sampleStudent.curriculum,
      career: sampleStudent.career,
    );
    final container = createContainer();
    final auth = container.read(authControllerProvider.notifier);
    Future<void> logInAs(String number) async {
      await auth.logout();
      source.student = student(number);
      await auth.login(
        FakeUnimiDataSource.validUsername,
        FakeUnimiDataSource.validPassword,
      );
    }

    Future<List<TimetableCourse>> extra() async =>
        (await container.read(timetableCoursesProvider.future)).extra;

    await logInAs('1');
    await container.read(timetableCoursesProvider.notifier).add(sampleVision);
    expect(await extra(), [sampleVision]);

    await logInAs('2');
    // Changed before the choices of the second student are loaded.
    await container
        .read(timetableCoursesProvider.notifier)
        .setVisible(sampleAlgorithms, false);
    expect(await extra(), isEmpty);
    expect(store.selections['1']?.extra, [sampleVision]);
    expect(store.selections['1']?.hidden, isEmpty);
    expect(store.selections['2']?.hidden, {sampleAlgorithms.id});

    await logInAs('1');
    expect(await extra(), [sampleVision]);
  });

  test('the choices do not need unimia once the student is known', () async {
    final container = createContainer()
      ..listen(timetableCoursesProvider, (_, _) {});
    final courses = container.read(timetableCoursesProvider.notifier);
    await courses.add(sampleVision);

    source.studentError = StateError('down');
    await expectLater(
      container.read(studentControllerProvider.notifier).refresh(),
      throwsA(anything),
    );
    await pumpEventQueue();
    await courses.setVisible(sampleAlgorithms, false);
    expect(store.selection.extra, [sampleVision]);
    expect(store.selection.hidden, {sampleAlgorithms.id});

    // The app opened again.
    final again = await createContainer().read(timetableCoursesProvider.future);
    expect(again.extra, [sampleVision]);
  });

  test('a page without the matriculation number changes nothing', () async {
    final student = source.student;
    source.student = StudentData(
      profile: ProfileData.fromMap({}),
      curriculum: student.curriculum,
      career: student.career,
    );
    store.selections['123456'] = const TimetableSelection(
      extra: [sampleVision],
    );
    await expectLater(
      createContainer().read(timetableCoursesProvider.future),
      throwsA(anything),
    );
    store.student = '123456';
    final known = await createContainer().read(timetableCoursesProvider.future);
    expect(known.extra, [sampleVision]);
  });

  test('uses the saved catalog while it is recent', () async {
    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    final catalog = await createContainer().read(
      timetableCatalogProvider.future,
    );
    expect(catalog, [sampleVision]);
    expect(source.catalogFetchCount, 0);
  });

  test('downloads an old catalog again, keeps it when offline', () async {
    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(catalogMaxAge * 2),
    );
    expect(
      await createContainer().read(timetableCatalogProvider.future),
      sampleTimetableCourses,
    );

    store.catalog = (
      courses: const [sampleVision],
      savedAt: DateTime.now().subtract(catalogMaxAge * 2),
    );
    source.timetableOffline = true;
    expect(await createContainer().read(timetableCatalogProvider.future), [
      sampleVision,
    ]);
  });

  test('shows the last lessons when offline', () async {
    final saved = [sampleLessons().first];
    store
      ..lessons = saved
      ..catalog = (courses: sampleTimetableCourses, savedAt: DateTime.now());
    source.timetableOffline = true;
    expect(await createContainer().read(lessonsProvider.future), saved);
  });

  test('finds the lessons of a day and the Monday of its week', () {
    final today = DateTime(2026, 12, 18);
    final lessons = sampleLessons(today);
    expect(lessonsOn(lessons, today), hasLength(4));
    expect(
      lessonsOn(lessons, DateTime(2026, 12, 19)).single.courseId,
      sampleDistributed.id,
    );
    expect(weekStart(today), DateTime(2026, 12, 14));
    expect(weekStart(DateTime(2026, 12, 14, 9)), DateTime(2026, 12, 14));
    // Across the end of daylight saving time (25 Oct 2026).
    expect(weekStart(DateTime(2026, 10, 27)), DateTime(2026, 10, 26));
    expect(weekStart(DateTime(2026, 10, 25)), DateTime(2026, 10, 19));
  });

  test('keeps the selection empty by default', () async {
    final selection = await createContainer().read(
      timetableCoursesProvider.future,
    );
    expect(selection.extra, isEmpty);
    expect(selection.hidden, isEmpty);
    expect(
      const TimetableSelection().visibleIds(const PlanTimetable()),
      isEmpty,
    );
  });
}
