import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'mini_cards.dart';

/// The other things below the card of the first one, in a row without a frame:
/// how many they are and which, then their cards in miniature. These are on the
/// right, away from the colour of the card above, and leave the room to the
/// words when the text is large.
class MoreRow extends StatelessWidget {
  const MoreRow({
    super.key,
    required this.cards,
    required this.title,
    required this.line,
    required this.onPress,
  });

  /// See [MiniCards].
  final List<MiniCard> cards;
  final String title;
  final String line;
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
                AppText(
                  line,
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                ),
              ],
            ),
          ),
          if (!context.largeText) ...[
            const SizedBox(width: AppSpacing.md),
            MiniCards(cards),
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
