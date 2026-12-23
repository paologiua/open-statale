import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../tokens/app_spacing.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'app_text.dart';

/// Shows a dialog with an optional icon, a title, a message and one button.
Future<void> showAppDialog({
  required BuildContext context,
  required String title,
  required String message,
  IconData? icon,
  String confirmLabel = 'Ok',
}) {
  return showFDialog<void>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      semanticsLabel: title,
      builder: (context, style) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              AppIcon.tinted(icon, tint: tintFor(context, 0)),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppText.title(title),
            const SizedBox(height: AppSpacing.sm),
            AppText(message, tone: AppTextTone.muted),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: confirmLabel,
              onPress: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Asks to confirm an action. True if [confirmLabel] was pressed.
/// [destructive] paints it red, for actions such as cancelling a booking.
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Annulla',
  IconData? icon,
  bool destructive = false,
}) async {
  final confirmed = await showFDialog<bool>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      semanticsLabel: title,
      builder: (context, style) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              AppIcon.tinted(icon, tint: tintFor(context, 0)),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppText.title(title),
            const SizedBox(height: AppSpacing.sm),
            AppText(message, tone: AppTextTone.muted),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: confirmLabel,
              variant: destructive
                  ? AppButtonVariant.destructive
                  : AppButtonVariant.primary,
              onPress: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: cancelLabel,
              variant: AppButtonVariant.ghost,
              onPress: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}

/// Shows [builder]'s content in a dialog with a title and a cancel button.
/// The content closes it with a result through the `close` callback it is
/// given; null if the user cancels.
Future<T?> showAppPanel<T>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context, void Function(T result) close)
  builder,
  String? message,
  String cancelLabel = 'Annulla',
}) => showFDialog<T>(
  context: context,
  builder: (context, style, animation) => FDialog(
    animation: animation,
    semanticsLabel: title,
    builder: (context, style) => Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // On a small screen this scrolls, and the button stays in sight.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.title(title),
                  if (message != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppText(message, tone: AppTextTone.muted),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  builder(
                    context,
                    (result) => Navigator.of(context).pop(result),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.ghost,
            onPress: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  ),
);
