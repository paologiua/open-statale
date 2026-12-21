import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/last_exam.dart';

/// The last recorded exam, with its grade in a soft blue badge.
class LastGradeTile extends StatelessWidget {
  const LastGradeTile({super.key, required this.exam});

  final LastRecordedExam exam;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (exam.course.isEmpty) {
      return const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Ultimo voto',
              variant: AppTextVariant.label,
              tone: AppTextTone.muted,
            ),
            SizedBox(height: AppSpacing.sm),
            AppText(
              "Ancora nessun esame. Il primo è dietro l'angolo!",
              variant: AppTextVariant.bodySmall,
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: AppText(
                    'Ultimo voto',
                    variant: AppTextVariant.label,
                    tone: AppTextTone.muted,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: AppRadii.pillAll,
                  ),
                  child: AppText(
                    exam.vote,
                    variant: AppTextVariant.title,
                    color: colors.onPrimarySoft,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppText(
              titleCase(exam.course),
              variant: AppTextVariant.bodyStrong,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppText.caption(exam.date),
          ],
        ),
      ),
    );
  }
}
