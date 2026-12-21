import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/career_statistics.dart';

/// The share of the earned credits of each scientific-disciplinary sector.
class SectorsCard extends StatelessWidget {
  const SectorsCard({super.key, required this.sectors});

  final List<SectorCredits> sectors;

  @override
  Widget build(BuildContext context) {
    final total = sectors.fold(0.0, (sum, sector) => sum + sector.cfu);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Crediti per settore'),
          for (final (i, sector) in sectors.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            _SectorRow(sector: sector, share: sector.cfu / total),
          ],
        ],
      ),
    );
  }
}

class _SectorRow extends StatelessWidget {
  const _SectorRow({required this.sector, required this.share});

  final SectorCredits sector;
  final double share;

  @override
  Widget build(BuildContext context) {
    final average = sector.average;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  sector.sector.isEmpty ? 'Senza settore' : sector.sector,
                  variant: AppTextVariant.label,
                ),
              ),
              AppText(
                '${formatCfu(sector.cfu)} CFU',
                variant: AppTextVariant.label,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: AppProgressBar(value: share, color: context.colors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText.caption(
            '${sector.exams == 1 ? '1 esame' : '${sector.exams} esami'}'
            '${average == null ? '' : ' · media ${formatAverage(average)}'}',
          ),
        ],
      ),
    );
  }
}
