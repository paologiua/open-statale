import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/rome_time.dart';

const _weekdays = [
  'lunedì',
  'martedì',
  'mercoledì',
  'giovedì',
  'venerdì',
  'sabato',
  'domenica',
];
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

String _two(int n) => n.toString().padLeft(2, '0');

/// "Martedì 22 dicembre", with the year when it isn't the one of [now]
/// (today): "Lunedì 17 marzo 2025".
String formatLongDay(DateTime day, {DateTime? now}) {
  final weekday = _weekdays[day.weekday - 1];
  final year = day.year == (now ?? DateTime.now()).year ? '' : ' ${day.year}';
  return '${weekday[0].toUpperCase()}${weekday.substring(1)} '
      '${day.day} ${_months[day.month - 1]}$year';
}

/// "22 dicembre", with the year when it isn't the one of [now] (today).
String formatMonthDay(DateTime day, {DateTime? now}) {
  final year = day.year == (now ?? DateTime.now()).year ? '' : ' ${day.year}';
  return '${day.day} ${_months[day.month - 1]}$year';
}

/// "mar 22", for the day chips.
String formatShortDay(DateTime day) =>
    '${_weekdays[day.weekday - 1].substring(0, 3)} ${day.day}';

/// "10:00".
String formatTime(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

/// "10:00 – 11:00".
String formatTimeRange(DateTime start, DateTime end) =>
    '${formatTime(start)} – ${formatTime(end)}';

/// "1 ora", "1 ora e 30", "2 ore".
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final h = hours == 1 ? '1 ora' : '$hours ore';
  if (hours == 0) return '$minutes minuti';
  return minutes == 0 ? h : '$h e $minutes';
}

/// "Su prenotazione", "Accesso libero" or "Chiusa".
String accessLabel(LibraryRoom room) => switch (room.access) {
  RoomAccess.booking => 'Su prenotazione',
  RoomAccess.free => 'Accesso libero',
  RoomAccess.closed => 'Chiusa',
};

/// What the band of the libraries says: the next seat among the [upcoming]
/// bookings, first the soonest, or how to get one.
({String title, String message}) libraryWords(
  List<LibraryReservation> upcoming, {
  DateTime? now,
}) {
  final next = upcoming.firstOrNull;
  if (next == null) {
    return (
      title: 'Trova un posto',
      message: 'Prenota una sala o entra con il QR code.',
    );
  }
  final time = now ?? romeNow();
  if (!next.start.isAfter(time)) {
    return (
      title: 'Hai un posto',
      message: 'Fino alle ${formatTime(next.end)}.',
    );
  }
  return (
    title: 'Hai un posto',
    message:
        '${daysUntil(next.start, today: time)}, dalle '
        '${formatTime(next.start)} alle ${formatTime(next.end)}.',
  );
}
