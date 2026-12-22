import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/library/widgets/library_reservation_card.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/services/link_opener.dart';

/// The "Biblioteche" tab: the student's upcoming bookings, the QR access
/// pass and the reading rooms of the libraries, from the library booking
/// portal.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(libraryCatalogProvider),
    loading: (_) => const ListSkeleton(),
    onRetry: () => ref.invalidate(libraryCatalogProvider),
    data: (context, catalog) => AppRefresh(
      onRefresh: () => Future.wait([
        ref.refresh(libraryCatalogProvider.future),
        // Its own section shows the error, if any.
        ref
            .refresh(libraryReservationsProvider.future)
            .then((_) {}, onError: (_) {}),
      ]),
      child: _content(context, ref, catalog),
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref, LibraryCatalog catalog) {
    final pass = catalog.accessPass;
    final favorites = ref.watch(favoriteLibrariesProvider).value ?? {};
    // Starred libraries first; the order is otherwise the catalog's (by name).
    final libraries = [
      ...catalog.libraries.where((l) => favorites.contains(l.id)),
      ...catalog.libraries.where((l) => !favorites.contains(l.id)),
    ];
    final sections = <Widget>[
      const _UpcomingReservations(),
      // The pass is only needed where access is free.
      if (pass != null && catalog.rooms.any((r) => r.access == RoomAccess.free))
        AccessPassCard(pass: pass),
      // Above the libraries: their list is long, at the bottom these would
      // never be seen.
      const _LibraryLinks(),
      for (final library in libraries)
        AppTileGroup(
          key: ValueKey(library.id),
          label: library.name,
          labelTrailing: _FavoriteStar(
            library: library,
            starred: favorites.contains(library.id),
          ),
          children: [
            for (final room in library.rooms)
              AppTile(
                title: room.name,
                subtitle: accessLabel(room),
                onPress: () =>
                    Navigator.of(context)
                        .pushNamed('/library-room', arguments: room),
              ),
          ],
        ),
    ];
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding,
      itemCount: sections.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (_, i) => Appear(index: i, child: sections[i]),
    );
  }
}

/// "Su prenotazione", "Accesso libero" or "Chiusa".
String accessLabel(LibraryRoom room) => switch (room.access) {
  RoomAccess.booking => 'Su prenotazione',
  RoomAccess.free => 'Accesso libero',
  RoomAccess.closed => 'Chiusa',
};

class _UpcomingReservations extends ConsumerWidget {
  const _UpcomingReservations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(libraryReservationsProvider);
    final upcoming = [...?value.value?.where((r) => !r.isOver())]
      ..sort((a, b) => a.start.compareTo(b.start));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          'Le tue prenotazioni',
          trailing: AppButton(
            label: 'Tutte',
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.sm,
            expand: false,
            onPress: () =>
                Navigator.of(context).pushNamed('/library-reservations'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (value.isLoading && !value.hasValue)
          const AppSkeleton(height: 96, radius: AppRadii.lg)
        else if (value.hasError && !value.hasValue)
          AppButton(
            label: 'Prenotazioni non disponibili, riprova',
            icon: AppIcons.refresh,
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.sm,
            onPress: () => ref.invalidate(libraryReservationsProvider),
          )
        else if (upcoming.isEmpty)
          const AppText(
            'Nessuna prenotazione in programma.',
            tone: AppTextTone.muted,
          )
        else
          for (final reservation in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: LibraryReservationCard(reservation: reservation),
            ),
      ],
    );
  }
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
          tint: context.colors.violet,
          title: 'Minerva',
          caption: 'Catalogo di libri e riviste',
          url: minervaUrl,
        ),
      ),
      BentoTile(
        child: _LinkCard(
          icon: AppIcons.help,
          tint: context.colors.emerald,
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
    padding: const EdgeInsets.all(AppSpacing.md),
    onPress: () async {
      final opened = await ref.read(linkOpenerProvider).open(url);
      if (!opened && context.mounted) {
        await showAppDialog(
          context: context,
          icon: AppIcons.error,
          title: 'Impossibile aprire il link',
          message: url,
        );
      }
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon.tinted(icon, tint: tint),
            const Spacer(),
            AppIcon(
              AppIcons.link,
              size: 18,
              color: context.colors.mutedForeground,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppText(title, variant: AppTextVariant.bodyStrong, maxLines: 1),
        AppText(
          caption,
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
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
  Widget build(BuildContext context, WidgetRef ref) => AppPressable(
    semanticLabel: starred
        ? 'Togli ${library.name} dalle preferite'
        : 'Metti ${library.name} tra le preferite',
    onPress: () =>
        ref.read(favoriteLibrariesProvider.notifier).toggle(library.id),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: AppIcon(
        starred ? AppIcons.favoriteActive : AppIcons.favorite,
        size: 20,
        color: starred
            ? context.colors.amber.foreground
            : context.colors.mutedForeground,
      ),
    ),
  );
}

/// Explains free access and generates the QR pass for whoever has no
/// Carta La Statale, or opens the one already valid today.
class AccessPassCard extends ConsumerWidget {
  const AccessPassCard({super.key, required this.pass});

  final LibraryRoom pass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tint = context.colors.sky;
    final valid = ref
        .watch(libraryReservationsProvider)
        .value
        ?.where((r) => r.roomId == pass.id && !r.isOver())
        .firstOrNull;
    return AppCard(
      tint: tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon.tinted(AppIcons.qrCode, tint: tint),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppText(
                  'Accesso con QR code',
                  variant: AppTextVariant.title,
                  color: tint.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            valid == null
                ? 'Nelle sale ad accesso libero entri con la Carta La Statale. '
                      'Se non ce l\'hai, genera un QR code valido per oggi e '
                      'mostralo all\'ingresso.'
                : 'Hai già il QR code di oggi, valido fino alle '
                      '${formatTime(valid.end)}: mostralo all\'ingresso delle '
                      'sale ad accesso libero.',
          ),
          const SizedBox(height: AppSpacing.md),
          if (valid == null)
            BusyButton(
              label: 'Genera QR code',
              icon: AppIcons.qrCode,
              onPress: () => createAccessPass(context, ref, pass),
            )
          else
            AppButton(
              label: 'Mostra il QR code',
              icon: AppIcons.qrCode,
              onPress: () =>
                  Navigator.of(context)
                      .pushNamed('/library-reservation', arguments: valid),
            ),
        ],
      ),
    );
  }
}
