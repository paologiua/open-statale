import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import 'band_page.dart';
import 'illustrated_hero.dart';
import 'section_tabs.dart';

/// A page made of a coloured [band] under the status bar, a row of [tabs]
/// and the current section as [child].
///
/// The page scrolls as one, see [BandPage]; the tabs stop under the status
/// bar, or under [bar], and switch the section in place.
class SectionedPage extends StatelessWidget {
  const SectionedPage({
    super.key,
    required this.band,
    required this.tabs,
    required this.index,
    required this.onChange,
    required this.onRefresh,
    required this.child,
    this.bar,
  });

  final IllustratedHero band;
  final List<SectionTab> tabs;
  final int index;
  final ValueChanged<int> onChange;
  final Future<void> Function() onRefresh;

  /// For a page opened over another one.
  final BandBar? bar;

  /// The section at [index]. It doesn't scroll by itself.
  final Widget child;

  @override
  Widget build(BuildContext context) => BandPage(
    color: band.color ?? context.colors.hero,
    words: HeroText(hero: band),
    minHeight: band.minHeight(context),
    reserve: band.reserve(context),
    drawing: band.drawing,
    drawingSize: band.drawingSize(context),
    bar: bar,
    header: SectionTabs(tabs: tabs, index: index, onChange: onChange),
    section: index,
    onRefresh: onRefresh,
    child: child,
  );
}
