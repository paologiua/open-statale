import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_illustration.dart';
import '../primitives/app_refresh.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'illustrated_hero.dart';

/// The row above the band of a page opened over another one: the way back
/// and the name of the page.
class BandBar {
  const BandBar({this.title = '', required this.scrolledTitle});

  /// On the band, when its words don't say what the page is.
  final String title;

  /// Once the panel has taken the bar in.
  final String scrolledTitle;

  static const height = 70.0;
}

/// The frame of the pages with a coloured band under the status bar and the
/// content on a panel with round corners.
///
/// The page scrolls as one, until [header] stops below the status bar. With a
/// [bar] the way back stays where it is: when the panel gets there it takes
/// the bar in, and [header] stops below it.
///
/// Use it through `SectionedPage` or `BandDetailPage`.
class BandPage extends StatefulWidget {
  const BandPage({
    super.key,
    required this.color,
    required this.words,
    required this.minHeight,
    required this.reserve,
    required this.child,
    this.drawing,
    this.drawingSize = Size.zero,
    this.bar,
    this.header,
    this.section = 0,
    this.onRefresh,
  });

  /// Of the band. Light in both themes.
  final Color color;

  /// In ink, on the band.
  final Widget words;

  /// Of the band, from the top of the screen.
  final double minHeight;

  /// Free space of the band below its words.
  final double reserve;
  final AppDrawing? drawing;
  final Size drawingSize;
  final BandBar? bar;

  /// Stays at the top of the panel, such as the tabs.
  final Widget? header;

  /// When it changes, the content starts again right below [header].
  final int section;
  final Future<void> Function()? onRefresh;

  /// It doesn't scroll by itself.
  final Widget child;

  @override
  State<BandPage> createState() => _BandPageState();
}

/// Where everything is for the current scroll, from the sizes last laid out.
class _Motion extends ChangeNotifier {
  _Motion() {
    scroll.addListener(notifyListeners);
  }

  final scroll = ScrollController();
  final band = GlobalKey();

  /// Set at each build: the status bar and the [BandBar].
  double inset = 0;
  double bar = 0;

  /// Of what is pinned below the bar, zero without a header.
  double headerHeight = 0;

  /// With reduced motion the panel takes the bar in at once.
  bool still = false;

  static double heightOf(GlobalKey key) =>
      switch (key.currentContext?.findRenderObject()) {
        RenderBox(hasSize: true, :final size) => size.height,
        _ => 0,
      };

  double get offset => scroll.hasClients ? scroll.offset : 0;
  double get bandHeight => heightOf(band);

  // A short page ends right there: rounding must not leave it a hair before.
  bool get pinned => offset > 0 && offset >= bandHeight - 0.01;

  /// Where the panel starts, from the top of the screen. It moves with the
  /// page, then twice as fast just before [pinned], to get behind the bar.
  double get panelTop {
    if (pinned) return inset;
    final top = inset + bar + bandHeight - offset;
    // Also at the first build, when the band has no height yet.
    if (offset <= 0) return top;
    return still ? top : top - math.max(0, bar - (bandHeight - offset));
  }

  /// The panel is behind the button and the title of the bar.
  bool get covered => bar > 0 && panelTop < inset + bar / 2;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }
}

class _BandPageState extends State<BandPage> {
  final _motion = _Motion();

