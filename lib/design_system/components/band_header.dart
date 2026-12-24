import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../icons/app_icons.dart';
import 'band_page.dart';
import 'illustrated_hero.dart';

/// The bar of a page that needs all the room for its content, such as a
/// document: the way back and the title on the [color] of its area. Without
/// a [color] they are on the page itself, as on a `BandPage` once scrolled.
class BandHeader extends StatelessWidget {
  const BandHeader({super.key, this.color, required this.title});

  /// Light enough for ink, in both themes.
  final Color? color;
  final String title;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value:
        (color == null && context.colors.isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: const Color(0x00000000)),
    child: ColoredBox(
      color: color ?? context.colors.background,
      child: SafeArea(
        bottom: false,
        child: HeroScope(
          covered: color == null,
          child: SizedBox(
            height: BandBar.height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Row(
                children: [
                  HeroButton(
                    icon: AppIcons.back,
                    semanticLabel: 'Indietro',
                    onPress: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: AppText(
                        title,
                        variant: AppTextVariant.subtitle,
                        color: color == null
                            ? context.colors.foreground
                            : context.colors.ink,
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
      ),
    ),
  );
}
