import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_card.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// A tappable card that leads to another page: tinted icon, title, subtitle.
class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onPress,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AppTint tint;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => AppCard(
    onPress: onPress,
    semanticLabel: title,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        AppIcon.tinted(icon, tint: tint),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(title, variant: AppTextVariant.bodyStrong, maxLines: 1),
              AppText(
                subtitle,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
                maxLines: 1,
              ),
            ],
          ),
        ),
        AppIcon(AppIcons.chevronRight, color: context.colors.mutedForeground),
      ],
    ),
  );
}
