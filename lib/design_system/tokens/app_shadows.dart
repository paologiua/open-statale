import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// The one elevation of the app: a soft, wide shadow for what floats above
/// the page, such as the "to do" cards and the dialogs.
abstract final class AppShadows {
  static List<BoxShadow> raised(AppColors colors) => [
    BoxShadow(
      color: colors.shadow.withValues(alpha: colors.isDark ? 0.40 : 0.12),
      offset: const Offset(0, 6),
      blurRadius: 20,
    ),
  ];
}
