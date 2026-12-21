import 'package:flutter/widgets.dart';

import '../components/geometric_backdrop.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

enum _AppCardKind { surface, tinted, hero }

/// A rounded surface: white with a hairline border and soft elevation,
/// a pastel [tint], or the blue [AppCard.hero] gradient.
///
/// forui's FCard has a fixed title/subtitle layout, so the surface is drawn
/// here; everything inside a card still uses forui-backed primitives.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    AppTint? tint,
    this.semanticLabel,
  }) : _tint = tint,
       _kind = tint == null ? _AppCardKind.surface : _AppCardKind.tinted,
       decorated = false,
       dots = false;

  /// The blue gradient card for the one most important number of a page.
  /// Text inside should use `colors.onHero`.
  const AppCard.hero({
    super.key,
    required this.child,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.semanticLabel,
    this.decorated = true,
    this.dots = true,
  }) : _tint = null,
       _kind = _AppCardKind.hero;

  final Widget child;
  final VoidCallback? onPress;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  /// Whether a hero card shows the geometric decoration.
  final bool decorated;

  /// Whether the decoration includes the dot grid (top-right).
  final bool dots;

  final AppTint? _tint;
  final _AppCardKind _kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final decoration = switch (_kind) {
      _AppCardKind.surface => BoxDecoration(
        color: colors.card,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: colors.border),
        boxShadow: AppShadows.elevated(colors),
      ),
      _AppCardKind.tinted => BoxDecoration(
        color: _tint!.background,
        borderRadius: AppRadii.lgAll,
      ),
      _AppCardKind.hero => BoxDecoration(
        gradient: colors.heroGradient,
        borderRadius: AppRadii.lgAll,
        boxShadow: AppShadows.hero(colors),
      ),
    };

    Widget content = Padding(padding: padding, child: child);
    if (_kind == _AppCardKind.hero && decorated) {
      content = Stack(
        children: [
          Positioned.fill(child: GeometricBackdrop(dots: dots)),
          content,
        ],
      );
    }

    final surface = DecoratedBox(
      decoration: decoration,
      child: ClipRRect(borderRadius: AppRadii.lgAll, child: content),
    );

    if (onPress == null) return surface;
    return AppPressable(
      onPress: onPress,
      semanticLabel: semanticLabel,
      child: surface,
    );
  }
}
