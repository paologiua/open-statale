import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/course_info/course_info_api.dart';
import 'package:open_statale/data/course_info/course_info_html_parser.dart';
import 'package:open_statale/data/studenti_unimi/studenti_unimi_api.dart';

import 'course_info_fixtures.dart';

/// Answers each request with the (status, body) of [respond]; records every
/// requested URI.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final (int, String) Function(Uri uri) respond;
  final requests = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    final (status, body) = respond(options.uri);
    return ResponseBody.fromBytes(
      utf8.encode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['text/html; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _page =
    'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea/2027/'
    'algoritmi-e-complessita-0';

void main() {
  group('CourseInfoHtmlParser', () {
    test('reads the academic years of the catalog, newest first', () {
      expect(CourseInfoHtmlParser.parseYears(teachingYearsHtml), [
        2027,
        2026,
        2025,
        2024,
        2023,
        2022,
        2021,
      ]);
    });

    test('reads the rows of a search', () {
      final hits = CourseInfoHtmlParser.parseSearch(teachingSearchHtml);

      expect(hits, hasLength(2));
      expect(hits.first.title, "Algoritmi e complessita'");
      expect(
        hits.first.url,
        'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea/2027/'
        'algoritmi-e-complessita',
      );
      expect(hits.first.teachers, ['Bianchi Anna']);
      expect(hits.first.period, 'Primo quadrimestre');
      expect(hits.first.language, 'Italiano');
      expect(hits.first.cfu, '6');
      expect(hits.first.degreeCourses, [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
      ]);
      expect(hits.last.url, endsWith('algoritmi-e-complessita-0'));
    });

    test('reads a teaching page', () {
      final info = CourseInfoHtmlParser.parsePage(teachingPageHtml, url: _page);

      expect(info.title, "Algoritmi e complessita'");
      expect(info.url, _page);
      expect(info.academicYear, '2026/2027');
      expect(info.cfu, '6');
      expect(info.hours, '48');
      expect(info.ssd, 'INFO-01/A');
      expect(info.language, 'Italiano');
      expect(info.period, 'Primo quadrimestre');
      expect(info.assessment, 'Esame');
      expect(info.grading, 'voto verbalizzato in trentesimi');
      expect(info.degreeCourses, [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ]);
      expect(info.objectives.single, startsWith("L'insegnamento si propone"));
      expect(info.outcomes.single, startsWith('Lo studente deve'));
      expect(
        info.teachingSites.single.url,
        'https://myariel.unimi.it/course/view.php?id=14676',
      );
      expect(
        info.teachingSites.single.label,
        "Algoritmi e complessita' (a.a. 2026/27)",
      );

      final edition = info.editions.single;
      expect(edition.name, 'Edizione unica');
      expect(edition.coordinator, 'Bianchi Anna');
      expect(edition.period, 'Primo quadrimestre');
      expect(edition.sharedProgramUrl, isEmpty);
      expect(
        [for (final s in edition.sections) s.title],
        [
          'Programma',
          'Prerequisiti',
          'Metodi didattici',
          'Materiale di riferimento',
          'Modalità di verifica dell’apprendimento e criteri di valutazione',
          'Organizzazione didattica',
        ],
      );
      // One paragraph per line of the page.
      expect(edition.sections.first.paragraphs, [
        '* Algoritmi di approssimazione',
        '- Tecniche greedy',
        '-- Load balancing [A]',
        '* Algoritmi probabilistici',
      ]);
      expect(edition.sections.last.paragraphs, [
        'INFO-01/A - Informatica - CFU: 6',
        'Lezioni: 48 ore',
        'Docente: Bianchi Anna',
      ]);

      final teacher = info.teachers.single;
      expect(teacher.name, 'Bianchi Anna');
      expect(teacher.website, 'https://bianchi.di.unimi.it/');
      expect(teacher.officeHours, ['Su appuntamento', 'via Celoria 18']);
    });

    test('keeps the link of a program shared with another teaching', () {
      final info = CourseInfoHtmlParser.parsePage(
        sharedProgramPageHtml,
        url: _page,
      );

      final edition = info.editions.single;
      expect(
        edition.sharedProgramUrl,
        'https://www.unimi.it/it/ugov/of/af20260000fba-17',
      );
      expect(
        [for (final s in edition.sections) s.title],
        ['Organizzazione didattica'],
      );
      expect(info.academicYear, '2025/2026');
      expect(info.teachingSites, isEmpty);
    });
  });

  test('reads the degree courses by code', () {
    expect(
      CourseInfoHtmlParser.parseDegreeCourses('''
<select><option value="All">- Qualsiasi -</option>
<option value="F94">Informatica (Classe LM-18) - F94</option>
<option value="BAF">Politics (IPLE) (Classe L-36 R) - BAF</option></select>
'''),
      {
        'F94': 'Informatica (Classe LM-18)',
        'BAF': 'Politics (IPLE) (Classe L-36 R)',
      },
    );
  });

  test('reads what a teacher teaches, by year', () {
    final page = CourseInfoHtmlParser.parseTeacher('''
<h1 class="page-header">Lanzi Andrea</h1>
<div class="field field--name-dynamic-block-fieldugov-rubrica-coperture">
<div class="item-list"><h3>A.A. 2026/2027</h3><ul><li>
<a href="/it/corsi/insegnamenti-dei-corsi-di-laurea/2027/x">Corso X</a>
</li></ul></div></div>''', url: 'https://www.unimi.it/p');
    expect(page.name, 'Lanzi Andrea');
    expect(page.teachings.keys, [2027]);
    expect(page.teachings[2027]!.single.label, 'Corso X');
    expect(
      page.teachings[2027]!.single.url,
      'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea/2027/x',
    );
  });

  group('CourseInfoApi', () {
    late _FakeAdapter adapter;
    late CourseInfoApi api;

    setUp(() {
      adapter = _FakeAdapter((uri) {
        if (uri.path.contains('af20260000fba-17')) {
          return (200, teachingPageHtml);
        }
        if (uri.path.contains('/ugov/of/')) return (404, 'Pagina non trovata');
        if (uri.path.contains('insegnamenti-dei-corsi-di-laurea-2026-2027')) {
          return (200, teachingSearchHtml);
        }
        if (uri.path.endsWith('/2026/algoritmi-e-complessita')) {
          return (200, sharedProgramPageHtml);
        }
        return (200, teachingYearsHtml);
      });
      api = CourseInfoApi(
        dio: Dio(
          BaseOptions(
            baseUrl: CourseInfoApi.baseUrl,
            validateStatus: (s) => s != null && s < 500,
          ),
        )..httpClientAdapter = adapter,
      );
    });

    test('searches the catalog of a year by name', () async {
      final hits = await api.search(2027, 'algoritmi e complessita');

      expect(hits, hasLength(2));
      final uri = adapter.requests.single;
      expect(
        uri.path,
        '/it/corsi/insegnamenti-dei-corsi-di-laurea/'
        'insegnamenti-dei-corsi-di-laurea-2026-2027',
      );
      expect(
        uri.queryParameters['nome_insegnamento'],
        'algoritmi e complessita',
      );
    });

    test('finds no teaching for a code missing that year', () async {
      expect(await api.fetchByCode(2025, 'FBA-89'), isNull);
      expect(
        adapter.requests.single.toString(),
        'https://www.unimi.it/it/ugov/of/af20250000fba-89',
      );
    });

    test('brings in the program a page shares with another one', () async {
      final info = await api.fetchPage(
        'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea/2026/'
        'algoritmi-e-complessita',
      );

      final sections = info.editions.single.sections;
      expect(sections.first.title, 'Programma');
      expect(sections.first.paragraphs.first, '* Algoritmi di approssimazione');
      // Its own organization, not the other page's.
      expect(sections.last.paragraphs.first, 'INF/01 - INFORMATICA - CFU: 6');
      expect(adapter.requests, hasLength(2));
    });

    test('never reads pages outside www.unimi.it', () async {
      await expectLater(
        api.fetchPage('https://example.com/teaching'),
        throwsArgumentError,
      );
      expect(adapter.requests, isEmpty);
    });
  });

  group('StudentiUnimiApi', () {
    test('reads courses with their groups and links', () {
      final courses = StudentiUnimiJsonParser.parseCourses(
        jsonDecode(studentsCoursesJson),
      );

      expect(courses, hasLength(4));
      // Written twice in a row by the network: once is enough.
      expect(courses.first.name, 'Sistemi multimediali e interaction design');
      final algorithms = courses.last;
      expect(algorithms.name, 'Algoritmi e complessità');
      expect(algorithms.telegramUrl, 'https://t.me/+example4');
      expect(
        algorithms.groupTitle,
        'Algoritmi e complessità - Informatica magistrale',
      );
      expect(
        algorithms.arielLinks.single.url,
        'https://abianchi.ariel.ctu.unimi.it/',
      );
      expect(algorithms.links, hasLength(2));
    });

    test('ignores links that are not Telegram or web links', () {
      final courses = StudentiUnimiJsonParser.parseCourses([
        {
          'course': {
            'name': 'Basi di dati',
            'links': [
              {'name': 'Ariel', 'url': 'javascript:alert(1)'},
            ],
            'group': {'title': 'Basi di dati', 'invite_link': 'https://x.com'},
          },
        },
      ]);

      expect(courses.single.telegramUrl, isEmpty);
      expect(courses.single.links, isEmpty);
    });

    test('picks the degree by name and type', () {
      final degrees = StudentiUnimiJsonParser.parseDegrees(
        jsonDecode(studentsDegreesJson),
      );

      expect(pickDegree(degrees, 'INFORMATICA', 'M'), 6);
      expect(pickDegree(degrees, 'INFORMATICA', 'B'), 1);
      expect(pickDegree(degrees, 'Informatica musicale', ''), 2);
      // Two degrees with that name and no type to choose by.
      expect(pickDegree(degrees, 'Informatica', ''), 1);
      expect(pickDegree(degrees, 'Informatica', 'C'), isNull);
      expect(pickDegree(degrees, 'Fisica', 'B'), isNull);
    });

    test('finds the degree, then its courses', () async {
      final adapter = _FakeAdapter(
        (uri) => uri.path.endsWith('search-degrees')
            ? (200, studentsDegreesJson)
            : (200, studentsCoursesJson),
      );
      final api = StudentiUnimiApi(
        dio: Dio(BaseOptions(baseUrl: StudentiUnimiApi.baseUrl))
          ..httpClientAdapter = adapter,
      );

      final courses = await api.fetchCourses(degree: 'INFORMATICA', type: 'M');

      expect(courses, hasLength(4));
      expect(adapter.requests.first.queryParameters['q'], 'INFORMATICA');
      expect(adapter.requests.last.path, '/api/courses');
      expect(adapter.requests.last.queryParameters['deg_id'], '6');
    });
  });
}
