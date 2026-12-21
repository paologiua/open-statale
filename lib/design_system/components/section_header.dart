import 'package:flutter/widgets.dart';

import '../primitives/app_text.dart';
import '../tokens/app_spacing.dart';

/// Title of a section inside a page, with an optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          Expanded(child: AppText(title, variant: AppTextVariant.subtitle)),
          if (trailing != null) trailing!,
        ],
      ),
    ),
  );
}
