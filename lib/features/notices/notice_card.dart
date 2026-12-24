import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/notice.dart';

/// A notice with its date and summary. Opens the detail when there is more:
/// a page with the full text, or links and attachments.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice});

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
