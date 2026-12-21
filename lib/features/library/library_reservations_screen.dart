import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/widgets/library_reservation_card.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/library.dart';

/// All the library bookings of the student: those still to come, then the
/// past ones.
class LibraryReservationsScreen extends ConsumerWidget {
  const LibraryReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppDetailHeader(title: 'Prenotazioni biblioteche'),
    body: AsyncValueView(
      value: ref.watch(libraryReservationsProvider),
      loading: (_) => const ListSkeleton(),
      onRetry: () => ref.invalidate(libraryReservationsProvider),
      data: (context, reservations) => AppRefresh(
        onRefresh: () => ref.refresh(libraryReservationsProvider.future),
        child: _content(reservations),
      ),
    ),
  );

  Widget _content(List<LibraryReservation> reservations) {
    if (reservations.isEmpty) {
      return const EmptyState(
        icon: AppIcons.library,
        title: 'Nessuna prenotazione',
        message: 'Non hai mai prenotato un posto in biblioteca.',
      );
    }
    final upcoming = reservations.where((r) => !r.isOver()).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past = reservations.where((r) => r.isOver()).toList()
      ..sort((a, b) => b.start.compareTo(a.start));

    var index = 0;
    Widget card(LibraryReservation r) => Appear(
      index: index++,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: LibraryReservationCard(reservation: r),
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding,
      children: [
        if (upcoming.isNotEmpty) ...[
          const SectionHeader('In programma'),
          const SizedBox(height: AppSpacing.sm),
          ...upcoming.map(card),
          const SizedBox(height: AppSpacing.md),
        ],
        if (past.isNotEmpty) ...[
          const SectionHeader('Passate'),
          const SizedBox(height: AppSpacing.sm),
          ...past.map(card),
        ],
      ],
    );
  }
}
