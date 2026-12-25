import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

const _ink = Color(0xFF1D1B22);

/// Stands in for the PDF, which only the real viewer can draw.
class PdfStandIn extends StatelessWidget {
  const PdfStandIn({super.key, required this.receipt});
  final bool receipt;

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFD9D7DE),
    padding: const EdgeInsets.all(AppSpacing.lg),
    alignment: Alignment.topCenter,
    child: AspectRatio(
      aspectRatio: 210 / 297,
      child: Container(
        color: const Color(0xFFFFFFFF),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              receipt ? 'Ricevuta di iscrizione' : 'Prenotazione',
              variant: AppTextVariant.title,
              color: _ink,
            ),
            const SizedBox(height: AppSpacing.md),
            AppText(
              receipt
                  ? 'Basi di dati, 20/01/2027'
                  : 'BSGU - Diritto del Lavoro, 12/01/2027',
              variant: AppTextVariant.bodySmall,
              color: _ink,
            ),
            const SizedBox(height: AppSpacing.xl),
            const _Lines(6),
          ],
        ),
      ),
    ),
  );
}

class _Lines extends StatelessWidget {
  const _Lines(this.count);
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < count; i++)
        Container(
          height: 8,
          width: const [240.0, 210.0, 170.0][i % 3],
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          color: const Color(0xFFE6E4EA),
        ),
    ],
  );
}
