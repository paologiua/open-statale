import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_pressable.dart';
import 'app_spinner.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, destructive }

enum AppButtonSize { sm, md, lg }

/// A button. While [loading] it shows a spinner and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPress,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.lg,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPress;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Whether the button fills the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return FButton(
      onPress: loading ? null : onPress,
      variant: switch (variant) {
        AppButtonVariant.primary => FButtonVariant.primary,
        AppButtonVariant.secondary => FButtonVariant.secondary,
        AppButtonVariant.outline => FButtonVariant.outline,
        AppButtonVariant.ghost => FButtonVariant.ghost,
        AppButtonVariant.destructive => FButtonVariant.destructive,
      },
      size: switch (size) {
        AppButtonSize.sm => FButtonSizeVariant.sm,
        AppButtonSize.md => FButtonSizeVariant.md,
        AppButtonSize.lg => FButtonSizeVariant.lg,
      },
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      semanticsLabel: loading ? '$label, caricamento' : null,
      prefix: loading
          ? const AppSpinner(size: AppSpinnerSize.sm)
          : (icon != null ? Icon(icon) : null),
      child: Text(label),
    );
  }
}

/// A square icon-only button with an accessible label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPress,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => FHeaderAction(
    icon: Icon(icon),
    onPress: onPress,
    semanticsLabel: semanticLabel,
  );
}

/// An icon-only button for use inside a page (not a header), with a
/// 44-point touch target and an accessible label.
class AppInlineIconButton extends StatelessWidget {
  const AppInlineIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPress,
    this.color,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPress;

  /// Defaults to the primary text colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => AppPressable(
    semanticLabel: semanticLabel,
    onPress: onPress,
    child: SizedBox.square(
      dimension: 44,
      child: Center(
        child: AppIcon(
          icon,
          size: 22,
          color: onPress == null
              ? context.colors.mutedForeground
              : color ?? context.colors.primaryText,
        ),
      ),
    ),
  );
}
