import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/library.dart';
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
    final facts = [
      InfoEntry('Quando', formatLongDay(r.start), icon: AppIcons.calendar),
      InfoEntry(
        isPass ? 'Valido' : 'Orario',
        formatTimeRange(r.start, r.end),
        icon: AppIcons.time,
      ),
      if (r.libraryName.isNotEmpty)
        InfoEntry('Biblioteca', r.libraryName, icon: AppIcons.library),
      if (r.seat.isNotEmpty) InfoEntry('Posto', r.seat, icon: AppIcons.seat),
      InfoEntry('Codice', r.code, icon: AppIcons.badge),
    ];

    return AppScaffold(
      header: AppDetailHeader(
        title: isPass ? 'Pass di accesso' : 'Prenotazione',
      ),
      body: ListView(
        padding: listPagePadding,
        children: [
          Appear(
            child: AppText.headline(
              r.roomName.isEmpty ? 'Prenotazione' : r.roomName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Appear(
            index: 1,
            child: _QrCode(
              reservation: r,
              loading: detail.isLoading,
              failed: detail.hasError,
              onRetry: () =>
                  ref.invalidate(libraryReservationDetailProvider(reservation)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Appear(
            index: 2,
            child: InfoTileGroup(label: 'Dettagli', entries: facts),
          ),
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: 'PDF della prenotazione',
                  icon: AppIcons.pdf,
                  variant: AppButtonVariant.outline,
                  onPress: () =>
                      Navigator.of(context)
                          .pushNamed('/library-reservation-pdf', arguments: r),
                ),
                if (!over && !isPass) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: 'Aggiungi al calendario',
                    icon: AppIcons.addToCalendar,
                    variant: AppButtonVariant.outline,
                    onPress: () => _addToCalendar(ref, r),
                  ),
                ],
                if (!over && !isPass) ...[
                  const SizedBox(height: AppSpacing.sm),
                  BusyButton(
                    label: 'Annulla prenotazione',
                    icon: AppIcons.cancel,
                    variant: AppButtonVariant.ghost,
                    onPress: () => _cancel(context, ref, r),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCalendar(WidgetRef ref, LibraryReservation r) => ref
      .read(calendarAdderProvider)
      .add(
        title: r.roomName.isEmpty ? 'Biblioteca' : r.roomName,
        start: r.start,
        end: r.end,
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
    return AppCard(
      child: Column(
        children: [
          if (qr != null)
            // White behind the code, so scanners read it in dark mode too.
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Image.memory(
                  qr,
                  width: 200,
                  height: 200,
                  filterQuality: FilterQuality.none,
                  semanticLabel: 'QR code della prenotazione',
                ),
              ),
            )
          else if (loading)
            const SizedBox(
              width: 200,
              height: 200,
              child: Center(child: AppSpinner(semanticLabel: 'Carico il QR')),
            )
          else if (failed)
            AppButton(
              label: 'QR code non disponibile, riprova',
              icon: AppIcons.refresh,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onPress: onRetry,
            ),
          const SizedBox(height: AppSpacing.md),
          AppText(reservation.code, variant: AppTextVariant.metric),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            qr != null || loading || failed
                ? 'Mostra il QR code all\'ingresso della biblioteca.'
                // The portal sends the QR of a seat only when it is booked:
                // for bookings made elsewhere it is in the PDF.
                : 'Il QR code di questa prenotazione è nel PDF: aprilo e '
                      'mostralo all\'ingresso della biblioteca.',
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
            textAlign: TextAlign.center,
          ),
          if (qr == null && !loading && !failed) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Apri il PDF con il QR code',
              icon: AppIcons.qrCode,
              size: AppButtonSize.sm,
              expand: false,
              onPress: () => Navigator.of(
                context,
              ).pushNamed('/library-reservation-pdf', arguments: reservation),
            ),
          ],
        ],
      ),
    );
  }
}
