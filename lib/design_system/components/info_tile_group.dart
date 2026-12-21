import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_tile.dart';
import '../theme/app_theme.dart';

/// One label/value pair of an [InfoTileGroup].
class InfoEntry {
  const InfoEntry(this.label, this.value, {this.icon});

  final String label;
  final String value;
  final IconData? icon;
}

/// A group of read-only rows: the value first, its label below.
/// Empty values show a dash.
class InfoTileGroup extends StatelessWidget {
  const InfoTileGroup({super.key, required this.label, required this.entries});

  final String label;
  final List<InfoEntry> entries;

  @override
  Widget build(BuildContext context) => AppTileGroup(
    label: label,
    children: [
      for (final e in entries)
        AppTile(
          leading: e.icon == null
              ? null
              : AppIcon(e.icon!, color: context.colors.primaryText),
          title: e.value.trim().isEmpty ? '—' : e.value,
          subtitle: e.label,
        ),
    ],
  );
}
