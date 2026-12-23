/// The times of the library portal are those of the clock in Italy. The app
/// keeps them as they are read there: a [DateTime] whose hour is the one on
/// the wall in Rome, whatever the time zone of the phone. These functions go
/// from and to real instants.
library;

/// Summer time in the EU: from the last Sunday of March to the last one of
/// October, both at 01:00 UTC.
Duration _romeOffset(DateTime utc) {
  DateTime lastSunday(int month) {
    final last = DateTime.utc(utc.year, month, 31, 1);
    return DateTime.utc(utc.year, month, 31 - last.weekday % 7, 1);
  }

  final summer =
      !utc.isBefore(lastSunday(DateTime.march)) &&
      utc.isBefore(lastSunday(DateTime.october));
  return Duration(hours: summer ? 2 : 1);
}

/// The clock in Rome at [instant].
DateTime romeClock(DateTime instant) {
  final utc = instant.toUtc();
  final t = utc.add(_romeOffset(utc));
  return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
}

/// The clock in Rome now.
DateTime romeNow() => romeClock(DateTime.now());

/// When the clock in Rome shows [clock], as a time of this device.
DateTime romeInstant(DateTime clock) {
  final asUtc = DateTime.utc(
    clock.year,
    clock.month,
    clock.day,
    clock.hour,
    clock.minute,
    clock.second,
  );
  final summer = asUtc.subtract(const Duration(hours: 2));
  final instant = _romeOffset(summer).inHours == 2
      ? summer
      : asUtc.subtract(const Duration(hours: 1));
  return instant.toLocal();
}
