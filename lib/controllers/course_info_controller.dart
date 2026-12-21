import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/degree_courses_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/course_matching.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/course_match_store.dart';

part 'course_info_controller.g.dart';

/// The academic years of the teaching catalog, by their last year, most
/// recent first. Kept once downloaded.
@riverpod
Future<List<int>> teachingYears(Ref ref) async {
  final years = await loadFromSource(ref, (s) => s.fetchTeachingYears());
  ref.keepAlive();
  return years;
}

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it for sure. Kept once downloaded: only
/// the years the student opens are asked for. The page found is remembered
/// on the device, so the next time it is opened without searching.
@riverpod
Future<CourseInfo?> courseInfo(Ref ref, CourseRef course, int endYear) async {
  final student = await _student(ref);
  final profile = student?.profile;
  final known = course.withPlanCode(student?.curriculum ?? const []);
  final store = ref.read(courseMatchStoreProvider);
  // Without the profile the match may be of another cohort: not remembered.
  final key = profile == null ? null : _matchKey(known, endYear, profile);

  final info = await loadFromSource(ref, (source) async {
    final saved = key == null ? null : await store.load(key);
    if (saved != null) {
      try {
        return await source.fetchTeaching(saved);
      } on StateError {
        // The page is gone: look for the course again.
        await store.remove(key!);
      }
    }
    final (:found, :sure) = await _findTeaching(
      ref,
      source,
      known,
      endYear,
      profile,
    );
    if (found != null && sure && key != null) await store.save(key, found.url);
    return found;
  });
  ref.keepAlive();
  return info;
}

/// Looks for [course] on the university site: by its timetable code, then
/// by name in the catalog, then by the code of the timetable course that
/// matches its name and teacher. Not [sure] when the degree course it belongs
/// to couldn't be looked up: with it, another page might be found.
Future<({CourseInfo? found, bool sure})> _findTeaching(
  Ref ref,
  UnimiDataSource source,
  CourseRef course,
  int endYear,
  ProfileData? profile,
) async {
  final current = academicEndYear(DateTime.now());
  // Timetable codes name the teaching exactly, but only from the year the
  // timetable is of.
  if (course.timetableCode.isNotEmpty && endYear >= current) {
    final found = await source.fetchTeachingByCode(
      endYear,
      course.timetableCode,
    );
    if (found != null) return (found: found, sure: true);
  }

  final (:owner, :sure) = await _owningDegree(ref, course, profile);
  final teachers = _teachers(ref, course);
  final hit = pickTeaching(
    await source.searchTeachings(endYear, teachingQuery(course.name)),
    course.name,
    degree: profile?.degree ?? '',
    owner: owner,
    enrolledIn: profile == null ? null : enrolmentYear(profile.year, current),
    teachers: teachers,
  );
  if (hit != null) {
    return (found: await source.fetchTeaching(hit.url), sure: sure);
  }

  if (course.timetableCode.isNotEmpty || endYear != current) {
    return (found: null, sure: sure);
  }
  final code = findTimetableCode(
    await _timetableCatalog(ref),
    course.name,
    teachers: teachers,
  );
  return (
    found: code == null
        ? null
        : await source.fetchTeachingByCode(endYear, code),
    sure: sure,
  );
}

/// The degree course the code of [course] belongs to, as "Informatica
/// (Classe LM-18)", "" if its code doesn't say. Not [sure] if the list of
/// the degree courses can't be read. The list is asked for only for codes of
/// other degree courses than the student's, and again only for codes the
/// one on the device doesn't have.
Future<({String owner, bool sure})> _owningDegree(
  Ref ref,
  CourseRef course,
  ProfileData? profile,
) async {
  final code = owningDegreeCode(
    course.code.isEmpty ? course.timetableCode : course.code,
  );
  if (code.isEmpty) return (owner: '', sure: true);
  final degree = profile?.degree ?? '';
  if (code == degreeCode(degree)) return (owner: degree, sure: true);

  try {
    final degrees = await degreeCoursesFor(ref, {code});
    return (owner: degrees[code] ?? '', sure: true);
  } catch (_) {
    return (owner: '', sure: false);
  }
}

/// The name of the degree course [course] comes from, when it isn't the
/// student's. Null unless both its code and its page in the year ending
/// [endYear] say so.
@riverpod
Future<String?> otherDegree(Ref ref, CourseRef course, int endYear) async {
  final info = await ref.watch(courseInfoProvider(course, endYear).future);
  final student = await _student(ref);
  final profile = student?.profile;
  if (info == null || profile == null || profile.degree.isEmpty) return null;
  if (info.degreeCourses.any((d) => sameDegree(d, profile.degree))) return null;
  final (:owner, sure: _) = await _owningDegree(
    ref,
    course.withPlanCode(student!.curriculum),
    profile,
  );
  return info.degreeCourses.any((d) => sameDegree(d, owner))
      ? plainDegreeName(owner)
      : null;
}

/// What a match is remembered by: the course, the year, and the degree
/// course and enrolment year that decide between cohorts.
String _matchKey(CourseRef course, int endYear, ProfileData profile) {
  final id = [
    course.timetableCode,
    course.code,
    nameKey(course.name),
  ].firstWhere((s) => s.isNotEmpty);
  final enrolled = enrolmentYear(profile.year, academicEndYear(DateTime.now()));
  return '$id|$endYear|${degreeKey(profile.degree)}|${enrolled ?? ''}';
}

