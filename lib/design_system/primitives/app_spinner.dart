import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';

enum AppSpinnerSize { sm, md, lg }

/// Indeterminate loading indicator.
class AppSpinner extends StatelessWidget {
  const AppSpinner({
    super.key,
    this.size = AppSpinnerSize.md,
    this.semanticLabel,
  }) : onHero = false;

  /// A dark spinner for the yellow bands.
  const AppSpinner.onHero({
    super.key,
    this.size = AppSpinnerSize.md,
    this.semanticLabel,
  }) : onHero = true;

  final AppSpinnerSize size;
  final String? semanticLabel;
  final bool onHero;

  @override
  Widget build(BuildContext context) => onHero
      ? SizedBox.square(
          dimension: switch (size) {
            AppSpinnerSize.sm => 16,
            AppSpinnerSize.md => 24,
            AppSpinnerSize.lg => 36,
          },
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: context.colors.ink,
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
