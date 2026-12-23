import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// What an exam card shows.
typedef ExamCardData = ({
  String course,

  /// How long until the exam, "" to leave it out.
  String countdown,

  /// Under the name; the empty ones are left out.
  List<String> lines,
  AppDrawing drawing,
  Color surface,
  VoidCallback onPress,
});

/// A titled row of exam cards to swipe, each with a drawing.
class ExamCards extends StatelessWidget {
  const ExamCards({
    super.key,
    required this.title,
    required this.cards,
    this.onOpen,
  });

  final String title;
  final List<ExamCardData> cards;

  /// Opens the page about all of them.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final room = MediaQuery.sizeOf(context).width - AppSpacing.page * 2;
    // One exam fills the row; with more, the next one peeks in.
    final width = cards.length == 1 ? room : math.min(room * 0.78, 300.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: SectionHeader(title, onPress: onOpen),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, card) in cards.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                SizedBox(width: width, child: _ExamCard(card)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard(this.card);

  final ExamCardData card;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: card.onPress,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 230,
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: card.surface,
            borderRadius: AppRadii.lgAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (card.countdown.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: AppRadii.pillAll,
                  ),
                  child: AppText(card.countdown, variant: AppTextVariant.label),
                ),
              Expanded(child: Center(child: AppIllustration(card.drawing))),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppText(card.course, variant: AppTextVariant.bodyStrong),
        for (final line in card.lines)
          if (line.isNotEmpty)
            AppText(
              line,
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
      ],
    ),
  );
}
