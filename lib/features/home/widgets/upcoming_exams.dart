import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/exam_booking.dart';

/// The exams the student has registered for, as a row of cards to swipe,
/// nearest first. A card opens the registrations.
class UpcomingExams extends StatelessWidget {
  const UpcomingExams({super.key, required this.bookings, required this.now});

  final List<ExamBooking> bookings;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.of(context).pushNamed('/registrations');
    final colors = context.colors;
    final surfaces = [colors.artMint, colors.artPeach, colors.artLilac];
    final room = MediaQuery.sizeOf(context).width - AppSpacing.page * 2;
    // One exam fills the row; with more, the next one peeks in.
    final width = bookings.length == 1 ? room : math.min(room * 0.78, 300.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: SectionHeader('I tuoi prossimi esami', onPress: open),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, booking) in byDay(bookings).indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: width,
                  child: _ExamCard(
                    booking: booking,
                    surface: surfaces[i % surfaces.length],
                    now: now,
                    onPress: open,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.booking,
    required this.surface,
    required this.now,
    required this.onPress,
  });

  final ExamBooking booking;
  final Color surface;
  final DateTime now;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final day = booking.day;
    final countdown = day == null ? '' : daysUntil(day, today: now);
    final when = [
      if (day != null) formatLongDay(day, now: now) else booking.date,
      if (booking.time.isNotEmpty) 'ore ${booking.time}',
    ].where((p) => p.isNotEmpty).join(', ');
    return AppPressable(
      onPress: onPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 230,
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: AppRadii.lgAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (countdown.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: AppText(countdown, variant: AppTextVariant.label),
                  ),
                Expanded(
                  child: Center(
                    child: AppIllustration(examDrawing(day, now: now)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            titleCase(booking.course),
            variant: AppTextVariant.bodyStrong,
          ),
          for (final line in [
            when.isEmpty ? 'Data non disponibile' : when,
            booking.place,
          ])
            if (line.isNotEmpty)
              AppText(
                line,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
        ],
      ),
    );
  }
}
