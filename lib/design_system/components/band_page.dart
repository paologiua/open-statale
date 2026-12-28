import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_illustration.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_refresh.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'choice_sheet.dart';
import 'illustrated_hero.dart';

/// The row above the band of a page opened over another one: the way back
/// and the name of the page.
class BandBar {
  const BandBar({
    this.title = '',
    required this.scrolledTitle,
    this.scrolledNote = '',
    this.scrolledChoice,
    this.choiceLabel = '',
    this.action,
  });

  /// On the band, when its words don't say what the page is.
  final String title;

  /// Once the panel has taken the bar in.
  final String scrolledTitle;

  /// Small below [scrolledTitle], without a [scrolledChoice].
  final String scrolledNote;

  /// Its current option goes small below [scrolledTitle]: together they are
  /// one button, which opens the others. [choiceLabel] says what it chooses.
  final AppChoice? scrolledChoice;
  final String choiceLabel;

  /// At the end of the bar, on the band and once scrolled.
  final BandAction? action;

  static const height = 70.0;
}

/// Something to open from a [BandBar]: a pill with its [label] on the band,
/// the [icon] alone once the panel has taken the bar in, to leave the room to
/// the title.
class BandAction {
  const BandAction({
    required this.icon,
    required this.label,
    required this.onPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPress;
}

/// The frame of the pages with a coloured band under the status bar and the
/// content on a panel with round corners.
///
/// The page scrolls as one, until [header] stops below the status bar. With a
/// [bar] the way back stays where it is: when the panel gets there it takes
/// the bar in, and [header] stops below it.
///
/// Use it through `SectionedPage`, `BandDetailPage` or `SubjectPage`.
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

  /// Of the band. Where it is dark, the bar and the status bar turn light.
  final Color color;

  /// In ink on a light [color], in the text colour on a dark one.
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
  final Object section;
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
      // Measured again while laying out, if there is one.
      ..headerHeight = widget.header == null ? 0 : _motion.headerHeight
      ..still = bar == null || AppMotion.reduced(context);
    final dark = widget.color.computeLuminance() < 0.2;

    final scroll = CustomScrollView(
      controller: _motion.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (bar != null)
          PinnedHeaderSliver(
            child: _follow(() => _bar(colors, bar, dark: dark)),
          ),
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
      // Dark status bar icons over a light band, in both themes.
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: const Color(0x00000000)),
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

  Widget _bar(AppColors colors, BandBar bar, {required bool dark}) {
    final covered = _motion.covered;
    final title = covered ? bar.scrolledTitle : bar.title;
    final choose = covered ? bar.scrolledChoice : null;
    final text = title.isEmpty
        ? const SizedBox.shrink()
        : AppText(
            title,
            variant: AppTextVariant.subtitle,
            color: covered || dark ? colors.foreground : colors.ink,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    final row = SizedBox(
      height: BandBar.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Row(
          children: [
            HeroScope(
              covered: covered,
              dark: dark,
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
                excluding: choose == null,
                child: AnimatedSwitcher(
                  duration: AppMotion.reduced(context)
                      ? Duration.zero
                      : AppMotion.fast,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, if (current != null) current],
                  ),
                  child: KeyedSubtree(
                    key: ValueKey((covered, title)),
                    child: choose != null
                        ? _choice(bar, text, choose)
                        : covered && bar.scrolledNote.isNotEmpty
                        ? _twoLines(text, bar.scrolledNote)
                        : text,
                  ),
                ),
              ),
            ),
            if (bar.action case final action?) ...[
              const SizedBox(width: AppSpacing.md),
              HeroScope(
                covered: covered,
                dark: dark,
                child: HeroPill(
                  icon: action.icon,
                  label: action.label,
                  onPress: action.onPress,
                ),
              ),
            ],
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

/// The scrolled title with its choice, as one button.
Widget _choice(BandBar bar, Widget title, AppChoice choice) => Builder(
  builder: (context) => AppPressable(
    semanticLabel:
        '${bar.scrolledTitle}, ${bar.choiceLabel} ${choice.current}, cambia',
    onPress: () =>
        showAppChoice(context, title: bar.choiceLabel, choice: choice),
    child: ExcludeSemantics(
      child: _twoLines(title, choice.current, arrow: true),
    ),
  ),
);

/// The bar doesn't grow: two lines fit in it up to this text size.
Widget _twoLines(Widget title, String note, {bool arrow = false}) =>
    MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Container(
        height: BandBar.height,
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            Builder(
              builder: (context) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: AppText.caption(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (arrow) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppIcon(
                      AppIcons.chevronDown,
                      size: 12,
                      color: context.colors.mutedForeground,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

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
