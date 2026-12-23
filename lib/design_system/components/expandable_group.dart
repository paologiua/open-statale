import 'package:flutter/widgets.dart';

import '../primitives/app_card.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'expandable_section.dart';

/// [ExpandableSection]s one under the other in a card, with a line between.
class ExpandableGroup extends StatelessWidget {
  const ExpandableGroup({super.key, required this.children});

  final List<ExpandableSection> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.only(left: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            SizedBox(
              height: 1,
              child: ColoredBox(color: context.colors.border),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, AppSpacing.lg, 6),
            child: child,
          ),
        ],
      ],
    ),
  );
}
