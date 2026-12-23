import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The arrow at the end of a row that leads out of the app.
class ExternalMark extends StatelessWidget {
  const ExternalMark({super.key});

  @override
  Widget build(BuildContext context) =>
      AppIcon(AppIcons.link, size: 18, color: context.colors.mutedForeground);
}
