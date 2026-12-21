import 'package:flutter/widgets.dart';

import '../tokens/app_spacing.dart';

/// One tile of a [BentoRow]: [flex] sets how much of the row it takes.
class BentoTile {
  const BentoTile({required this.child, this.flex = 1});

  final Widget child;
  final int flex;
}

/// A row of tiles of different widths and equal height, the building block
/// of bento layouts. Stack rows in a column with [AppSpacing.md] between.
class BentoRow extends StatelessWidget {
  const BentoRow({super.key, required this.tiles, this.gap = AppSpacing.md});

  final List<BentoTile> tiles;
  final double gap;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, tile) in tiles.indexed) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(flex: tile.flex, child: tile.child),
        ],
      ],
    ),
  );
}
