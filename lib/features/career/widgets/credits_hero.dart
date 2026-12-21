import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';

/// Hero card of the Career tab: a big ring with earned against planned CFU.
class CreditsHero extends StatelessWidget {
  const CreditsHero({super.key, required this.earned, required this.planned});

  final double earned;

  /// Sum of the study plan's CFU; 0 when the plan is empty.
  final double planned;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = planned > 0 ? earned / planned : 0.0;
    final percent = (progress.clamp(0, 1) * 100).round();
    final remaining = planned - earned;

    return AppCard.hero(
      child: Row(
        children: [
          ProgressRing(
            value: progress,
            size: 116,
            stroke: 11,
            color: colors.onHero,
            trackColor: const Color(0x33FFFFFF),
            semanticLabel: 'Crediti acquisiti',
            center: AppText(
              '$percent%',
              variant: AppTextVariant.headline,
              color: colors.onHero,
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Crediti',
                  variant: AppTextVariant.label,
                  color: colors.onHeroMuted,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  planned > 0
                      ? '${formatCfu(earned)} / ${formatCfu(planned)}'
                      : formatCfu(earned),
                  variant: AppTextVariant.headline,
                  color: colors.onHero,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppText(
                  planned <= 0
                      ? 'CFU acquisiti'
                      : remaining <= 0
                      ? 'Hai completato il piano. Grande!'
                      : 'Mancano ${formatCfu(remaining)} CFU al traguardo',
                  variant: AppTextVariant.bodySmall,
                  color: colors.onHeroMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
