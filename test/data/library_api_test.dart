import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/library/library_api.dart';
import 'package:open_statale/data/library/library_json_parser.dart';
import 'package:open_statale/data/scraping/scraping_unimi_data_source.dart';
import 'package:open_statale/data/scraping/unimi_http_client.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/rome_time.dart';

import 'library_fixtures.dart';

/// A request the app made, with its JSON body if it had one.
typedef _Request = ({String method, Uri uri, Object? body, Map headers});

/// Answers each request from [respond]; records every request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(
    String method,
    Uri uri,
    Object? body,
    Map<String, dynamic> headers,
  )
  respond;
  final requests = <_Request>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object? body;
    if (requestStream != null) {
      final bytes = await requestStream.expand((b) => b).toList();
      final text = utf8.decode(bytes);
      body = text.isEmpty ? null : jsonDecode(text);
    }
    requests.add((
      method: options.method,
      uri: options.uri,
      body: body,
      headers: options.headers,
    ));
    return respond(options.method, options.uri, body, options.headers);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String json, [int status = 200]) => ResponseBody.fromString(
  json,
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _page(String html, {Map<String, List<String>>? headers}) =>
    ResponseBody.fromString(
      html,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/html; charset=utf-8'],
        ...?headers,
      },
    );

ResponseBody _redirect(String location, {String? cookie}) =>
    ResponseBody.fromBytes(
      const [],
      302,
      headers: {
        'location': [location],
        'set-cookie': [?cookie],
      },
    );

/// A JWT like the portal's, with invented claims and no valid signature.
final _jwt = [
  base64Url.encode(utf8.encode('{"typ":"JWT","alg":"HS256"}')),
  base64Url
      .encode(
        utf8.encode(
          jsonEncode({
            'matricola': '123456',
            'name': 'MARIO',
            'surname': 'ROSSI',
            'cognome_nome': 'Rossi Mario',
            'codice_fiscale': 'RSSMRA00A01F205X',
            'email': 'mario.rossi@studenti.unimi.it',
            'phone': null,
            'provider': 'CAS',
            'user_type': 'S',
          }),
        ),
      )
      .replaceAll('=', ''),
  'signature',
].join('.');

const _api = LibraryApi.apiUrl;

/// The portal with the CAS session still valid: [api] answers the API calls
/// (path after `portalePlanningAPI/`, with the query). The library in the
/// `entry-filters` cookie is added to the path as ` area=<id>`.
_FakeAdapter _portal(
  ResponseBody Function(String method, String path, Object? body) api, {
  bool casExpired = false,
}) => _FakeAdapter((method, uri, body, headers) {
  final url = uri.toString();
  if (url == LibraryApi.loginUrl) {
    return casExpired
        ? _redirect('https://cas.unimi.it/login?service=x')
        : _redirect('https://cas.unimi.it/login?service=x&sso=1');
  }
  if (url.startsWith('https://cas.unimi.it/login')) {
    return casExpired
        ? _page('<form id="fm1"></form>')
        : _redirect('${LibraryApi.loginUrl}?ticket=ST-1');
  }
  if (url.startsWith('${LibraryApi.loginUrl}?ticket=')) {
    return _page(
      '<script type="text/javascript">'
      'window.location="${_api}api/auth/me/$_jwt"</script>',
    );
  }
  if (url == '${_api}api/auth/me/$_jwt') {
    return _redirect(
      'https://prenotabiblio.sba.unimi.it/portalePlanning/welcome',
      cookie: 'user=$_jwt; path=/',
    );
  }
  if (url.endsWith('/portalePlanning/welcome')) return _page('<html></html>');
  if (url.startsWith(_api)) {
    final filter = RegExp(r'entry-filters=([^;]+)')
        .firstMatch('${headers['cookie'] ?? ''}')
        ?.group(1);
    final area = filter == null
        ? null
        : (jsonDecode(Uri.decodeComponent(filter)) as Map)['area']['id'];
    final path = url.substring(_api.length);
    return api(method, area == null ? path : '$path area=$area', body);
  }
  throw DioException(requestOptions: RequestOptions(path: url));
});

