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
    required this.heading,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.accent,
    required this.onAccent,
    required this.highlight,
    required this.onHighlight,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.onHeroMuted,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.destructive,
    required this.onDestructive,
    required this.success,
    required this.shadow,
    required this.blue,
    required this.sky,
    required this.amber,
    required this.emerald,
    required this.violet,
  });

  final Brightness brightness;

  /// Page background.
  final Color background;

  /// Body text.
  final Color foreground;

  /// Big titles.
  final Color heading;

  /// Surfaces that sit on [background]: cards, tiles, sheets.
  final Color card;

  /// unimia navy: main actions, selection.
  final Color primary;
  final Color onPrimary;

  /// Primary as text or a small icon on [background] (≥ 4.5:1).
  final Color primaryText;

  /// Pale blue for secondary buttons and highlights.
  final Color primarySoft;
  final Color onPrimarySoft;

  /// Bright blue: links and progress.
  final Color accent;
  final Color onAccent;

  /// Orange call-to-action colour for grades and milestones (the skill's
  /// "trust blue + orange CTA"). Use sparingly.
  final Color highlight;
  final Color onHighlight;

  /// Gradient of hero surfaces (login header, average tile) and the text on it.
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color onHeroMuted;

  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color destructive;
  final Color onDestructive;
  final Color success;

  /// Base colour of the elevation shadows.
  final Color shadow;

  /// Pastel tints for badges, stat tiles and icons.
  final AppTint blue;
  final AppTint sky;
  final AppTint amber;
  final AppTint emerald;
  final AppTint violet;

  static const light = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFF4F7FB),
    foreground: Color(0xFF0F1B2D),
    heading: Color(0xFF0F1B2D),
    card: Color(0xFFFFFFFF),
    primary: Color(0xFF0B3D7A),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFF0B3D7A),
    primarySoft: Color(0xFFE6EEFA),
    onPrimarySoft: Color(0xFF0B3D7A),
    accent: Color(0xFF2563EB),
    onAccent: Color(0xFFFFFFFF),
    highlight: Color(0xFFEA580C),
    onHighlight: Color(0xFF0F1B2D),
    heroStart: Color(0xFF0B3D7A),
    heroEnd: Color(0xFF1D4ED8),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFC7D7F2),
    muted: Color(0xFFEAEFF6),
    mutedForeground: Color(0xFF52607A),
    border: Color(0xFFE3E9F2),
    destructive: Color(0xFFDC2626),
    onDestructive: Color(0xFFFFFFFF),
    success: Color(0xFF047857),
    shadow: Color(0xFF0B1B3A),
    blue: AppTint(background: Color(0xFFDBEAFE), foreground: Color(0xFF1E40AF)),
    sky: AppTint(background: Color(0xFFE0F2FE), foreground: Color(0xFF0369A1)),
    amber: AppTint(
      background: Color(0xFFFEF3C7),
      foreground: Color(0xFF92400E),
    ),
    emerald: AppTint(
      background: Color(0xFFD1FAE5),
      foreground: Color(0xFF047857),
    ),
    violet: AppTint(
      background: Color(0xFFEDE9FE),
      foreground: Color(0xFF6D28D9),
    ),
  );

  static const dark = AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF0B1220),
    foreground: Color(0xFFEAF0FA),
    heading: Color(0xFFEAF0FA),
    card: Color(0xFF131C2E),
    primary: Color(0xFF7DA8F5),
    onPrimary: Color(0xFF0B1220),
    primaryText: Color(0xFF7DA8F5),
    primarySoft: Color(0xFF1B2A47),
    onPrimarySoft: Color(0xFF93C5FD),
    accent: Color(0xFF60A5FA),
    onAccent: Color(0xFF0B1220),
    highlight: Color(0xFFFB923C),
    onHighlight: Color(0xFF0B1220),
    heroStart: Color(0xFF12305F),
    heroEnd: Color(0xFF1E3A8A),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFC7D7F2),
    muted: Color(0xFF1A2438),
    mutedForeground: Color(0xFF9AA8C2),
    border: Color(0xFF22304A),
    destructive: Color(0xFFF87171),
    onDestructive: Color(0xFF0B1220),
    success: Color(0xFF6EE7B7),
    shadow: Color(0xFF000000),
    blue: AppTint(background: Color(0xFF1B2A47), foreground: Color(0xFF93C5FD)),
    sky: AppTint(background: Color(0xFF0F2A3D), foreground: Color(0xFF7DD3FC)),
    amber: AppTint(
      background: Color(0xFF3A2A0E),
      foreground: Color(0xFFFCD34D),
    ),
    emerald: AppTint(
      background: Color(0xFF0F2E26),
      foreground: Color(0xFF6EE7B7),
    ),
    violet: AppTint(
      background: Color(0xFF2A2148),
      foreground: Color(0xFFC4B5FD),
    ),
  );

  bool get isDark => brightness == Brightness.dark;

  /// The hero gradient, top-left to bottom-right.
  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroStart, heroEnd],
  );

  /// The tints in a fixed order, for varied but stable list colours.
  List<AppTint> get tints => [blue, sky, emerald, violet, amber];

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
      heading: c(heading, other.heading),
      card: c(card, other.card),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryText: c(primaryText, other.primaryText),
      primarySoft: c(primarySoft, other.primarySoft),
      onPrimarySoft: c(onPrimarySoft, other.onPrimarySoft),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      highlight: c(highlight, other.highlight),
      onHighlight: c(onHighlight, other.onHighlight),
      heroStart: c(heroStart, other.heroStart),
      heroEnd: c(heroEnd, other.heroEnd),
      onHero: c(onHero, other.onHero),
      onHeroMuted: c(onHeroMuted, other.onHeroMuted),
      muted: c(muted, other.muted),
      mutedForeground: c(mutedForeground, other.mutedForeground),
      border: c(border, other.border),
      destructive: c(destructive, other.destructive),
      onDestructive: c(onDestructive, other.onDestructive),
      success: c(success, other.success),
      shadow: c(shadow, other.shadow),
      blue: AppTint.lerp(blue, other.blue, t),
      sky: AppTint.lerp(sky, other.sky, t),
      amber: AppTint.lerp(amber, other.amber, t),
      emerald: AppTint.lerp(emerald, other.emerald, t),
      violet: AppTint.lerp(violet, other.violet, t),
    );
  }
}
