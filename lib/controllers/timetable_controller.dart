import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/degree_courses_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/course_matching.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/timetable_store.dart';

part 'timetable_controller.g.dart';

/// How long the catalog of courses kept on the device is used before
/// downloading it again: it is a few MB and changes rarely.
const catalogMaxAge = Duration(days: 7);

/// Every teaching with a timetable this academic year, from the device when
/// it was downloaded less than [catalogMaxAge] ago.
@Riverpod(keepAlive: true)
class TimetableCatalog extends _$TimetableCatalog {
  @override
  Future<List<TimetableCourse>> build() async {
    final store = ref.read(timetableStoreProvider);
    final saved = await store.loadCatalog();
    if (saved != null &&
        saved.courses.isNotEmpty &&
        DateTime.now().difference(saved.savedAt) < catalogMaxAge) {
      return saved.courses;
    }
    try {
      return await _download();
    } catch (_) {
      // Offline: an old catalog is better than none.
      if (saved != null && saved.courses.isNotEmpty) return saved.courses;
      rethrow;
    }
  }

  Future<List<TimetableCourse>> _download() async {
    final courses = await loadFromSource(
      ref,
      (source) => source.fetchTimetableCourses(),
    );
    await ref.read(timetableStoreProvider).saveCatalog(courses);
    return courses;
  }

  /// Downloads the catalog again.
  Future<void> reload() async {
    state = await AsyncValue.guard(_download);
  }
}

/// The exams of the study plan not passed yet, matched to their courses.
@riverpod
Future<PlanTimetable> planTimetable(Ref ref) async {
  final exams = await ref.watch(degreeExamsProvider.future);
  final catalog = await ref.watch(timetableCatalogProvider.future);
  final codes = degreeCodesToMatch(exams.plan, catalog);
  if (codes.isEmpty) return matchPlanCourses(exams.plan, catalog);
  try {
    final student = await ref.watch(studentControllerProvider.future);
    return matchPlanCourses(
      exams.plan,
      catalog,
      degrees: await degreeCoursesFor(ref, codes),
      degree: student.profile.degree,
    );
  } on SessionExpiredException {
    rethrow;
  } catch (_) {
    // Courses of other degree courses too are better than no timetable.
    return matchPlanCourses(exams.plan, catalog);
  }
}

/// The courses the student added to or hid from the timetable. They stay on
/// the device after a logout, each student's apart: another one who logs in
/// has their own.
@Riverpod(keepAlive: true)
class TimetableCourses extends _$TimetableCourses {
  /// The matriculation number the selection is kept under.
  String _student = '';

  @override
  Future<TimetableSelection> build() async {
    // Again at every login: it may be another student.
    await ref.watch(authControllerProvider.future);
    final store = ref.read(timetableStoreProvider);
    // Kept until the logout: unimia is only needed the first time.
    final student = await store.loadStudent() ?? await _askStudent(store);
    _student = student;
    return store.loadSelection(student);
  }

  Future<String> _askStudent(TimetableStore store) async {
    final student = await ref.watch(
      studentControllerProvider.selectAsync((s) => s.profile.serialNumber),
    );
    // Without a number it can't be told whose they are.
    if (student.isEmpty) throw StateError('No matriculation number');
    // Not after a logout, which has just forgotten it.
    if (ref.mounted) await store.saveStudent(student);
    return student;
  }

  Future<void> add(TimetableCourse course) => _update(
    (s) => s.extra.contains(course)
        ? s
        : TimetableSelection(extra: [...s.extra, course], hidden: s.hidden),
  );

  Future<void> remove(TimetableCourse course) => _update(
    (s) => TimetableSelection(
      extra: [...s.extra.where((c) => c != course)],
      hidden: s.hidden,
    ),
  );

  /// Shows or hides a course of the study plan.
  Future<void> setVisible(TimetableCourse course, bool visible) => _update(
    (s) => TimetableSelection(
      extra: s.extra,
      hidden: visible
          ? ({...s.hidden}..remove(course.id))
          : {...s.hidden, course.id},
    ),
  );

  Future<void> _update(
    TimetableSelection Function(TimetableSelection current) change,
  ) async {
    // Not state.value: while loading it is still the previous student's.
    final next = change(await future);
    state = AsyncData(next);
    await ref.read(timetableStoreProvider).saveSelection(_student, next);
  }
}

/// The selection once loaded, null until then: the value kept while loading
/// or after an error may be of the student who was logged in before.
TimetableSelection? loadedSelection(AsyncValue<TimetableSelection> value) =>
    value.isLoading || value.hasError ? null : value.value;

/// The lessons of the courses shown in the timetable, by start. When they
/// can't be downloaded, the last ones downloaded.
@riverpod
Future<List<Lesson>> lessons(Ref ref) async {
  final store = ref.read(timetableStoreProvider);
  try {
    final plan = await ref.watch(planTimetableProvider.future);
    final selection = await ref.watch(timetableCoursesProvider.future);
    final ids = selection.visibleIds(plan);
    final lessons = [
      if (ids.isNotEmpty)
        ...await loadFromSource(ref, (source) => source.fetchLessons(ids)),
    ]..sort((a, b) => a.start.compareTo(b.start));
    // Not after a logout, which has just deleted them.
    if (ref.mounted) await store.saveLessons(lessons);
    return lessons;
  } on SessionExpiredException {
    rethrow;
  } catch (_) {
    final saved = await store.loadLessons();
    if (saved == null) rethrow;
    return saved;
  }
}

/// The last lessons downloaded, at once: what to expect while [lessons]
/// loads. Empty if there are none.
@riverpod
Future<List<Lesson>> savedLessons(Ref ref) async =>
    await ref.read(timetableStoreProvider).loadLessons() ?? const [];

/// Loads the lessons again and what they are worked out from. The catalog is
/// downloaded again only if it failed: it is large and changes rarely.
void reloadTimetable(WidgetRef ref) {
  if (ref.read(timetableCatalogProvider).hasError) {
    ref.invalidate(timetableCatalogProvider);
  }
  // It failed for want of the matriculation number, which unimia gives.
  if (ref.read(timetableCoursesProvider).hasError) {
    ref
      ..invalidate(studentControllerProvider)
      ..invalidate(timetableCoursesProvider);
  }
  ref
    ..invalidate(degreeExamsProvider)
    ..invalidate(planTimetableProvider)
    ..invalidate(lessonsProvider);
}

/// The lessons of [day], by start.
List<Lesson> lessonsOn(List<Lesson> lessons, DateTime day) => [
  for (final l in lessons)
    if (l.isOn(day)) l,
];

/// The Monday of the week of [day], at midnight.
DateTime weekStart(DateTime day) {
  // By calendar fields, not by 24-hour days: safe across DST changes.
  return DateTime(day.year, day.month, day.day - (day.weekday - 1));
}
