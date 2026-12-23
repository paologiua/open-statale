import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// One of the [QuickActions].
class QuickAction {
  const QuickAction({
    required this.label,
    required this.icon,
    required this.tint,
    required this.onPress,
  });

  final String label;
  final IconData icon;
  final AppTint tint;
  final VoidCallback onPress;
}

/// Up to three actions side by side, each an icon with its name, instead of
/// a pile of buttons.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, action) in actions.indexed) ...[
        if (i > 0) const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppPressable(
            onPress: action.onPress,
            child: Column(
              children: [
                AppIcon.tinted(
                  action.icon,
                  tint: action.tint,
                  size: 24,
                  boxSize: 56,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppText(
                  action.label,
                  variant: AppTextVariant.label,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}
