import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Builds the forui and Material themes from the tokens, so that both
/// libraries draw with the same colours, fonts and radii.
abstract final class AppTheme {
  static final FThemeData forLight = _forui(AppColors.light);
  static final FThemeData forDark = _forui(AppColors.dark);

  static final ThemeData materialLight = _material(AppColors.light, forLight);
  static final ThemeData materialDark = _material(AppColors.dark, forDark);

  static FThemeData _forui(AppColors c) {
    final base = c.isDark ? FColors.neutralDark : FColors.neutralLight;
    final colors = base.copyWith(
      brightness: c.brightness,
      systemOverlayStyle: c.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      background: c.background,
      foreground: c.foreground,
      primary: c.primary,
      primaryForeground: c.onPrimary,
      secondary: c.primarySoft,
      secondaryForeground: c.onPrimarySoft,
      muted: c.muted,
      mutedForeground: c.mutedForeground,
      destructive: c.destructive,
      destructiveForeground: c.onDestructive,
      error: c.destructive,
      errorForeground: c.onDestructive,
      card: c.card,
      border: c.border,
    );

    final typography = FTypography(
      display: FTypeface.inherit(
        colors: colors,
        touch: true,
        fontFamily: AppTypography.family,
      ),
      body: FTypeface.inherit(
        colors: colors,
        touch: true,
        fontFamily: AppTypography.family,
      ),
    );

    final style =
        FStyle.inherit(
          colors: colors,
          typography: typography,
          touch: true,
        ).copyWith(
          borderRadius: const FBorderRadius(
            xs: BorderRadius.all(Radius.circular(8)),
            sm: AppRadii.smAll,
            md: AppRadii.mdAll,
            lg: AppRadii.lgAll,
            xl: AppRadii.xlAll,
          ),
          shadow: AppShadows.raised(c),
          // Headers line up with the content of the page.
          pagePadding: const .delta(
            left: AppSpacing.page,
            right: AppSpacing.page,
          ),
        );

    // The rows of the lists, on the type scale and on the spacing grid.
    const rowPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    );
    final row = FTileStyleDelta.delta(
      contentStyle: .delta(
        titleTextStyle: .delta([
          .all(
            .delta(
              fontSize: AppTypography.bodyLarge.fontSize,
              height: AppTypography.bodyLarge.height,
            ),
          ),
        ]),
        subtitleTextStyle: .delta([
          .all(
            .delta(
              fontSize: AppTypography.bodySmall.fontSize,
              height: AppTypography.bodySmall.height,
            ),
          ),
        ]),
        titleMaxLines: () => 4,
        subtitleMaxLines: () => 4,
        suffixedPadding: const .value(rowPadding),
        unsuffixedPadding: const .value(rowPadding),
        prefixIconSpacing: AppSpacing.md,
        titleSpacing: 2,
        suffixIconSpacing: AppSpacing.sm,
      ),
    );

    final theme = FThemeData(
      touch: true,
      debugLabel: c.isDark ? 'openStatale Dark' : 'openStatale Light',
      colors: colors,
      typography: typography,
      icons: AppIcons.forui,
      style: style,
    );
    return theme.copyWith(
      tileStyles: .delta([.all(row)]),
      tileGroupStyle: .delta(
        decoration: .value(
          ShapeDecoration(
            shape: RoundedRectangleBorder(
              side: BorderSide(color: c.border),
              borderRadius: AppRadii.lgAll,
            ),
          ),
        ),
        tileStyles: .delta([.all(row)]),
        descriptionTextStyle: .delta([
          .all(
            .delta(
              fontSize: AppTypography.bodySmall.fontSize,
              height: AppTypography.bodySmall.height,
            ),
          ),
        ]),
        descriptionPadding: const .value(EdgeInsets.only(top: AppSpacing.sm)),
      ),
    );
  }

  static ThemeData _material(AppColors c, FThemeData forui) {
    final base = forui.toApproximateMaterialTheme();
    return base.copyWith(
      scaffoldBackgroundColor: c.background,
      colorScheme: base.colorScheme.copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.primary,
        onSecondary: c.onPrimary,
        surface: c.background,
        onSurface: c.foreground,
        error: c.destructive,
        onError: c.onDestructive,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: AppTypography.family,
        bodyColor: c.foreground,
        displayColor: c.foreground,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      extensions: [c],
    );
  }
}

/// Shortcuts to the tokens from any widget.
extension AppThemeContext on BuildContext {
  /// The system's text is so large that what sits side by side should stack.
  bool get largeText => MediaQuery.textScalerOf(this).scale(10) > 13;

  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}
