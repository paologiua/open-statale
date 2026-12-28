import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/data/library/library_json_parser.dart';
import 'package:open_statale/data/scraping/unimi_http_client.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/rome_time.dart';

/// Client of the library booking portal, prenotabiblio.sba.unimi.it
/// (EasyStaff "portalePlanning"), which talks to its JSON API the way the
/// portal's own web page does.
///
/// It shares the cookies of the unimia client, so the CAS single sign-on
/// logs in without asking for the credentials again: the portal then keeps
/// the user in a `user` cookie holding a JWT.
class LibraryApi {
  /// [qrStore] is where the QR codes of the bookings are kept: null keeps
  /// them in memory only.
  LibraryApi(this._http, {Future<Directory?> Function()? qrStore})
    : _qrStore = qrStore ?? (() async => null);

  final Future<UnimiHttpClient> Function() _http;
  final Future<Directory?> Function() _qrStore;

  /// QR codes of the bookings made in the app, by booking code. The portal
  /// sends the QR of a seat only when it is booked, so the app keeps it.
  final _qrCodes = <String, Uint8List>{};

  static const loginUrl =
      'https://prenotabiblio.sba.unimi.it/auth/auth_planning.php';
  static const apiUrl =
      'https://prenotabiblio.sba.unimi.it/portalePlanningAPI/';
  static const _client = 'biblio';
  static const _clientId = 2;

  /// The public key the portal's web page sends on the requests made with
  /// its global HTTP client: only those, the others would be refused.
  static const _apiKey =
      'Bearer eyJpdiI6IjlSOWp2S1pRazlaT2FXbTR6ZnhKOVE9PSIsInZhbHVlIjoiM2JnbGpa'
      'TUd4RGJIeHB5d1I5N1Y2UT09Ii';

  /// Sent like the portal's page does: it refuses some requests, such as
  /// cancelling a booking, from any other origin.
  static const _jsonHeaders = {
    'Accept': 'application/json',
    'X-APP-LOCALE': 'it',
    'Referer': 'https://prenotabiblio.sba.unimi.it/portalePlanning/biblio',
  };
  static const _origin = 'https://prenotabiblio.sba.unimi.it';

  Future<_User>? _user;

  /// Forgets who is logged in, before someone logs in by hand: it may be
  /// another student. The QR codes stay, the portal wouldn't send them again;
  /// they are only shown with the bookings of their owner.
  void forgetUser() => _user = null;

