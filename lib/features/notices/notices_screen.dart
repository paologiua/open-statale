import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/notice.dart';

/// Notices from the university ("Avvisi - studenti").
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Avvisi'),
    body: StudentDataView(
      loading: (_) => const ListSkeleton(),
      builder: (context, student) => _content(student.notices),
    ),
  );

  Widget _content(List<Notice> notices) {
    if (notices.isEmpty) {
      return const EmptyState(
        icon: AppIcons.notice,
        title: 'Nessun avviso',
        message: 'Non ci sono avvisi per te in questo momento.',
      );
    }

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        itemCount: notices.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) => Appear(
          index: i,
          child: _NoticeCard(notice: notices[i]),
        ),
      ),
    );
  }
}

/// A notice with its date and summary. Opens the detail when there is more:
/// a page with the full text, or links and attachments.
class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasDetail = notice.hasDetail;
    final attachments = notice.links.length;
    return AppCard(
      onPress: hasDetail
          ? () => Navigator.of(context).pushNamed('/notice', arguments: notice)
          : null,
      semanticLabel: hasDetail ? '${notice.title}, apri l\'avviso' : null,
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice.date.isNotEmpty) ...[
              AppText.caption(notice.date),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppText(notice.title, variant: AppTextVariant.bodyStrong),
            if (notice.body.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                notice.body,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ],
            if (hasDetail) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  AppText(
                    notice.url.isNotEmpty
                        ? 'Leggi tutto'
                        : attachments == 1
                        ? '1 link'
                        : '$attachments link',
                    variant: AppTextVariant.label,
                    color: colors.primaryText,
                  ),
                  AppIcon(
                    AppIcons.chevronRight,
                    size: 18,
                    color: colors.primaryText,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
