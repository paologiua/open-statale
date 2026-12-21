import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/library.dart';

/// A booking in a list: when, where and its code. Opens the booking with its
/// QR code.
class LibraryReservationCard extends StatelessWidget {
  const LibraryReservationCard({super.key, required this.reservation});

  final LibraryReservation reservation;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final over = r.isOver();
    final countdown = over ? '' : daysUntil(r.start);
    final place = [
      if (r.libraryName.isNotEmpty) r.libraryName,
      if (r.seat.isNotEmpty) r.seat,
    ].join(' · ');

    return AppCard(
      onPress: () =>
          Navigator.of(context).pushNamed('/library-reservation', arguments: r),
      semanticLabel: 'Prenotazione ${r.roomName}, ${formatLongDay(r.start)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  '${formatLongDay(r.start)} · '
                  '${formatTimeRange(r.start, r.end)}',
                  variant: AppTextVariant.caption,
                ),
              ),
              if (countdown.isNotEmpty)
                AppBadge(label: countdown, tint: context.colors.emerald),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            r.roomName.isEmpty ? 'Prenotazione' : r.roomName,
            variant: AppTextVariant.title,
            tone: over ? AppTextTone.muted : null,
          ),
          if (place.isNotEmpty)
            AppText(
              place,
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            'Codice ${r.code}',
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        ],
      ),
    );
  }
}
