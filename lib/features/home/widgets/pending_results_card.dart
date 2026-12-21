import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/student_status.dart';

/// Warns that some exam results wait to be accepted or rejected.
class PendingResultsCard extends StatelessWidget {
  const PendingResultsCard({super.key, required this.status});

  final StudentStatus status;

  @override
  Widget build(BuildContext context) {
    final tint = context.colors.amber;
    return AppCard(
      tint: tint,
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(AppIcons.alert, color: tint.foreground),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'Hai esiti da accettare',
                    variant: AppTextVariant.bodyStrong,
                    color: tint.foreground,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final result in status.pendingResults)
                    AppText(
                      result,
                      variant: AppTextVariant.bodySmall,
                      color: tint.foreground,
                    ),
                  AppText(
                    'Puoi accettarli o rifiutarli entro 10 giorni dalla '
                    'pubblicazione, su unimia.',
                    variant: AppTextVariant.bodySmall,
                    color: tint.foreground,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
