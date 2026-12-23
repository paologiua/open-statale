import 'dart:convert';
import 'dart:typed_data';

import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/rome_time.dart';

/// Turns the JSON of the library booking portal (prenotabiblio.sba.unimi.it)
/// into domain models. Pure functions, no I/O.
class LibraryJsonParser {
  const LibraryJsonParser._();

  /// The libraries of `api/aree/2` that students can see, unsorted and
  /// without rooms.
  static List<Library> parseLibraries(Object? areas) => [
    for (final area in _list(areas, 'aree'))
      if (_int(area['public_hidden']) != 1)
        Library(
          id: _int(area['id']) ?? 0,
          name: _string(area['area_name']),
          address: _string(area['address']),
        ),
  ];

  /// [areas] is `api/aree/2`, and [roomsByLibrary] the answer of
  /// `api/servizi/2` for each of its libraries: the portal lists only the
  /// rooms of a library when its id is in the `entry-filters` cookie.
  /// [shortServices] and [shortAreas] are the same with `?brevi=true`,
  /// where the QR access pass is.
  static LibraryCatalog parseCatalog({
    required Object? areas,
    required Map<int, Object?> roomsByLibrary,
    Object? shortServices,
    Object? shortAreas,
  }) {
    final libraries = [
      for (final library in parseLibraries(areas))
        if ([
              for (final service in _list(
                roomsByLibrary[library.id],
                'servizi',
              ))
                if (_int(service['servizio_breve']) != 1)
                  _room(service).inLibrary(library),
            ]
            case final rooms when rooms.isNotEmpty)
          library.withRooms(rooms..sort((a, b) => a.name.compareTo(b.name))),
    ]..sort((a, b) => a.name.compareTo(b.name));

    final passArea = _list(shortAreas, 'aree').firstOrNull;
    final passService = _list(
      shortServices,
      'servizi',
    ).where((s) => _int(s['servizio_breve']) == 1).firstOrNull;
    LibraryRoom? accessPass;
    if (passService != null && passArea != null) {
      accessPass = _room(passService).inLibrary(
        Library(
          id: _int(passArea['id']) ?? 0,
          name: _string(passArea['area_name']),
        ),
      );
    }

    return LibraryCatalog(libraries: libraries, accessPass: accessPass);
  }

  static LibraryRoom _room(Map<String, dynamic> service) {
    final notice = _notice(_string(service['description']));
    final durations = [
      for (final value in (service['durate_select'] as List?) ?? const [])
        if (int.tryParse('$value') case final seconds? when seconds > 0)
          Duration(seconds: seconds),
    ]..sort();
    return LibraryRoom(
      id: _int(service['id']) ?? 0,
      name: _string(service['type']),
      description: notice.text,
      links: notice.links,
      durations: durations,
      seats: _int(service['numero_risorse']) ?? 0,
      access: roomAccess(notice.text),
    );
  }

  static final _free = RegExp(
    r'accesso\b[^.]{0,160}?\sè\s+libero',
    caseSensitive: false,
  );
  static final _closed = RegExp(
    r'rimarr[àa]\s+chius|\sè\s+chius|chius[ao]\s+(fino|per)',
    caseSensitive: false,
  );

  /// Whether a room with the notice [description] is booked, free or closed.
  static RoomAccess roomAccess(String description) {
    if (_closed.hasMatch(description)) return RoomAccess.closed;
    if (_free.hasMatch(description)) return RoomAccess.free;
    return RoomAccess.booking;
  }

  /// The Italian part of a notice (the English one follows an `<hr>`), as
  /// plain text, with its links. The link to the QR access pass is left out:
  /// the app generates the pass itself.
  static ({String text, List<NoticeLink> links}) _notice(String html) {
    if (html.trim().isEmpty) return (text: '', links: const []);
    final italian = html
        .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .split(RegExp(r'<hr\s*/?>', caseSensitive: false))
        .first
        .replaceAll(RegExp(r'<br\s*/?>|</p>', caseSensitive: false), '\n');
    final bs = BeautifulSoup(italian);
    final links = <NoticeLink>[];
    for (final anchor in bs.findAll('a')) {
      final url = anchor.attributes['href']?.trim() ?? '';
      if (!url.startsWith('https://') || url.contains('/servizi_brevi')) {
        continue;
      }
      if (links.any((l) => l.url == url)) continue;
      final label = _clean(anchor.text);
      links.add(NoticeLink(label: label.isEmpty ? url : label, url: url));
    }
    final text = bs.text
        .split('\n')
        .map((line) => _clean(line.replaceAll('\u00a0', ' ')))
        .where((line) => line.isNotEmpty)
        .join('\n');
    return (text: text, links: links);
  }

  static String _clean(String text) =>
      text.replaceAll(RegExp(r'\s+'), ' ').trim();

  /// The days of `api/entry/{room}/schedule/{yyyy-MM}/...` with at least
  /// one free time, in order.
  static List<DateTime> parseDays(Object? json) {
    final schedule = json is Map ? json['schedule'] : null;
    if (schedule is! Map) return const [];
    return [
      for (final MapEntry(:key, :value) in schedule.entries)
        if (value is List && value.isNotEmpty)
          if (DateTime.tryParse('$key') case final day?) day,
    ]..sort();
  }