  /// Forgets the portal session and the saved QR codes, for a logout.
  Future<void> reset() async {
    _user = null;
    _qrCodes.clear();
    try {
      final dir = await _qrStore();
      if (dir != null && dir.existsSync()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Nothing to delete.
    }
  }

  Future<void> _saveQr(LibraryReservation booking) async {
    final qr = booking.qrCode;
    if (qr == null) return;
    _qrCodes[booking.code] = qr;
    try {
      final dir = await _qrStore();
      if (dir == null) return;
      await dir.create(recursive: true);
      await File('${dir.path}/${_fileName(booking.code)}.png').writeAsBytes(qr);
    } on FileSystemException {
      // Kept in memory for this session at least.
    }
  }

  Future<Uint8List?> _savedQr(String code) async {
    if (_qrCodes[code] case final qr?) return qr;
    try {
      final dir = await _qrStore();
      final file = File('${dir?.path}/${_fileName(code)}.png');
      if (dir == null || !file.existsSync()) return null;
      return _qrCodes[code] = await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  static String _fileName(String code) =>
      code.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_');

  Future<LibraryCatalog> fetchCatalog() async {
    final [areas, shortServices, shortAreas] = await Future.wait([
      _get('api/aree/$_clientId'),
      _get('api/servizi/$_clientId?brevi=true'),
      _get('api/aree/$_clientId?brevi=true'),
    ]);
    final libraries = LibraryJsonParser.parseLibraries(areas);
    final roomsByLibrary = <int, Object?>{};
    // A few at a time, like a student opening the libraries one by one.
    for (var i = 0; i < libraries.length; i += 4) {
      final batch = libraries.skip(i).take(4).toList();
      final rooms = await Future.wait([for (final l in batch) _roomsOf(l)]);
      for (final (j, library) in batch.indexed) {
        roomsByLibrary[library.id] = rooms[j];
      }
    }
    return LibraryJsonParser.parseCatalog(
      areas: areas,
      roomsByLibrary: roomsByLibrary,
      shortServices: shortServices,
      shortAreas: shortAreas,
    );
  }

  /// `api/servizi/2` lists the rooms of the library in the `entry-filters`
  /// cookie, which the portal's page sets when a library is chosen.
  Future<Object?> _roomsOf(Library library) {
    final filter = jsonEncode({
      'area': {'id': library.id},
    });
    return _get(
      'api/servizi/$_clientId',
      headers: {'cookie': 'entry-filters=${Uri.encodeComponent(filter)}'},
    );
  }

  /// The days from today on with free times for bookings of [duration],
  /// in this month and the next one.
  Future<List<DateTime>> fetchDays(
    LibraryRoom room,
    Duration duration, {
    DateTime? today,
  }) async {
    final now = today ?? romeNow();
    final start = DateTime(now.year, now.month, now.day);
    final months = [
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    ];
    final days = <DateTime>[];
    for (final month in months) {
      final found = await _get(
        'api/entry/${room.id}/schedule/${_month(month)}/${_library(room)}/'
        '${_seconds(duration)}',
        user: true,
      );
      days.addAll(LibraryJsonParser.parseDays(found));
    }
    return days.where((d) => !d.isBefore(start)).toSet().toList()..sort();
  }

  /// The times of [day] at which a booking of [duration] can start.
  Future<List<LibrarySlot>> fetchSlots(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  ) async {
    final json = await _get(
      'api/entry/${room.id}/schedule/${_day(day)}/${_library(room)}/'
      '${_seconds(duration)}',
      user: true,
    );
    return LibraryJsonParser.parseSlots(json, room);
  }

  /// Books [slot] and confirms it, as the portal does.
  Future<LibraryReservation> book(
    LibrarySlot slot, {
    required String recaptchaToken,
  }) => _store(
    slot.room,
    slot.start,
    slot.end,
    duration: slot.duration.inSeconds,
    recaptchaToken: recaptchaToken,
  );

  /// A QR access pass for the libraries with free access, valid from now to
  /// closing time today.
  Future<LibraryReservation> createAccessPass(
    LibraryRoom pass, {
    required String recaptchaToken,
    DateTime? now,
  }) async {
    final today = now ?? romeNow();
    final json = await _get(
      'api/entry/${pass.id}/schedule/${_day(today)}/${_library(pass)}/0',
      user: true,
    );
    final slot = LibraryJsonParser.parseSlots(
      json,
      pass,
    ).where((s) => s.available > 0 && s.end.isAfter(today)).firstOrNull;
    if (slot == null) {
      throw const LibraryBookingException(
        'Oggi non è più possibile generare il QR code: le biblioteche sono '
        'chiuse.',
      );
    }
    return _store(
      pass,
      slot.start,
      slot.end,
      duration: 'max',
      recaptchaToken: recaptchaToken,
    );
  }

  Future<LibraryReservation> _store(
    LibraryRoom room,
    DateTime start,
    DateTime end, {
    required Object duration,
    required String recaptchaToken,
  }) async {
    final user = await _session();
    final library = _library(room);
    final fields = await _formFields(room, user);
    final response = await _post('api/entry/store', {
      'reservation_number': 0,
      'cliente': _client,
      'start_time': _epoch(start),
      'end_time': _epoch(end),
      'durata': duration,
      'entry_type': room.id,
      'area': library,
      'public_primary': user.fiscalCode,
      'utente': fields.user,
      'servizio': fields.service,
      'backoffice': <String, Object>{},
      'risorsa': null,
      'recaptchaToken': recaptchaToken,
      'timezone': 'Europe/Rome',
    });
    final booking = LibraryJsonParser.parseStored(
      response,
      room.inLibrary(Library(id: library, name: room.libraryName)),
    );
    // The portal's "Conferma" step: until then the booking is only held,
    // and it is dropped after a while.
    if (booking.entryId case final entry?) {
      await _post('api/entry/confirm/$entry', null);
    }
    await _saveQr(booking);
    return booking;
  }

  /// The fields of the booking form, filled from the portal's own login
  /// data: the user's name, tax code and email.
  Future<({Map<String, Object?> user, Map<String, Object?> service})>
  _formFields(LibraryRoom room, _User user) async {
    final form = await _get('api/cliente/$_client/formData/${room.id}');
    final values = {
      'user': <String, Object?>{},
      'service': <String, Object?>{},
    };
    for (final field in form is List ? form : const []) {
      if (field is! Map) continue;
      final code = '${field['codice'] ?? ''}';
      final section = switch ('${field['posizione']}') {
        '1' => values['user']!,
        '2' => values['service']!,
        _ => null,
      };
      if (code.isEmpty || section == null) continue;
      final value = user.claims['${field['valore_auth'] ?? code}'];
      if (value == null && '${field['obbligatorio']}' == '1') {
        throw const LibraryBookingException(
          'Questa sala chiede dati che l\'app non conosce: prenota dal sito '
          'del Servizio Bibliotecario.',
        );
      }
      section[code] = value;
    }
    return (user: values['user']!, service: values['service']!);
  }

  /// All the bookings of the user, newest first.
  Future<List<LibraryReservation>> fetchReservations() async {
    final user = await _session();
    final all = <LibraryReservation>[];
    var lastPage = 1;
    // A cap, in case the portal ever answers with a wrong page count.
    for (var page = 1; page <= lastPage && page <= 20; page++) {
      final json = await _post('api/reservations/$_clientId?page=$page', {
        'user': user.jwt,
        'filters': <String, Object>{},
      }, apiKey: true);
      final parsed = LibraryJsonParser.parseReservations(json);
      all.addAll(parsed.items);
      lastPage = parsed.lastPage;
    }
    return all..sort((a, b) => b.start.compareTo(a.start));
  }

  /// [reservation] with its entry id and QR code.
  Future<LibraryReservation> fetchDetail(LibraryReservation reservation) async {
    final user = await _session();
    final json = await _get(
      'api/entry/manage/${Uri.encodeComponent(reservation.code)}'
      '?chiave=${Uri.encodeQueryComponent(user.fiscalCode)}',
    );
    final detail = LibraryJsonParser.parseManage(json);
    return reservation.withDetail(
      entryId: detail.entryId,
      qrCode: detail.qrCode ?? await _savedQr(reservation.code),
    );
  }

  Future<void> cancel(LibraryReservation reservation) async {
    final user = await _session();
    await _post(
      'api/entry/delete/${Uri.encodeComponent(reservation.code)}'
      '?chiave=${Uri.encodeQueryComponent(user.fiscalCode)}',
      null,
    );
  }

  Future<Uint8List> fetchPdf(LibraryReservation reservation) async {
    final entry =
        reservation.entryId ?? (await fetchDetail(reservation)).entryId;
    if (entry == null) throw StateError('Booking not found');
    final bytes = await _bytes('api/entry/pdf/$entry');
    if (!_startsWith(bytes, '%PDF')) throw StateError('Not a PDF');
    return bytes;
  }

  static int _library(LibraryRoom room) =>
      room.libraryId ??
      (throw const LibraryBookingException(
        'Non riesco a trovare questa sala sul portale delle biblioteche.',
      ));

  /// The logged-in user, logging in through the CAS single sign-on first.
  Future<_User> _session() =>
      _user ??= _login().catchError((Object e, StackTrace stack) {
        _user = null;
        // With its own stack: problem reports tell where it came from.
        Error.throwWithStackTrace(e, stack);
      });

  Future<_User> _login() async {
    final http = await _http();
    final page = await http.get(loginUrl);
    if (_isCasLogin(page.realUri)) throw const SessionExpiredException();
    // The page sends the browser to ".../api/auth/me/<JWT>", which stores
    // the JWT in the `user` cookie.
    final match = RegExp(
      r'''window\.location\s*=\s*["']([^"']+/api/auth/me/([\w.-]+))["']''',
    ).firstMatch(page.data ?? '');
    if (match == null) throw StateError('Library login failed');
    final meUrl = match.group(1)!;
    if (!meUrl.startsWith(apiUrl)) throw StateError('Unexpected login URL');
    await http.get(meUrl);
    final user = _User.fromJwt(match.group(2)!);
    // The portal knows the tax code, which the rest of the app doesn't.
    DiagnosticsLog.shared.remember(user.personal);
    return user;
  }

  static bool _isCasLogin(Uri uri) =>
      uri.host == 'cas.unimi.it' && uri.path.startsWith('/login');

  /// With [user], the request is made as the logged-in user, who is named
  /// in the query (`user_primary`) as the portal's page does.
  Future<Object?> _get(
    String path, {
    bool user = false,
    Map<String, String> headers = const {},
  }) async {
    var url = '$apiUrl$path';
    if (user) {
      final primary = Uri.encodeQueryComponent((await _session()).fiscalCode);
      url += '${path.contains('?') ? '&' : '?'}user_primary=$primary';
    }
    final http = await _http();
    final response = await _retrying(
      user,
      () => http.get(url, headers: {..._jsonHeaders, ...headers}),
    );
    return _decode(response);
  }

  Future<Object?> _post(
    String path,
    Object? body, {
    bool apiKey = false,
  }) async {
    await _session();
    final http = await _http();
    final response = await _retrying(
      true,
      () => http.postJson(
        '$apiUrl$path',
        body,
        headers: {
          ..._jsonHeaders,
          'Origin': _origin,
          if (apiKey) 'Authorization': _apiKey,
        },
      ),
    );
    return _decode(response);
  }

  /// Logs in again once if the portal session has expired.
  Future<Response<String>> _retrying(
    bool user,
    Future<Response<String>> Function() request,
  ) async {
    var response = await request();
    if (user && response.statusCode == 401) {
      _user = null;
      await _session();
      response = await request();
      if (response.statusCode == 401) throw const SessionExpiredException();
    }
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    return response;
  }

  Future<Uint8List> _bytes(String path) async {
    final response = await (await _http()).getBytes('$apiUrl$path');
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Download returned ${response.statusCode}');
    }
    return Uint8List.fromList(response.data ?? const []);
  }

  static Object? _decode(Response<String> response) {
    final status = response.statusCode ?? 0;
    Object? json;
    try {
      json = jsonDecode(response.data ?? '');
    } on FormatException {
      json = null;
    }
    if (status >= 400) {
      throw LibraryBookingException(
        LibraryJsonParser.parseError(json) ??
            'Il portale delle biblioteche non ha accettato la richiesta.',
      );
    }
    return json;
  }

  static bool _startsWith(Uint8List bytes, String prefix) =>
      bytes.length >= prefix.length &&
      String.fromCharCodes(bytes.take(prefix.length)) == prefix;

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _month(DateTime d) => '${d.year}-${_two(d.month)}';
  static String _day(DateTime d) => '${_month(d)}-${_two(d.day)}';
  static int _epoch(DateTime d) =>
      romeInstant(d).millisecondsSinceEpoch ~/ 1000;
  static int _seconds(Duration d) => d.inSeconds;
}

/// The user as the portal knows them, from the claims of its JWT.
class _User {
  const _User(this.jwt, this.claims);

  factory _User.fromJwt(String jwt) {
    final parts = jwt.split('.');
    if (parts.length != 3) throw const FormatException('Not a JWT');
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final claims = jsonDecode(payload);
    if (claims is! Map<String, dynamic>) {
      throw const FormatException('Not a JWT');
    }
    return _User(jwt, claims);
  }

  final String jwt;

  /// matricola, name, surname, cognome_nome, codice_fiscale, email...
  final Map<String, dynamic> claims;

  /// What the portal uses as the user's key ("primaria").
  String get fiscalCode => '${claims['codice_fiscale'] ?? ''}';

  /// What must never be in a problem report.
  List<String> get personal => [
    for (final key in const [
      'matricola',
      'name',
      'surname',
      'cognome_nome',
      'codice_fiscale',
      'email',
    ])
      if (claims[key] case final String value when value.isNotEmpty) value,
  ];
}
