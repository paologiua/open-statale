import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// Frosted glass panel for content on blue hero surfaces: backdrop blur,
/// translucent white fill and a hairline white border.
///
/// Only use it on [AppColors.heroGradient] backgrounds, with white text.
class AppGlass extends StatelessWidget {
  const AppGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onPress,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onPress;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final panel = ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadii.lgAll,
            color: const Color(0x24FFFFFF),
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onPress == null) return panel;
    return AppPressable(
      onPress: onPress,
      semanticLabel: semanticLabel,
      child: panel,
    );
  }
}