  @override
  void didUpdateWidget(BandPage old) {
    super.didUpdateWidget(old);
    if (old.section == widget.section || !_motion.scroll.hasClients) return;
    final position = _motion.scroll.position;
    // With the header at the top, the new section starts right below it. The
    // page is about to be laid out again: no need to notify the change.
    final bandHeight = _motion.bandHeight;
    if (position.pixels > bandHeight) position.correctPixels(bandHeight);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  Widget _follow(Widget Function() build) =>
      ListenableBuilder(listenable: _motion, builder: (_, __) => build());

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bar = widget.bar;
    final inset = MediaQuery.paddingOf(context).top;
    _motion
      ..inset = inset
      ..bar = bar == null ? 0 : BandBar.height
      ..still = bar == null || AppMotion.reduced(context);

    final scroll = CustomScrollView(
      controller: _motion.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (bar != null)
          PinnedHeaderSliver(child: _follow(() => _bar(colors, bar))),
        SliverToBoxAdapter(
          child: ConstrainedBox(
            key: _motion.band,
            constraints: BoxConstraints(
              minHeight: math.max(0, widget.minHeight - inset - _motion.bar),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.only(
                  top: bar == null ? AppSpacing.xl : AppSpacing.xs,
                  bottom: widget.reserve,
                ),
                child: widget.words,
              ),
            ),
          ),
        ),
        if (widget.header != null)
          PinnedHeaderSliver(
            child: _Measured(
              onLayout: (height) => _motion.headerHeight = height,
              child: _follow(
                () => _motion.pinned && bar == null
                    ? HeroPanel(behind: widget.color, child: widget.header!)
                    : ColoredBox(
                        color: _motion.pinned
                            ? colors.background
                            : const Color(0x00000000),
                        child: widget.header,
                      ),
              ),
            ),
          ),
        // However short, the content is as tall as the page below what is
        // pinned: the panel can always rise to the top.
        SliverLayoutBuilder(
          builder: (_, constraints) => SliverToBoxAdapter(
            child: Container(
              constraints: BoxConstraints(
                minHeight: math.max(
                  0,
                  constraints.viewportMainAxisExtent -
                      _motion.bar -
                      _motion.headerHeight,
                ),
              ),
              alignment: Alignment.topCenter,
              child: KeyedSubtree(
                key: ValueKey(widget.section),
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark status bar icons over the band, in both themes.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: ColoredBox(
        color: widget.color,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Flow(
                  delegate: _Backdrop(_motion),
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadii.xl),
                        ),
                      ),
                    ),
                    if (widget.drawing != null)
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.page,
                          ),
                          child: AppIllustration(
                            widget.drawing!,
                            width: widget.drawingSize.width,
                            height: widget.drawingSize.height,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: widget.onRefresh == null
                  ? scroll
                  : AppRefresh(onRefresh: widget.onRefresh!, child: scroll),
            ),
            // One pixel over what is pinned: where pixels are not whole, the
            // page scrolling below would show through the seam.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: inset + 1,
              child: IgnorePointer(child: ColoredBox(color: widget.color)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(AppColors colors, BandBar bar) {
    final covered = _motion.covered;
    final title = covered ? bar.scrolledTitle : bar.title;
    final row = SizedBox(
      height: BandBar.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Row(
          children: [
            HeroScope(
              covered: covered,
              child: Builder(
                builder: (context) => HeroButton(
                  icon: AppIcons.back,
                  semanticLabel: 'Indietro',
                  onPress: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              // The page's own title is read by screen readers.
              child: ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, if (current != null) current],
                  ),
                  child: title.isEmpty
                      ? const SizedBox.shrink()
                      : AppText(
                          title,
                          key: ValueKey(title),
                          variant: AppTextVariant.subtitle,
                          color: covered ? colors.foreground : colors.ink,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // Never see-through: the words of the band scroll below it.
    return ClipRect(
      child: ColoredBox(
        color: widget.color,
        child: Stack(
          children: [
            Positioned(
              top: math.min(BandBar.height, _motion.panelTop - _motion.inset),
              left: 0,
              right: 0,
              height: BandBar.height + AppRadii.xl,
              child: HeroPanel(
                behind: widget.color,
                child: const SizedBox.expand(),
              ),
            ),
            row,
          ],
        ),
      ),
    );
  }
}

/// Tells the height of [child] while the page is being laid out, in time for
/// what comes after it.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onLayout, required super.child});

  final ValueSetter<double> onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onLayout);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) =>
      renderObject.onLayout = onLayout;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onLayout);

  ValueSetter<double> onLayout;

  @override
  void performLayout() {
    super.performLayout();
    onLayout(size.height);
  }
}

/// Paints the drawing and the panel over it where [_Motion] says. It reads
/// the sizes while painting, once the page has been laid out.
class _Backdrop extends FlowDelegate {
  _Backdrop(this.motion) : super(repaint: motion);

  final _Motion motion;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      i == 0
      ? BoxConstraints.tight(constraints.biggest)
      : BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  void paintChildren(FlowPaintingContext context) {
    if (context.childCount > 1) {
      final bottom = motion.inset + motion.bar + motion.bandHeight;
      final height = context.getChildSize(1)!.height;
      context.paintChild(
        1,
        transform: Matrix4.translationValues(
          0,
          bottom - IllustratedHero.lift - height - motion.offset,
          0,
        ),
      );
    }
    context.paintChild(
      0,
      transform: Matrix4.translationValues(0, motion.panelTop, 0),
    );
  }

  @override
  bool shouldRepaint(_Backdrop old) => true;
}
