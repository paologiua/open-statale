import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

enum _AppCardKind { surface, raised, solid }

/// A rounded surface: flat with a hairline border, filled with a pastel
/// [tint], [AppCard.raised] above the page or [AppCard.solid] in one colour.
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
  }) : _color = tint?.background,
       _kind = tint == null ? _AppCardKind.surface : _AppCardKind.solid;

  /// Floats above the page, for what waits for the student.
  const AppCard.raised({
    super.key,
    required this.child,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.semanticLabel,
  }) : _color = null,
       _kind = _AppCardKind.raised;

  /// Filled with [color], for the one most important thing of a page. The
  /// content sets its own readable colours.
  const AppCard.solid({
    super.key,
    required this.child,
    required Color this._color,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.page),
    this.semanticLabel,
  }) : _kind = _AppCardKind.solid;

  final Widget child;
  final VoidCallback? onPress;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final Color? _color;
  final _AppCardKind _kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: _color ?? colors.card,
        borderRadius: AppRadii.lgAll,
        // Shadows barely show on dark pages: there the border stays.
        border:
            _kind == _AppCardKind.surface ||
                (_kind == _AppCardKind.raised && colors.isDark)
            ? Border.all(color: colors.border)
            : null,
        boxShadow: _kind == _AppCardKind.raised
            ? AppShadows.raised(colors)
            : null,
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
