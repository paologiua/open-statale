import 'dart:math' as math;

import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// How alike two names must be to be of the same course, when the teacher
/// is the same too. High on purpose: at 0.74 "Sicurezza delle reti" was
/// taken for "Sicurezza dei sistemi e delle reti", by the same teacher.
const similarNameThreshold = 0.9;

/// Whether [a] and [b] are almost the same name: a typo or a word ending
/// apart. Names of different parts ("Programmazione I" and "II") never are.
bool similarNames(String a, String b) {
  final keyA = nameKey(a);
  final keyB = nameKey(b);
  if (keyA.isEmpty || keyB.isEmpty) return false;
  if (keyA == keyB) return true;
  if (_parts(keyA) != _parts(keyB)) return false;
  final longest = math.max(keyA.length, keyB.length);
  return 1 - _distance(keyA, keyB) / longest >= similarNameThreshold;
}

/// The numbers and single letters of a name, which tell its parts apart.
String _parts(String key) => key
    .split(' ')
    .where((w) => RegExp(r'^([IVX]+|\d+|[A-Z])$').hasMatch(w))
    .join(' ');

/// The Levenshtein distance between [a] and [b].
int _distance(String a, String b) {
  var previous = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final row = [i];
    for (var j = 1; j <= b.length; j++) {
      final replace = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      row.add(math.min(replace, math.min(previous[j], row[j - 1]) + 1));
    }
    previous = row;
  }
  return previous.last;
}

/// Whether a teacher of [a] is also in [b]. The sources write them in
/// different ways: "CORDONE ROBERTO", "R. CORDONE", and several separated
/// by commas.
bool shareTeacher(Iterable<String> a, Iterable<String> b) {
  List<List<String>> people(Iterable<String> names) => [
    for (final name in names)
      for (final person in name.split(','))
        if (_nameWords(person) case final words when words.isNotEmpty) words,
  ];
  final others = people(b);
  return people(a)
      .any((x) => others.any((y) => _samePerson(x, y) || _samePerson(y, x)));
}

/// "Nicolo' D'Amico" → [NICOLO, DAMICO].
List<String> _nameWords(String person) =>
    normalizeName(person.replaceAll(RegExp("['’`]"), ''))
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();

/// Whether every word of [short] is in [full], its initials standing for
/// one of the words left. A surname alone isn't enough.
bool _samePerson(List<String> short, List<String> full) {
  if (short.length < 2) return false;
  final left = [...full];
  for (final word in short.where((w) => w.length > 1)) {
    if (!left.remove(word)) return false;
  }
  if (short.every((w) => w.length == 1)) return false;
  for (final initial in short.where((w) => w.length == 1)) {
    final i = left.indexWhere((w) => w.startsWith(initial));
    if (i < 0) return false;
    left.removeAt(i);
  }
  return true;
}

/// The addresses the page of [teacher] may have on www.unimi.it, whose
/// last part is the first name and then the surname: "CESA BIANCHI NICOLO'"
/// → "nicolo-cesa-bianchi". [teacher] is written with the surname first,
/// but not where it ends: one address for each way to split it. None for
/// an abbreviated name ("R. CORDONE").
List<String> teacherSlugs(String teacher) {
  final words = [for (final w in _nameWords(teacher)) w.toLowerCase()];
  if (words.length < 2 || words.any((w) => w.length == 1)) return const [];
  return [
    for (var i = words.length - 1; i > 0; i--)
      [words[i], ...words.take(i)].join('-'),
  ];
}

/// How much of their goals two teachings must share for one to be,
/// perhaps, the other under a new name.
const sameGoalsThreshold = 0.85;

/// Whether [a] and [b] state almost the same goals and outcomes, word by
/// word. False when either says too little to tell.
bool sameGoals(CourseInfo a, CourseInfo b) {
  List<String> words(CourseInfo info) =>
      normalizeName([...info.objectives, ...info.outcomes].join(' '))
          .split(' ')
          .where((w) => w.isNotEmpty)
          .toList();
  final wordsA = words(a);
  final wordsB = words(b);
  if (math.min(wordsA.length, wordsB.length) < 20) return false;
  final left = [...wordsB];
  final shared = wordsA.where(left.remove).length;
  return 2 * shared / (wordsA.length + wordsB.length) >= sameGoalsThreshold;
}

