import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_illustration.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// The coloured band at the top of a page: a big title, a sentence and a
/// drawing, under the status bar. [panel] follows on the page's own colour,
/// with round corners over the band.
///
/// The band takes about half of the screen, the same on every page, and grows
/// with the text. A `SectionedPage` takes its parts to move them while scrolling.
class IllustratedHero extends StatelessWidget {
  const IllustratedHero({
    super.key,
    required this.title,
    required this.message,
    required this.drawing,
    this.color,
    this.overline,
    this.panel,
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

  /// In the top-right corner.
  final Widget? action;

  /// How much of the screen's width the drawing takes, on a tall one.
  final double drawingWidth;

  /// The empty top-left corner of the drawing, as parts of its size: the
  /// text may run over it.
  final double clearWidth;
  final double clearHeight;

  /// Only the title: for when the keyboard takes the screen.
  final bool compact;

  /// Air between the drawing and the panel below.
  static const lift = AppSpacing.xl;

  Size drawingSize(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    // Smaller on short screens, or it would make some bands taller.
    final scale = math.min(1.0, screen.height / 844);
    final width = math.min(screen.width * drawingWidth * scale, 380.0);
    return Size(width, width / drawing.aspectRatio);
  }

  /// Of the whole band, from the top of the screen.
  double minHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.5).clamp(376, 460);

  /// What the text leaves free below it for the drawing. Large text takes
  /// the whole width, above the drawing.
  double reserve(BuildContext context) =>
      drawingSize(context).height * (context.largeText ? 1 : 1 - clearHeight) +
      lift;

  @override
  Widget build(BuildContext context) {
    final size = drawingSize(context);
    return ColoredBox(
      color: color ?? context.colors.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact ? 0 : minHeight(context),
            ),
            child: Stack(
              children: [
                if (!compact)
                  Positioned(
                    right: AppSpacing.page,
                    bottom: lift,
                    child: AppIllustration(
                      drawing,
                      width: size.width,
                      height: size.height,
                    ),
                  ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: compact ? AppSpacing.md : AppSpacing.xl,
                      bottom: compact ? AppSpacing.md : reserve(context),
                    ),
                    child: HeroText(hero: this),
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

/// The words of an [IllustratedHero], and its action.
class HeroText extends StatelessWidget {
  const HeroText({super.key, required this.hero});

  final IllustratedHero hero;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    final size = hero.drawingSize(context);
    final messageWidth = context.largeText
        ? double.infinity
        : MediaQuery.sizeOf(context).width -
              AppSpacing.page * 2 -
              size.width * (1 - hero.clearWidth) -
              AppSpacing.sm;
    // The title leaves room for the action, the message doesn't need to.
    final room = hero.action == null ? 0.0 : HeroButton.size + AppSpacing.md;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hero.overline != null) ...[
              Semantics(
                header: true,
                child: AppText(
                  hero.overline!,
                  variant: AppTextVariant.subtitle,
                  color: ink,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Padding(
              padding: EdgeInsets.only(right: room),
              child: Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AppText.display(hero.title, color: ink),
                ),
              ),
            ),
          ],
        ),
        if (!hero.compact && hero.message.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: messageWidth),
            child: AppText(
              hero.message,
              variant: AppTextVariant.subtitle,
              color: ink,
            ),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Stack(
        children: [
          SizedBox(width: double.infinity, child: words),
          if (hero.action != null)
            Positioned(top: 0, right: 0, child: hero.action!),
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

/// Tells the [HeroButton]s below it whether the panel reached them, and
/// whether the band is dark.
class HeroScope extends InheritedWidget {
  const HeroScope({
    super.key,
    required this.covered,
    this.dark = false,
    required super.child,
  });

  final bool covered;
  final bool dark;

  static HeroScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeroScope>();

  static bool coveredOf(BuildContext context) => _of(context)?.covered ?? false;

  /// The surface of what sits on the band: white, or the one of the cards
  /// where the band is dark.
  static Color surfaceOf(BuildContext context) => _of(context)?.dark ?? false
      ? context.colors.card
      : const Color(0xFFFFFFFF);

  @override
  bool updateShouldNotify(HeroScope old) =>
      covered != old.covered || dark != old.dark;
}

/// A round button on a band: white, then grey once the panel is behind it.
class HeroButton extends StatelessWidget {
  const HeroButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPress,
  });

  static const size = 46.0;

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final covered = HeroScope.coveredOf(context);
    final dark = HeroScope._of(context)?.dark ?? false;
    return AppPressable(
      semanticLabel: semanticLabel,
      onPress: onPress,
      child: AnimatedContainer(
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: covered ? colors.muted : HeroScope.surfaceOf(context),
          shape: BoxShape.circle,
        ),
        child: AppIcon(
          icon,
          size: 22,
          color: covered || dark ? colors.foreground : colors.ink,
        ),
      ),
    );
  }
}

/// A [HeroButton] that also says what it opens, while there is room: once the
/// panel is behind it, or when the text is large, only the icon is left.
class HeroPill extends StatelessWidget {
  const HeroPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onPress,
  });

  /// Leaves some room to the title of the bar on the narrowest screens.
  static const _maxWidth = 180.0;

  final IconData icon;
  final String label;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final covered = HeroScope.coveredOf(context);
    final dark = HeroScope._of(context)?.dark ?? false;
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.fast;
    final color = covered || dark ? colors.foreground : colors.ink;
    final short = covered || context.largeText;
    return AppPressable(
      semanticLabel: label,
      onPress: onPress,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: duration,
          height: HeroButton.size,
          constraints: const BoxConstraints(
            minWidth: HeroButton.size,
            maxWidth: _maxWidth,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: covered ? colors.muted : HeroScope.surfaceOf(context),
            borderRadius: BorderRadius.circular(HeroButton.size / 2),
          ),
          child: AnimatedSize(
            duration: duration,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(icon, size: 22, color: color),
                if (!short)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.sm,
                        right: AppSpacing.xs,
                      ),
                      child: AppText(
                        label,
                        variant: AppTextVariant.bodyStrong,
                        color: color,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
