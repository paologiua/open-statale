import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../components/section_header.dart';
import '../icons/app_icons.dart';
import '../tokens/app_spacing.dart';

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
    this.expanded,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPress;
  final bool destructive;

  /// Defaults to true when [onPress] is set and the tile is not destructive.
  final bool? showChevron;

  /// Whether the tiles below that this one opens and closes are shown. Null
  /// for a tile that doesn't: the others are the heading of theirs.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final expanded = this.expanded;
    final chevron = showChevron ?? (onPress != null && !destructive);
    final tile = FTile(
      variant: destructive ? FItemVariant.destructive : FItemVariant.primary,
      prefix: leading,
      title: expanded == null
          ? Text(title)
          // One line alone would be too low to tap.
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      suffix:
          trailing ??
          switch (expanded) {
            true => const Icon(AppIcons.chevronUp),
            false => const Icon(AppIcons.chevronDown),
            null => chevron ? const Icon(AppIcons.chevronRight) : null,
          },
      onPress: onPress,
    );
    return expanded == null ? tile : Semantics(expanded: expanded, child: tile);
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
  Widget build(BuildContext context) {
    final group = FTileGroup(
      description: description == null ? null : Text(description!),
      children: children,
    );
    if (label == null) return group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(label!, trailing: labelTrailing),
        group,
      ],
    );
  }
}
