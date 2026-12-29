import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/exam_cards.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';

/// The exams the student has registered for, nearest first. A card opens the
/// registrations.
class UpcomingExams extends StatelessWidget {
  const UpcomingExams({super.key, required this.bookings, required this.now});

  final List<ExamBooking> bookings;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.of(context).pushNamed('/registrations');
    final colors = context.colors;
    final surfaces = [colors.artMint, colors.artPeach, colors.artLilac];
    return ExamCards(
      title: 'I tuoi prossimi esami',
      onOpen: open,
      cards: [
        for (final (i, booking) in byDay(bookings).indexed)
          _card(booking, surfaces[i % surfaces.length], open),
      ],
    );
  }

  ExamCardData _card(ExamBooking booking, Color surface, VoidCallback open) {
    final day = booking.day;
    final when = [
      if (day != null) formatLongDay(day, now: now) else booking.date,
      if (booking.time.isNotEmpty) 'ore ${booking.time}',
    ].where((p) => p.isNotEmpty).join(', ');
    return (
      course: courseTitle(booking.course),
      badge: day == null ? '' : daysUntil(day, today: now),
      alerted: false,
      lines: [
        when.isEmpty ? 'Data non disponibile' : when,
        placeName(booking.place),
      ],
      drawing: examDrawing(day, now: now),
      surface: surface,
      onPress: open,
    );
  }
}
