import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

enum AppSpinnerSize { sm, md, lg }

/// Indeterminate loading indicator.
class AppSpinner extends StatelessWidget {
  const AppSpinner({
    super.key,
    this.size = AppSpinnerSize.md,
    this.semanticLabel,
  }) : onDark = false;

  /// A white spinner for blue hero surfaces.
  const AppSpinner.onDark({
    super.key,
    this.size = AppSpinnerSize.md,
    this.semanticLabel,
  }) : onDark = true;

  final AppSpinnerSize size;
  final String? semanticLabel;
  final bool onDark;

  @override
  Widget build(BuildContext context) => onDark
      ? SizedBox.square(
          dimension: switch (size) {
            AppSpinnerSize.sm => 16,
            AppSpinnerSize.md => 24,
            AppSpinnerSize.lg => 36,
          },
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: const Color(0xFFFFFFFF),
            semanticsLabel: semanticLabel ?? 'Caricamento',
          ),
        )
      : FCircularProgress(
          size: switch (size) {
            AppSpinnerSize.sm => FCircularProgressSizeVariant.sm,
            AppSpinnerSize.md => FCircularProgressSizeVariant.md,
            AppSpinnerSize.lg => FCircularProgressSizeVariant.xl,
          },
          semanticsLabel: semanticLabel ?? 'Caricamento',
        );
}
