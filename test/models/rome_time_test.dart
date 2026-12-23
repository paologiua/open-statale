import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/rome_time.dart';

/// True in any time zone: run it with TZ=Europe/London too.
void main() {
  test('goes from the clock in Rome to the instant and back', () {
    for (final (clock, utc) in [
      (DateTime(2026, 12, 22, 9), DateTime.utc(2026, 12, 22, 8)),
      (DateTime(2027, 7, 1, 9), DateTime.utc(2027, 7, 1, 7)),
      // The days summer time starts and ends, before and after.
      (DateTime(2027, 3, 28, 0, 30), DateTime.utc(2027, 3, 27, 23, 30)),
      (DateTime(2027, 3, 28, 9), DateTime.utc(2027, 3, 28, 7)),
      (DateTime(2027, 10, 31, 1), DateTime.utc(2027, 10, 30, 23)),
      (DateTime(2027, 10, 31, 9), DateTime.utc(2027, 10, 31, 8)),
      // The last day of the month is a Sunday.
      (DateTime(2024, 3, 31, 9), DateTime.utc(2024, 3, 31, 7)),
    ]) {
      expect(romeInstant(clock).toUtc(), utc);
      expect(romeClock(utc), clock);
    }
  });
}
