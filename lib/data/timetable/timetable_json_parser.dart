import 'dart:convert';

import 'package:open_statale/models/timetable.dart';

/// Reads the answers of the timetable portal (orari.unimi.it, EasyAcademy).
abstract final class TimetableJsonParser {
  /// The academic years of `combo.php?sw=ec_&aa=1`, a script that sets
  /// `var anni_accademici_ec = {"2026": {...}, ...}`: their first years.
  static List<int> parseYears(String js) {
    final json = _assignedJson(js, 'anni_accademici_ec', '{', '}');
    if (json is! Map) return const [];
    return [
      for (final key in json.keys)
        if (int.tryParse('$key') case final year?) year,
    ]..sort();
  }

  /// The teachings of `combo.php?sw=ec_&aa=<year>&page=attivita`, a script
  /// that sets `var elenco_attivita = [...]`, sorted by name.
  static List<TimetableCourse> parseCourses(String js) {
    final json = _assignedJson(js, 'elenco_attivita', '[', ']');
    if (json is! List) return const [];
    final seen = <String>{};
    final courses = <TimetableCourse>[];
    for (final item in json) {
      if (item is! Map) continue;
      final id = _string(item['valore']);
      if (id.isEmpty || !seen.add(id)) continue;
      final combined = _string(item['codice_combinato']);
      final periods = item['periodi'];
      courses.add(
        TimetableCourse(
          id: id,
          code: combined.isEmpty ? id : combined.split('^').last,
          name: _clean(_string(item['nome_insegnamento'])).isEmpty
              ? _clean(_string(item['label']))
              : _clean(_string(item['nome_insegnamento'])),
          teacher: _clean(_string(item['docente'])),
          period: periods is List && periods.isNotEmpty && periods.first is Map
              ? _clean(_string((periods.first as Map)['label']))
              : '',
        ),
      );
    }
    courses.sort(
      (a, b) => a.name.toUpperCase().compareTo(b.name.toUpperCase()),
    );
    return courses;
  }

  /// The lessons in the `celle` of a `grid_call.php` answer, by start.
  static List<Lesson> parseLessons(Map<String, Object?> json) {
    final cells = json['celle'];
    if (cells is! List) return const [];
    final lessons = <Lesson>[];
    for (final cell in cells) {
      if (cell is! Map) continue;
      final day = _parseDay(_string(cell['data']));
      final start = _at(day, _string(cell['ora_inizio']));
      final end = _at(day, _string(cell['ora_fine']));
      if (start == null || end == null) continue;
      final room = _room(cell);
      lessons.add(
        Lesson(
          courseId: _string(cell['codice_insegnamento']),
          courseCode: _string(cell['CodiceGenerale']),
          courseName: _clean(_string(cell['nome_insegnamento'])),
          start: start,
          end: end,
          type: _clean(_string(cell['tipo'])),
          teacher: _clean(_string(cell['docente'])),
          teacherEmails: [
            for (final m in _email.allMatches(_string(cell['mail_docente'])))
              m.group(0)!,
          ],
          room: room.name,
          roomCapacity: room.capacity,
          site: room.site,
          siteAddress: room.address,
          path: _clean(_string(cell['percorso_didattico'])),
          cancelled: {
            '1',
            'true',
            'si',
            'sì',
          }.contains(_string(cell['Annullato']).toLowerCase()),
          notes: {
            for (final key in ['notes', 'NoteSettimanali', 'NoteAula'])
              if (_clean(_string(cell[key])) case final note
                  when note.isNotEmpty)
                note,
          }.toList(),
          onlineLinks: {
            for (final m in _url.allMatches(
              jsonEncode(cell['link_lezione_online']),
            ))
              m.group(0)!,
          }.toList(),
        ),
      );
    }
    lessons.sort((a, b) => a.start.compareTo(b.start));
    return lessons;
  }

  static final _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');
  static final _url = RegExp(r'https?://[^\s"<>\\]+');

  /// Name, seats and building of the room. The details box ("Aula") reads
  /// "Nome aula: Bs / Capacità: 58 / Sede: Biologia [Via Celoria, 26, ...]";
  /// without it, `aula` reads "Bs [Biologia]".
  static ({String name, int capacity, String site, String address}) _room(
    Map cell,
  ) {
    var name = '';
    var capacity = 0;
    var site = '';
    var address = '';
    final box = _detail(cell, 'aula');
    if (box.isNotEmpty) {
      for (final line in _lines(box)) {
        final i = line.indexOf(':');
        if (i < 0) continue;
        final key = line.substring(0, i).trim().toLowerCase();
        final value = line.substring(i + 1).trim();
        if (key.startsWith('nome aula') && name.isEmpty) {
          name = value;
        } else if (key.startsWith('capacit') && capacity == 0) {
          capacity = int.tryParse(value) ?? 0;
        } else if (key.startsWith('sede') && site.isEmpty) {
          final bracket = RegExp(r'^(.*?)\s*\[(.*)\]$').firstMatch(value);
          site = bracket?.group(1)?.trim() ?? value;
          address = bracket?.group(2)?.trim() ?? '';
        }
      }
    }
    final aula = _clean(_string(cell['aula']));
    if (name.isEmpty || site.isEmpty) {
      final bracket = RegExp(r'^(.*?)\s*\[(.*)\]$').firstMatch(aula);
      if (name.isEmpty) name = bracket?.group(1)?.trim() ?? aula;
      if (site.isEmpty) site = bracket?.group(2)?.trim() ?? '';
    }
    return (name: name, capacity: capacity, site: site, address: address);
  }

  /// The HTML of the details box with [id] in `informazioni_lezione`.
  static String _detail(Map cell, String id) {
    final info = cell['informazioni_lezione'];
    final content = info is Map ? info['contenuto'] : null;
    if (content is! Map) return '';
    for (final group in content.values) {
      if (group is! List) continue;
      for (final entry in group) {
        if (entry is Map && entry['id'] == id) {
          return _string(entry['contenuto']);
        }
      }
    }
    return '';
  }

  /// The lines of an HTML fragment, without tags.
  static List<String> _lines(String html) => [
    for (final line in html.split(RegExp(r'<br\s*/?>', caseSensitive: false)))
      if (_clean(line) case final text when text.isNotEmpty) text,
  ];

  /// Text without tags, entities decoded, spaces collapsed.
  static String _clean(String html) => html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String _string(Object? value) => value == null ? '' : '$value';

  /// dd-MM-yyyy.
  static DateTime? _parseDay(String text) {
    final m = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$').firstMatch(text.trim());
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(3)!),
      int.parse(m.group(2)!),
      int.parse(m.group(1)!),
    );
  }

  /// [day] at HH:mm.
  static DateTime? _at(DateTime? day, String time) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(time.trim());
    if (day == null || m == null) return null;
    return DateTime(
      day.year,
      day.month,
      day.day,
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
    );
  }

  /// The JSON value assigned to `var <name>` in a script, between its first
  /// [open] and the last [close].
  static Object? _assignedJson(
    String js,
    String name,
    String open,
    String close,
  ) {
    final at = js.indexOf(name);
    if (at < 0) return null;
    final start = js.indexOf(open, at);
    final end = js.lastIndexOf(close);
    if (start < 0 || end < start) return null;
    try {
      return jsonDecode(js.substring(start, end + 1));
    } on FormatException {
      return null;
    }
  }
}
