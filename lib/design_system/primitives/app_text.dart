import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_typography.dart';

enum AppTextVariant {
  displayLarge,
  headline,
  title,
  subtitle,
  body,
  bodyStrong,
  bodySmall,
  label,
  caption,
  metric,
  metricMedium,
  metricLarge,
}

enum AppTextTone { normal, muted, primary, destructive }

/// Text in one of the type scale's styles, coloured by tone.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.variant = AppTextVariant.body,
    this.tone,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  const AppText.display(
    this.data, {
    super.key,
    this.tone,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : variant = AppTextVariant.displayLarge;
  const AppText.headline(
    this.data, {
    super.key,
    this.tone,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : variant = AppTextVariant.headline;
  const AppText.title(
    this.data, {
    super.key,
    this.tone,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : variant = AppTextVariant.title;
  const AppText.caption(
    this.data, {
    super.key,
    this.tone,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : variant = AppTextVariant.caption;

  final String data;
  final AppTextVariant variant;

  /// Defaults to muted for captions, normal otherwise.
  final AppTextTone? tone;

  /// Overrides [tone], for text on tinted surfaces.
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  static TextStyle styleOf(AppTextVariant variant) => switch (variant) {
    AppTextVariant.displayLarge => AppTypography.displayLarge,
    AppTextVariant.headline => AppTypography.headline,
    AppTextVariant.title => AppTypography.title,
    AppTextVariant.subtitle => AppTypography.subtitle,
    AppTextVariant.body => AppTypography.bodyLarge,
    AppTextVariant.bodyStrong => AppTypography.bodyStrong,
    AppTextVariant.bodySmall => AppTypography.bodySmall,
    AppTextVariant.label => AppTypography.label,
    AppTextVariant.caption => AppTypography.caption,
    AppTextVariant.metric => AppTypography.metric,
    AppTextVariant.metricMedium => AppTypography.metricMedium,
    AppTextVariant.metricLarge => AppTypography.metricLarge,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedTone =
        tone ??
        switch (variant) {
          AppTextVariant.caption => AppTextTone.muted,
          _ => AppTextTone.normal,
        };
    final toneColor = switch (resolvedTone) {
      AppTextTone.normal => colors.foreground,
      AppTextTone.muted => colors.mutedForeground,
      AppTextTone.primary => colors.primaryText,
      AppTextTone.destructive => colors.destructive,
    };

    return Text(
      data,
      style: styleOf(variant).copyWith(color: color ?? toneColor),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
    );
  }
}
