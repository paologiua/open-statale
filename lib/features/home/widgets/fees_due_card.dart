import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/fees.dart';

/// Warns that some fees are to be paid, and by when if the office says it.
/// Opens the fees.
class FeesDueCard extends StatelessWidget {
  const FeesDueCard({super.key, required this.fees});

  final Fees fees;

  @override
  Widget build(BuildContext context) {
    final tint = context.colors.amber;
    final title = 'Tasse da pagare: ${formatEuro(fees.toPay)}';
    final deadline = fees.nextDeadline;
    return AppCard(
      tint: tint,
      semanticLabel: deadline.isEmpty ? title : '$title, scadenza $deadline',
      onPress: () => Navigator.of(context).pushNamed('/fees'),
      child: Row(
        children: [
          AppIcon(AppIcons.fees, color: tint.foreground),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  variant: AppTextVariant.bodyStrong,
                  color: tint.foreground,
                ),
                if (deadline.isNotEmpty)
                  AppText(
                    'Scadenza $deadline',
                    variant: AppTextVariant.bodySmall,
                    color: tint.foreground,
                  ),
              ],
            ),
          ),
          AppIcon(AppIcons.chevronRight, color: tint.foreground),
        ],
      ),
    );
  }
}
