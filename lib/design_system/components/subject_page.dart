import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'band_page.dart';
import 'choice_sheet.dart';
import 'section_tabs.dart';

/// The page of a subject, or of something of its own like a lesson: a band in
/// the soft [tint] of the subject with its whole name, the year to change or
/// a [subtitle], and its icon, then the [tabs] and the current section as
/// [child].
///
/// It scrolls like every [BandPage] with a bar: when the panel gets there,
/// the name goes in the bar with the line below it.
class SubjectPage extends StatelessWidget {
  const SubjectPage({
    super.key,
    required this.barTitle,
    required this.title,
    required this.tint,
    required this.icon,
    this.years,
    this.subtitle = '',
    this.note = '',
    this.tabs = const [],
    this.index = 0,
    this.onTab,
    this.section = 0,
    this.scrolledNote,
    this.action,
    this.onRefresh,
    required this.child,
  });

  /// What the page is about, next to the way back.
  final String barTitle;

  /// Never cut.
  final String title;
  final AppTint tint;
  final AppDuotoneIcon icon;

  /// As "2026/27". Null while they aren't known.
  final AppChoice? years;

  /// In the place of the [years], when there is nothing to change.
  final String subtitle;

  /// Below the year.
  final String note;

  /// Without any, the page is the [child] alone.
  final List<SectionTab> tabs;
  final int index;
  final ValueChanged<int>? onTab;

  /// When it changes, the [child] starts again from its top.
  final Object section;

  /// Below the name once scrolled, in the place of the [subtitle].
  final String? scrolledNote;

  /// At the end of the bar.
  final BandAction? action;
  final Future<void> Function()? onRefresh;

  /// It doesn't scroll by itself.
  final Widget child;

  @override
  Widget build(BuildContext context) => BandPage(
    color: tint.background,
    bar: BandBar(
      title: barTitle,
      scrolledTitle: title,
      scrolledNote: scrolledNote ?? subtitle,
      scrolledChoice: years,
      choiceLabel: _yearLabel,
      action: action,
    ),
    onRefresh: onRefresh,
    minHeight: 0,
    reserve: AppSpacing.xxl + AppSpacing.lg,
    header: tabs.isEmpty
        ? null
        : SectionTabs(tabs: tabs, index: index, onChange: onTab ?? (_) {}),
    section: section,
    words: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: AppText.headline(title)),
                    if (years case final years?)
                      _YearButton(years: years)
                    else
                      Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.touchTarget,
                        ),
                        alignment: Alignment.centerLeft,
                        child: AppText(
                          subtitle,
                          variant: AppTextVariant.subtitle,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                // As on the cards of the lessons.
                child: AppDuotoneGlyph(icon, tint: tint, size: 40),
              ),
            ],
          ),
          if (note.isNotEmpty) AppText(note, variant: AppTextVariant.bodySmall),
        ],
      ),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      child: child,
    ),
  );
}

const _yearLabel = 'Anno accademico';

class _YearButton extends StatelessWidget {
  const _YearButton({required this.years});

  final AppChoice years;

  @override
  Widget build(BuildContext context) => AppPressable(
    semanticLabel: '$_yearLabel ${years.current}, cambia',
    onPress: () => showAppChoice(context, title: _yearLabel, choice: years),
    child: ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: AppText(
                'Anno ${years.current}',
                variant: AppTextVariant.subtitle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIcon(
              AppIcons.chevronDown,
              size: 16,
              color: context.colors.foreground,
            ),
          ],
        ),
      ),
    ),
  );
}
