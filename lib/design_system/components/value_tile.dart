import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// A small coloured square that opens a row with a short value, such as a
/// grade, or with an icon.
class ValueTile extends StatelessWidget {
  const ValueTile(String this.value, {super.key, this.tint}) : icon = null;

  const ValueTile.icon(IconData this.icon, {super.key, this.tint})
    : value = null;

  final String? value;
  final IconData? icon;

  /// Defaults to violet.
  final AppTint? tint;

  static const double size = 56;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint ?? context.colors.violet;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: tint.background,
        borderRadius: AppRadii.mdAll,
      ),
      child: icon != null
          ? AppIcon(icon!, size: 26, color: tint.foreground)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText.headline(value!, color: tint.foreground),
            ),
    );
  }
}
