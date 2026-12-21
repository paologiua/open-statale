import 'package:open_statale/services/calendar_adder.dart';

/// Records the events instead of opening the calendar.
class FakeCalendarAdder implements CalendarAdder {
  final events =
      <
        ({
          String title,
          DateTime start,
          DateTime end,
          String? location,
          String? notes,
        })
      >[];

  @override
  Future<void> add({
    required String title,
    required DateTime start,
    required DateTime end,
    String? location,
    String? notes,
  }) async => events.add((
    title: title,
    start: start,
    end: end,
    location: location,
    notes: notes,
  ));
}
