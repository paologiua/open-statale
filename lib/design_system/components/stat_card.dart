import 'package:flutter/widgets.dart';

import '../primitives/app_card.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// A big number with a label on a pastel card, e.g. "27,4 · Media".
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.tint,
    this.onPress,
  });

  final String value;
  final String label;
  final IconData icon;
  final AppTint tint;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => AppCard(
    tint: tint,
    onPress: onPress,
    semanticLabel: '$label: $value',
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, color: tint.foreground, size: 20),
          const SizedBox(height: AppSpacing.md),
          // Fixed height, so that cards in a row match even when a long
          // value is scaled down to fit.
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(34),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AppText(
                value,
                variant: AppTextVariant.metric,
                color: tint.foreground,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            label,
            variant: AppTextVariant.label,
            color: tint.foreground,
            maxLines: 2,
          ),
        ],
      ),
    ),
  );
}
