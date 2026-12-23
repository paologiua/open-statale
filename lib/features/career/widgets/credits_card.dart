import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';

/// The feature card of the Career tab: earned against planned CFU.
class CreditsCard extends StatelessWidget {
  const CreditsCard({super.key, required this.earned, required this.planned});

  final double earned;

  /// Sum of the study plan's CFU; 0 when the plan is empty.
  final double planned;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remaining = planned - earned;
    return AppCard.solid(
      color: colors.artLilac,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            'Crediti',
            variant: AppTextVariant.bodyStrong,
            color: colors.ink,
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AppText(
              planned > 0
                  ? '${formatCfu(earned)} / ${formatCfu(planned)}'
                  : formatCfu(earned),
              variant: AppTextVariant.metricLarge,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (planned > 0) ...[
            AppProgressBar(
              value: earned / planned,
              semanticLabel: 'Crediti acquisiti',
              color: colors.feature,
              trackColor: const Color(0x8CFFFFFF),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppText(
            planned <= 0
                ? 'CFU acquisiti'
                : remaining <= 0
                ? 'Hai completato il piano. Grande!'
                : 'Mancano ${formatCfu(remaining)} CFU al traguardo',
            variant: AppTextVariant.bodySmall,
            color: colors.ink,
          ),
        ],
      ),
    );
  }
}
