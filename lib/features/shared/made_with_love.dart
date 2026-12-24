import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/open_link.dart';

/// Who made the app, at the end of the login and of the profile. Opens
/// their GitHub.
class MadeWithLove extends ConsumerWidget {
  const MadeWithLove({super.key});

  static const url = 'https://github.com/paologiua';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AppText words(String text) => AppText(
      text,
      variant: AppTextVariant.bodySmall,
      tone: AppTextTone.muted,
    );
    return AppPressable(
      semanticLabel: 'Made with love by Paolo Giua, GitHub',
      onPress: () => openLink(context, ref, url),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              words('Made with'),
              AppIcon(AppIcons.love, size: 16, color: context.colors.primary),
              words('by Paolo Giua'),
            ],
          ),
        ),
      ),
    );
  }
}