/// Who holds [course]: as the screen it was opened from knows, else the
/// presidents of its exam sessions if they are already loaded (reading them
/// takes a request per exam).
List<String> _teachers(Ref ref, CourseRef course) {
  if (course.teacher.isNotEmpty) return [course.teacher];
  // The replacement the deprecation names, provider.exist, isn't in
  // Riverpod 3.5 yet.
  // ignore: deprecated_member_use
  if (!ref.exists(planExamsProvider)) return const [];
  final exams = ref.read(planExamsProvider).value ?? const [];
  final key = nameKey(course.name);
  for (final exam in exams) {
    if (course.code.isEmpty
        ? nameKey(exam.name) == key
        : exam.code == course.code) {
      return exam.presidents;
    }
  }
  return const [];
}

/// The courses of the timetable portal, none if they can't be loaded.
Future<List<TimetableCourse>> _timetableCatalog(Ref ref) async {
  try {
    // Watched, not read: a provider only read is disposed before it loads.
    return await ref.watch(timetableCatalogProvider.future);
  } catch (_) {
    return const [];
  }
}

/// The most recent academic year, other than the one ending [notIn], whose
/// catalog has [course]. Null if none has. Asks for one year at a time and
/// stops at the first found.
@riverpod
Future<int?> latestTeachingYear(Ref ref, CourseRef course, int notIn) async {
  final years = [...await ref.watch(teachingYearsProvider.future)]
    ..sort((a, b) => b.compareTo(a));
  for (final year in years) {
    if (year == notIn) continue;
    final info = await ref.watch(courseInfoProvider(course, year).future);
    if (info != null) return year;
  }
  return null;
}

/// The exam of [course] in the student's plan with its sessions, null if it
/// isn't there or was already passed.
@riverpod
Future<PlanExam?> courseExam(Ref ref, CourseRef course) async {
  if (course.takenOn != null) return null;
  return loadFromSource(
    ref,
    (s) => s.fetchPlanExam(code: course.code, name: course.name),
  );
}

/// The page on the university site of who holds [course], for a course the
/// catalog of the year ending [notIn] doesn't have. Null if unknown.
@riverpod
Future<TeacherPage?> courseTeacherPage(
  Ref ref,
  CourseRef course,
  int notIn,
) async {
  Future<TeacherPage?> pageOf(Iterable<String> teachers) async {
    for (final teacher in teachers.expand((t) => t.split(','))) {
      final page = await loadFromSource(
        ref,
        (s) => s.fetchTeacherPage(teacher.trim()),
      );
      if (page != null) return page;
    }
    return null;
  }

  return await pageOf(_teachers(ref, course)) ??
      await pageOf(
        await _orNull(
              ref
                  .watch(courseExamProvider(course).future)
                  .then((exam) => exam?.presidents),
            ) ??
            const [],
      ) ??
      await pageOf([
        ...?(await _olderInfo(ref, course, notIn))?.teachers.map((t) => t.name),
      ]);
}

/// The latest page of [course] in a year other than the one ending
/// [notIn], null if there is none.
Future<CourseInfo?> _olderInfo(Ref ref, CourseRef course, int notIn) async {
  final year = await ref.watch(
    latestTeachingYearProvider(course, notIn).future,
  );
  return year == null
      ? null
      : ref.watch(courseInfoProvider(course, year).future);
}

/// The value of [future], null if it fails.
Future<T?> _orNull<T>(Future<T?> future) async {
  try {
    return await future;
  } catch (_) {
    return null;
  }
}

/// What [course] may be called in the year ending [endYear], whose catalog
/// doesn't have it: a teaching of the same teacher with almost the same
/// goals as its latest page. Only a hint for the student, never a match.
/// Null if there is none, or no older page to compare.
@riverpod
Future<CourseLink?> renamedCourse(
  Ref ref,
  CourseRef course,
  int endYear,
) async {
  final older = await _olderInfo(ref, course, endYear);
  if (older == null) return null;
  final page = await ref.watch(
    courseTeacherPageProvider(course, endYear).future,
  );
  final seen = {nameKey(course.name), nameKey(older.title)};
  for (final link in page?.teachings[endYear] ?? const <CourseLink>[]) {
    if (!seen.add(nameKey(link.label))) continue;
    try {
      final info = await loadFromSource(ref, (s) => s.fetchTeaching(link.url));
      if (sameGoals(older, info)) return link;
    } on StateError {
      // That page is gone: try the next one.
    }
  }
  return null;
}

/// The courses of the student's degree course in the StudentiUniMi
/// network. Kept once downloaded.
@riverpod
Future<List<StudentsCourse>> studentsCourses(Ref ref) async {
  final profile = (await _student(ref))?.profile;
  if (profile == null || profile.degree.isEmpty) return const [];
  final courses = await loadFromSource(
    ref,
    (s) => s.fetchStudentsCourses(
      degree: profile.degree,
      degreeType: profile.degreeType,
    ),
  );
  ref.keepAlive();
  return courses;
}

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.
@riverpod
Future<StudentsCourse?> studentsCourse(Ref ref, String courseName) async =>
    matchStudentsCourse(
      await ref.watch(studentsCoursesProvider.future),
      courseName,
    );

/// The year of [years] to show first for [course]: the one of the exam for
/// a passed exam, else the current one; the closest earlier one when the
/// catalog doesn't have it yet.
int initialTeachingYear(List<int> years, CourseRef course, {DateTime? now}) {
  final wanted = academicEndYear(course.takenOn ?? now ?? DateTime.now());
  if (years.isEmpty || years.contains(wanted)) return wanted;
  final sorted = [...years]..sort((a, b) => b.compareTo(a));
  return sorted.firstWhere((y) => y <= wanted, orElse: () => sorted.last);
}

/// The student's data, null when it can't be loaded: the course page works
/// without it, only less precisely.
Future<StudentData?> _student(Ref ref) async {
  try {
    return await ref.watch(studentControllerProvider.future);
  } catch (_) {
    return null;
  }
}
