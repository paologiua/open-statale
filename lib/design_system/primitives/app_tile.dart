import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';

/// A row of a [AppTileGroup]: optional leading widget, title, subtitle and
/// a chevron when it can be tapped.
class AppTile extends StatelessWidget with FTileMixin {
  const AppTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onPress,
    this.destructive = false,
    this.showChevron,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPress;
  final bool destructive;

  /// Defaults to true when [onPress] is set and the tile is not destructive.
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    final chevron = showChevron ?? (onPress != null && !destructive);
    return FTile(
      variant: destructive ? FItemVariant.destructive : FItemVariant.primary,
      prefix: leading,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      suffix: trailing ?? (chevron ? const Icon(AppIcons.chevronRight) : null),
      onPress: onPress,
    );
  }
}

/// A rounded group of [AppTile]s with an optional label above, and
/// [labelTrailing] at the end of the label, such as an action.
class AppTileGroup extends StatelessWidget {
  const AppTileGroup({
    super.key,
    required this.children,
    this.label,
    this.labelTrailing,
    this.description,
  });

  final List<AppTile> children;
  final String? label;
  final Widget? labelTrailing;
  final String? description;

  @override
  Widget build(BuildContext context) => FTileGroup(
    label: label == null
        ? null
        : labelTrailing == null
        ? Text(label!)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(label!)),
              const SizedBox(width: 8),
              labelTrailing!,
            ],
          ),
    description: description == null ? null : Text(description!),
    children: children,
  );
}
