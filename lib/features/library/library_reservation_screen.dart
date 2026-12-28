import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/library/widgets/library_ticket.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/rome_time.dart';
import 'package:open_statale/services/calendar_adder.dart';

/// A booking: the QR code to show at the entrance, its details and what can
/// be done with it. Opened with the [LibraryReservation] as route argument;
/// its QR code is loaded if the booking doesn't have it yet.
class LibraryReservationScreen extends ConsumerWidget {
  const LibraryReservationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservation =
        ModalRoute.of(context)!.settings.arguments! as LibraryReservation;
    final detail = ref.watch(libraryReservationDetailProvider(reservation));
    final r = detail.value ?? reservation;
    final over = r.isOver();
    // The QR access pass only lets the student in: no seat to give back,
    // and the portal doesn't offer to cancel it.
    final passId = ref.watch(libraryCatalogProvider).value?.accessPass?.id;
    final isPass = passId != null && r.roomId == passId;
    final colors = context.colors;
    final sections = [
      TicketCard(
        tint: colors.violet,
        top: _QrCode(
          reservation: r,
          loading: detail.isLoading,
          failed: detail.hasError,
          onRetry: () =>
              ref.invalidate(libraryReservationDetailProvider(reservation)),
        ),
        bottom: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TicketTotal('Codice', r.code),
            ReservationRows(r, isPass: isPass),
          ],
        ),
      ),
      AppTileGroup(
        children: [
          if (!over && !isPass)
            AppTile(
              leading: AppIcon.tinted(
                AppIcons.addToCalendar,
                tint: colors.mint,
              ),
              title: 'Aggiungi al calendario',
              subtitle: 'Con orario e biblioteca',
              onPress: () => _addToCalendar(ref, r),
            ),
          AppTile(
            leading: AppIcon.tinted(AppIcons.pdf, tint: colors.peach),
            title: 'PDF della prenotazione',
            subtitle: 'Da salvare o stampare',
            onPress: () =>
                Navigator.of(context)
                    .pushNamed('/library-reservation-pdf', arguments: r),
          ),
        ],
      ),
      if (!over && !isPass)
        BusyButton(
          label: 'Annulla prenotazione',
          icon: AppIcons.cancel,
          variant: AppButtonVariant.destructive,
          onPress: () => _cancel(context, ref, r),
        ),
    ];

    return AppScaffold(
      body: BandDetailPage(
        color: colors.artSky,
        context: isPass
            ? 'Pass di accesso'
            : r.libraryName.isEmpty
            ? 'Prenotazione'
            : r.libraryName,
        title: r.roomName.isEmpty ? 'Prenotazione' : r.roomName,
        children: [
          for (final (i, section) in sections.indexed)
            Appear(index: i, child: section),
        ],
      ),
    );
  }

  Future<void> _addToCalendar(WidgetRef ref, LibraryReservation r) => ref
      .read(calendarAdderProvider)
      .add(
        title: r.roomName.isEmpty ? 'Biblioteca' : r.roomName,
        start: romeInstant(r.start),
        end: romeInstant(r.end),
        location: r.libraryName.isEmpty ? null : r.libraryName,
        notes:
            'Prenotazione ${r.code}: mostra il QR code all\'ingresso '
            'della biblioteca.',
      );

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    LibraryReservation reservation,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      icon: AppIcons.cancel,
      title: 'Annulli la prenotazione?',
      message:
          '${reservation.roomName}\n${formatLongDay(reservation.start)}, '
          '${formatTimeRange(reservation.start, reservation.end)}\n\n'
          'Il posto tornerà libero per gli altri.',
      confirmLabel: 'Annulla prenotazione',
      cancelLabel: 'Tienila',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(libraryActionsProvider.notifier).cancel(reservation);
      if (context.mounted) Navigator.of(context).pop();
    } on SessionExpiredException {
      // The app is already going back to the login.
    } catch (error) {
      if (context.mounted) await showLibraryError(context, error);
    }
  }
}

class _QrCode extends StatelessWidget {
  const _QrCode({
    required this.reservation,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final LibraryReservation reservation;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final qr = reservation.qrCode;
    final inPdf = qr == null && !loading && !failed;
    if (inPdf) {
      // The portal sends the QR of a seat only when it is booked: for
      // bookings made elsewhere it is in the PDF.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppText(
            'Il QR code di questa prenotazione è nel PDF: aprilo e '
            'mostralo all\'ingresso della biblioteca.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Apri il PDF con il QR code',
            icon: AppIcons.pdf,
            onPress: () => Navigator.of(context)
                .pushNamed('/library-reservation-pdf', arguments: reservation),
          ),
        ],
      );
    }
    return Column(
      children: [
        // White behind the code, so scanners read it in dark mode too.
        if (qr != null)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xFFFFFFFF),
              borderRadius: AppRadii.mdAll,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Image.memory(
                qr,
                width: 208,
                height: 208,
                filterQuality: FilterQuality.none,
                semanticLabel: 'QR code della prenotazione',
              ),
            ),
          )
        else if (loading)
          const SizedBox(
            width: 232,
            height: 232,
            child: Center(child: AppSpinner(semanticLabel: 'Carico il QR')),
          )
        else
          Appear(
            child: AppButton(
              label: 'QR code non disponibile, riprova',
              icon: AppIcons.refresh,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.sm,
              onPress: onRetry,
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        AppText(
          'Mostra il QR code all\'ingresso della biblioteca.',
          variant: AppTextVariant.bodySmall,
          color: context.colors.violet.foreground,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
