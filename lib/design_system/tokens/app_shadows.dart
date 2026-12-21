import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Cool, soft elevation: a wide low-opacity blur plus a tight contact shadow.
abstract final class AppShadows {
  static List<BoxShadow> elevated(AppColors colors) => [
    BoxShadow(
      color: colors.shadow.withValues(alpha: colors.isDark ? 0.40 : 0.06),
      offset: const Offset(0, 6),
      blurRadius: 20,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: colors.shadow.withValues(alpha: colors.isDark ? 0.30 : 0.04),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// Stronger glow under hero surfaces, tinted with the hero colour.
  static List<BoxShadow> hero(AppColors colors) => [
    BoxShadow(
      color: colors.heroEnd.withValues(alpha: colors.isDark ? 0.35 : 0.28),
      offset: const Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -8,
    ),
  ];
}
