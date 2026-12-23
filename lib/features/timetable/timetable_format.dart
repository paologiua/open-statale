import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/models/timetable.dart';

const _shortMonths = [
  'gen',
  'feb',
  'mar',
  'apr',
  'mag',
  'giu',
  'lug',
  'ago',
  'set',
  'ott',
  'nov',
  'dic',
];

const _shortWeekdays = ['lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom'];

const _months = [
  'gennaio',
  'febbraio',
  'marzo',
  'aprile',
  'maggio',
  'giugno',
  'luglio',
  'agosto',
  'settembre',
  'ottobre',
  'novembre',
  'dicembre',
];

const _weekdays = [
  'lunedì',
  'martedì',
  'mercoledì',
  'giovedì',
  'venerdì',
  'sabato',
  'domenica',
];

/// "14 – 20 dicembre", "28 dic – 3 gen", for the week starting on [monday].
String formatWeek(DateTime monday) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  return monday.month == sunday.month
      ? '${monday.day} – ${sunday.day} ${_months[sunday.month - 1]}'
      : '${monday.day} ${_shortMonths[monday.month - 1]} – '
            '${sunday.day} ${_shortMonths[sunday.month - 1]}';
}

/// "Oggi, lunedì 11", "Martedì 12", for the days of the week view.
String formatWeekDay(DateTime day, {required DateTime today}) {
  final text = '${_weekdays[day.weekday - 1]} ${day.day}';
  return sameDay(day, today) ? 'Oggi, $text' : _capitalize(text);
}

/// "Sabato e domenica non hai lezioni.", "" without [days].
String freeDays(List<DateTime> days) {
  if (days.isEmpty) return '';
  final names = [for (final d in days) _weekdays[d.weekday - 1]];
  final last = names.removeLast();
  final list = names.isEmpty ? last : '${names.join(', ')} e $last';
  return '${_capitalize(list)} non hai lezioni.';
}

String _capitalize(String s) => '${s[0].toUpperCase()}${s.substring(1)}';

const _counts = ['Zero', 'Una', 'Due', 'Tre', 'Quattro', 'Cinque', 'Sei'];

String _count(int n) => n < _counts.length ? _counts[n] : '$n';

/// "Due ore libere", "Un'ora e mezza libera": the time between two lessons.
/// "" under half an hour, which is only the way to the next room.
String freeTime(Duration gap) {
  if (gap.inMinutes < 30) return '';
  final hours = gap.inMinutes ~/ 60;
  final minutes = gap.inMinutes % 60;
  if (hours == 0) return '$minutes minuti liberi';
  final h = hours == 1 ? "Un'ora" : '${_count(hours)} ore';
  final free = hours == 1 ? 'libera' : 'libere';
  return switch (minutes) {
    0 => '$h $free',
    30 => '$h e mezza $free',
    _ => '$h e $minutes minuti $free',
  };
}

/// "domani", "lunedì 11 gennaio".
String _when(DateTime day, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  if (sameDay(day, now)) return 'oggi';
  return sameDay(day, tomorrow)
      ? 'domani'
      : formatLongDay(day, now: now).toLowerCase();
}

/// The room without the word "Aula", for where a label says it already.
String roomName(String room) {
  final name = room.replaceFirst(RegExp(r'^aula\s+', caseSensitive: false), '');
  return name.isEmpty ? room : name;
}

/// What the band of the timetable says: how the day stands, then the next
/// lesson. [hasCourses] is null while it isn't known.
({String title, String message}) timetableWords(
  List<Lesson>? lessons, {
  required bool? hasCourses,
  required DateTime now,
}) {
  if (hasCourses == false) {
    return (
      title: 'Il tuo orario',
      message: 'Scegli i corsi che segui: le lezioni compaiono qui.',
    );
  }
  if (lessons == null) return (title: 'Il tuo orario', message: '');
  final valid = lessons.where((l) => !l.cancelled);
  final today = valid.where((l) => l.isOn(now)).toList();
  final left = today.where((l) => l.end.isAfter(now)).toList();
  if (left.isNotEmpty) {
    final next = left.first;
    final name = courseTitle(next.courseName);
    final room = next.room.isEmpty ? '' : ', in ${next.room}';
    final n = left.length;
    final noun = n == 1 ? 'lezione' : 'lezioni';
    return (
      title: n == today.length
          ? '${_count(n)} $noun oggi'
          : 'Ancora ${_count(n).toLowerCase()} $noun',
      message: next.start.isAfter(now)
          ? 'Alle ${formatTime(next.start)} $name$room.'
          : 'In corso: $name$room.',
    );
  }
  final next = valid.where((l) => l.start.isAfter(now)).firstOrNull;
  return (
    title: today.isEmpty ? 'Oggi libero' : 'Finito per oggi',
    message: next == null
        ? 'Nessuna lezione in programma.'
        : 'Prossima: ${_when(next.start, now)} alle '
              '${formatTime(next.start)}, ${courseTitle(next.courseName)}.',
  );
}

/// "lun", for the day strip.
String shortWeekday(DateTime day) => _shortWeekdays[day.weekday - 1];

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The tint of a course, the same on every screen and at every launch.
AppTint courseTint(BuildContext context, String courseCode) {
  var hash = 0;
  for (final unit in courseCode.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return tintFor(context, hash);
}

/// The room and its building: "Bs · Biologia".
String lessonPlace(Lesson lesson) => [
  if (lesson.room.isNotEmpty) lesson.room,
  if (lesson.site.isNotEmpty) lesson.site,
].join(' · ');

/// Course names come in capitals from the portal: "ALGORITMI E
/// COMPLESSITA'" → "Algoritmi e complessita'".
String courseTitle(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty || trimmed != trimmed.toUpperCase()) return trimmed;
  final lower = trimmed.toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}
