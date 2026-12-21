import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/library/library_screen.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/library.dart';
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

    return AppScaffold(
      header: const AppDetailHeader(title: 'Sala'),
      body: ListView(
        padding: listPagePadding,
        children: [
          Appear(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.caption(
                  [
                    if (room.libraryName.isNotEmpty) room.libraryName,
                    if (room.seats > 0) '${room.seats} posti',
                  ].join(' · '),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText.headline(room.name),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Appear(index: 1, child: _Notice(room: room)),
          if (room.access == RoomAccess.free && pass != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Appear(index: 2, child: AccessPassCard(pass: pass)),
          ],
          if (room.canBook) ...[
            const SizedBox(height: AppSpacing.xl),
            Appear(index: 2, child: _booking(room)),
          ],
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
        const SizedBox(height: AppSpacing.sm),
        _Choices(
          options: room.durations,
          selected: duration,
          label: formatDuration,
          onSelect: (d) => setState(() => _duration = d),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader('Giorno'),
        const SizedBox(height: AppSpacing.sm),
        AsyncValueView(
          value: days,
          loading: (_) => const AppSkeleton(height: 40, radius: AppRadii.md),
          onRetry: () => ref.invalidate(libraryDaysProvider(room, duration)),
          data: (context, days) {
            if (days.isEmpty) {
              return const AppText(
                'Nessun giorno con posti liberi. Si prenota con pochi giorni '
                'di anticipo: riprova più avanti.',
                tone: AppTextTone.muted,
              );
            }
            final day = days.contains(_day) ? _day! : days.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Choices(
                  options: days,
                  selected: day,
                  label: formatShortDay,
                  onSelect: (d) => setState(() => _day = d),
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(formatLongDay(day)),
                const SizedBox(height: AppSpacing.sm),
                _Slots(room: room, day: day, duration: duration),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The notice of the room on the portal, with its links.
class _Notice extends ConsumerWidget {
  const _Notice({required this.room});

  final LibraryRoom room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final (tint, icon) = switch (room.access) {
      RoomAccess.free => (colors.emerald, AppIcons.freeAccess),
      RoomAccess.closed => (colors.amber, AppIcons.closed),
      RoomAccess.booking => (null, AppIcons.seat),
    };
    return AppCard(
      tint: tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon.tinted(icon, tint: tint ?? colors.blue),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppText(
                  accessLabel(room),
                  variant: AppTextVariant.title,
                  color: tint?.foreground,
                ),
              ),
            ],
          ),
          if (room.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            AppText(room.description),
          ],
          for (final link in room.links)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              // A row rather than a button: library names are long and
              // must wrap instead of overflowing.
              child: AppPressable(
                semanticLabel: link.label,
                onPress: () => ref.read(linkOpenerProvider).open(link.url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: AppIcon(
                          AppIcons.link,
                          size: 18,
                          color: context.colors.primaryText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppText(
                          link.label,
                          variant: AppTextVariant.label,
                          tone: AppTextTone.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Slots extends ConsumerWidget {
  const _Slots({required this.room, required this.day, required this.duration});

  final LibraryRoom room;
  final DateTime day;
  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = librarySlotsProvider(room, day, duration);
    return AsyncValueView(
      value: ref.watch(provider),
      loading: (_) => const AppSkeleton(height: 160, radius: AppRadii.lg),
      onRetry: () => ref.invalidate(provider),
      data: (context, slots) {
        final now = DateTime.now();
        final free = slots
            .where((s) => s.available > 0 && s.end.isAfter(now))
            .toList();
        if (free.isEmpty) {
          return const AppText(
            'Nessun posto libero in questo giorno.',
            tone: AppTextTone.muted,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final slot in free)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onPress: () => bookSlot(context, ref, slot),
                  semanticLabel:
                      'Prenota ${formatTimeRange(slot.start, slot.end)}',
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          formatTimeRange(slot.start, slot.end),
                          variant: AppTextVariant.bodyStrong,
                        ),
                      ),
                      AppText(
                        slot.available == 1
                            ? '1 posto libero'
                            : '${slot.available} posti liberi',
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                    ],
                  ),
                ),
              ),
          ],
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
