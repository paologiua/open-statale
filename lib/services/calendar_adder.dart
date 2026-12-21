import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the system's "new event" sheet, filled in, for the student to
/// save to their calendar. Replaceable in tests.
abstract interface class CalendarAdder {
  Future<void> add({
    required String title,
    required DateTime start,
    required DateTime end,
    String? location,
    String? notes,
  });
}

class SystemCalendarAdder implements CalendarAdder {
  const SystemCalendarAdder();

  @override
  Future<void> add({
    required String title,
    required DateTime start,
    required DateTime end,
    String? location,
    String? notes,
  }) async {
    // The result is false both when the student cancels and when access is
    // refused (only asked before iOS 17): nothing to report either way.
    await Add2Calendar.addEvent2Cal(
      Event(
        title: title,
        startDate: start,
        endDate: end,
        location: location,
        description: notes,
      ),
    );
  }
}

// Declared by hand like recaptchaSolverProvider: no code generation needed.
final calendarAdderProvider = Provider<CalendarAdder>(
  (ref) => const SystemCalendarAdder(),
);
