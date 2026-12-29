import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/data/scraping/scraping_unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source.dart';

import 'exam_results_fixtures.dart';
import 'exam_sessions_fixtures.dart';
import 'unimi_html_parser_test.dart'
    show
        bookingsHtml,
        careerHtml,
        homeHtml,
        loginErrorHtml,
        noticeHtml,
        noticeListHtml;

/// Answers each URL from a map. Unknown URLs fail like a network error.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(Uri uri) respond;
  final requested = <Uri>[];
  final headers = <Uri, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested.add(options.uri);
    headers[options.uri] = options.headers;
    return respond(options.uri);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _page(String html) => ResponseBody.fromString(
  html,
  200,
  headers: {
    Headers.contentTypeHeader: ['text/html; charset=utf-8'],
  },
);

ResponseBody _redirect(String location) => ResponseBody.fromBytes(
  utf8.encode(''),
  302,
  headers: {
    'location': [location],
  },
);

ResponseBody _redirectToCas() => ResponseBody.fromBytes(
  utf8.encode(''),
  302,
  headers: {
    'location': ['${ScrapingUnimiDataSource.casLoginUrl}?service=x'],
  },
);

ScrapingUnimiDataSource _source(
  _FakeAdapter adapter, {
  DiagnosticsLog? diagnostics,
}) => ScrapingUnimiDataSource(
  diagnostics: diagnostics,
  cookieJarFactory: () async => CookieJar(),
  dio: Dio()..httpClientAdapter = adapter,
  libraryQrStore: () async => null,
);

