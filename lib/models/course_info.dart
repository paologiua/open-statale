import 'package:open_statale/models/course_matching.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/timetable.dart';

/// A subject the student can open the course page of, as the screens
/// that list subjects know it.
class CourseRef {
  const CourseRef({
    required this.name,
    this.code = '',
    this.timetableCode = '',
    this.takenOn,
    this.teacher = '',
  });

  /// As the listing writes it, e.g. "ALGORITMI E COMPLESSITA'".
  final String name;

  /// The code of the exam registration service or of the study plan, e.g.
  /// "F943F": shown only, the university site uses other codes.
  final String code;

  /// The code of the timetable portal, e.g. "FBA-89": the university site
  /// knows the teachings of the current year by it.
  final String timetableCode;

  /// When the exam was passed, for the transcript: its academic year is
  /// the one shown first.
  final DateTime? takenOn;

  /// Who holds it, as the listing writes it ("CORDONE ROBERTO", "R.
  /// CORDONE"), "" if unknown: tells apart courses with alike names.
  final String teacher;

  /// This course with the code the study plan [plan] has for its name, when
  /// the listing it comes from has no codes (the transcript). Unchanged if it
  /// has one already, or if the plan has none or more than one.
  CourseRef withPlanCode(List<CurriculumData> plan) {
    if (code.isNotEmpty || timetableCode.isNotEmpty) return this;
    final key = nameKey(name);
    final codes = {
      for (final c in plan)
        if (c.code.isNotEmpty && nameKey(c.course) == key) c.code,
    };
    if (codes.length != 1) return this;
    return CourseRef(
      name: name,
      code: codes.single,
      takenOn: takenOn,
      teacher: teacher,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CourseRef &&
      other.name == name &&
      other.code == code &&
      other.timetableCode == timetableCode &&
      other.takenOn == takenOn &&
      other.teacher == teacher;

  @override
  int get hashCode => Object.hash(name, code, timetableCode, takenOn, teacher);
}

/// A link with its label.
class CourseLink {
  const CourseLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  bool operator ==(Object other) =>
      other is CourseLink && other.label == label && other.url == url;

  @override
  int get hashCode => Object.hash(label, url);
}

/// A row of the teaching catalog of an academic year on www.unimi.it.
class TeachingHit {
  const TeachingHit({
    required this.title,
    required this.url,
    this.teachers = const [],
    this.period = '',
    this.language = '',
    this.cfu = '',
    this.degreeCourses = const [],
  });

  final String title;

  /// The teaching page, absolute.
  final String url;
  final List<String> teachers;
  final String period;
  final String language;
  final String cfu;

  /// The degree courses that use it, with their cohorts, e.g.
  /// "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26".
  final List<String> degreeCourses;
}

/// A titled block of text of a course page, one paragraph per line.
class CourseSection {
  const CourseSection({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;
}

/// An edition of a teaching (a single one, or one per group of students).
class CourseEdition {
  const CourseEdition({
    required this.name,
    this.coordinator = '',
    this.period = '',
    this.sections = const [],
    this.sharedProgramUrl = '',
  });

  /// "Edizione unica", "Turno A"...
  final String name;
  final String coordinator;
  final String period;

  /// Program, prerequisites, material, exam, organization...
  final List<CourseSection> sections;

  /// The page of the teaching this edition shares its program with, when
  /// the page only links to it.
  final String sharedProgramUrl;

  CourseEdition withSections(List<CourseSection> sections) => CourseEdition(
    name: name,
    coordinator: coordinator,
    period: period,
    sections: sections,
  );
}

/// A teacher of a course, with office hours as the page writes them.
class CourseTeacher {
  const CourseTeacher({
    required this.name,
    this.website = '',
    this.officeHours = const [],
  });

  final String name;
  final String website;
  final List<String> officeHours;
}

/// The page of a teacher on www.unimi.it, with what they teach.
class TeacherPage {
  const TeacherPage({
    required this.name,
    required this.url,
    this.teachings = const {},
  });

  /// "Lanzi Andrea".
  final String name;
  final String url;

  /// Their teaching pages by academic year (its last year).
  final Map<int, List<CourseLink>> teachings;
}

/// The page of a teaching in one academic year, from www.unimi.it.
class CourseInfo {
  const CourseInfo({
    required this.title,
    required this.url,
    this.academicYear = '',
    this.cfu = '',
    this.hours = '',
    this.ssd = '',
    this.language = '',
    this.degreeCourses = const [],
    this.objectives = const [],
    this.outcomes = const [],
    this.period = '',
    this.assessment = '',
    this.grading = '',
    this.editions = const [],
    this.teachers = const [],
    this.teachingSites = const [],
  });

  final String title;
  final String url;

  /// "2026/2027".
  final String academicYear;
  final String cfu;
  final String hours;

  /// Scientific-disciplinary sector, e.g. "INF/01".
  final String ssd;
  final String language;
  final List<String> degreeCourses;
  final List<String> objectives;
  final List<String> outcomes;
  final String period;

  /// "Esame", "Idoneità"...
  final String assessment;

  /// "voto verbalizzato in trentesimi"...
  final String grading;
  final List<CourseEdition> editions;
  final List<CourseTeacher> teachers;

  /// The course's sites, usually on MyAriel.
  final List<CourseLink> teachingSites;

  CourseInfo withEditions(List<CourseEdition> editions) => CourseInfo(
    title: title,
    url: url,
    academicYear: academicYear,
    cfu: cfu,
    hours: hours,
    ssd: ssd,
    language: language,
    degreeCourses: degreeCourses,
    objectives: objectives,
    outcomes: outcomes,
    period: period,
    assessment: assessment,
    grading: grading,
    editions: editions,
    teachers: teachers,
    teachingSites: teachingSites,
  );
}

/// A course of the Telegram network of StudentiUniMi (studentiunimi.it).
class StudentsCourse {
  const StudentsCourse({
    required this.name,
    this.groupTitle = '',
    this.telegramUrl = '',
    this.links = const [],
  });

  final String name;
  final String groupTitle;

  /// The invite link of its Telegram group, "" if it has none.
  final String telegramUrl;

  /// Its Ariel site, its page on www.unimi.it...
  final List<CourseLink> links;

  /// The links to Ariel or MyAriel.
  List<CourseLink> get arielLinks => [
    for (final link in links)
      if (Uri.tryParse(link.url)?.host.contains('ariel') ?? false) link,
  ];
}

/// The academic year a day belongs to, by its last year: from September
/// on, the one starting that year (December 2026 → 2027, the year
/// 2026/2027).
int academicEndYear(DateTime day) => day.month >= 9 ? day.year + 1 : day.year;

/// "2027" → "2026/27".
String academicYearLabel(int endYear) =>
    '${endYear - 1}/${(endYear % 100).toString().padLeft(2, '0')}';

/// The first year of the cohorts a degree course row is for: "…
/// immatricolati nell'a.a. 2025/26" is (2025, 2025), "… dall'a.a.
/// 2014/2015 al 2024/2025" (2014, 2024). Null when it doesn't say.
(int, int)? cohortYears(String degreeCourse) {
  final years = [
    for (final m in RegExp(r'(\d{4})\s*/\s*\d{2,4}').allMatches(degreeCourse))
      int.parse(m.group(1)!),
  ];
  if (years.isEmpty) return null;
  return (years.first, years.last);
}

/// The name of a degree course without what follows it in brackets:
/// unimia writes "Informatica (classe lm-18) (codice F94, classe LM-18 -
/// Informatica)", the catalog "Informatica (Classe LM-18)-immatricolati…".
String plainDegreeName(String degree) =>
    degree.split(RegExp(r'\(|-\s*immatricolati')).first.trim();

/// The degree course name of a catalog row: "Informatica (Classe
/// LM-18)-immatricolati…" → "INFORMATICA".
String degreeKey(String degreeCourse) =>
    normalizeName(plainDegreeName(degreeCourse));

/// The class of a degree course: "Informatica (Classe LM-18)" → "LM-18",
/// "" if it doesn't say. The reformed classes ("LM-66 R") are the same as
/// the ones they replace.
String degreeClass(String degree) =>
    RegExp(
      // The catalog also writes "Classer".
      r'classer?\s+([a-z]+\s*[-/]\s*[a-z]*\d+)',
      caseSensitive: false,
    ).firstMatch(degree)?.group(1)?.toUpperCase().replaceAll(' ', '') ??
    '';

/// Whether [a] and [b] are the same degree course, whatever the cohort:
/// same name and, when both say it, same class. The class tells apart
/// "Informatica" (L-31) and "Informatica" (LM-18).
bool sameDegree(String a, String b) {
  final name = degreeKey(a);
  if (name.isEmpty || name != degreeKey(b)) return false;
  final classA = degreeClass(a);
  final classB = degreeClass(b);
  return classA.isEmpty || classB.isEmpty || classA == classB;
}

/// The code of the student's degree course, e.g. "F94", from unimia's
/// "Corso": "Informatica (classe lm-18) (codice F94, …)". "" if it doesn't
/// say.
String degreeCode(String degree) =>
    RegExp(
      r'codice\s+([a-z0-9]+)',
      caseSensitive: false,
    ).firstMatch(degree)?.group(1)?.toUpperCase() ??
    '';

/// The code of the degree course an exam or a teaching belongs to, the
/// first three characters of its own: "F2Y03" → "F2Y", "FBA-89" → "FBA".
/// "" for a code too short to have it.
String owningDegreeCode(String code) {
  final plain = normalizeCode(code);
  return plain.length < 4 ? '' : plain.substring(0, 3);
}

/// The row of [hits] for the teaching [name]: same name first, then the
/// degree course its code belongs to ([owner], "" if unknown), else the
/// student's [degree], then the cohort of the year they enrolled in
/// ([enrolledIn], first year). [owner] is only a preference: some exams have
/// the code of a degree course that has nothing to do with them.
///
/// A different name is accepted only if almost the same and held by one of
/// [teachers]. Outside the student's degree course (plans may have courses
/// of others) [teachers] decide between teachings with the same name. Null
/// when no row is the right one for sure: better none than another course.
TeachingHit? pickTeaching(
  List<TeachingHit> hits,
  String name, {
  String degree = '',
  String owner = '',
  int? enrolledIn,
  List<String> teachers = const [],
}) {
  final key = nameKey(name);
  var pool = [
    for (final h in hits)
      if (nameKey(h.title) == key) h,
  ];
  if (pool.isEmpty) {
    pool = [
      for (final h in hits)
        if (shareTeacher(teachers, h.teachers) && similarNames(name, h.title))
          h,
    ];
  }
  if (pool.isEmpty) return null;

  var chosen = '';
  for (final wanted in [owner, degree]) {
    final ofDegree = [
      for (final h in pool)
        if (h.degreeCourses.any((d) => sameDegree(d, wanted))) h,
    ];
    if (ofDegree.isEmpty) continue;
    pool = ofDegree;
    chosen = wanted;
    break;
  }
  if (chosen.isEmpty) {
    if (degreeKey(owner).isNotEmpty || degreeKey(degree).isNotEmpty) {
      final ofTeacher = [
        for (final h in pool)
          if (shareTeacher(teachers, h.teachers)) h,
      ];
      if (ofTeacher.isNotEmpty) {
        pool = ofTeacher;
      } else if ({for (final h in pool) _degreesKey(h)}.length > 1) {
        return null;
      }
    }
  }

  if (enrolledIn != null) {
    for (final h in pool) {
      for (final d in h.degreeCourses) {
        if (chosen.isNotEmpty && !sameDegree(d, chosen)) continue;
        final cohort = cohortYears(d);
        if (cohort != null &&
            cohort.$1 <= enrolledIn &&
            enrolledIn <= cohort.$2) {
          return h;
        }
      }
    }
  }
  return pool.first;
}

/// The degree courses of [hit], whatever the order and the cohorts.
String _degreesKey(TeachingHit hit) => ({
  for (final d in hit.degreeCourses) '${degreeKey(d)} ${degreeClass(d)}',
}.toList()..sort()).join('|');

/// What to type in the catalog search for [name]: without the edition
/// ("Ediz: …") and with accents written as apostrophes dropped
/// ("COMPLESSITA'" → "COMPLESSITA"), so it matches both spellings.
String teachingQuery(String name) => name
    .replaceFirst(RegExp(r'\s+(ediz|turno)\s*:.*$', caseSensitive: false), '')
    .replaceAllMapped(RegExp(r"([aeiouAEIOU])'(?=\s|$)"), (m) => m.group(1)!)
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The year the student enrolled in the degree course (first year), from
/// their year of course in the academic year ending [currentEndYear].
/// Null for an unknown year of course.
int? enrolmentYear(int yearOfCourse, int currentEndYear) =>
    yearOfCourse <= 0 ? null : currentEndYear - yearOfCourse;

/// The degree type code of studentiunimi.it for unimia's "Tipo di corso":
/// "B" (triennale), "M" (magistrale), "C" (magistrale a ciclo unico), ""
/// if unknown.
String studentsDegreeType(String degreeType) {
  final type = degreeType.toLowerCase();
  if (type.contains('ciclo unico')) return 'C';
  if (type.contains('magistrale') || type.contains('specialistica')) {
    return 'M';
  }
  if (type.contains('laurea') || type.contains('triennale')) return 'B';
  return '';
}

/// The course of [courses] named like [name] ([nameKey]), null if none.
StudentsCourse? matchStudentsCourse(List<StudentsCourse> courses, String name) {
  final key = nameKey(name);
  for (final course in courses) {
    if (nameKey(course.name) == key) return course;
  }
  return null;
}
