import 'package:material_ui/material_ui.dart';

/// A pastel tint: a soft background with a readable foreground on top.
@immutable
class AppTint {
  const AppTint({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  static AppTint lerp(AppTint a, AppTint b, double t) => AppTint(
    background: Color.lerp(a.background, b.background, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
  );
}

/// Semantic colour tokens of the app, for the light and the dark theme.
///
/// Source of truth: `design-system/open-statale/MASTER.md`. Widgets read them
/// with `context.colors`, never with raw hex values.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.feature,
    required this.onFeature,
    required this.onFeatureMuted,
    required this.hero,
    required this.artMint,
    required this.artPeach,
    required this.artLilac,
    required this.ink,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.destructive,
    required this.onDestructive,
    required this.success,
    required this.mintStrong,
    required this.shadow,
    required this.violet,
    required this.mint,
    required this.peach,
    required this.sun,
    required this.sky,
  });

  final Brightness brightness;

  /// Page background.
  final Color background;

  /// Body text and titles.
  final Color foreground;

  /// Surfaces that sit on [background]: cards, tiles, sheets.
  final Color card;

  /// Violet: main actions, selection, progress and charts.
  final Color primary;
  final Color onPrimary;

  /// Primary as text or a small icon on [background] (≥ 4.5:1).
  final Color primaryText;

  /// Pale violet for secondary buttons and grade tiles.
  final Color primarySoft;
  final Color onPrimarySoft;

  /// Solid violet of the one feature card of a page, in both themes.
  final Color feature;
  final Color onFeature;
  final Color onFeatureMuted;

  /// Yellow of the illustrated bands: Home, login, splash.
  final Color hero;

  /// Solid surfaces behind the drawings. Always light enough for black ink,
  /// also in the dark theme.
  final Color artMint;
  final Color artPeach;
  final Color artLilac;

  /// Text and lines on [hero] and on the art surfaces.
  final Color ink;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color destructive;
  final Color onDestructive;
  final Color success;

  /// The full colour of [mint], for marks in charts.
  final Color mintStrong;

  /// Base colour of the elevation shadows.
  final Color shadow;

  /// Pastel tints for badges, stat tiles and icons. Sun also means "to do"
  /// and mint "done".
  final AppTint violet;
  final AppTint mint;
  final AppTint peach;
  final AppTint sun;
  final AppTint sky;

  static const light = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF222222),
    card: Color(0xFFFFFFFF),
    primary: Color(0xFF6D3FD1),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFF6D3FD1),
    primarySoft: Color(0xFFECE4FF),
    onPrimarySoft: Color(0xFF5529B3),
    feature: Color(0xFF6D3FD1),
    onFeature: Color(0xFFFFFFFF),
    onFeatureMuted: Color(0xFFE9E0FF),
    hero: Color(0xFFFFD95E),
    artMint: Color(0xFFBFE3DA),
    artPeach: Color(0xFFFFD2C2),
    artLilac: Color(0xFFE9E0FF),
    ink: Color(0xFF222222),
    muted: Color(0xFFF4F2F7),
    mutedForeground: Color(0xFF6A6A6A),
    border: Color(0xFFEBEBEB),
    destructive: Color(0xFFC62828),
    onDestructive: Color(0xFFFFFFFF),
    success: Color(0xFF1B7A57),
    mintStrong: Color(0xFF4DBD9C),
    shadow: Color(0xFF000000),
    violet: AppTint(
      background: Color(0xFFECE4FF),
      foreground: Color(0xFF5529B3),
    ),
    mint: AppTint(background: Color(0xFFD6EFE8), foreground: Color(0xFF1C5A4B)),
    peach: AppTint(
      background: Color(0xFFFFE4DA),
      foreground: Color(0xFF8A3A1E),
    ),
    sun: AppTint(background: Color(0xFFFFF0C2), foreground: Color(0xFF6B4E00)),
    sky: AppTint(background: Color(0xFFDDEBFF), foreground: Color(0xFF1F4B8C)),
  );

  static const dark = AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF151317),
    foreground: Color(0xFFF3F0F7),
    card: Color(0xFF1F1C23),
    primary: Color(0xFFB79BFA),
    onPrimary: Color(0xFF1D1033),
    primaryText: Color(0xFFB79BFA),
    primarySoft: Color(0xFF35284F),
    onPrimarySoft: Color(0xFFD9C9FF),
    feature: Color(0xFF5B34B5),
    onFeature: Color(0xFFFFFFFF),
    onFeatureMuted: Color(0xFFE0D4FF),
    hero: Color(0xFFE9C351),
    artMint: Color(0xFF9CC8BD),
    artPeach: Color(0xFFE8B5A3),
    artLilac: Color(0xFFC3B2EA),
    ink: Color(0xFF222222),
    muted: Color(0xFF2A2630),
    mutedForeground: Color(0xFFA9A3B3),
    border: Color(0xFF332F3A),
    destructive: Color(0xFFFF8A80),
    onDestructive: Color(0xFF2A0A08),
    success: Color(0xFF7FD6B4),
    mintStrong: Color(0xFF62C9A9),
    shadow: Color(0xFF000000),
    violet: AppTint(
      background: Color(0xFF35284F),
      foreground: Color(0xFFD9C9FF),
    ),
    mint: AppTint(background: Color(0xFF1E3B34), foreground: Color(0xFFA6DDCE)),
    peach: AppTint(
      background: Color(0xFF452A21),
      foreground: Color(0xFFFFC2AD),
    ),
    sun: AppTint(background: Color(0xFF40340F), foreground: Color(0xFFFFDF85)),
    sky: AppTint(background: Color(0xFF1D304D), foreground: Color(0xFFAFCEFF)),
  );

  bool get isDark => brightness == Brightness.dark;

  /// The tints in a fixed order, for varied but stable list colours.
  List<AppTint> get tints => [violet, sun, mint, peach, sky];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: c(background, other.background),
      foreground: c(foreground, other.foreground),
      card: c(card, other.card),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryText: c(primaryText, other.primaryText),
      primarySoft: c(primarySoft, other.primarySoft),
      onPrimarySoft: c(onPrimarySoft, other.onPrimarySoft),
      feature: c(feature, other.feature),
      onFeature: c(onFeature, other.onFeature),
      onFeatureMuted: c(onFeatureMuted, other.onFeatureMuted),
      hero: c(hero, other.hero),
      artMint: c(artMint, other.artMint),
      artPeach: c(artPeach, other.artPeach),
      artLilac: c(artLilac, other.artLilac),
      ink: c(ink, other.ink),
      muted: c(muted, other.muted),
      mutedForeground: c(mutedForeground, other.mutedForeground),
      border: c(border, other.border),
      destructive: c(destructive, other.destructive),
      onDestructive: c(onDestructive, other.onDestructive),
      success: c(success, other.success),
      mintStrong: c(mintStrong, other.mintStrong),
      shadow: c(shadow, other.shadow),
      violet: AppTint.lerp(violet, other.violet, t),
      mint: AppTint.lerp(mint, other.mint, t),
      peach: AppTint.lerp(peach, other.peach, t),
      sun: AppTint.lerp(sun, other.sun, t),
      sky: AppTint.lerp(sky, other.sky, t),
    );
  }
}
