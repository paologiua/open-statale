import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';

/// A Remix icon. Decorative by default: pass [semanticLabel] when the icon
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
        borderRadius: AppRadii.mdAll,
      ),
      alignment: Alignment.center,
      child: semanticLabel == null ? ExcludeSemantics(child: glyph) : glyph,
    );
  }
}

/// Picks one of the four tints from a seed, so lists get varied colours that
/// stay stable across rebuilds.
AppTint tintFor(BuildContext context, int seed) {
  final tints = context.colors.tints;
  return tints[seed.abs() % tints.length];
}
