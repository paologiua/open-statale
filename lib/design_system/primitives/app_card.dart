import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// A rounded surface: flat with a hairline border, filled with a pastel
/// [tint], or [AppCard.solid] in one colour.
///
/// forui's FCard has a fixed title/subtitle layout, so the surface is drawn
/// here; everything inside a card still uses forui-backed primitives.
class AppCard extends StatelessWidget {
  AppCard({
    super.key,
    required this.child,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    AppTint? tint,
    this.semanticLabel,
  }) : _color = tint?.background;

  /// Filled with [color], for the one most important thing of a page. The
  /// content sets its own readable colours.
  const AppCard.solid({
    super.key,
    required this.child,
    required Color this._color,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.page),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPress;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  /// None on the flat surface, which has a border instead.
  final Color? _color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: _color ?? colors.card,
        borderRadius: AppRadii.lgAll,
        border: _color == null ? Border.all(color: colors.border) : null,
      ),
      child: ClipRRect(
        borderRadius: AppRadii.lgAll,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onPress == null) return surface;
    return AppPressable(
      onPress: onPress,
      semanticLabel: semanticLabel,
      child: surface,
    );
  }
}
