import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';
import '../tokens/app_typography.dart';
import '../theme/app_theme.dart';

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
