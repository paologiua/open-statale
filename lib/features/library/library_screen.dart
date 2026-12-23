import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/library/widgets/access_pass_card.dart';
import 'package:open_statale/features/library/widgets/library_reservation_card.dart';
import 'package:open_statale/features/library/widgets/library_ticket.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/models/library.dart';

/// The sections of the libraries.
enum LibrarySection {
  overview('Panoramica', AppIcons.services),
  rooms('Sale', AppIcons.seat),
  reservations('Prenotazioni', AppIcons.calendar);

  const LibrarySection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The "Biblioteche" tab: the next seat of the student on a sky band, then
/// the bookings with the QR access pass, the reading rooms of the libraries
/// and every booking, from the library booking portal.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  LibrarySection _section = LibrarySection.overview;

  void _open(LibrarySection section) => setState(() => _section = section);

  Future<void> _refresh() => Future.wait([
    // Their own sections show the errors, if any.
    ref.refresh(libraryCatalogProvider.future).then((_) {}, onError: (_) {}),
    ref
        .refresh(libraryReservationsProvider.future)
        .then((_) {}, onError: (_) {}),
  ]);

  @override
  Widget build(BuildContext context) {
    final passId = ref.watch(libraryCatalogProvider).value?.accessPass?.id;
    // The QR pass is no seat: it has its own card.
    final seats = [
      ...?ref
          .watch(libraryReservationsProvider)
          .value
          ?.where((r) => !r.isOver() && (passId == null || r.roomId != passId)),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final words = libraryWords(seats);

    return SectionedPage(
      band: IllustratedHero(
        color: context.colors.artSky,
        overline: 'Biblioteche',
        title: words.title,
        message: words.message,
        drawing: AppDrawing.reading,
        low: true,
        drawingWidth: 0.36,
        clearWidth: 0,
        clearHeight: 0.6,
      ),
      tabs: [
        for (final s in LibrarySection.values)
          SectionTab(label: s.label, icon: s.icon),
      ],
      index: _section.index,
      onChange: (i) => _open(LibrarySection.values[i]),
      onRefresh: _refresh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xl,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        child: switch (_section) {
          LibrarySection.overview => _Overview(seats: seats, onOpen: _open),
          LibrarySection.rooms => const _Rooms(),
          LibrarySection.reservations => _Reservations(
            onChooseRoom: () => _open(LibrarySection.rooms),
          ),
        },
      ),
    );
  }
}

/// The sections of a tab one after the other, coming in in turn.
class _Sections extends StatelessWidget {
  const _Sections(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xl),
        Appear(index: i, child: child),
      ],
    ],
  );
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.seats, required this.onOpen});

  /// The bookings still to come, first the soonest.
  final List<LibraryReservation> seats;
  final ValueChanged<LibrarySection> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(libraryCatalogProvider);
    final pass = catalog.value?.accessPass;
    return _Sections([
      _upcoming(ref),
      if (catalog.isLoading && !catalog.hasValue)
        const AppSkeleton(height: 220, radius: AppRadii.lg)
      // The pass is only needed where access is free.
      else if (pass != null &&
          catalog.value!.rooms.any((r) => r.access == RoomAccess.free))
        AccessPassCard(pass: pass),
      const _LibraryLinks(),
    ]);
  }

  Widget _upcoming(WidgetRef ref) {
    final value = ref.watch(libraryReservationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Le tue prenotazioni',
          onPress: () => onOpen(LibrarySection.reservations),
        ),
        if (value.isLoading && !value.hasValue)
          const AppSkeleton(height: 260, radius: AppRadii.lg)
        else if (value.hasError && !value.hasValue)
          AppButton(
            label: 'Prenotazioni non disponibili, riprova',
            icon: AppIcons.refresh,
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.sm,
            onPress: () => ref.invalidate(libraryReservationsProvider),
          )
        else if (seats.isEmpty)
          _NoSeat(onChooseRoom: () => onOpen(LibrarySection.rooms))
        else ...[
          NextReservationTicket(reservation: seats.first),
          for (final reservation in seats.skip(1))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: LibraryReservationCard(reservation: reservation),
            ),
        ],
      ],
    );
  }
}

/// No booking to come, and the way to the rooms.
class _NoSeat extends StatelessWidget {
  const _NoSeat({required this.onChooseRoom});

  final VoidCallback onChooseRoom;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppText(
        'Nessuna prenotazione in programma.',
        tone: AppTextTone.muted,
      ),
      const SizedBox(height: AppSpacing.md),
      AppButton(
        label: 'Scegli una sala',
        icon: AppIcons.seat,
        variant: AppButtonVariant.outline,
        onPress: onChooseRoom,
      ),
    ],
  );
}

