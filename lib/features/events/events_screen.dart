import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/events_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/uni_event.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// The labs, seminars and other events of the registration service. Those
/// of other degree courses, which the student can't register for, are kept
/// apart.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppDetailHeader(title: 'Laboratori e seminari'),
    body: AsyncValueView(
      value: ref.watch(eventsProvider),
      loading: (_) => const ListSkeleton(),
      onRetry: () => ref.invalidate(eventsProvider),
      data: (context, events) => AppRefresh(
        onRefresh: () => ref.refresh(eventsProvider.future),
        child: _content(context, ref, events),
      ),
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref, List<UniEvent> events) {
    void openSite() =>
        ref.read(unimiWebOpenerProvider).open(context, UnimiWebPage.events);
    if (events.isEmpty) {
      return StateMessage(
        icon: AppIcons.event,
        title: 'Nessun evento',
        message: 'Non ci sono laboratori o seminari in arrivo.',
        actionLabel: 'Vedi sul sito',
        actionIcon: AppIcons.link,
        onAction: openSite,
      );
    }
    final available = [
      for (final e in events)
        if (e.available) e,
    ];
    final others = [
      for (final e in events)
        if (!e.available) e,
    ];
    final items = <Widget>[
      if (available.isEmpty)
        const AppText(
          'Nessun evento a cui puoi iscriverti.',
          tone: AppTextTone.muted,
        )
      else ...[
        AppButton(
          label: 'Iscriviti sul sito',
          icon: AppIcons.link,
          variant: AppButtonVariant.outline,
          onPress: openSite,
        ),
        for (final event in available) _EventCard(event: event),
      ],
      if (others.isNotEmpty) ...[
        const SectionHeader('Non disponibili per te'),
        for (final event in others) _EventCard(event: event),
      ],
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding,
      children: [
        for (final (i, item) in items.indexed)
          Appear(
            index: i,
            child: Padding(
              padding: EdgeInsets.only(
                top: i == 0
                    ? 0
                    : item is SectionHeader
                    ? AppSpacing.lg
                    : AppSpacing.md,
              ),
              child: item,
            ),
          ),
      ],
    );
  }
}

/// A lab or seminar with its date, full title and whether registrations are
/// open. Events the student can't register for show no status.
class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final UniEvent event;

  @override
  Widget build(BuildContext context) {
    final status = event.available ? event.registrationStatus() : null;
    return AppCard(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.date.isNotEmpty || status != null) ...[
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (event.date.isNotEmpty) AppText.caption(event.date),
                    if (status != null) _badge(context, status),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppText(event.title, variant: AppTextVariant.bodyStrong),
            for (final line in [
              if (event.registrationFrom.isNotEmpty)
                'Iscrizioni dal ${event.registrationFrom} '
                    'al ${event.registrationTo}',
            ]) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                line,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Widget _badge(BuildContext context, RegistrationStatus status) =>
      switch (status) {
        RegistrationStatus.open => AppBadge(
          label: 'Iscrizioni aperte',
          tint: context.colors.emerald,
        ),
        RegistrationStatus.upcoming => AppBadge(
          label: 'Iscrizioni in arrivo',
          tint: context.colors.blue,
        ),
        RegistrationStatus.closed => const AppBadge(label: 'Iscrizioni chiuse'),
      };
}
