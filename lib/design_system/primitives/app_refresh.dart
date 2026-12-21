import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pull-to-refresh around a scrollable, in the brand colour.
class AppRefresh extends StatelessWidget {
  const AppRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) => RefreshIndicator.adaptive(
    color: context.colors.primary,
    onRefresh: onRefresh,
    child: child,
  );
}