  /// The times of `api/entry/{room}/schedule/{yyyy-MM-dd}/...`, in order:
  /// `{"schedule": {"2026-12-21": {"09:00-10:00": {"disponibili": 10,
  /// "su": 10, "reserved": false}}}}`.
  static List<LibrarySlot> parseSlots(Object? json, LibraryRoom room) {
    final schedule = json is Map ? json['schedule'] : null;
    if (schedule is! Map) return const [];
    final slots = <LibrarySlot>[];
    for (final MapEntry(key: day, value: times) in schedule.entries) {
      final date = DateTime.tryParse('$day');
      if (date == null || times is! Map) continue;
      for (final MapEntry(key: range, value: info) in times.entries) {
        final match = RegExp(r'^(\d{1,2}):(\d{2})-(\d{1,2}):(\d{2})$')
            .firstMatch('$range');
        if (match == null) continue;
        DateTime at(int hour, int minute) =>
            DateTime(date.year, date.month, date.day, hour, minute);
        final g = [for (var i = 1; i <= 4; i++) int.parse(match.group(i)!)];
        final details = info is Map ? info : const {};
        final reserved = details['reserved'] == true;
        slots.add(
          LibrarySlot(
            room: room,
            start: at(g[0], g[1]),
            end: at(g[2], g[3]),
            available: reserved ? 0 : _int(details['disponibili']) ?? 0,
            total: _int(details['su']) ?? 0,
          ),
        );
      }
    }
    return slots..sort((a, b) => a.start.compareTo(b.start));
  }

  /// One page of `api/reservations/2`, a Laravel paginated list, and the
  /// number of the last page.
  static ({List<LibraryReservation> items, int lastPage}) parseReservations(
    Object? json,
  ) {
    final map = json is Map ? json : const {};
    final meta = map['meta'];
    final items = <LibraryReservation>[];
    for (final item in (map['data'] as List?) ?? const []) {
      if (item is! Map) continue;
      final entry = item['entry'] is Map ? item['entry'] as Map : const {};
      final start = _time(entry['start_time']);
      final end = _time(entry['end_time']);
      final code = _string(item['codice']);
      if (start == null || end == null || code.isEmpty) continue;
      final resource = entry['risorsa'];
      final area = resource is Map && resource['area'] is Map
          ? resource['area'] as Map
          : const {};
      items.add(
        LibraryReservation(
          code: code,
          start: start,
          end: end,
          roomId: _int(entry['servizio_id']),
          roomName: _string(entry['servizio']),
          libraryName: _string(area['area_name']),
          seat: resource is Map ? _string(resource['resource_name']) : '',
          status: _string(item['stato']),
          repeatId: _int(item['repeat_id']),
        ),
      );
    }
    return (
      items: items,
      lastPage: meta is Map ? _int(meta['last_page']) ?? 1 : 1,
    );
  }

  /// The answer of `api/entry/store`: a list with the booking just made.
  static LibraryReservation parseStored(Object? json, LibraryRoom room) {
    final item = json is List ? json.firstOrNull : json;
    if (item is! Map) throw const FormatException('No booking in the answer');
    final start = _time(item['start_time']);
    final end = _time(item['end_time']);
    final code = _string(item['codice_prenotazione']);
    if (start == null || end == null || code.isEmpty) {
      throw const FormatException('Incomplete booking');
    }
    final resource = item['risorsa'];
    return LibraryReservation(
      code: code,
      start: start,
      end: end,
      roomId: room.id,
      roomName: room.name,
      libraryName: room.libraryName,
      seat: resource is Map ? _string(resource['resource_name']) : '',
      status: 'CONFERMATA',
      repeatId: _int(item['repeat_id']),
      entryId: _int(item['entry']),
      qrCode: decodeImage(item['qr_code']),
    );
  }

  /// The entry id and QR code of `api/entry/manage/{code}`.
  static ({int? entryId, Uint8List? qrCode}) parseManage(Object? json) {
    final map = json is Map ? json : const {};
    final entry = map['entry'];
    return (
      entryId: entry is Map ? _int(entry['id']) : null,
      qrCode: decodeImage(map['qr_code']),
    );
  }

  /// The bytes of a `data:image/png;base64,...` URL, null for anything else.
  static Uint8List? decodeImage(Object? value) {
    final text = value is String ? value : '';
    final comma = text.indexOf(',');
    if (!text.startsWith('data:image/') || comma < 0) return null;
    try {
      return base64Decode(text.substring(comma + 1));
    } on FormatException {
      return null;
    }
  }

  /// The error message of an answer, in Italian when the portal sends a
  /// readable one, else null.
  static String? parseError(Object? json) {
    final message = json is Map ? _string(json['message']) : '';
    // Codes such as "server.errors.x" or "bad_request" aren't for people.
    if (message.isEmpty || !message.contains(' ')) return null;
    return message;
  }

  static List<Map<String, dynamic>> _list(Object? json, String key) {
    final list = json is Map ? json[key] : json;
    return [
      if (list is List)
        for (final item in list)
          if (item is Map) item.cast<String, dynamic>(),
    ];
  }

  static DateTime? _time(Object? seconds) => switch (_int(seconds)) {
    final s? => romeClock(DateTime.fromMillisecondsSinceEpoch(s * 1000)),
    null => null,
  };

  static int? _int(Object? value) =>
      value is int ? value : int.tryParse('${value ?? ''}');

  static String _string(Object? value) =>
      value is String ? value.trim() : (value == null ? '' : '$value');
}
