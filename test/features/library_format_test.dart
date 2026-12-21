import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/library/library_format.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  test('a day of this year has no year', () {
    expect(
      formatLongDay(DateTime(2026, 12, 22), now: now),
      'Martedì 22 dicembre',
    );
  });

  test('a day of another year says which', () {
    expect(
      formatLongDay(DateTime(2025, 3, 17), now: now),
      'Lunedì 17 marzo 2025',
    );
    expect(
      formatLongDay(DateTime(2027, 1, 11), now: now),
      'Lunedì 11 gennaio 2027',
    );
  });

  test('durations and times', () {
    expect(formatDuration(const Duration(minutes: 90)), '1 ora e 30');
    expect(formatDuration(const Duration(hours: 2)), '2 ore');
    expect(
      formatTimeRange(DateTime(2026, 1, 1, 9), DateTime(2026, 1, 1, 10, 30)),
      '09:00 – 10:30',
    );
  });
}
