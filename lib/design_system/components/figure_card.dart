import 'package:flutter/widgets.dart';

import '../primitives/app_card.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../icons/app_icons.dart';
import '../tokens/app_spacing.dart';

/// Something that waits for the student, on a pastel [tint] with its figure
/// large: a grade, an amount.
///
/// Alone it takes the width of the page, with the figure on the left. Two of
/// them share a `BentoRow` as [FigureCard.half], with the figure below the
/// [label].
class FigureCard extends StatelessWidget {
  const FigureCard({
    super.key,
    required this.label,
    required this.tint,
    required this.onPress,
    this.figure,
    this.icon,
    this.lines = const [],
  }) : _half = false,
       assert((figure == null) != (icon == null));

  const FigureCard.half({
    super.key,
    required this.label,
    required this.tint,
    required this.onPress,
    this.figure,
    this.icon,
    this.lines = const [],
  }) : _half = true,
       assert((figure == null) != (icon == null));

  final String label;

  /// Short: it shrinks rather than wrap.
  final String? figure;

  /// In place of the [figure], when there is none.
  final IconData? icon;
  final List<String> lines;
  final AppTint tint;
  final VoidCallback onPress;
  final bool _half;

  static const _figureHeight = 36.0;

  /// The most a figure takes of a wide card.
  static const _figureWidth = 136.0;

  Widget _figure(BuildContext context) => figure == null
      ? AppIcon(icon!, size: _figureHeight, color: tint.foreground)
      : FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText(
            figure!,
            variant: AppTextVariant.metric,
            color: context.colors.foreground,
          ),
        );

  List<Widget> get _lines => [
    for (final line in lines)
      AppText(line, variant: AppTextVariant.bodySmall, color: tint.foreground),
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    tint: tint,
    onPress: onPress,
    child: _half ? _column(context) : _row(context),
  );

  Widget _column(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: AppText.caption(label, color: tint.foreground)),
          const SizedBox(width: AppSpacing.sm),
          AppIcon(AppIcons.chevronRight, size: 16, color: tint.foreground),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      _figure(context),
      const SizedBox(height: AppSpacing.xs),
      ..._lines,
    ],
  );

  Widget _row(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _figureWidth),
          child: _figure(context),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(label, variant: AppTextVariant.bodyStrong),
              ..._lines,
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AppIcon(AppIcons.chevronRight, size: 20, color: tint.foreground),
      ],
    ),
  );
}
