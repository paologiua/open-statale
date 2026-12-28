import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_pressable.dart';
import 'app_spinner.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, destructive }

enum AppButtonSize { sm, md, lg }

/// A button. While [loading] it shows a spinner and ignores taps.
///
/// The small one is drawn 40 points tall but takes taps on 44, the least a
/// finger can aim at.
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
    final button = FButton(
      // Full colour while loading: at half strength the label is hard to
      // read just when one waits for it.
      onPress: loading ? () {} : onPress,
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
      // Wraps rather than overflowing when the text is large.
      child: Flexible(child: Text(label, textAlign: TextAlign.center)),
    );
    if (loading) return IgnorePointer(child: button);
    if (size != AppButtonSize.sm || onPress == null) return button;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // The button below already says what a tap does.
      excludeFromSemantics: true,
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _smallInset),
        child: button,
      ),
    );
  }

  /// Taken around the small button to make its 40 points 44.
  static const double _smallInset = 2;
}

/// An icon-only button for use inside a page, with a 44-point
/// touch target and an accessible label.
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
