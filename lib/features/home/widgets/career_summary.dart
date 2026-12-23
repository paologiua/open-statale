import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/credits_progress.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/student_data.dart';

/// The career in short: the average, the credits and the last grade. Leads
/// to the Career tab.
class CareerSummary extends StatelessWidget {
  const CareerSummary({super.key, required this.data, this.onOpen});

  final StudentData data;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final career = data.career;
    final last = career.lastRecordedExam;
    final exams = career.recordedExamsNumber;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader('La tua carriera', onPress: onOpen),
        const SizedBox(height: AppSpacing.sm),
        AppCard.solid(
          color: colors.artLilac,
          padding: EdgeInsets.zero,
          child: data.average <= 0
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: AppText(
                    "Ancora nessun voto. Il primo è dietro l'angolo!",
                    variant: AppTextVariant.subtitle,
                    color: colors.ink,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.lg,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Media',
                              variant: AppTextVariant.bodyStrong,
                              color: colors.ink,
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AppText(
                                formatAverage(data.average),
                                variant: AppTextVariant.metricLarge,
                                color: colors.ink,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            AppText(
                              exams == 1
                                  ? 'su 1 esame\nregistrato'
                                  : 'su $exams esami\nregistrati',
                              variant: AppTextVariant.bodySmall,
                              color: colors.ink,
                            ),
                          ],
                        ),
                      ),
                      const Expanded(
                        flex: 9,
                        child: AppIllustration(AppDrawing.groovy),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.page),
        CreditsProgress(
          earned: career.totalCfu,
          planned: plannedCfu(data.curriculum),
        ),
        if (last.course.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.page),
          MergeSemantics(
            child: Row(
              children: [
                ValueTile(last.vote),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        courseTitle(last.course),
                        variant: AppTextVariant.bodyStrong,
                      ),
                      AppText(
                        [
                          'Ultimo voto',
                          if (last.date.isNotEmpty) last.date,
                        ].join(', '),
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
