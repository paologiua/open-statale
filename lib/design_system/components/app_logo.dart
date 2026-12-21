import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// The unimia wordmark. Drawn white on blue hero surfaces ([onDark]) and in
/// the foreground colour in dark mode, where the original grey and navy
/// would disappear.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 28, this.onDark = false});

  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = Image.asset(
      'assets/images/logo.png',
      height: height,
      semanticLabel: 'unimia',
    );
    final tint = onDark
        ? colors.onHero
        : (colors.isDark ? colors.foreground : null);
    if (tint == null) return image;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      child: image,
    );
  }
}
