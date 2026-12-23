import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../primitives/app_refresh.dart';
import '../theme/app_theme.dart';
import 'illustrated_hero.dart';
import 'section_tabs.dart';

/// A root page made of a coloured [band] under the status bar, a row of
/// [tabs] and the current section as [child].
///
/// The page scrolls as one; the tabs stop under the status bar and switch
/// the section in place.
class SectionedPage extends StatefulWidget {
  const SectionedPage({
    super.key,
    required this.band,
    required this.bandColor,
    required this.tabs,
    required this.index,
    required this.onChange,
    required this.onRefresh,
    required this.child,
  });

  /// Drawn below the status bar.
  final Widget band;

  /// Of the band, also under the status bar. Light in both themes.
  final Color bandColor;
  final List<SectionTab> tabs;
  final int index;
  final ValueChanged<int> onChange;
  final Future<void> Function() onRefresh;

  /// The section at [index]. It doesn't scroll by itself.
  final Widget child;

  @override
  State<SectionedPage> createState() => _SectionedPageState();
}

class _SectionedPageState extends State<SectionedPage> {
  final _scroll = ScrollController();
  final _band = GlobalKey();
  final _tabs = GlobalKey();

  /// Keeps the tabs at the top when the new section is shorter than the page.
  double _minHeight = 0;

  @override
  void didUpdateWidget(SectionedPage old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index || !_scroll.hasClients) return;
    final position = _scroll.position;
    // With the tabs at the top, the new section starts right below them. The
    // page is about to be laid out again: no need to notify the change.
    final bandHeight = _heightOf(_band);
    if (position.pixels > bandHeight) position.correctPixels(bandHeight);
    _minHeight = position.viewportDimension - _heightOf(_tabs);
  }

  /// As last laid out: this is asked while building.
  static double _heightOf(GlobalKey key) =>
      switch (key.currentContext?.findRenderObject()) {
        RenderBox(hasSize: true, :final size) => size.height,
        _ => 0,
      };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = ColoredBox(color: widget.bandColor);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark status bar icons over the band, in both themes.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: Stack(
        children: [
          // Under the status bar, and when the page is pulled down.
          Positioned.fill(
            bottom: MediaQuery.sizeOf(context).height / 2,
            child: color,
          ),
          SafeArea(
            bottom: false,
            child: AppRefresh(
              onRefresh: widget.onRefresh,
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: KeyedSubtree(key: _band, child: widget.band),
                  ),
                  PinnedHeaderSliver(
                    child: HeroPanel(
                      key: _tabs,
                      behind: widget.bandColor,
                      child: SectionTabs(
                        tabs: widget.tabs,
                        index: widget.index,
                        onChange: widget.onChange,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      color: context.colors.background,
                      constraints: BoxConstraints(minHeight: _minHeight),
                      alignment: Alignment.topCenter,
                      child: KeyedSubtree(
                        key: ValueKey(widget.index),
                        child: widget.child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // One pixel over the pinned tabs: where pixels are not whole, the
          // page scrolling below would show through the seam.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top + 1,
            child: IgnorePointer(child: color),
          ),
        ],
      ),
    );
  }
}
