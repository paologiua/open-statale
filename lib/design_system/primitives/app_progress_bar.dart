import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';

/// A chunky progress bar for a value between 0 and 1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.trackColor,
  });

  final double value;
  final String? semanticLabel;
  final Color? color;

  /// Defaults to pale violet.
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FDeterminateProgress(
      value: value.clamp(0, 1).toDouble(),
      semanticsLabel: semanticLabel,
      style: .delta(
        constraints: const BoxConstraints.tightFor(height: 10),
        trackDecoration: .value(
          BoxDecoration(
            color: trackColor ?? colors.primarySoft,
            borderRadius: AppRadii.pillAll,
          ),
        ),
        fillDecoration: .value(
          BoxDecoration(
            color: color ?? colors.primary,
            borderRadius: AppRadii.pillAll,
          ),
        ),
      ),
    );
  }
}