void main() {
  test('loads home, career tab and detailed bookings', () async {
    final adapter = _FakeAdapter((uri) {
      final url = uri.toString();
      if (url == ScrapingUnimiDataSource.homeUrl) return _page(homeHtml);
      if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
      if (url.contains('esami2.html')) return _page(bookingsHtml);
      if (url == ScrapingUnimiDataSource.noticesUrl) {
        return _page(noticeListHtml);
      }
      throw DioException(requestOptions: RequestOptions(path: url));
    });

    final data = await _source(adapter).fetchStudentData();

    expect(
      data.notices.map((n) => n.title),
      contains('Proroga immatricolazioni'),
    );

    expect(data.profile.name, 'Mario Rossi');
    expect(data.transcript.exams, hasLength(3));
    expect(data.bookings.first.time, '09:30');
    expect(adapter.requested.where((u) => u.path.contains('esami2.html')), [
      isA<Uri>().having(
        (u) => u.queryParameters['extended-view'],
        'extended-view',
        'true',
      ),
    ]);
  });

  test('notes the parts the home page comes without', () async {
    final log = DiagnosticsLog();
    final data = await _source(
      _FakeAdapter((uri) {
        final url = uri.toString();
        if (url == ScrapingUnimiDataSource.homeUrl) {
          return _page(homeHtml.replaceAll('lista-tasse', 'altro'));
        }
        if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
        throw DioException(requestOptions: RequestOptions(path: url));
      }),
      diagnostics: log,
    ).fetchStudentData();
    expect(data.fees.available, isFalse);
    final event = log.eventFor(data.problem)!;
    expect(event.kind, DiagnosticKind.parse);
    expect(event.message, 'Home page without fees');
    expect(event.skeleton, isNotEmpty);
  });

  group('names cut in the study plan', () {
    const whole =
        'INTELLIGENT SYSTEMS FOR INDUSTRY, SUPPLY CHAIN AND ENVIRONMENT';
    final cut = whole.substring(0, whole.length - 1);

    Future<List<String>> planNames(ResponseBody Function() planExams) async {
      final adapter = _FakeAdapter((uri) {
        final url = uri.toString();
        if (url == ScrapingUnimiDataSource.homeUrl) {
          return _page(
            homeHtml.replaceFirst(
              '<td>X0001-</td><td>ALGORITMI AVANZATI</td>',
              '<td>F1X01-</td><td>$cut</td>',
            ),
          );
        }
        if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
        if (url == ScrapingUnimiDataSource.planExamsUrl) return planExams();
        if (uri.host == 'cas.unimi.it') return _page('<html>login</html>');
        throw DioException(requestOptions: RequestOptions(path: url));
      });
      final data = await _source(adapter).fetchStudentData();
      return [for (final c in data.curriculum) c.course];
    }

    test('are completed by the exam registration service', () async {
      final names = await planNames(
        () => _page(planExamsHtml.replaceFirst('ALGORITMI AVANZATI', whole)),
      );
      expect(names, [whole, 'PROVA FINALE']);
    });

    test('stay whole when a new list cannot be read', () async {
      var down = false;
      final source = _source(
        _FakeAdapter((uri) {
          final url = uri.toString();
          if (url == ScrapingUnimiDataSource.homeUrl) {
            return _page(
              homeHtml.replaceFirst(
                '<td>X0001-</td><td>ALGORITMI AVANZATI</td>',
                '<td>F1X01-</td><td>$cut</td>',
              ),
            );
          }
          if (url == ScrapingUnimiDataSource.careerUrl) {
            return _page(careerHtml);
          }
          if (url == ScrapingUnimiDataSource.planExamsUrl && !down) {
            return _page(
              planExamsHtml.replaceFirst('ALGORITMI AVANZATI', whole),
            );
          }
          throw DioException(requestOptions: RequestOptions(path: url));
        }),
      );
      for (down in [false, true]) {
        final data = await source.fetchStudentData();
        expect(data.curriculum.first.course, whole, reason: 'down: $down');
      }
    });

    test('are kept if the service fails or wants a new login', () async {
      expect(
        await planNames(
          () => throw DioException(requestOptions: RequestOptions()),
        ),
        [cut, 'PROVA FINALE'],
      );
      expect(await planNames(_redirectToCas), [cut, 'PROVA FINALE']);
    });
  });

  test('keeps the booked course names if the detailed view fails', () async {
    final adapter = _FakeAdapter((uri) {
      final url = uri.toString();
      if (url == ScrapingUnimiDataSource.homeUrl) return _page(homeHtml);
      if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
      throw DioException(requestOptions: RequestOptions(path: url));
    });

    final data = await _source(adapter).fetchStudentData();

    expect(data.bookings.map((b) => b.course), [
      'ALGORITMI AVANZATI',
      'BASI DI DATI',
    ]);
    // www.unimi.it unreachable: the notices of the portal box are kept.
    expect(data.notices.map((n) => n.title), [
      'Chiusura biblioteche',
      'Graduatoria borse',
    ]);
  });

  test('downloads a notice page from www.unimi.it', () async {
    final adapter = _FakeAdapter((_) => _page(noticeHtml));

    final detail = await _source(adapter)
        .fetchNotice('https://www.unimi.it/it/archivio-avvisi/graduatoria');

    expect(detail.title, 'Graduatoria borse di studio');
    expect(adapter.requested.single.host, 'www.unimi.it');
  });

  test('refuses notice URLs outside www.unimi.it', () async {
    final adapter = _FakeAdapter((_) => _page(noticeHtml));
    final source = _source(adapter);

    for (final url in [
      'http://www.unimi.it/it/avviso',
      'https://unimia.unimi.it/portal/server.pt',
      'https://www.unimi.it.example.com/avviso',
      'not a url',
    ]) {
      await expectLater(source.fetchNotice(url), throwsArgumentError);
    }
    expect(adapter.requested, isEmpty);
  });

  test('reports an expired session unchanged', () async {
    final adapter = _FakeAdapter((uri) {
      if (uri.host == 'cas.unimi.it') return _page('<html>login</html>');
      return _redirectToCas();
    });

    await expectLater(
      _source(adapter).fetchStudentData(),
      throwsA(isA<SessionExpiredException>()),
    );
  });

  group('login', () {
    const cas = ScrapingUnimiDataSource.casLoginUrl;

    test('is done if CAS sends back to the portal at once', () async {
      final adapter = _FakeAdapter(
        (uri) => uri.host == 'cas.unimi.it'
            ? _redirect(ScrapingUnimiDataSource.homeUrl)
            : _page(homeHtml),
      );
      await _source(adapter).login('user', 'password', renewing: true);
      // The form was not posted: that would look like a wrong password.
      expect(adapter.requested.where((u) => '$u' == cas), isEmpty);
    });

    test('tells wrong credentials from any other refusal', () async {
      Future<void> login(String html) =>
          _source(_FakeAdapter((_) => _page(html))).login('user', 'password');
      await expectLater(
        login(loginErrorHtml),
        throwsA(isA<InvalidCredentialsException>()),
      );
      await expectLater(
        login(
          '<input type="hidden" name="execution" value="x">Account bloccato',
        ),
        throwsA(isA<UnexpectedLoginException>()),
      );
    });

    test('is never done without giving the password to CAS', () async {
      // Sent elsewhere, for maintenance.
      for (final renewing in [false, true]) {
        final adapter = _FakeAdapter(
          (uri) => uri.host == 'cas.unimi.it'
              ? _redirect('https://www.unimi.it/manutenzione')
              : _page('<html>manutenzione</html>'),
        );
        await expectLater(
          _source(adapter).login('user', 'password', renewing: renewing),
          throwsStateError,
          reason: 'renewing: $renewing',
        );
      }
      // A page without the form.
      final adapter = _FakeAdapter((_) => _page('<html>manutenzione</html>'));
      await expectLater(
        _source(adapter).login('user', 'password'),
        throwsStateError,
      );
    });

    test('by hand without network keeps the session', () async {
      final uri = Uri.parse('https://studente.unimi.it/');
      final jar = CookieJar();
      await jar.saveFromResponse(uri, [Cookie('session', 'old')]);
      final source = ScrapingUnimiDataSource(
        cookieJarFactory: () async => jar,
        dio: Dio()
          ..httpClientAdapter = _FakeAdapter(
            (_) => throw DioException(requestOptions: RequestOptions()),
          ),
        libraryQrStore: () async => null,
      );
      await expectLater(
        source.login('user', 'password'),
        throwsA(isA<DioException>()),
      );
      expect(await jar.loadForRequest(uri), hasLength(1));
    });

    test('by hand forgets who was logged in, a renewal does not', () async {
      final uri = Uri.parse('https://studente.unimi.it/');
      for (final renewing in [false, true]) {
        final jar = CookieJar();
        await jar.saveFromResponse(uri, [Cookie('session', 'old')]);
        final source = ScrapingUnimiDataSource(
          cookieJarFactory: () async => jar,
          dio: Dio()
            ..httpClientAdapter = _FakeAdapter((_) => _page(loginErrorHtml)),
          libraryQrStore: () async => null,
        );
        await expectLater(
          source.login('user', 'password', renewing: renewing),
          throwsA(isA<InvalidCredentialsException>()),
        );
        expect(
          await jar.loadForRequest(uri),
          hasLength(renewing ? 1 : 0),
          reason: 'renewing: $renewing',
        );
      }
    });
  });

  test('an error page of unimia is an error, not an empty career', () async {
    final source = _source(
      _FakeAdapter(
        (_) => ResponseBody.fromString('<html>Forbidden</html>', 403),
      ),
    );
    await expectLater(source.restoreSession(), throwsStateError);
    await expectLater(source.fetchStudentData(), throwsStateError);
  });

  group('exam sessions', () {
    const exams = ScrapingUnimiDataSource.planExamsUrl;
    const base = 'https://studente.unimi.it/foIscrizioneEsami/';

    ResponseBody site(Uri uri) {
      final url = uri.toString();
      if (url == exams) return _redirect('$exams?2');
      // The degree course has no other exams.
      if (url == ScrapingUnimiDataSource.degreeExamsUrl) {
        return _page('<html></html>');
      }
      if (url == '$exams?2') return _page(planExamsHtml);
      if (url.contains('rows-1-cells-4')) {
        return _redirect('${base}iscrizioneAppelloPack/SelezioneAppelloPage?3');
      }
      if (url.contains('rows-2-cells-4')) return _page(noSessionsHtml);
      if (url.endsWith('SelezioneAppelloPage?3')) {
        return _page(examSessionsHtml);
      }
      if (url.contains('appelli-0-detailLink')) {
        return _page(openSessionDetailXml);
      }
      if (url.contains('appelli-1-detailLink')) {
        return _page(closedSessionDetailXml);
      }
      throw DioException(requestOptions: RequestOptions(path: url));
    }

    test('lists the exams of the plan with their sessions', () async {
      final adapter = _FakeAdapter(site);
      final list = await _source(adapter).fetchPlanExams();

      expect(list.map((e) => [e.code, e.sessions.length, e.canRegister]), [
        ['F1X01', 2, true],
        ['F1X03', 0, false],
      ]);
      // Only of the session shown, to say until when one can register.
      expect(
        adapter.requested.where((u) => '$u'.contains('detailLink')),
        hasLength(1),
      );
      expect(list.first.sessions.map((s) => s.closesOn), ['01/01/2027', '']);
    });

    test('reads asked for together run one after the other', () async {
      final apart = _FakeAdapter(site);
      final first = _source(apart);
      await first.fetchPlanExams();
      await first.fetchDegreeExams();

      // The site only keeps the links of the page last opened.
      final together = _FakeAdapter(site);
      final second = _source(together);
      await Future.wait([second.fetchPlanExams(), second.fetchDegreeExams()]);
      expect(together.requested, apart.requested);
    });

    test('a read that fails does not stop the next one', () async {
      var down = true;
      final source = _source(
        _FakeAdapter((uri) {
          if (down) throw DioException(requestOptions: RequestOptions());
          return site(uri);
        }),
      );
      await expectLater(source.fetchPlanExams(), throwsA(anything));
      down = false;
      expect(await source.fetchPlanExams(), hasLength(2));
    });

    test('loads the details of the sessions of an exam', () async {
      final adapter = _FakeAdapter(site);
      final sessions = await _source(adapter).fetchExamSessions('F1X01');

      expect(sessions.map((s) => [s.date, s.time, s.closesOn]), [
        ['08/01/2027', '09:30', '01/01/2027'],
        ['29/03/2027', '14:30', '23/03/2027'],
      ]);
      final detail = adapter.requested.firstWhere(
        (u) => u.toString().contains('appelli-0-detailLink'),
      );
      expect(adapter.headers[detail]?['Wicket-Ajax'], 'true');
      expect(
        adapter.headers[detail]?['Wicket-Ajax-BaseURL'],
        'iscrizioneAppelloPack/SelezioneAppelloPage?3',
      );
    });

    test('finds an exam of the plan by code, else by name', () async {
      final source = _source(_FakeAdapter(site));
      final byCode = await source.fetchPlanExam(code: 'F1X01-', name: '');
      expect(byCode?.presidents, isNotEmpty);
      expect(byCode?.sessions.first.closesOn, '01/01/2027');

      final byName = await source.fetchPlanExam(
        code: 'X0001-',
        name: 'Algoritmi avanzati',
      );
      expect(byName?.code, 'F1X01');
    });

    test('searches only the plan for the exam of a course', () async {
      final adapter = _FakeAdapter(site);
      final exam = await _source(adapter)
          .fetchPlanExam(code: 'NOPE', name: 'Nessuno');
      expect(exam, isNull);
      expect(
        adapter.requested.map((u) => '$u'),
        isNot(contains(contains('DelCorsoPage'))),
      );
    });

    test('never opens a registration link', () async {
      final adapter = _FakeAdapter(site);
      final source = _source(adapter);
      await source.fetchPlanExams();
      await source.fetchExamSessions('F1X01');
      await source.fetchExamSessions('F1X03');
      await source.fetchPlanExam(code: 'F1X01', name: '');

      for (final uri in adapter.requested) {
        expect(uri.toString(), isNot(contains('selezionaAppello')));
        expect(uri.toString(), isNot(contains('IFormSubmitListener')));
        expect(uri.host, 'studente.unimi.it');
      }
    });

    test('keeps the sessions if their details fail', () async {
      final adapter = _FakeAdapter((uri) {
        if (uri.toString().contains('detailLink')) {
          throw DioException(requestOptions: RequestOptions(path: '$uri'));
        }
        return site(uri);
      });
      final sessions = await _source(adapter).fetchExamSessions('F1X01');
      expect(sessions.map((s) => [s.date, s.time]), [
        ['08/01/2027', ''],
        ['29/03/2027', ''],
      ]);
    });

    test('reports an expired single sign-on', () async {
      final adapter = _FakeAdapter(
        (uri) => uri.host == 'cas.unimi.it'
            ? _page('<form id="fm1"></form>')
            : _redirectToCas(),
      );
      await expectLater(
        _source(adapter).fetchPlanExams(),
        throwsA(isA<SessionExpiredException>()),
      );
    });

    test('returns nothing for an exam not in the plan', () async {
      final adapter = _FakeAdapter(site);
      expect(await _source(adapter).fetchExamSessions('NOPE'), isEmpty);
    });
  });

  group('confirmed registrations', () {
    const list = ScrapingUnimiDataSource.confirmedRegistrationsUrl;

    ResponseBody site(Uri uri) {
      final url = uri.toString();
      if (url == list) return _redirect('$list?3');
      if (url == '$list?3') return _page(confirmedRegistrationsHtml);
      if (url.contains('rows-1-cells-5')) return _page(registrationSummaryHtml);
      if (url.contains('rows-2-cells-5')) {
        throw DioException(requestOptions: RequestOptions(path: url));
      }
      throw DioException(requestOptions: RequestOptions(path: url));
    }

    test('downloads the receipt of a registration', () async {
      final adapter = _FakeAdapter((uri) {
        if (uri.query.contains('IResourceListener-form-print')) {
          return ResponseBody.fromString(
            '%PDF-1.4 receipt',
            200,
            headers: {
              Headers.contentTypeHeader: ['application/pdf'],
            },
          );
        }
        return site(uri);
      });
      final pdf = await _source(adapter)
          .fetchRegistrationReceipt('F1X04', '20/01/2027');
      expect(utf8.decode(pdf), '%PDF-1.4 receipt');
      expect(
        adapter.requested.last.toString(),
        'https://studente.unimi.it/foIscrizioneEsami/esame/'
        'iscrizioneAppelloRiepilogo?4-IResourceListener-form-print',
      );
    });

    test('refuses a receipt that is not a PDF', () async {
      final adapter = _FakeAdapter(
        (uri) => uri.query.contains('IResourceListener')
            ? _page('<html>Errore</html>')
            : site(uri),
      );
      await expectLater(
        _source(adapter).fetchRegistrationReceipt('F1X04', '20/01/2027'),
        throwsStateError,
      );
      await expectLater(
        _source(adapter).fetchRegistrationReceipt('F1X04', '01/01/2000'),
        throwsStateError,
      );
    });

    test('loads each registration with its summary', () async {
      final adapter = _FakeAdapter(site);
      final registrations = await _source(adapter)
          .fetchConfirmedRegistrations();

      expect(
        registrations.map(
          (r) => [r.course, r.date, r.time, r.confirmationCode],
        ),
        [
          ['BASI DI DATI', '20/01/2027', '09:30', '1A23BCDEF4-56GH'],
          // Its summary failed: what the list says is kept.
          ['RETI', '11/02/2027', '', ''],
        ],
      );
      for (final uri in adapter.requested) {
        expect(uri.host, 'studente.unimi.it');
        expect(uri.query.toLowerCase(), isNot(contains('cancel')));
        expect(uri.query, isNot(contains('IResourceListener')));
      }
    });

    test('reports an expired single sign-on', () async {
      final adapter = _FakeAdapter(
        (uri) => uri.host == 'cas.unimi.it'
            ? _page('<form id="fm1"></form>')
            : _redirectToCas(),
      );
      await expectLater(
        _source(adapter).fetchConfirmedRegistrations(),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });

  group('degree exams', () {
    const degree = ScrapingUnimiDataSource.degreeExamsUrl;
    const plan = ScrapingUnimiDataSource.planExamsUrl;
    const base = 'https://studente.unimi.it/foIscrizioneEsami/';

    ResponseBody site(Uri uri) {
      final url = uri.toString();
      if (url == degree) return _redirect('$degree?5');
      if (url == '$degree?5') return _page(degreeExamsPage1Html);
      if (url.contains('5-1.ILinkListener-form-listEsamiPanel-pager-next')) {
        return _redirect('$degree?6');
      }
      if (url == '$degree?6') return _page(degreeExamsPage2Html);
      if (url == plan) return _page(planExamsHtml);
      if (url.contains(
        '6-1.ILinkListener-form-listEsamiPanel-table-body-rows-1',
      )) {
        return _redirect('${base}iscrizioneAppelloPack/SelezioneAppelloPage?7');
      }
      if (url.endsWith('SelezioneAppelloPage?7')) {
        return _page(examSessionsHtml);
      }
      if (url.contains('detailLink')) return _page(openSessionDetailXml);
      throw DioException(requestOptions: RequestOptions(path: url));
    }

    test('lists the plan exams, then the others of every page', () async {
      final (:plan, :others) = await _source(_FakeAdapter(site))
          .fetchDegreeExams();
      expect(plan.map((e) => e.name), ['ALGORITMI AVANZATI', 'CRITTOGRAFIA']);
      // ALGORITMI AVANZATI is in both lists: shown once, in the plan.
      expect(others.map((e) => [e.code, e.name, e.credits]), [
        ['F1X09', 'COMPUTER VISION', '6'],
        ['F1X10', 'INFORMATICA TEORICA', '6'],
      ]);
    });

    test('loads the sessions of an exam not in the plan', () async {
      final adapter = _FakeAdapter(site);
      final sessions = await _source(adapter).fetchExamSessions('F1X10');
      expect(sessions.map((s) => s.date), ['08/01/2027', '29/03/2027']);
      // Its link was followed from the page it is on.
      expect(
        adapter.requested.map((u) => u.toString()),
        contains(
          contains('6-1.ILinkListener-form-listEsamiPanel-table-body-rows-1'),
        ),
      );
    });
  });

  group('exam results', () {
    const base = 'https://studente.unimi.it/foVerbalizzazione/';

    ResponseBody site(Uri uri) {
      final url = uri.toString();
      if (url == base) return _redirect('${base}checkLogin.asp?1');
      if (url == '${base}checkLogin.asp?1') return _page(resultsHomeHtml);
      if (url.endsWith('form-esitiFinali-link')) {
        return _redirect('${base}esitiFinali?2');
      }
      if (url == '${base}esitiFinali?2') return _page(examResultsHtml);
      if (url.endsWith('form-esitiProve-link')) {
        return _page(intermediateResultsHtml);
      }
      throw DioException(requestOptions: RequestOptions(path: url));
    }

    test('loads both lists without touching the actions', () async {
      final adapter = _FakeAdapter(site);
      final results = await _source(adapter).fetchExamResults();
      expect(results.exams, hasLength(2));
      expect(results.intermediate.single.grade, '29');
      expect(
        adapter.requested.where((u) => u.toString().contains('azioni')),
        isEmpty,
      );
    });

    test('reports an expired session', () {
      final adapter = _FakeAdapter(
        (uri) => uri.host == 'cas.unimi.it' ? _page('') : _redirectToCas(),
      );
      expect(
        _source(adapter).fetchExamResults(),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });

  group('events', () {
    test('reads only the list, never a registration link', () async {
      final adapter = _FakeAdapter(
        (_) => _page(
          '<table><tr><th>Nome</th><th>Data</th><th></th></tr>'
          '<tr><td>Laboratorio</td><td>07/01/2027 14:30</td>'
          '<td><span class="btn" disabled="disabled">Iscrizione</span></td>'
          '</tr></table>',
        ),
      );
      final events = await _source(adapter).fetchEvents();
      expect(events.single.available, isFalse);
      expect(adapter.requested.map((u) => u.toString()), [
        'https://studente.unimi.it/foIscrizioneEsami/eventi',
      ]);
    });

    test('reports an expired session', () {
      final adapter = _FakeAdapter(
        (uri) => uri.host == 'cas.unimi.it' ? _page('') : _redirectToCas(),
      );
      expect(
        _source(adapter).fetchEvents(),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });

  test('hands over only the cookies of the CAS login', () async {
    final jar = CookieJar();
    await jar.saveFromResponse(Uri.parse('https://cas.unimi.it/login'), [
      Cookie('CASTGC', 'cas-session')
        ..domain = 'unimi.it'
        ..path = '/',
      Cookie('JSESSIONID', 'cas')..path = '/',
    ]);
    await jar.saveFromResponse(
      Uri.parse('https://studente.unimi.it/foVerbalizzazione/'),
      [Cookie('JSESSIONID', 'service')..path = '/foVerbalizzazione'],
    );
    final source = ScrapingUnimiDataSource(
      cookieJarFactory: () async => jar,
      // Logged in: CAS sends back to the service.
      dio: Dio()
        ..httpClientAdapter = _FakeAdapter(
          (_) => _redirect('${ScrapingUnimiDataSource.serviceUrl}?ticket=ST-1'),
        ),
      libraryQrStore: () async => null,
    );

    final cookies = await source.fetchSessionCookies();
    // Both handed to cas.unimi.it, the session cookie too, though set for
    // the whole unimi.it.
    expect(
      cookies.map((c) => [c.name, c.value, c.domain, c.path]),
      unorderedEquals([
        ['CASTGC', 'cas-session', 'cas.unimi.it', '/'],
        ['JSESSIONID', 'cas', 'cas.unimi.it', '/'],
      ]),
    );
  });

  test('tells an expired CAS session before handing its cookies', () {
    // CAS shows its form instead of sending back to the service.
    final adapter = _FakeAdapter((_) => _page('<form id="fm1"></form>'));
    expect(
      _source(adapter).fetchSessionCookies(),
      throwsA(isA<SessionExpiredException>()),
    );
  });
}
