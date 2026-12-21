import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/timetable/timetable_api.dart';
import 'package:open_statale/data/timetable/timetable_json_parser.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/course_matching.dart';
import 'package:open_statale/models/timetable.dart';

import 'timetable_fixtures.dart';

/// Answers each request from [respond]; records every request with its
/// form body.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final String Function(RequestOptions options) respond;
  final requests = <({Uri uri, String body})>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? <int>[]
        : await requestStream.expand((b) => b).toList();
    requests.add((uri: options.uri, body: utf8.decode(bytes)));
    return ResponseBody.fromString(respond(options), 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('parser', () {
    test('reads the academic years', () {
      expect(TimetableJsonParser.parseYears(yearsJs), [2024, 2025, 2026]);
      expect(TimetableJsonParser.parseYears('nothing'), isEmpty);
    });

    test('reads the courses, once each, by name', () {
      final courses = TimetableJsonParser.parseCourses(coursesJs);
      expect(courses.map((c) => [c.id, c.code, c.name, c.teacher, c.period]), [
        ['ECABB-29_1', 'ABB-29', "Abilita' informatica", 'C. Verdi', ''],
        [
          'ECFBA-89_1',
          'FBA-89',
          "ALGORITMI E COMPLESSITA'",
          'A. Bianchi',
          'primo quadrimestre',
        ],
      ]);
    });

    test('reads every detail of a lesson', () {
      final [lesson] = TimetableJsonParser.parseLessons({
        'celle': [lessonCell],
      });
      expect(lesson.courseId, 'ECFBA-89_1');
      expect(lesson.courseCode, 'FBA-89');
      expect(lesson.courseName, "ALGORITMI E COMPLESSITA'");
      expect(lesson.start, DateTime(2026, 9, 15, 10, 30));
      expect(lesson.end, DateTime(2026, 9, 15, 12, 30));
      expect(lesson.type, 'Lezione');
      expect(lesson.teacher, 'Bianchi Anna');
      expect(lesson.teacherEmails, ['anna.bianchi@unimi.it']);
      expect(lesson.room, 'Bs');
      expect(lesson.roomCapacity, 58);
      expect(lesson.site, 'Biologia');
      expect(lesson.siteAddress, 'Via Celoria, 26, Milano, 20133');
      expect(lesson.path, startsWith('INFORMATICA (Classe LM-18)'));
      expect(lesson.cancelled, isFalse);
      // The same note in two fields is shown once, without tags.
      expect(lesson.notes, ['Portare il portatile']);
      expect(lesson.onlineLinks, ['https://unimi.zoom.us/j/123']);
    });

    test('reads a cancelled lesson without details box, by start', () {
      final lessons = TimetableJsonParser.parseLessons({
        'celle': [lessonCell, cancelledCell, 'junk'],
      });
      expect(lessons, hasLength(2));
      final first = lessons.first;
      expect(first.start, DateTime(2026, 9, 8, 14, 30));
      expect(first.cancelled, isTrue);
      expect(first.room, 'Aula 201');
      expect(first.site, 'Settore didattico');
      expect(first.siteAddress, '');
      expect(first.teacherEmails, [
        'anna.bianchi@unimi.it',
        'carlo.verdi@unimi.it',
      ]);
      expect(first.onlineLinks, isEmpty);
    });

    test('survives a lesson round trip through JSON', () {
      final [lesson] = TimetableJsonParser.parseLessons({
        'celle': [lessonCell],
      });
      final copy = Lesson.fromJson(
        jsonDecode(jsonEncode(lesson.toJson())) as Map<String, Object?>,
      );
      expect(copy.toJson(), lesson.toJson());
    });
  });

  group('matching the study plan', () {
    const algorithms = TimetableCourse(
      id: 'ECFBA-89_1',
      code: 'FBA-89',
      name: "ALGORITMI E COMPLESSITA'",
    );
    const algorithms2 = TimetableCourse(
      id: 'ECFBA-89_2',
      code: 'FBA-89',
      name: "ALGORITMI E COMPLESSITA' Ediz: Cognomi M-Z",
    );
    const skills = TimetableCourse(
      id: 'ECABB-29_1',
      code: 'ABB-29',
      name: "Abilita' informatica",
    );
    const catalog = [algorithms, algorithms2, skills];

    test('by code, whatever the punctuation, with every edition', () {
      final plan = matchPlanCourses([
        const PlanExam(code: 'FBA89', name: 'ALTRO NOME'),
      ], catalog);
      expect(plan.courses, [algorithms, algorithms2]);
      expect(plan.unmatched, isEmpty);
    });

    test('by name when the code differs, ignoring accents', () {
      final plan = matchPlanCourses([
        const PlanExam(code: 'X1', name: 'ABILITÀ INFORMATICA'),
      ], catalog);
      expect(plan.courses, [skills]);
    });

    test('by name, with every edition and singular or plural words', () {
      const heuristics = TimetableCourse(
        id: 'ECFBA-111_1',
        code: 'FBA-111',
        name: 'HEURISTICS ALGORITHMS',
      );
      final plan = matchPlanCourses(
        [
          const PlanExam(code: 'F943F', name: 'HEURISTIC ALGORITHMS'),
          const PlanExam(code: 'F9499', name: "ALGORITMI E COMPLESSITA'"),
        ],
        [...catalog, heuristics],
      );
      expect(plan.courses, [heuristics, algorithms, algorithms2]);
      expect(plan.unmatched, isEmpty);
      expect(
        nameKey('Algoritmi e complessità Ediz: Cognomi M-Z'),
        'ALGORITMI E COMPLESSITA',
      );
    });

    test('of courses with the same name, keeps those of the exam’s degree '
        'course', () {
      TimetableCourse databases(String code) =>
          TimetableCourse(id: code, code: code, name: 'BASI DI DATI');
      final bachelor = databases('FAA-1');
      final security = databases('FBB-2');
      final law = databases('LAW-3');
      final all = [bachelor, security, law];
      const exam = PlanExam(code: 'F2Y03', name: 'BASI DI DATI');
      const degrees = {
        'F2Y': 'Sicurezza informatica (Classe LM-66)',
        'FBB': 'Sicurezza informatica (Classe LM-66 R)',
        'FAA': 'Informatica (Classe L-31 R)',
        'F94': 'Informatica (Classe LM-18)',
      };
      List<TimetableCourse> match(PlanExam exam, [String degree = '']) =>
          matchPlanCourses(
            [exam],
            all,
            degrees: degrees,
            degree: degree,
          ).courses;

      expect(degreeCodesToMatch([exam], all), {'F2Y', 'FAA', 'FBB', 'LAW'});
      expect(degreeCodesToMatch([exam], [security]), isEmpty);
      expect(match(exam), [security]);
      const mine = PlanExam(code: 'F9401', name: 'BASI DI DATI');
      // Informatica LM-18 has none: the bachelor's isn't it.
      expect(match(mine, 'Informatica (classe lm-18)'), all);
      // The student's degree course, when the code says another one.
      expect(
        match(
          const PlanExam(code: 'F7Y0F', name: 'BASI DI DATI'),
          'Informatica (classe l-31)',
        ),
        [bachelor],
      );
    });

    test('keeps the exams with no course apart', () {
      final plan = matchPlanCourses([
        const PlanExam(code: 'Z9', name: 'CRITTOGRAFIA'),
        const PlanExam(code: 'FBA-89', name: 'ALGORITMI'),
      ], catalog);
      expect(plan.courses, [algorithms, algorithms2]);
      expect(plan.unmatched.map((e) => e.name), ['CRITTOGRAFIA']);
    });

    test('shows the plan courses not hidden, then the extra ones', () {
      final plan = matchPlanCourses([
        const PlanExam(code: 'FBA-89', name: ''),
      ], catalog);
      final selection = TimetableSelection(
        extra: const [skills, algorithms],
        hidden: {algorithms2.id},
      );
      expect(selection.visibleIds(plan), [algorithms.id, skills.id]);
    });
  });

  group('api', () {
    test('loads the lessons of many courses in one request', () async {
      final adapter = _FakeAdapter((options) {
        if (options.path.contains('combo')) return yearsJs;
        return jsonEncode({
          'celle': [lessonCell],
        });
      });
      final api = TimetableApi(
        dio: Dio(BaseOptions(baseUrl: TimetableApi.baseUrl))
          ..httpClientAdapter = adapter,
        now: () => DateTime(2026, 12, 18),
      );

      final lessons = await api.fetchLessons(['ECFBA-89_1', 'ECABB-29_1']);

      expect(lessons.single.room, 'Bs');
      final grid = adapter.requests.last;
      expect(grid.uri.path, '/PortaleStudenti/grid_call.php');
      final form = Uri.splitQueryString(grid.body);
      expect(form['anno'], '2026');
      expect(form['all_events'], '1');
      expect(form['date'], '18-12-2026');
      expect(
        RegExp(r'attivita%5B%5D=([^&]+)')
            .allMatches(grid.body)
            .map((m) => m.group(1)),
        ['ECFBA-89_1', 'ECABB-29_1'],
      );
      expect(await api.fetchLessons([]), isEmpty);
    });

    test('picks the academic year in progress', () async {
      Future<int> yearOn(DateTime now, String js) => TimetableApi(
        dio: Dio(BaseOptions(baseUrl: TimetableApi.baseUrl))
          ..httpClientAdapter = _FakeAdapter((_) => js),
        now: () => now,
      ).currentYear();

      expect(await yearOn(DateTime(2026, 12, 18), yearsJs), 2026);
      expect(await yearOn(DateTime(2027, 3, 1), yearsJs), 2026);
      // 2027/2028 isn't published yet in August.
      expect(await yearOn(DateTime(2027, 8, 20), yearsJs), 2026);
    });
  });
}
