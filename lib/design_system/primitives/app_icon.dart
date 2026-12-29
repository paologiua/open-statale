import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';

/// An icon of [AppIcons]. Decorative by default: pass [semanticLabel] when the icon
/// carries meaning on its own.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.color,
    this.semanticLabel,
  }) : tint = null,
       boxSize = null;

  /// The icon centred in a rounded pastel square.
  const AppIcon.tinted(
    this.icon, {
    super.key,
    required AppTint this.tint,
    this.size = 22,
    this.boxSize = 44,
    this.semanticLabel,
  }) : color = null;

  final IconData icon;
  final double size;
  final Color? color;
  final AppTint? tint;
  final double? boxSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(
      icon,
      size: size,
      color: tint?.foreground ?? color,
      semanticLabel: semanticLabel,
    );
    if (tint == null) {
      return semanticLabel == null ? ExcludeSemantics(child: glyph) : glyph;
    }

    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: tint!.background,
        borderRadius: boxSize! < 40 ? AppRadii.smAll : AppRadii.mdAll,
      ),
      alignment: Alignment.center,
      child: semanticLabel == null ? ExcludeSemantics(child: glyph) : glyph,
    );
  }
}

/// A two-tone icon of [SubjectIcons] alone, for surfaces that already have
/// the colour of the [tint].
class AppDuotoneGlyph extends StatelessWidget {
  const AppDuotoneGlyph(
    this.icon, {
    super.key,
    required this.tint,
    required this.size,
    this.color,
    this.fillOpacity = 0.4,
  });

  final AppDuotoneIcon icon;
  final AppTint tint;
  final double size;

  /// Of the lines. Defaults to the one of the text.
  final Color? color;

  /// Of the soft fill, lighter on a large icon.
  final double fillOpacity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      children: [
        Icon(
          icon.primary,
          size: size,
          color: tint.foreground.withValues(alpha: fillOpacity),
        ),
        Icon(
          icon.secondary,
          size: size,
          color: color ?? context.colors.foreground,
        ),
      ],
    ),
  );
}

/// A two-tone icon of [SubjectIcons] centred in a rounded [tint] square.
class AppDuotoneTile extends StatelessWidget {
  const AppDuotoneTile(
    this.icon, {
    super.key,
    required this.tint,
    this.boxSize = 44,
  });

  final AppDuotoneIcon icon;
  final AppTint tint;
  final double boxSize;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: boxSize,
      height: boxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.background,
        borderRadius: boxSize < 40 ? AppRadii.smAll : AppRadii.mdAll,
      ),
      child: AppDuotoneGlyph(icon, tint: tint, size: boxSize * 0.56),
    ),
  );
}

/// Picks one of the tints from a seed, so lists get varied colours that
/// stay stable across rebuilds.
AppTint tintFor(BuildContext context, int seed) {
  final tints = context.colors.tints;
  return tints[seed.abs() % tints.length];
}
