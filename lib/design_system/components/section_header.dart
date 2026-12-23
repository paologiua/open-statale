import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../tokens/app_spacing.dart';

/// Title of a section inside a page. With [onPress] it has an arrow and
/// leads to the whole page of that section; [trailing] goes at the end.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.onPress});

  final String title;
  final Widget? trailing;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final header = Semantics(
      header: true,
      child: Row(
        children: [
          Flexible(
            fit: trailing == null ? FlexFit.loose : FlexFit.tight,
            child: AppText.title(title),
          ),
          if (onPress != null) ...[
            const SizedBox(width: AppSpacing.sm),
            const AppIcon(AppIcons.chevronRight, size: 18),
          ],
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
    if (onPress == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: header,
      );
    }
    return AppPressable(
      onPress: onPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
        child: header,
      ),
    );
  }
}
