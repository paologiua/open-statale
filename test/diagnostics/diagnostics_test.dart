import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/scraping/unimi_html_parser.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/diagnostics/diagnostics_interceptor.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/diagnostics/diagnostics_observer.dart';
import 'package:open_statale/diagnostics/html_skeleton.dart';
import 'package:open_statale/diagnostics/issue_report.dart';

import '../data/exam_results_fixtures.dart';
import '../data/unimi_html_parser_test.dart' show homeHtml;

const app = AppInfo(version: '1.0.0 (1)', system: 'ios 18.2');

/// Answers every request with [status].
class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('page of Mario Rossi', status);

  @override
  void close({bool force = false}) {}
}

/// A stack that starts in the app's own code.
final fromApp = StackTrace.fromString(
  '#0      parse (package:open_statale/data/a.dart:12:5)',
);

void main() {
  group('sanitize', () {
    test('removes mail, tax code, query strings and long numbers', () {
      final out = sanitize(
        'mario.rossi@studenti.unimi.it RSSMRA80A01F205X '
        'https://x.unimi.it/a?ticket=ST-1 matricola 123456',
      );
      expect(out, isNot(contains('mario.rossi')));
      expect(out, isNot(contains('RSSMRA80A01F205X')));
      expect(out, isNot(contains('ticket')));
      expect(out, isNot(contains('123456')));
      expect(out, contains('https://x.unimi.it/a?…'));
    });

    test('removes tokens and session ids from paths', () {
      const jwt =
          'eyJhbGciOiJIUzI1NiJ9.eyJjb2RpY2VfZmlzY2FsZSI6IlJTU01SQSJ9.c2lnbmF0dXJl';
      expect(
        sanitize('GET prenotabiblio.sba.unimi.it/api/auth/me/$jwt'),
        'GET prenotabiblio.sba.unimi.it/api/auth/me/[token]',
      );
      expect(
        sanitize('GET studente.unimi.it/foVerbalizzazione/;jsessionid=A1B2'),
        'GET studente.unimi.it/foVerbalizzazione/;…',
      );
      expect(sanitize('GET x/a1b2c3d4e5f6a7b8c9d0e1f2'), 'GET x/[token]');
      // Words and paths of the code stay.
      expect(
        sanitize('data/scraping/scraping_unimi_data_source.dart:12'),
        'data/scraping/scraping_unimi_data_source.dart:12',
      );
    });

    test('removes tax codes, also omocodic and stuck to an id', () {
      expect(sanitize('div#cf_RSSMRA85T10A562S'), 'div#cf_[codice fiscale]');
      expect(sanitize('div#cfRSSMRA85T10A562S'), 'div#cf[codice fiscale]');
      expect(sanitize('RSSMRA85T10A5S2L'), '[codice fiscale]');
    });

    test('removes phone numbers written in groups', () {
      expect(sanitize('chiama 333 123 4567'), 'chiama [numero]');
      expect(sanitize('+39 02 1234 567'), '[numero]');
      expect(sanitize('App 1.0.0, HTTP 404'), 'App 1.0.0, HTTP 404');
    });

    test('removes the given strings as whole words, split by - and _', () {
      expect(
        sanitize(
          'foto/mario-rossi.jpg div#user_rossi Rossiano',
          also: ['mario', 'rossi'],
        ),
        'foto/[nome]-[nome].jpg div#user_[nome] Rossiano',
      );
      expect(
        sanitize("D'Angelo e De-Luca", also: ["D'Angelo", 'De-Luca']),
        '[nome] e [nome]',
      );
    });

    test('removes an address and a phone number whole', () {
      expect(
        sanitize(
          'abito in Via Roma 12, 20100 Milano, tel. 02 1234567',
          also: ['Via Roma 12, 20100 Milano', '02 1234567', 'Via'],
        ),
        'abito in [nome], tel. [nome]',
      );
    });

    test('leaves the names in the code as they are', () {
      for (final name in [
        'authControllerProvider',
        'studentControllerProvider',
        'libraryReservationDetailProvider',
        'registrationReceiptProvider',
        'timetableCatalogProvider',
      ]) {
        expect(sanitize(name), name);
      }
    });

    test('removes the given strings, whatever the case', () {
      expect(
        sanitize('Ciao MARIO rossi', also: ['Mario', 'Rossi']),
        'Ciao [nome] [nome]',
      );
    });
  });

  test('keeps only the frames of the app, without the columns', () {
    final stack = StackTrace.fromString(
      '#0      parse (package:open_statale/data/a.dart:12:5)\n'
      '#1      run (package:dio/src/dio.dart:3:1)\n'
      '#2      load (package:open_statale/controllers/b.dart:40:9)',
    );
    expect(appFrames(stack), ['data/a.dart:12', 'controllers/b.dart:40']);
  });

  group('log', () {
    test('records an error once and finds its event', () {
      final log = DiagnosticsLog();
      final error = StateError('boom');
      final event = log.record(DiagnosticKind.parse, where: 'x', error: error);
      expect(
        log.record(DiagnosticKind.provider, where: 'y', error: error),
        isNull,
      );
      expect(log.eventFor(error), same(event));
      expect(log.events, hasLength(1));
    });

    test('keeps only the last ones', () {
      final log = DiagnosticsLog(capacity: 2);
      for (var i = 0; i < 3; i++) {
        log.record(DiagnosticKind.crash, where: '$i', error: StateError('e'));
      }
      expect(log.events.map((e) => e.where), ['1', '2']);
    });

    test('the fingerprint ignores the numbers that change', () {
      DiagnosticEvent at(String where) => DiagnosticEvent(
        time: DateTime(2026),
        kind: DiagnosticKind.http,
        where: where,
        type: 'HTTP 500',
        message: '',
      );
      expect(at('GET a/207').fingerprint, at('GET a/208').fingerprint);
      expect(at('GET a').fingerprint, isNot(at('GET b').fingerprint));
    });

    test('removes the personal strings from the messages', () {
      final log = DiagnosticsLog()..personal = ['Mario'];
      final event = log.record(
        DiagnosticKind.parse,
        where: 'x',
        error: StateError('No row for Mario'),
        stack: fromApp,
      );
      expect(event!.message, 'No row for [nome]');
    });

    test('keeps the messages of the app only', () {
      final log = DiagnosticsLog();
      DiagnosticEvent? of(Object error, StackTrace stack) => log.record(
        DiagnosticKind.provider,
        where: 'p',
        error: error,
        stack: stack,
      );

      expect(
        of(StateError('Receipt not found'), fromApp)!.message,
        'Receipt not found',
      );
      // jsonDecode quotes the answer it couldn't read.
      Object? json;
      StackTrace? jsonStack;
      try {
        jsonDecode('{"name": "Mario Rossi", ');
      } catch (e, s) {
        (json, jsonStack) = (e, s);
      }
      final library = of(json!, jsonStack!)!;
      expect(library.type, 'FormatException');
      expect(library.message, isEmpty);
      // Flutter and the other libraries: the type only.
      expect(
        of(
          FlutterError('A RenderFlex overflowed: Text("Mario Rossi")'),
          StackTrace.fromString('#0 f (package:flutter/src/x.dart:1:1)'),
        )!.message,
        isEmpty,
      );
    });

    test('of an ArgumentError, never the value', () {
      final error = ArgumentError.value(
        'https://studente.unimi.it/x?ticket=ST-1',
        'url',
        'Not a read-only exam page',
      );
      expect(appMessage(error, fromApp), 'url: Not a read-only exam page');
    });
  });

  test('forgets the events and the strings when the session ends', () {
    final log = DiagnosticsLog()..remember(['Mario', '']);
    log.record(DiagnosticKind.crash, where: 'x', error: StateError('e'));
    expect(log.personal, ['Mario']);
    log.forget();
    expect(log.events, isEmpty);
    expect(log.personal, isEmpty);
  });

  test('a table error names only known columns, never the headers', () {
    final message = UnimiHtmlParser.knownColumns(
      ['ANALISI MATEMATICA 28/30', 'CFU'],
      ['Insegnamento e codice', 'CFU'],
    );
    expect(message, 'CFU');
    expect(UnimiHtmlParser.knownColumns(['Mario'], ['CFU']), 'none');
  });

  group('skeleton', () {
    test('has the tags of the page but none of its text', () {
      final skeleton = htmlSkeleton(homeHtml);
      expect(skeleton, isNotEmpty);
      for (final word
          in RegExp(r'>([^<>]{4,})<')
              .allMatches(homeHtml)
              .map((m) => m.group(1)!.trim())
              .where((w) => w.length > 3)) {
        expect(skeleton, isNot(contains(word)));
      }
    });

    test('writes runs of alike siblings once', () {
      expect(
        htmlSkeleton('<body><ul><li>a</li><li>b</li><li>c</li></ul></body>'),
        'ul\n  li ×3\n',
      );
    });

    test('works on the result pages', () {
      expect(htmlSkeleton(examResultsHtml), contains('table'));
    });
  });

  group('report', () {
    final event = DiagnosticEvent(
      time: DateTime(2026, 12, 28, 10, 30),
      kind: DiagnosticKind.parse,
      where: 'parseExamResults',
      type: 'FormatException',
      message: 'Unknown results table',
      stack: const ['data/scraping/unimi_html_parser.dart:464'],
      skeleton: 'table.results\n',
    );

    test('has the error, the system and the fingerprint', () {
      final report = composeReport(
        description: 'La lista dei voti è vuota',
        app: app,
        event: event,
      );
      expect(report.automatic, isTrue);
      expect(report.title, 'FormatException in parseExamResults');
      expect(report.body, contains('ios 18.2'));
      expect(report.body, contains('unimi_html_parser.dart:464'));
      expect(report.body, contains('table.results'));
      expect(report.body, contains('fp-${event.fingerprint}'));
      expect(report.fingerprint, event.fingerprint);
    });

    test('without the technical details, only the words', () {
      final report = composeReport(
        description: 'Non va',
        app: app,
        event: event,
        recent: [event],
        technical: false,
      );
      expect(report.body, isNot(contains('parseExamResults')));
      expect(report.fingerprint, isNull);
      expect(report.title, 'Non va');
    });

    test('a long description keeps the sections and the fingerprint', () {
      final report = composeReport(
        description: 'x' * (maxBodyLength * 2),
        app: app,
        event: event,
        recent: List.filled(30, event),
      );
      expect(report.body.length, lessThanOrEqualTo(maxBodyLength));
      expect(report.body, contains('### Environment'));
      expect(report.body, contains('fp-${event.fingerprint}'));
    });

    test('a description cut after a tax code is cleaned first', () {
      final report = composeReport(
        description: '${'x' * (maxDescriptionLength - 10)} RSSMRA85T10A562S',
        app: app,
      );
      expect(report.body, isNot(contains('RSSMRA85')));
    });

    test('never has the personal strings', () {
      final report = composeReport(
        description: 'Sono Mario Rossi, matricola 987654',
        app: app,
        personal: ['Mario', 'Rossi'],
      );
      expect(report.body, isNot(contains('Mario')));
      expect(report.body, isNot(contains('987654')));
      expect(report.automatic, isFalse);
    });
  });

  test('no network and an expired session are not reported', () {
    final offline = DioException(
      requestOptions: RequestOptions(),
      type: DioExceptionType.connectionError,
    );
    expect(isReportable(offline), isFalse);
    expect(isReportable(const SessionExpiredException()), isFalse);
    expect(isReportable(StateError('x')), isTrue);
    expect(isReportable(null), isTrue);
  });

  group('observer', () {
    Future<DiagnosticsLog> fail(Object error) async {
      final log = DiagnosticsLog();
      final provider = FutureProvider<int>(
        (ref) async => throw error,
        name: 'failingProvider',
      );
      final container = ProviderContainer(
        observers: [DiagnosticsObserver(log)],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      await expectLater(container.read(provider.future), throwsA(error));
      return log;
    }

    test('records the providers that fail', () async {
      final log = await fail(StateError('boom'));
      expect(log.last?.where, 'failingProvider');
      expect(log.last?.kind, DiagnosticKind.provider);
    });

    test('not an expired session', () async {
      final log = await fail(const SessionExpiredException());
      expect(log.events, isEmpty);
    });

    Future<(DiagnosticsLog, Object)> failBelow(Object error) async {
      final log = DiagnosticsLog();
      final below = FutureProvider<int>(
        (ref) async => throw error,
        name: 'belowProvider',
      );
      final above = FutureProvider<int>(
        (ref) => ref.watch(below.selectAsync((n) => n + 1)),
        name: 'aboveProvider',
      );
      final container = ProviderContainer(
        observers: [DiagnosticsObserver(log)],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      Object? seen;
      try {
        await container.read(above.future);
      } catch (e) {
        seen = e;
      }
      return (log, seen!);
    }

    test('the error of a dependency, once, where it failed', () async {
      final error = StateError('boom');
      final (log, seen) = await failBelow(error);
      expect(log.events, hasLength(1));
      expect(log.last?.where, 'belowProvider');
      expect(log.last?.type, 'StateError');
      expect(log.eventFor(seen), same(log.last));
    });

    test('not an expired session or no network behind a dependency', () async {
      for (final error in <Object>[
        const SessionExpiredException(),
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      ]) {
        final (log, seen) = await failBelow(error);
        expect(log.events, isEmpty);
        expect(isReportable(seen), isFalse);
      }
    });
  });

  test('the interceptor keeps the path, not the query or the page', () async {
    final log = DiagnosticsLog();
    final dio = Dio()
      ..httpClientAdapter = _StatusAdapter(404)
      ..interceptors.add(DiagnosticsInterceptor(log));
    await expectLater(
      dio.get<String>('https://unimia.unimi.it/portal/a?ticket=ST-123'),
      throwsA(isA<DioException>()),
    );
    final event = log.last!;
    expect(event.where, 'GET unimia.unimi.it/portal/a');
    expect(event.type, 'HTTP 404');
    expect(event.message, isEmpty);
  });
}
