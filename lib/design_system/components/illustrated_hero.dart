import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../primitives/app_illustration.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// The coloured band at the top of a page: a big title, a sentence and a
/// drawing, under the status bar. [panel] follows on the page's own colour,
/// with round corners over the band.
///
/// The band takes about half of the screen and grows with the text.
class IllustratedHero extends StatelessWidget {
  const IllustratedHero({
    super.key,
    required this.title,
    required this.message,
    required this.drawing,
    this.color,
    this.overline,
    this.panel,
    this.inset = 0,
    this.action,
    this.drawingWidth = 0.72,
    this.clearWidth = 0.52,
    this.clearHeight = 0.32,
    this.compact = false,
  });

  final String title;
  final String message;
  final AppDrawing drawing;

  /// Light enough for ink, in both themes. Defaults to the yellow.
  final Color? color;

  /// The name of the page, small above a [title] that doesn't say it.
  final String? overline;
  final Widget? panel;

  /// Height of the band already drawn above this one, such as a fixed strip
  /// under the status bar.
  final double inset;

  /// In the top-right corner.
  final Widget? action;

  /// How much of the screen's width the drawing takes.
  final double drawingWidth;

  /// The empty top-left corner of the drawing, as parts of its size: the
  /// text may run over it.
  final double clearWidth;
  final double clearHeight;

  /// Only the title: for when the keyboard takes the screen.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final screen = MediaQuery.sizeOf(context);
    final width = math.min(screen.width * drawingWidth, 380.0);
    final height = width / drawing.aspectRatio;
    const edge = AppSpacing.page;
    // Air between the drawing and the panel below.
    const lift = AppSpacing.xl;
    final messageWidth =
        screen.width - edge - width * (1 - clearWidth) - AppSpacing.page - 8;

    return ColoredBox(
      color: color ?? colors.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact
                  ? 0
                  : (screen.height * 0.5).clamp(320, 460) - inset,
            ),
            child: Stack(
              children: [
                if (!compact)
                  Positioned(
                    right: edge,
                    bottom: lift,
                    child: AppIllustration(
                      drawing,
                      width: width,
                      height: height,
                    ),
                  ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      compact ? AppSpacing.md : AppSpacing.xl,
                      AppSpacing.page,
                      compact
                          ? AppSpacing.md
                          : height * (1 - clearHeight) + lift,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (overline != null) ...[
                          Semantics(
                            header: true,
                            child: AppText(
                              overline!,
                              variant: AppTextVariant.subtitle,
                              color: colors.ink,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: AppText.display(
                                    title,
                                    color: colors.ink,
                                  ),
                                ),
                              ),
                            ),
                            if (action != null) ...[
                              const SizedBox(width: AppSpacing.md),
                              action!,
                            ],
                          ],
                        ),
                        if (!compact) ...[
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: messageWidth),
                            child: AppText(
                              message,
                              variant: AppTextVariant.subtitle,
                              color: colors.ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (panel != null) HeroPanel(behind: color, child: panel!),
        ],
      ),
    );
  }
}

/// The page's own colour with round top corners over the yellow of an
/// [IllustratedHero], or over the colour of another band.
class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.child, this.behind});

  final Widget child;

  /// Seen at the round corners. Defaults to the yellow.
  final Color? behind;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: behind ?? context.colors.hero,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
      ),
      child: child,
    ),
  );
}