/// The timetable portal's code of the teaching [name] held by [teachers],
/// null if [catalog] doesn't have it for sure: the same name, with the
/// teacher deciding between teachings that share it, or else a
/// [similarNames] with the same teacher.
String? findTimetableCode(
  List<TimetableCourse> catalog,
  String name, {
  List<String> teachers = const [],
}) {
  String? onlyCode(Iterable<TimetableCourse> courses) {
    final codes = {
      for (final c in courses)
        if (c.code.isNotEmpty) c.code,
    };
    return codes.length == 1 ? codes.single : null;
  }

  final key = nameKey(name);
  final named = catalog.where((c) => nameKey(c.name) == key).toList();
  if (named.isNotEmpty) {
    return onlyCode(named) ??
        onlyCode(named.where((c) => shareTeacher(teachers, [c.teacher])));
  }
  return onlyCode(
    catalog.where(
      (c) => shareTeacher(teachers, [c.teacher]) && similarNames(name, c.name),
    ),
  );
}

/// Matches each exam of [exams] to the courses of [catalog] with the same
/// code, or else the same name. Codes are compared without punctuation
/// ("FBA-89" and "FBA89-" are the same); names with [nameKey]. Every
/// edition of a match is kept.
///
/// In practice the name decides: the exam registration service uses other
/// codes than the timetable portal ("F943F" against "FBA-111"). Of courses
/// with the same name in several degree courses, only those of the one the
/// exam belongs to are kept, else those of the student's [degree], else all
/// of them. [degrees] says which degree course each code is of.
PlanTimetable matchPlanCourses(
  List<PlanExam> exams,
  List<TimetableCourse> catalog, {
  Map<String, String> degrees = const {},
  String degree = '',
}) {
  final courses = <TimetableCourse>[];
  final unmatched = <PlanExam>[];
  for (final (exam, :found) in _coursesOf(exams, catalog)) {
    if (found.isEmpty) unmatched.add(exam);
    for (final course in _ofDegree(exam, found, degrees, degree)) {
      if (!courses.contains(course)) courses.add(course);
    }
  }
  return PlanTimetable(courses: courses, unmatched: unmatched);
}

/// The codes of the degree courses to know to match [exams] to [catalog]:
/// those of the exams found in several degree courses, and of the courses
/// found. Empty when each exam is in one only.
Set<String> degreeCodesToMatch(
  List<PlanExam> exams,
  List<TimetableCourse> catalog,
) => {
  for (final (exam, :found) in _coursesOf(exams, catalog))
    if (_degreeCodes(found) case final codes when codes.length > 1) ...[
      owningDegreeCode(exam.code),
      ...codes,
    ],
}..remove('');

Set<String> _degreeCodes(List<TimetableCourse> courses) => {
  for (final c in courses) owningDegreeCode(c.code),
};

/// Each exam with the courses of its code, else of its name.
Iterable<(PlanExam, {List<TimetableCourse> found})> _coursesOf(
  List<PlanExam> exams,
  List<TimetableCourse> catalog,
) sync* {
  final byCode = <String, List<TimetableCourse>>{};
  final byName = <String, List<TimetableCourse>>{};
  for (final course in catalog) {
    (byCode[normalizeCode(course.code)] ??= []).add(course);
    (byName[nameKey(course.name)] ??= []).add(course);
  }
  for (final exam in exams) {
    final code = normalizeCode(exam.code);
    yield (
      exam,
      found:
          (code.isEmpty ? null : byCode[code]) ??
          byName[nameKey(exam.name)] ??
          const [],
    );
  }
}

List<TimetableCourse> _ofDegree(
  PlanExam exam,
  List<TimetableCourse> found,
  Map<String, String> degrees,
  String degree,
) {
  if (_degreeCodes(found).length < 2) return found;
  for (final wanted in [degrees[owningDegreeCode(exam.code)] ?? '', degree]) {
    final of = [
      for (final c in found)
        if (sameDegree(degrees[owningDegreeCode(c.code)] ?? '', wanted)) c,
    ];
    if (of.isNotEmpty) return of;
  }
  return found;
}
