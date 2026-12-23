import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/notice.dart';

/// Notices from the university ("Avvisi - studenti"). A section of Home.
class NoticesSection extends StatelessWidget {
  const NoticesSection({super.key, required this.notices});

  final List<Notice> notices;

  @override
  Widget build(BuildContext context) {
    if (notices.isEmpty) {
      return const EmptyState(
        title: 'Nessun avviso',
        message: 'Non ci sono avvisi per te in questo momento.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, notice) in notices.indexed)
          Appear(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _NoticeCard(notice: notice),
            ),
          ),
      ],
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
      semanticLabel: hasDetail
          ? '${sentenceCase(notice.title)}, apri l\'avviso'
          : null,
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice.date.isNotEmpty) ...[
              AppText.caption(notice.date),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppText(
              sentenceCase(notice.title),
              variant: AppTextVariant.bodyStrong,
            ),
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
