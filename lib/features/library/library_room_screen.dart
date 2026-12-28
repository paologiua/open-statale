import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/library/widgets/access_pass_card.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/rome_time.dart';
import 'package:open_statale/services/link_opener.dart';

/// A reading room: its notice and, when it is booked, the free times by
/// length and day. Opened with the [LibraryRoom] as route argument.
class LibraryRoomScreen extends ConsumerStatefulWidget {
  const LibraryRoomScreen({super.key});

  @override
  ConsumerState<LibraryRoomScreen> createState() => _LibraryRoomScreenState();
}

class _LibraryRoomScreenState extends ConsumerState<LibraryRoomScreen> {
  Duration? _duration;
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final room = ModalRoute.of(context)!.settings.arguments! as LibraryRoom;
    final pass = ref.watch(libraryCatalogProvider).value?.accessPass;

    final sections = [
      _Notice(room: room),
      if (room.access == RoomAccess.free && pass != null)
        AccessPassCard(pass: pass),
      if (room.canBook) _booking(room),
    ];
    return AppScaffold(
      body: BandDetailPage(
        color: context.colors.artSky,
        context: [
          if (room.libraryName.isNotEmpty) room.libraryName,
          if (room.seats > 0) '${room.seats} posti',
        ].join(' · '),
        title: room.name,
        children: [
          for (final (i, section) in sections.indexed)
            Appear(index: i, child: section),
        ],
      ),
    );
  }

  Widget _booking(LibraryRoom room) {
    if (room.durations.isEmpty) {
      return const AppText(
        'Questa sala non ha orari prenotabili dall\'app.',
        tone: AppTextTone.muted,
      );
    }
    final duration = _duration ?? room.durations.first;
    final days = ref.watch(libraryDaysProvider(room, duration));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Durata'),
        _Choices(
          options: room.durations,
          selected: duration,
          label: formatDuration,
          onSelect: (d) => setState(() => _duration = d),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader('Giorno'),
        AsyncValueView(
          value: days,
          loading: (_) => const AppSkeleton(height: 40, radius: AppRadii.md),
          onRetry: () => ref.invalidate(libraryDaysProvider(room, duration)),
          data: (context, days) {
            if (days.isEmpty) {
              return const Appear(
                child: AppText(
                  'Nessun giorno con posti liberi. Si prenota con pochi giorni '
                  'di anticipo: riprova più avanti.',
                  tone: AppTextTone.muted,
                ),
              );
            }
            final day = days.contains(_day) ? _day! : days.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Appear(
                  child: _Choices(
                    options: days,
                    selected: day,
                    label: formatShortDay,
                    onSelect: (d) => setState(() => _day = d),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Appear(index: 1, child: SectionHeader(formatLongDay(day))),
                _Slots(room: room, day: day, duration: duration),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The notice of the room on the portal, with its links. Free access is
/// plain text, so that the pass below stands out; else a coloured card.
class _Notice extends StatelessWidget {
  const _Notice({required this.room});

  final LibraryRoom room;

  @override
  Widget build(BuildContext context) {
    if (room.access == RoomAccess.free) {
      final color = context.colors.primaryText;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: AppText.title(accessLabel(room))),
          if (room.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            AppText(room.description),
          ],
          for (final link in room.links)
            _NoticeLink(
              link,
              children: [
                Expanded(child: AppText(link.label, color: color)),
                const SizedBox(width: AppSpacing.md),
                AppIcon(AppIcons.link, size: 18, color: color),
              ],
            ),
        ],
      );
    }
    final (icon, tint) = accessLook(context, room.access);
    return LibraryCard(
      tint: tint,
      icon: icon,
      title: accessLabel(room),
      children: [
        if (room.description.isNotEmpty) AppText(room.description),
        for (final link in room.links)
          _NoticeLink(
            link,
            children: [
              AppIcon(AppIcons.link, size: 18, color: tint.foreground),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppText(
                  link.label,
                  variant: AppTextVariant.label,
                  color: tint.foreground,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A link of the notice. A row rather than a button: library names are long
/// and must wrap instead of overflowing.
class _NoticeLink extends ConsumerWidget {
  const _NoticeLink(this.link, {required this.children});

  final NoticeLink link;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPressable(
    semanticLabel: link.label,
    onPress: () => ref.read(linkOpenerProvider).open(link.url),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
      child: Row(children: children),
    ),
  );
}

class _Slots extends ConsumerStatefulWidget {
  const _Slots({required this.room, required this.day, required this.duration});

  final LibraryRoom room;
  final DateTime day;
  final Duration duration;

  @override
  ConsumerState<_Slots> createState() => _SlotsState();
}

class _SlotsState extends ConsumerState<_Slots> {
  /// The time being booked: until it is done no other can be chosen.
  LibrarySlot? _booking;

  Future<void> _book(LibrarySlot slot) async {
    try {
      await bookSlot(
        context,
        ref,
        slot,
        onConfirmed: () => setState(() => _booking = slot),
      );
    } finally {
      if (mounted) setState(() => _booking = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = librarySlotsProvider(
      widget.room,
      widget.day,
      widget.duration,
    );
    return AsyncValueView(
      value: ref.watch(provider),
      loading: (_) => const AppSkeleton(height: 160, radius: AppRadii.lg),
      onRetry: () => ref.invalidate(provider),
      data: (context, slots) {
        final now = romeNow();
        final free = slots
            .where((s) => s.available > 0 && s.end.isAfter(now))
            .toList();
        if (free.isEmpty) {
          return const Appear(
            child: AppText(
              'Nessun posto libero in questo giorno.',
              tone: AppTextTone.muted,
            ),
          );
        }
        return Appear(
          child: AppTileGroup(
            children: [
              for (final slot in free)
                AppTile(
                  title: formatTimeRange(slot.start, slot.end),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        slot.available == 1
                            ? '1 posto libero'
                            : '${slot.available} posti liberi',
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (slot == _booking)
                        const AppSpinner(
                          size: AppSpinnerSize.sm,
                          semanticLabel: 'Prenotazione in corso',
                        )
                      else
                        const AppIcon(AppIcons.chevronRight, size: 18),
                    ],
                  ),
                  onPress: _booking == null ? () => _book(slot) : null,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A row of options, one of them selected, that wraps on more lines.
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.label,
    required this.onSelect,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) label;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final option in options)
        AppButton(
          label: label(option),
          size: AppButtonSize.sm,
          expand: false,
          variant: option == selected
              ? AppButtonVariant.primary
              : AppButtonVariant.outline,
          onPress: () => onSelect(option),
        ),
    ],
  );
}
