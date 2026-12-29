import 'package:flutter/widgets.dart';

import '../primitives/app_button.dart';
import '../primitives/app_illustration.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'appear.dart';

/// A centred drawing, title, message and optional action: the base of empty
/// and error states. It comes in by itself: no [Appear] around it.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionLoading = false,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
    this.secondaryLoading = false,
    this.tertiaryLabel,
    this.tertiaryIcon,
    this.onTertiary,
    this.drawing = AppDrawing.chilling,
    this.surface,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool actionLoading;

  /// A second, quieter action below the first.
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;
  final bool secondaryLoading;

  /// A third one, as quiet as the second.
  final String? tertiaryLabel;
  final IconData? tertiaryIcon;
  final VoidCallback? onTertiary;
  final AppDrawing drawing;

  /// Behind the drawing. Defaults to the lilac art surface.
  final Color? surface;

  @override
  Widget build(BuildContext context) {
    return Appear(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 220,
                height: 160,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: surface ?? context.colors.artLilac,
                  borderRadius: AppRadii.lgAll,
                ),
                child: AppIllustration(drawing),
              ),
              const SizedBox(height: AppSpacing.xl),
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
                  loading: actionLoading,
                  expand: false,
                ),
              ],
              if (secondaryLabel != null) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: secondaryLabel!,
                  icon: secondaryIcon,
                  onPress: onSecondary,
                  loading: secondaryLoading,
                  variant: AppButtonVariant.ghost,
                  expand: false,
                ),
              ],
              if (tertiaryLabel != null) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: tertiaryLabel!,
                  icon: tertiaryIcon,
                  onPress: onTertiary,
                  variant: AppButtonVariant.ghost,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
