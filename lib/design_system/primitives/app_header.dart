import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';
import '../tokens/app_typography.dart';
import '../theme/app_theme.dart';

/// The top bar of a root page: a big title (or any widget) on the left.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.actions = const [],
  }) : assert(title != null || titleWidget != null);

  final String? title;
  final Widget? titleWidget;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => FHeader(
    title:
        titleWidget ??
        Text(
          title!,
          style: AppTypography.headline.copyWith(
            color: context.colors.foreground,
          ),
        ),
    suffixes: actions,
  );
}

/// The top bar of a pushed page: back button and centred title.
class AppDetailHeader extends StatelessWidget {
  const AppDetailHeader({super.key, required this.title, this.onBack});

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => FHeader.nested(
    title: Text(
      title,
      style: AppTypography.title.copyWith(color: context.colors.foreground),
    ),
    prefixes: [
      FHeaderAction(
        icon: const Icon(AppIcons.back),
        semanticsLabel: 'Indietro',
        onPress: onBack ?? () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}
