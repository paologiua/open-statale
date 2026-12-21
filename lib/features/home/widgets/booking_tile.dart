import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/exam_booking.dart';

/// A registered exam session: date, time and place, with a countdown.
/// [onPress] opens its details.
class BookingTile extends AppTile {
  BookingTile({
    super.key,
    required ExamBooking booking,
    required AppTint tint,
    DateTime? today,
    super.onPress,
  }) : super(
         title: titleCase(booking.course),
         subtitle: _details(booking),
         trailing: switch (booking.day) {
           final day? when daysUntil(day, today: today).isNotEmpty => AppBadge(
             label: daysUntil(day, today: today),
             tint: tint,
           ),
           _ => null,
         },
         showChevron: onPress != null,
       );

  static String _details(ExamBooking booking) {
    final details = [
      if (booking.date.isNotEmpty) booking.date,
      if (booking.time.isNotEmpty) 'ore ${booking.time}',
      if (booking.place.isNotEmpty) booking.place,
    ];
    return details.isEmpty ? 'Data non disponibile' : details.join(' · ');
  }
}
