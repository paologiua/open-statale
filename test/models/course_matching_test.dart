import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/course_matching.dart';
import 'package:open_statale/models/timetable.dart';

TimetableCourse _course(String code, String name, String teacher) =>
    TimetableCourse(
      id: 'EC${code}_1',
      code: code,
      name: name,
      teacher: teacher,
    );

void main() {
  test('similarNames accepts typos, not other courses', () {
    expect(similarNames('HEURISTIC ALGORITHMS', 'Heuristics algorithms'), true);
    expect(similarNames('Metodi euristici', 'Metodi euristico'), true);
    expect(
      similarNames(
        'SICUREZZA DELLE RETI',
        'SICUREZZA DEI SISTEMI E DELLE RETI',
      ),
      false,
    );
    expect(similarNames('', ''), false);
  });

  test('similarNames tells the parts of a course apart', () {
    expect(similarNames('SISTEMI OPERATIVI I', 'SISTEMI OPERATIVI II'), false);
    expect(
      similarNames('Laboratorio di fisica 1', 'Laboratorio di fisica 2'),
      false,
    );
  });

  test('shareTeacher understands how each source writes names', () {
    expect(shareTeacher(['CORDONE ROBERTO'], ['R. CORDONE']), true);
    expect(shareTeacher(['R. Cordone'], ['Cordone Roberto']), true);
    expect(
      shareTeacher(["CESA BIANCHI NICOLO' ANTONIO"], ['N. CESA BIANCHI']),
      true,
    );
    expect(shareTeacher(["D'AMICO MARCO"], ["M. D'Amico"]), true);
    expect(
      shareTeacher(['MALCHIODI DARIO'], ['M. ANISETTI, D. MALCHIODI']),
      true,
    );
    expect(shareTeacher(['ROSSI MARIO'], ['A. ROSSI']), false);
    expect(shareTeacher(['ROSSI MARIO'], ['Rossi']), false);
    expect(shareTeacher(const [], ['R. CORDONE']), false);
    expect(shareTeacher([''], ['']), false);
  });

  group('findTimetableCode', () {
    final catalog = [
      _course('FBA-111', 'METODI EURISTICO', 'R. CORDONE'),
      _course('FBA-140', 'DECISION METHODS AND MODELS', 'R. CORDONE'),
      _course('FBA-93', 'PROGRAMMAZIONE AVANZATA', 'W. CAZZOLA'),
      _course('AAA-1', 'BASI DI DATI', 'L. VERDI'),
      _course('BBB-1', 'BASI DI DATI', 'A. BIANCHI'),
    ];

    test('finds the same name', () {
      expect(findTimetableCode(catalog, 'Programmazione avanzata'), 'FBA-93');
    });

    test('needs the teacher for a similar name', () {
      expect(findTimetableCode(catalog, 'METODI EURISTICI'), isNull);
      expect(
        findTimetableCode(
          catalog,
          'METODI EURISTICI',
          teachers: ['CORDONE ROBERTO'],
        ),
        'FBA-111',
      );
    });

    test('needs the teacher between teachings with the same name', () {
      expect(findTimetableCode(catalog, 'BASI DI DATI'), isNull);
      expect(
        findTimetableCode(catalog, 'BASI DI DATI', teachers: ['BIANCHI ANNA']),
        'BBB-1',
      );
    });

    test('does not translate names', () {
      expect(
        findTimetableCode(
          catalog,
          'ADVANCED COMPUTER PROGRAMMING',
          teachers: ['CESELLI ALBERTO'],
        ),
        isNull,
      );
    });
  });

  test('teacherSlugs puts the first name first', () {
    expect(teacherSlugs('LANZI ANDREA'), ['andrea-lanzi']);
    expect(
      teacherSlugs("CESA BIANCHI NICOLO'"),
      contains('nicolo-cesa-bianchi'),
    );
    expect(teacherSlugs('R. CORDONE'), isEmpty);
  });

  test('sameGoals needs almost the same text, and enough of it', () {
    CourseInfo info(String goals) =>
        CourseInfo(title: '', url: '', objectives: [goals]);
    final goals = [for (var i = 0; i < 30; i++) 'parola$i'].join(' ');
    expect(sameGoals(info(goals), info('$goals altro')), isTrue);
    expect(
      sameGoals(info(goals), info(goals.replaceAll('parola1', 'altro1'))),
      isFalse,
    );
    expect(sameGoals(info('Poco testo'), info('Poco testo')), isFalse);
  });
}
