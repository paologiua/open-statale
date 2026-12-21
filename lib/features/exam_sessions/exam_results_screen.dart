import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/exam_result.dart';

/// The published results of the exams and of the intermediate tests. Read
/// only: results are accepted or rejected on unimia.
class ExamResultsScreen extends ConsumerWidget {
  const ExamResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppDetailHeader(title: 'Esiti degli esami'),
    body: AsyncValueView(
      value: ref.watch(examResultsProvider),
      loading: (_) => const ListSkeleton(),
      onRetry: () => ref.invalidate(examResultsProvider),
      data: (context, results) => AppRefresh(
        onRefresh: () => ref.refresh(examResultsProvider.future),
        child: _content(results),
      ),
    ),
  );

  Widget _content(ExamResults results) {
    final (:exams, :intermediate) = results;
    if (exams.isEmpty && intermediate.isEmpty) {
      return const EmptyState(
        icon: AppIcons.exam,
        title: 'Nessun esito',
        message: 'Non ci sono esiti pubblicati.',
      );
    }
    final items = <Widget>[
      if (exams.isNotEmpty) ...[
        const SectionHeader('Esiti finali'),
        for (final result in exams) _ResultCard(result: result),
      ],
      if (intermediate.isNotEmpty) ...[
        const SectionHeader('Prove in itinere'),
        for (final result in intermediate) _ResultCard(result: result),
      ],
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding,
      children: [
        for (final (i, item) in items.indexed)
          Appear(
            index: i,
            child: item is SectionHeader && i > 0
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: item,
                  )
                : item,
          ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final colors = context.colors;
    final facts = [
      if (r.president.isNotEmpty) 'Presidente: ${titleCase(r.president)}',
      [
        if (r.credits.isNotEmpty) '${r.credits} CFU',
        if (r.publishedOn.isNotEmpty) 'Pubblicato il ${r.publishedOn}',
      ].join(' · '),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      r.date.isEmpty ? 'Data non disponibile' : r.date,
                      variant: AppTextVariant.caption,
                    ),
                  ),
                  if (r.grade.isNotEmpty)
                    AppBadge(
                      label: r.grade,
                      tint: r.hasMark ? colors.emerald : colors.amber,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AppText(titleCase(r.course), variant: AppTextVariant.title),
              if (r.status.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                AppText(r.status),
              ],
              for (final fact in facts)
                if (fact.isNotEmpty)
                  AppText(
                    fact,
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
