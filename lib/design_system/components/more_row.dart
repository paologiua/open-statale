import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'mini_card.dart';

/// A line of a [MoreRow]. When it is too long the [text] is cut, not the [end].
typedef MoreLine = ({String text, String end});

/// The other thing below the card of the first one, in a row without a frame:
/// what it is, then its card in miniature. This is on the right, away from the
/// colour of the card above, and leaves the room to the words when the text is
/// large.
class MoreRow extends StatelessWidget {
  const MoreRow({
    super.key,
    required this.mini,
    required this.title,
    required this.lines,
    required this.onPress,
  });

  /// The card it stands for in miniature, as a [MiniTicket] or a
  /// [MiniSheet].
  final Widget mini;
  final String title;
  final List<MoreLine> lines;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: onPress,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(title, variant: AppTextVariant.bodyStrong),
                for (final (:text, :end) in lines)
                  if (context.largeText || end.isEmpty)
                    AppText(
                      '$text$end',
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    )
                  else
                    MergeSemantics(
                      child: Row(
                        children: [
                          Flexible(
                            child: AppText(
                              text,
                              variant: AppTextVariant.bodySmall,
                              tone: AppTextTone.muted,
                              maxLines: 1,
                            ),
                          ),
                          AppText(
                            end,
                            variant: AppTextVariant.bodySmall,
                            tone: AppTextTone.muted,
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          if (!context.largeText) ...[
            const SizedBox(width: AppSpacing.md),
            mini,
          ],
          const SizedBox(width: AppSpacing.md),
          AppIcon(
            AppIcons.chevronRight,
            size: 18,
            color: context.colors.mutedForeground,
          ),
        ],
      ),
    ),
  );
}
