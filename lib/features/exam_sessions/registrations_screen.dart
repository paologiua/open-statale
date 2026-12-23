import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/confirmed_registration.dart';

/// The exam sessions the student has registered for, from the exam
/// registration service: date and time, place, president and the
/// confirmation code of each registration.
class RegistrationsScreen extends ConsumerWidget {
  const RegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppDetailHeader(title: 'Iscrizioni confermate'),
    body: AsyncValueView(
      value: ref.watch(confirmedRegistrationsProvider),
      loading: (_) => const ListSkeleton(),
      onRetry: () => ref.invalidate(confirmedRegistrationsProvider),
      data: (context, registrations) => AppRefresh(
        onRefresh: () => ref.refresh(confirmedRegistrationsProvider.future),
        child: _content(registrations),
      ),
    ),
  );

  Widget _content(List<ConfirmedRegistration> registrations) {
    if (registrations.isEmpty) {
      return const EmptyState(
        title: 'Nessuna iscrizione',
        message: 'Non sei iscritto a nessun appello.',
      );
    }
    final sorted = [...registrations]
      ..sort(
        (a, b) => (a.day ?? DateTime(9999)).compareTo(b.day ?? DateTime(9999)),
      );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding,
      children: [
        for (final (i, registration) in sorted.indexed)
          Appear(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _RegistrationCard(registration: registration, index: i),
            ),
          ),
      ],
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard({required this.registration, required this.index});

  final ConfirmedRegistration registration;
  final int index;

  @override
  Widget build(BuildContext context) {
    final r = registration;
    final countdown = switch (r.day) {
      final day? => daysUntil(day),
      null => '',
    };
    final when = [
      if (r.date.isNotEmpty) r.date,
      if (r.time.isNotEmpty) 'ore ${r.time}',
    ].join(' · ');
    final details = [
      if (r.kind.isNotEmpty) sentenceCase(r.kind),
      if (r.place.isNotEmpty) placeName(r.place),
    ];
    final facts = [
      if (r.president.isNotEmpty) 'Presidente: ${personName(r.president)}',
      if (r.position.isNotEmpty) 'Iscrizione n. ${r.position}',
      if (r.credits.isNotEmpty) '${r.credits} CFU',
    ];

    return AppCard(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    when.isEmpty ? 'Data non disponibile' : when,
                    variant: AppTextVariant.caption,
                  ),
                ),
                if (countdown.isNotEmpty)
                  AppBadge(label: countdown, tint: tintFor(context, index)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppText(courseTitle(r.course), variant: AppTextVariant.title),
            if (details.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(details.join(' · ')),
            ],
            for (final fact in facts)
              AppText(
                fact,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            if (r.confirmationCode.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              const AppText(
                'Codice di conferma',
                variant: AppTextVariant.caption,
              ),
              AppText(r.confirmationCode, variant: AppTextVariant.bodyStrong),
            ],
            if (r.code.isNotEmpty && r.date.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Ricevuta',
                icon: AppIcons.pdf,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.sm,
                expand: false,
                onPress: () =>
                    Navigator.of(context).pushNamed('/receipt', arguments: r),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
