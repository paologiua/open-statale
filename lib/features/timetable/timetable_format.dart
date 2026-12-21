import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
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

/// "14 – 20 dic", "28 dic – 3 gen", for the week starting on [monday].
String formatWeek(DateTime monday) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  final end = '${sunday.day} ${_shortMonths[sunday.month - 1]}';
  return monday.month == sunday.month
      ? '${monday.day} – $end'
      : '${monday.day} ${_shortMonths[monday.month - 1]} – $end';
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