/// The reading rooms by library, the starred libraries first; the order is
/// otherwise the catalog's, by name.
class _Rooms extends ConsumerWidget {
  const _Rooms();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteLibrariesProvider).value ?? {};
    return AsyncValueView(
      value: ref.watch(libraryCatalogProvider),
      loading: (_) => const _RowsSkeleton(),
      onRetry: () => ref.invalidate(libraryCatalogProvider),
      data: (context, catalog) => _Sections([
        for (final library in [
          ...catalog.libraries.where((l) => favorites.contains(l.id)),
          ...catalog.libraries.where((l) => !favorites.contains(l.id)),
        ])
          AppTileGroup(
            key: ValueKey(library.id),
            label: library.name,
            labelTrailing: _FavoriteStar(
              library: library,
              starred: favorites.contains(library.id),
            ),
            children: [
              for (final room in library.rooms) _roomTile(context, room),
            ],
          ),
      ]),
    );
  }

  static AppTile _roomTile(BuildContext context, LibraryRoom room) {
    final (icon, tint) = accessLook(context, room.access);
    return AppTile(
      leading: AppIcon.tinted(icon, tint: tint),
      title: room.name,
      subtitle: accessLabel(room),
      onPress: () =>
          Navigator.of(context).pushNamed('/library-room', arguments: room),
    );
  }
}

/// Every booking of the student: those still to come, then the past ones.
class _Reservations extends ConsumerWidget {
  const _Reservations({required this.onChooseRoom});

  final VoidCallback onChooseRoom;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(libraryReservationsProvider),
    loading: (_) => const _RowsSkeleton(),
    onRetry: () => ref.invalidate(libraryReservationsProvider),
    data: (context, reservations) {
      if (reservations.isEmpty) {
        return StateMessage(
          title: 'Nessuna prenotazione',
          message: 'Non hai mai prenotato un posto in biblioteca.',
          actionLabel: 'Scegli una sala',
          actionIcon: AppIcons.seat,
          onAction: onChooseRoom,
        );
      }
      final upcoming = reservations.where((r) => !r.isOver()).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
      final past = reservations.where((r) => r.isOver()).toList()
        ..sort((a, b) => b.start.compareTo(a.start));
      return _Sections([
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('In programma'),
            if (upcoming.isEmpty) _NoSeat(onChooseRoom: onChooseRoom),
            for (final (i, r) in upcoming.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              LibraryReservationCard(reservation: r),
            ],
          ],
        ),
        if (past.isNotEmpty)
          AppTileGroup(
            label: 'Passate',
            children: [for (final r in past) _pastTile(context, r)],
          ),
      ]);
    },
  );

  static AppTile _pastTile(BuildContext context, LibraryReservation r) =>
      AppTile(
        title: r.roomName.isEmpty ? 'Prenotazione' : r.roomName,
        subtitle: [
          formatLongDay(r.start),
          formatTimeRange(r.start, r.end),
          if (r.seat.isNotEmpty) r.seat,
          'Codice ${r.code}',
        ].join(' · '),
        onPress: () =>
            Navigator.of(context)
                .pushNamed('/library-reservation', arguments: r),
      );
}

class _RowsSkeleton extends StatelessWidget {
  const _RowsSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < 4; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xl),
        const AppSkeleton(height: 104, radius: AppRadii.lg),
      ],
    ],
  );
}

/// The library system's own services, the same unimia links to: the
/// Minerva catalog and the BiblioHELP help desk, side by side so they take
/// little room above the libraries. Both open outside the app.
class _LibraryLinks extends StatelessWidget {
  const _LibraryLinks();

  static const minervaUrl = 'https://unimi.primo.exlibrisgroup.com/';
  static const biblioHelpUrl = 'https://unimi.libanswers.com/';

  @override
  Widget build(BuildContext context) => BentoRow(
    tiles: [
      BentoTile(
        child: _LinkCard(
          icon: AppIcons.catalog,
          tint: context.colors.peach,
          title: 'Minerva',
          caption: 'Catalogo di libri e riviste',
          url: minervaUrl,
        ),
      ),
      BentoTile(
        child: _LinkCard(
          icon: AppIcons.help,
          tint: context.colors.mint,
          title: 'BiblioHELP',
          caption: 'Chiedi ai bibliotecari',
          url: biblioHelpUrl,
        ),
      ),
    ],
  );
}

/// A compact card that opens [url] outside the app: tinted icon, the
/// open-outside mark, title and a short caption.
class _LinkCard extends ConsumerWidget {
  const _LinkCard({
    required this.icon,
    required this.tint,
    required this.title,
    required this.caption,
    required this.url,
  });

  final IconData icon;
  final AppTint tint;
  final String title;
  final String caption;
  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppCard(
    semanticLabel: '$title, $caption. Si apre fuori dall\'app',
    tint: tint,
    onPress: () => openLink(context, ref, url),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(icon, size: 26, color: tint.foreground),
            const Spacer(),
            AppIcon(AppIcons.link, size: 18, color: tint.foreground),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppText(title, variant: AppTextVariant.bodyStrong, maxLines: 1),
        AppText(
          caption,
          variant: AppTextVariant.bodySmall,
          color: tint.foreground,
        ),
      ],
    ),
  );
}

class _FavoriteStar extends ConsumerWidget {
  const _FavoriteStar({required this.library, required this.starred});

  final Library library;
  final bool starred;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppInlineIconButton(
    icon: starred ? AppIcons.favoriteActive : AppIcons.favorite,
    semanticLabel: starred
        ? 'Togli ${library.name} dalle preferite'
        : 'Metti ${library.name} tra le preferite',
    color: starred
        ? context.colors.sun.foreground
        : context.colors.mutedForeground,
    onPress: () =>
        ref.read(favoriteLibrariesProvider.notifier).toggle(library.id),
  );
}
