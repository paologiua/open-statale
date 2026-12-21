import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_typography.dart';

/// A small pill label, e.g. "9 CFU". Tinted when [tint] is given.
class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.label, this.tint});

  final String label;
  final AppTint? tint;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    return FBadge(
      variant: FBadgeVariant.secondary,
      style: tint == null
          ? const .context()
          : .delta(
              decoration: .value(
                BoxDecoration(
                  color: tint.background,
                  borderRadius: AppRadii.pillAll,
                ),
              ),
              labelTextStyle: .value(
                AppTypography.label.copyWith(color: tint.foreground),
              ),
            ),
      child: Text(label, maxLines: 1, softWrap: false),
    );
  }
}
