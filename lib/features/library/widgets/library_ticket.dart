import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/rome_time.dart';

/// The day, the hours and the seat of a booking, as lines of a ticket.
class ReservationRows extends StatelessWidget {
  const ReservationRows(this.reservation, {super.key, this.isPass = false});

  final LibraryReservation reservation;
  final bool isPass;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final tint = context.colors.violet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketRow('Giorno', formatLongDay(r.start), tint: tint),
        TicketRow(
          isPass ? 'Valido' : 'Orario',
          formatTimeRange(r.start, r.end),
          tint: tint,
        ),
        if (r.seat.isNotEmpty) TicketRow('Posto', r.seat, tint: tint),
      ],
    );
  }
}

/// The next booking of the student as a ticket. Opens it with its QR code.
class NextReservationTicket extends StatelessWidget {
  const NextReservationTicket({super.key, required this.reservation});

  final LibraryReservation reservation;

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final colors = context.colors;
    final tint = colors.violet;
    final countdown = daysUntil(r.start, today: romeNow());
    return TicketCard(
      tint: tint,
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppText.title(
                  r.roomName.isEmpty ? 'Prenotazione' : r.roomName,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppBadge(
                label: countdown.isEmpty ? 'In corso' : countdown,
                tint: AppTint(
                  background: colors.card,
                  foreground: colors.foreground,
                ),
              ),
            ],
          ),
          if (r.libraryName.isNotEmpty)
            AppText(
              r.libraryName,
              variant: AppTextVariant.bodySmall,
              color: tint.foreground,
            ),
          const SizedBox(height: AppSpacing.xs),
          ReservationRows(r),
        ],
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TicketTotal('Codice', r.code),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Mostra il QR code',
            icon: AppIcons.qrCode,
            onPress: () =>
                Navigator.of(context)
                    .pushNamed('/library-reservation', arguments: r),
          ),
        ],
      ),
    );
  }
}
