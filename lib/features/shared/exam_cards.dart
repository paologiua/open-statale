import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// What an exam card shows.
typedef ExamCardData = ({
  String course,

  /// On the drawing: how long until the exam, or until when one can register.
  /// "" to leave it out.
  String badge,

  /// The student asked to be told about it: the [badge] has a bell.
  bool alerted,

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
              if (card.badge.isNotEmpty)
                _Badge(card.badge, alerted: card.alerted),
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

class _Badge extends StatelessWidget {
  const _Badge(this.text, {required this.alerted});

  final String text;
  final bool alerted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // On the dark theme the violet is too close to the pastel of the card.
    final filled = alerted && colors.card.computeLuminance() > 0.5;
    return Container(
      padding: EdgeInsets.fromLTRB(
        alerted ? AppSpacing.sm : AppSpacing.md,
        5,
        AppSpacing.md,
        5,
      ),
      decoration: BoxDecoration(
        color: filled ? colors.primary : colors.card,
        borderRadius: AppRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alerted) ...[
            AppIcon(
              AppIcons.alertActive,
              size: 16,
              color: filled ? colors.onPrimary : colors.primaryText,
              semanticLabel: 'Avviso attivo',
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: AppText(
              text,
              variant: AppTextVariant.label,
              color: filled ? colors.onPrimary : null,
            ),
          ),
        ],
      ),
    );
  }
}