ScrapingUnimiDataSource _source(_FakeAdapter adapter, [CookieJar? jar]) =>
    ScrapingUnimiDataSource(
      cookieJarFactory: () async => jar ?? CookieJar(),
      dio: Dio()..httpClientAdapter = adapter,
      libraryQrStore: () async => null,
    );

LibraryRoom _room(int id) => LibraryJsonParser.parseCatalog(
  areas: jsonDecode(areasJson),
  roomsByLibrary: roomsByLibrary(),
).rooms.firstWhere((r) => r.id == id);

List<_Request> _apiCalls(_FakeAdapter adapter, String prefix) => [
  for (final r in adapter.requests)
    if (r.uri.toString().startsWith('$_api$prefix')) r,
];

void main() {
  test('loads the public catalog without logging in', () async {
    final adapter = _portal(
      (method, path, body) => switch (path) {
        final p when p.startsWith('api/servizi/2 area=') => _json(
          jsonEncode(roomsByLibrary()[int.parse(p.split('=').last)] ?? {}),
        ),
        'api/aree/2' => _json(areasJson),
        'api/servizi/2?brevi=true' => _json(shortServicesJson),
        'api/aree/2?brevi=true' => _json(shortAreasJson),
        _ => _json('{}', 404),
      },
    );
    final catalog = await _source(adapter).fetchLibraryCatalog();

    // Each library is asked for its own rooms, as the portal's page does.
    final egittologia = catalog.libraries.firstWhere((l) => l.id == 34);
    expect(egittologia.rooms.map((r) => r.id), [30]);
    expect(egittologia.rooms.single.libraryId, 34);
    expect(
      _apiCalls(adapter, 'api/servizi/2').where((r) => r.uri.query.isEmpty),
      hasLength(jsonDecode(areasJson)['aree'].length),
    );
    expect(catalog.accessPass?.id, 176);
    expect(
      adapter.requests.where((r) => r.uri.toString() == LibraryApi.loginUrl),
      isEmpty,
    );
  });

  test('logs in through the CAS single sign-on and reads the times', () async {
    final jar = CookieJar();
    final adapter = _portal(
      (method, path, body) => path.startsWith('api/entry/64/schedule/')
          ? _json(dayScheduleJson)
          : _json('{}', 404),
    );
    final slots = await _source(adapter, jar).fetchLibrarySlots(
      _room(64),
      DateTime(2026, 12, 21),
      const Duration(hours: 1),
    );

    expect(slots, hasLength(4));
    final call = _apiCalls(adapter, 'api/entry/64/schedule/').single;
    expect(
      call.uri.path,
      '/portalePlanningAPI/api/entry/64/schedule/2026-12-21/60/3600',
    );
    expect(call.uri.queryParameters['user_primary'], 'RSSMRA00A01F205X');
    // Like the portal's page: the user is known by the cookie, not a key.
    expect(call.headers['Authorization'], isNull);
    final cookies = await jar.loadForRequest(Uri.parse(_api));
    expect(cookies.map((c) => c.name), contains('user'));
  });

  test('reports an expired single sign-on', () async {
    final adapter = _portal(
      (method, path, body) => _json(dayScheduleJson),
      casExpired: true,
    );
    expect(
      _source(adapter).fetchLibrarySlots(
        _room(64),
        DateTime(2026, 12, 21),
        const Duration(hours: 1),
      ),
      throwsA(isA<SessionExpiredException>()),
    );
  });

  test('books a seat and confirms it, as the portal does', () async {
    final adapter = _portal(
      (method, path, body) => switch (path) {
        final p when p.startsWith('api/entry/30/schedule/') => _json(
          dayScheduleJson,
        ),
        'api/cliente/biblio/formData/30' => _json(formDataJson),
        'api/entry/store' => _json(storeJson),
        'api/entry/confirm/4823771' => _json(confirmJson),
        _ => _json('{}', 404),
      },
    );
    final room = _room(30);
    final slot = LibrarySlot(
      room: room,
      start: romeClock(DateTime.fromMillisecondsSinceEpoch(1797930000 * 1000)),
      end: romeClock(DateTime.fromMillisecondsSinceEpoch(1797933600 * 1000)),
      available: 8,
    );
    final booking = await _source(adapter)
        .bookLibrarySeat(slot, recaptchaToken: 'captcha-token');

    expect(booking.code, '7F3A21');
    expect(booking.qrCode, isNotNull);
    final store = _apiCalls(adapter, 'api/entry/store').single;
    expect(store.method, 'POST');
    expect(store.body, {
      'reservation_number': 0,
      'cliente': 'biblio',
      'start_time': 1797930000,
      'end_time': 1797933600,
      'durata': 3600,
      'entry_type': 30,
      'area': 34,
      'public_primary': 'RSSMRA00A01F205X',
      'utente': {
        'codice_fiscale': 'RSSMRA00A01F205X',
        'cognome_nome': 'Rossi Mario',
        'email': 'mario.rossi@studenti.unimi.it',
      },
      'servizio': <String, Object?>{},
      'backoffice': <String, Object?>{},
      'risorsa': null,
      'recaptchaToken': 'captcha-token',
      'timezone': 'Europe/Rome',
    });
    // Without it the portal drops the booking after a while.
    expect(_apiCalls(adapter, 'api/entry/confirm/4823771'), hasLength(1));
  });

  test('generates the QR access pass until closing time', () async {
    final adapter = _portal(
      (method, path, body) => switch (path) {
        final p when p.startsWith('api/entry/176/schedule/') => _json(
          passScheduleJson,
        ),
        'api/cliente/biblio/formData/176' => _json(formDataJson),
        'api/entry/store' => _json(storeJson),
        final p when p.startsWith('api/entry/confirm/') => _json(confirmJson),
        _ => _json('{}', 404),
      },
    );
    const pass = LibraryRoom(
      id: 176,
      name: 'Accesso tramite QR Code',
      libraryId: 79,
    );
    final http = UnimiHttpClient(
      cookieJar: CookieJar(),
      dio: Dio()..httpClientAdapter = adapter,
    );
    await LibraryApi(() async => http).createAccessPass(
      pass,
      recaptchaToken: 't',
      now: DateTime(2026, 12, 18, 13, 5),
    );

    final schedule = _apiCalls(adapter, 'api/entry/176/schedule/').single;
    expect(schedule.uri.path, endsWith('/2026-12-18/79/0'));
    final store = _apiCalls(adapter, 'api/entry/store').single.body! as Map;
    expect(store['durata'], 'max');
    expect(_apiCalls(adapter, 'api/entry/confirm/'), hasLength(1));
    expect(store['area'], 79);
    expect(
      store['start_time'],
      DateTime.utc(2026, 12, 18, 12, 1).millisecondsSinceEpoch ~/ 1000,
    );
    expect(
      store['end_time'],
      DateTime.utc(2026, 12, 18, 22).millisecondsSinceEpoch ~/ 1000,
    );
  });

  test('shows the reason when the portal refuses a booking', () async {
    final adapter = _portal(
      (method, path, body) => switch (path) {
        'api/cliente/biblio/formData/30' => _json(formDataJson),
        'api/entry/store' => _json(
          '{"message":"Hai già una prenotazione in questa fascia oraria"}',
          422,
        ),
        _ => _json('{}', 404),
      },
    );
    final room = _room(30);
    expect(
      _source(adapter).bookLibrarySeat(
        LibrarySlot(
          room: room,
          start: DateTime(2026, 12, 22, 10),
          end: DateTime(2026, 12, 22, 11),
        ),
        recaptchaToken: 't',
      ),
      throwsA(
        isA<LibraryBookingException>().having(
          (e) => e.message,
          'message',
          'Hai già una prenotazione in questa fascia oraria',
        ),
      ),
    );
  });

  test('reads every page of the bookings, newest first', () async {
    final adapter = _portal(
      (method, path, body) => switch (path) {
        'api/reservations/2?page=1' => _json(reservationsPage1Json),
        'api/reservations/2?page=2' => _json(reservationsPage2Json),
        _ => _json('{}', 404),
      },
    );
    final bookings = await _source(adapter).fetchLibraryReservations();

    expect(bookings.map((b) => b.code), ['9C1D2E', '60EA7B']);
    final first = _apiCalls(adapter, 'api/reservations/').first;
    expect(first.body, {'user': _jwt, 'filters': <String, Object?>{}});
    // These go through the portal's global client, which sends its key.
    expect(first.headers['Authorization'], startsWith('Bearer '));
  });

  test('cancels a booking with the user as key', () async {
    final adapter = _portal((method, path, body) => _json('{"success":true}'));
    await _source(adapter).cancelLibraryReservation(
      LibraryReservation(
        code: '7F3A21',
        start: DateTime(2026, 12, 22, 10),
        end: DateTime(2026, 12, 22, 11),
      ),
    );
    final call = _apiCalls(adapter, 'api/entry/delete/').single;
    expect(call.method, 'POST');
    expect(call.uri.path, endsWith('/api/entry/delete/7F3A21'));
    expect(call.uri.queryParameters['chiave'], 'RSSMRA00A01F205X');
    // Without it the portal answers "Unauthorized origin".
    expect(call.headers['Origin'], 'https://prenotabiblio.sba.unimi.it');
  });

  test(
    'keeps the QR code of a seat, which the portal sends only once',
    () async {
      final dir = Directory.systemTemp.createTempSync('library_qr');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      ScrapingUnimiDataSource source() => ScrapingUnimiDataSource(
        cookieJarFactory: () async => CookieJar(),
        dio: Dio()
          ..httpClientAdapter = _portal(
            (method, path, body) => switch (path) {
              'api/cliente/biblio/formData/30' => _json(formDataJson),
              'api/entry/store' => _json(storeJson),
              final p when p.startsWith('api/entry/confirm/') => _json(
                confirmJson,
              ),
              final p when p.startsWith('api/entry/manage/') => _json(
                manageJson.replaceFirst(
                  RegExp(r'"qr_code":"[^"]*"'),
                  '"qr_code":null',
                ),
              ),
              _ => _json('{}', 404),
            },
          ),
        libraryQrStore: () async => dir,
      );
      final booking = await source().bookLibrarySeat(
        LibrarySlot(
          room: _room(30),
          start: DateTime(2026, 12, 22, 10),
          end: DateTime(2026, 12, 22, 11),
        ),
        recaptchaToken: 't',
      );

      // Even after a restart of the app.
      final later = source();
      final detail = await later.fetchLibraryReservationDetail(
        LibraryReservation(
          code: booking.code,
          start: booking.start,
          end: booking.end,
        ),
      );
      expect(detail.qrCode, booking.qrCode);

      await later.logout();
      expect(dir.existsSync(), isFalse);
    },
  );

  test('downloads the PDF, refusing anything else', () async {
    var pdf = true;
    final adapter = _portal(
      (method, path, body) => switch (path) {
        'api/entry/pdf/4823771' => ResponseBody.fromBytes(
          utf8.encode(pdf ? '%PDF-1.4 ...' : '<html>error</html>'),
          200,
        ),
        final p when p.startsWith('api/entry/manage/') => _json(manageJson),
        _ => _json('{}', 404),
      },
    );
    final booking = LibraryReservation(
      code: '7F3A21',
      start: DateTime(2026, 12, 22, 10),
      end: DateTime(2026, 12, 22, 11),
    );
    final source = _source(adapter);
    final bytes = await source.fetchLibraryReservationPdf(booking);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');

    pdf = false;
    expect(
      source.fetchLibraryReservationPdf(booking),
      throwsA(isA<StateError>()),
    );
  });
}
