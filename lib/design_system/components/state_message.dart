import 'package:flutter/widgets.dart';

import '../primitives/app_button.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// A centred icon, title, message and optional action: the base of empty
/// and error states.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.tint,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final AppTint? tint;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon.tinted(
              icon,
              tint: tint ?? context.colors.blue,
              size: 32,
              boxSize: 72,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppText.title(title, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AppText(
                message!,
                tone: AppTextTone.muted,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: actionLabel!,
                icon: actionIcon,
                onPress: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
