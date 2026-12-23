import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';

/// The credits earned against those of the study plan, over a bar. Without
/// a plan it only says the credits.
class CreditsProgress extends StatelessWidget {
  const CreditsProgress({
    super.key,
    required this.earned,
    required this.planned,
  });

  final double earned;

  /// Sum of the study plan's CFU; 0 when the plan is empty.
  final double planned;

  @override
  Widget build(BuildContext context) {
    final missing = planned - earned;
    if (planned <= 0) {
      return AppText(
        '${formatCfu(earned)} CFU acquisiti',
        variant: AppTextVariant.bodyStrong,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.md,
          children: [
            AppText(
              '${formatCfu(earned)} CFU su ${formatCfu(planned)}',
              variant: AppTextVariant.bodyStrong,
            ),
            AppText(
              missing <= 0
                  ? 'Piano completato'
                  : 'Ne mancano ${formatCfu(missing)}',
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppProgressBar(
          value: earned / planned,
          semanticLabel: 'Crediti acquisiti',
        ),
      ],
    );
  }
}
