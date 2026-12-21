import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/course_info_controller.dart';
import 'package:open_statale/features/course_info/course_info_format.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';

TeachingHit _hit(String title, String url, List<String> degrees) =>
    TeachingHit(title: title, url: url, degreeCourses: degrees);

void main() {
  group('pickTeaching', () {
    final hits = [
      _hit("Algoritmi e complessita'", 'physics', [
        "Fisica (Classe L-30)-immatricolati nell'a.a. 2026/2027",
      ]),
      _hit("Algoritmi e complessita'", 'cohort-2025', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
      ]),
      _hit("Algoritmi e complessita'", 'cohort-2026', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ]),
      _hit('Algoritmi e complessità (modulo avanzato)', 'module', [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ]),
    ];

    test('prefers the degree course and the cohort of the student', () {
      final hit = pickTeaching(
        hits,
        "ALGORITMI E COMPLESSITA'",
        degree: 'INFORMATICA',
        enrolledIn: 2025,
      );
      expect(hit?.url, 'cohort-2025');
    });

    test('understands the degree course as unimia writes it', () {
      final hit = pickTeaching(
        hits,
        "ALGORITMI E COMPLESSITA'",
        degree:
            'Informatica (classe lm-18) (codice F94, classe LM-18 - '
            'Informatica)',
        enrolledIn: 2026,
      );
      expect(hit?.url, 'cohort-2026');
    });

    test('takes the first row of the degree without a known cohort', () {
      expect(
        pickTeaching(
          hits,
          'Algoritmi e complessità',
          degree: 'Informatica',
        )?.url,
        'cohort-2025',
      );
    });

    test('takes the only teaching with that name of another degree', () {
      expect(
        pickTeaching(
          [hits.first],
          'Algoritmi e complessità',
          degree: 'Chimica',
        )?.url,
        'physics',
      );
    });

    test('between other degrees only the teacher decides', () {
      const rows = [
        TeachingHit(
          title: 'Basi di dati',
          url: 'physics',
          teachers: ['Verdi Luca'],
          degreeCourses: ['Fisica (Classe L-30)'],
        ),
        TeachingHit(
          title: 'Basi di dati',
          url: 'maths',
          teachers: ['Bianchi Anna'],
          degreeCourses: ['Matematica (Classe L-35)'],
        ),
      ];
      TeachingHit? pick(List<String> teachers) => pickTeaching(
        rows,
        'BASI DI DATI',
        degree: 'Chimica',
        teachers: teachers,
      );
      expect(pick(['BIANCHI ANNA'])?.url, 'maths');
      expect(pick(const []), isNull);
    });

    test('matches a cohort range', () {
      final hit = pickTeaching(
        [
          _hit('Basi di dati', 'old', [
            "Informatica (Classe LM-18)-immatricolati dall'a.a. 2014/2015 "
                'al 2024/2025',
          ]),
          _hit('Basi di dati', 'new', [
            "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
          ]),
        ],
        'BASI DI DATI',
        degree: 'INFORMATICA',
        enrolledIn: 2020,
      );
      expect(hit?.url, 'old');
    });

    test('accepts a slightly different name only with the same teacher', () {
      const row = TeachingHit(
        title: 'Metodi euristico',
        url: 'typo',
        teachers: ['Cordone Roberto'],
      );
      TeachingHit? pick(List<String> teachers) =>
          pickTeaching([row], 'METODI EURISTICI', teachers: teachers);
      expect(pick(['CORDONE ROBERTO'])?.url, 'typo');
      expect(pick(['CAZZOLA WALTER']), isNull);
      expect(pick(const []), isNull);
    });

    test('never takes another teaching because it is the only one', () {
      expect(
        pickTeaching([
          _hit(
            'Sicurezza informatica, privacy e protezione dei dati sensibili',
            'law',
            ['Giurisprudenza c.u. (Classe LMG/01 R)'],
          ),
        ], 'SICUREZZA INFORMATICA'),
        isNull,
      );
      expect(pickTeaching(hits, 'Algoritmi e complessità avanzati'), isNull);
      expect(pickTeaching(const [], 'Basi di dati'), isNull);
    });
  });

  test('cohortYears reads single years and ranges', () {
    expect(cohortYears("Informatica-immatricolati nell'a.a. 2025/26"), (
      2025,
      2025,
    ));
    expect(
      cohortYears(
        "Informatica-immatricolati dall'a.a. 2014/2015 fino al 2024/25",
      ),
      (2014, 2024),
    );
    expect(cohortYears('Informatica (Classe LM-18)'), isNull);
  });

  test('plainDegreeName drops what follows the name', () {
    expect(
      plainDegreeName(
        'Informatica (classe lm-18) (codice F94, classe LM-18 - Informatica)',
      ),
      'Informatica',
    );
    expect(plainDegreeName('Informatica musicale'), 'Informatica musicale');
  });

  test('degreeKey keeps only the degree course name', () {
    expect(
      degreeKey("Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26"),
      'INFORMATICA',
    );
    expect(
      degreeKey('Scienze e tecnologie della comunicazione musicale'),
      'SCIENZE E TECNOLOGIE DELLA COMUNICAZIONE MUSICALE',
    );
  });

  test('teachingQuery drops the edition and accents written as '
      'apostrophes', () {
    expect(
      teachingQuery("ALGORITMI E COMPLESSITA'"),
      'ALGORITMI E COMPLESSITA',
    );
    expect(teachingQuery('BASI DI DATI Ediz: Cognomi A-L'), 'BASI DI DATI');
    expect(teachingQuery("Storia dell'arte"), "Storia dell'arte");
  });

  test('academic years go from September to August', () {
    expect(academicEndYear(DateTime(2026, 12, 18)), 2027);
    expect(academicEndYear(DateTime(2026, 9, 1)), 2027);
    expect(academicEndYear(DateTime(2026, 7, 10)), 2026);
    expect(academicYearLabel(2027), '2026/27');
    expect(enrolmentYear(2, 2027), 2025);
    expect(enrolmentYear(0, 2027), isNull);
  });

  test('studentsDegreeType maps unimia degree types', () {
    expect(studentsDegreeType('Laurea Magistrale'), 'M');
    expect(studentsDegreeType('Laurea Magistrale a ciclo unico'), 'C');
    expect(studentsDegreeType('Laurea Triennale'), 'B');
    expect(studentsDegreeType('Laurea'), 'B');
    expect(studentsDegreeType(''), '');
  });

  test('matchStudentsCourse compares names loosely', () {
    const courses = [
      StudentsCourse(name: 'Algoritmi e complessità'),
      StudentsCourse(name: 'Heuristic algorithms'),
    ];
    expect(
      matchStudentsCourse(courses, "ALGORITMI E COMPLESSITA'")?.name,
      'Algoritmi e complessità',
    );
    expect(
      matchStudentsCourse(courses, 'HEURISTICS ALGORITHMS')?.name,
      'Heuristic algorithms',
    );
    expect(matchStudentsCourse(courses, 'Basi di dati'), isNull);
  });

  group('initialTeachingYear', () {
    const years = [2027, 2026, 2025];
    final now = DateTime(2026, 12, 18);

    test('is the current year', () {
      expect(
        initialTeachingYear(years, const CourseRef(name: 'X'), now: now),
        2027,
      );
    });

    test('is the year of a passed exam', () {
      expect(
        initialTeachingYear(
          years,
          CourseRef(name: 'X', takenOn: DateTime(2025, 2, 10)),
          now: now,
        ),
        2025,
      );
    });

    test('is the closest earlier year the catalog has', () {
      expect(
        initialTeachingYear(
          const [2026, 2025],
          const CourseRef(name: 'X'),
          now: now,
        ),
        2026,
      );
      expect(
        initialTeachingYear(
          years,
          CourseRef(name: 'X', takenOn: DateTime(2019, 2, 10)),
          now: now,
        ),
        2025,
      );
    });
  });

  test('prettyCourseName writes accents and sentence case', () {
    expect(
      prettyCourseName("ALGORITMI E COMPLESSITA'"),
      'Algoritmi e complessità',
    );
    expect(
      prettyCourseName("Algoritmi e complessita'"),
      'Algoritmi e complessità',
    );
    expect(
      withAccents("Storia dell'arte e perche'."),
      "Storia dell'arte e perchè.",
    );
  });

  group('degree courses', () {
    const master =
        'Informatica (classe lm-18) (codice F94, classe LM-18 - '
        'Informatica)';

    test('are told apart by class, not by reform or cohort', () {
      expect(
        sameDegree(master, "Informatica (Classe LM-18)-immatricolati 2025/26"),
        isTrue,
      );
      expect(sameDegree(master, 'Informatica (Classe L-31)'), isFalse);
      expect(sameDegree(master, 'Informatica'), isTrue);
      expect(
        sameDegree(
          'Sicurezza informatica (Classe LM-66)',
          'Sicurezza informatica (Classer LM-66 R)',
        ),
        isTrue,
      );
    });

    test('are in the first characters of a code', () {
      expect(owningDegreeCode('F2Y03'), 'F2Y');
      expect(owningDegreeCode('FBA-89'), 'FBA');
      expect(owningDegreeCode('F94'), '');
      expect(degreeCode(master), 'F94');
    });

    TeachingHit hit(String id, String degree) =>
        TeachingHit(title: 'Basi di dati', url: id, degreeCourses: [degree]);

    test('of the code comes before the student’s', () {
      final hits = [
        hit('bachelor', 'Informatica (Classe L-31)'),
        hit('mine', 'Informatica (Classe LM-18)'),
        hit('security', 'Sicurezza informatica (Classe LM-66)'),
      ];
      String? pick(String owner) =>
          pickTeaching(hits, 'BASI DI DATI', degree: master, owner: owner)?.url;
      expect(pick(''), 'mine');
      expect(pick('Sicurezza informatica (Classe LM-66)'), 'security');
      // A degree course that doesn't have it: back to the student's.
      expect(pick('Industrial chemistry (Classe LM-71)'), 'mine');
    });

    test('with the same name and another class aren’t the student’s', () {
      final hits = [
        hit('bachelor', 'Informatica (Classe L-31)'),
        hit('music', 'Informatica musicale (Classe L-31)'),
      ];
      expect(pickTeaching(hits, 'Basi di dati', degree: master), isNull);
    });
  });

  test('a course of the transcript takes its code from the study plan', () {
    final plan = [
      CurriculumData(code: 'F2Y03', course: 'SICUREZZA DELLE RETI', cfu: '6'),
      CurriculumData(code: 'F9401', course: 'LABORATORIO', cfu: '3'),
      CurriculumData(code: 'F9402', course: 'LABORATORIO', cfu: '3'),
    ];
    String codeOf(CourseRef course) => course.withPlanCode(plan).code;
    expect(codeOf(const CourseRef(name: 'Sicurezza delle reti')), 'F2Y03');
    expect(codeOf(const CourseRef(name: 'Altro')), '');
    expect(codeOf(const CourseRef(name: 'Laboratorio')), '');
    expect(
      codeOf(const CourseRef(name: 'Sicurezza delle reti', code: 'F9')),
      'F9',
    );
  });
}
