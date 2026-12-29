import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/exam_sessions/other_exams_screen.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/grade_tile.dart';
import 'package:open_statale/features/shared/path_step.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/exam_booking.dart';

/// The exams over time, on one line: the sessions to come with the farthest at
/// the top, today, then the results. Those not yet open to registration, one
/// after the other, are one short stroke across the line until the student asks to see
/// them. The exams without a
/// place on it are in the search at the end. A section of Home.
///
/// Read only: results are accepted or rejected on unimia.
class ExamsSection extends ConsumerStatefulWidget {
  const ExamsSection({
    super.key,
    required this.bookings,
    required this.pendingResults,
    required this.now,
    this.fromToday = false,
  });

  /// The sessions the student has registered for.
  final List<ExamBooking> bookings;

  /// The results to accept, as unimia lists them.
  final List<({String course, String grade})> pendingResults;
  final DateTime now;

  /// Opens at today, for who comes to see a result.
  final bool fromToday;

  @override
  ConsumerState<ExamsSection> createState() => _ExamsSectionState();
}

class _ExamsSectionState extends ConsumerState<ExamsSection> {
  final _today = GlobalKey();
  late bool _reachToday = widget.fromToday;

  /// Whether the exams not yet open are rows rather than a stroke.
  bool _notOpenShown = false;

  /// Once what is above today is there, or it would be pushed down.
  void _goToToday() {
    _reachToday = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final today = _today.currentContext;
      if (today == null || !today.mounted) return;
      Scrollable.ensureVisible(
        today,
        duration: AppMotion.reduced(today) ? Duration.zero : AppMotion.medium,
        curve: AppMotion.enter,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now;
    final plan = ref.watch(planExamsProvider);
    final results = ref.watch(examResultsProvider);
    final planLoading = plan.isLoading && !plan.hasValue;
    final resultsLoading = results.isLoading && !results.hasValue;
    if (_reachToday && !planLoading && !resultsLoading) _goToToday();

    final exams = plan.value ?? const [];
    final toCome = examsToCome(exams, widget.bookings, now: now);
    final taken = examsTaken(results.value, widget.pendingResults, now: now);
    final notOpen = toCome.where(isNotOpen).length;
    final empty =
        toCome.isEmpty && taken.isEmpty && plan.hasValue && results.hasValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (empty)
          const EmptyState(
            title: 'Ancora niente',
            message: 'Non ci sono appelli in arrivo né esiti pubblicati.',
          )
        else ...[
          if (planLoading)
            const _LoadingRows('Carico gli appelli', line: PathLine.toDo)
          else if (!plan.hasValue)
            _Retry(
              'Appelli non disponibili, riprova',
              onPress: () => ref.invalidate(planExamsProvider),
            ),
          // Apart, as each comes in when it is loaded.
          if (!planLoading && toCome.isNotEmpty)
            Appear(
              key: const ValueKey('to-come'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (notOpen > 0) ...[
                    _NotOpenToggle(
                      line: notOpenToggleLine(notOpen),
                      action: notOpenToggleAction(shown: _notOpenShown),
                      shown: _notOpenShown,
                      onPress: () =>
                          setState(() => _notOpenShown = !_notOpenShown),
                    ),
                  ],
                  for (final (g, group) in notOpenGroups(toCome).indexed)
                    if (!isNotOpen(group.first))
                      PathStep(
                        above: g > 0 ? PathLine.toDo : null,
                        below: PathLine.toDo,
                        child: _ToComeRow(step: group.single, now: now),
                      )
                    else
                      _Folding(
                        shown: _notOpenShown,
                        fold: PathStep(
                          above: g > 0 ? PathLine.toDo : null,
                          below: PathLine.toDo,
                          child: PathTick(
                            semanticLabel: notOpenLabel(group, now: now),
                          ),
                        ),
                        rows: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, step) in group.indexed)
                              PathStep(
                                above: g > 0 || i > 0 ? PathLine.toDo : null,
                                below: PathLine.toDo,
                                child: _ToComeRow(step: step, now: now),
                              ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          Appear(
            key: const ValueKey('today'),
            index: 1,
            child: PathStep(
              key: _today,
              above: planLoading || toCome.isNotEmpty ? PathLine.toDo : null,
              below: taken.isNotEmpty || resultsLoading ? PathLine.done : null,
              wide: true,
              child: _Today(now: now),
            ),
          ),
          if (taken.isNotEmpty)
            Appear(
              key: const ValueKey('taken'),
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, step) in taken.indexed)
                    PathStep(
                      above: PathLine.done,
                      below: i < taken.length - 1 || resultsLoading
                          ? PathLine.done
                          : null,
                      child: _TakenRow(taken: step, now: now),
                    ),
                ],
              ),
            ),
          if (resultsLoading)
            const _LoadingRows('Carico gli esiti', line: PathLine.done)
          else if (!results.hasValue)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: _Retry(
                'Esiti non disponibili, riprova',
                onPress: () => ref.invalidate(examResultsProvider),
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.xl),
        _SearchRow(
          line: otherExamsLine(
            withoutSessions: examsWithoutSessions(
              exams,
              widget.bookings,
              now: now,
            ).length,
            outside: ref.watch(degreeExamsProvider).value?.others.length,
          ),
          onPress: () => Navigator.of(context).pushNamed(
            '/other-exams',
            arguments: OtherExamsArgs(bookings: widget.bookings, now: now),
          ),
        ),
      ],
    );
  }
}

/// The rows to come, with their tile and three lines of text, already on the
/// [line]: dashed down to today, or solid from it.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows(this.label, {required this.line});

  /// For screen readers.
  final String label;
  final PathLine line;

  /// How much of the row each line of text takes.
  static const _widths = [
    [0.62, 0.78, 0.5],
    [0.8, 0.66, 0.56],
    [0.5, 0.72, 0.44],
  ];

  @override
  Widget build(BuildContext context) {
    final toCome = line == PathLine.toDo;
    return Semantics(
      label: label,
      child: Column(
        children: [
          for (final (i, widths) in _widths.indexed)
            PathStep(
              above: toCome && i == 0 ? null : line,
              below: toCome || i < _widths.length - 1 ? line : null,
              child: Row(
                children: [
                  const AppSkeleton(
                    width: ValueTile.size,
                    height: ValueTile.size,
                    radius: AppRadii.md,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (j, width) in widths.indexed)
                          _LoadingLine(
                            width: width,
                            style: AppText.styleOf(
                              j == 0
                                  ? AppTextVariant.bodyStrong
                                  : AppTextVariant.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// As tall as a line of text in [style], with a bar as tall as its letters.
class _LoadingLine extends StatelessWidget {
  const _LoadingLine({required this.width, required this.style});

  /// A part of the room there is.
  final double width;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return SizedBox(
      height: size * style.height!,
      child: FractionallySizedBox(
        widthFactor: width,
        alignment: AlignmentDirectional.centerStart,
        child: Center(child: AppSkeleton(height: size * 0.8)),
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry(this.label, {required this.onPress});

  final String label;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => Appear(
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppButton(
        label: label,
        icon: AppIcons.refresh,
        variant: AppButtonVariant.ghost,
        size: AppButtonSize.sm,
        onPress: onPress,
      ),
    ),
  );
}

/// "2 appelli aprono più avanti   Mostra": shows or folds the
/// exams not yet open.
class _NotOpenToggle extends StatelessWidget {
  const _NotOpenToggle({
    required this.line,
    required this.action,
    required this.shown,
    required this.onPress,
  });

  final String line;
  final String action;
  final bool shown;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: shown,
    child: AppPressable(
      onPress: onPress,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
        // At the top, or the section would seem to start lower than the
        // others: what is left of the touch target is the space below.
        alignment: Alignment.topLeft,
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: SizedBox(
          width: double.infinity,
          child: MergeSemantics(
            // On two lines when the text is large; else at the two ends.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              children: [
                AppText(
                  line,
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                ),
                Text(
                  action,
                  style: AppText.styleOf(AppTextVariant.bodySmall).copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The [rows] of a group of exams not yet open while they are [shown], else
/// the one [fold] of the group: the one fades into the other while the height
/// follows.
class _Folding extends StatelessWidget {
  const _Folding({required this.shown, required this.fold, required this.rows});

  final bool shown;
  final Widget fold;
  final Widget rows;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.medium;
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        // The one that goes doesn't hold the height of the one that comes.
        layoutBuilder: (current, previous) => Stack(
          clipBehavior: Clip.none,
          children: [
            for (final child in previous)
              Positioned(top: 0, left: 0, right: 0, child: child),
            ?current,
          ],
        ),
        child: KeyedSubtree(key: ValueKey(shown), child: shown ? rows : fold),
      ),
    );
  }
}

/// Where the line passes from the sessions to the results.
class _Today extends StatelessWidget {
  const _Today({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final tint = context.colors.mint;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: tint.background,
          borderRadius: AppRadii.mdAll,
        ),
        // On two lines when the text is large.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.lg,
          children: [
            const AppText('Oggi', variant: AppTextVariant.bodyStrong),
            AppText(
              formatLongDay(now, now: now),
              variant: AppTextVariant.bodySmall,
              color: tint.foreground,
            ),
          ],
        ),
      ),
    );
  }
}

/// A tile, the name and the lines below it. Nothing on the right: the state is
/// in the tile and in the last line.
class _Row extends StatelessWidget {
  const _Row({required this.tile, required this.name, required this.lines});

  final Widget tile;
  final String name;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        tile,
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(courseTitle(name), variant: AppTextVariant.bodyStrong),
              ...lines,
            ],
          ),
        ),
      ],
    ),
  );
}

/// In colour when the student has registered, in the brand colour when they
/// can, else in a dashed outline. Opens the sessions of the exam.
class _ToComeRow extends StatelessWidget {
  const _ToComeRow({required this.step, required this.now});

  final ExamToCome step;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final exam = step.exam;
    final booked = step.booking != null;
    final open = !booked && (step.session?.canRegister ?? false);
    final lines = toComeLines(step, now: now);
    return AppPressable(
      onPress: () => exam == null
          ? Navigator.of(context).pushNamed('/registrations')
          : Navigator.of(context).pushNamed(
              '/exam-sessions',
              arguments: ExamSessionsArgs(
                exam,
                look: CourseLook.row(context, exam.name, exam.code),
              ),
            ),
      child: _Row(
        tile: booked
            ? AppDuotoneTile(
                courseIcon(step.name),
                tint: courseTint(context, exam?.code ?? step.name),
                boxSize: ValueTile.size,
              )
            : EmptyGradeTile(course: step.name, open: open),
        name: step.name,
        lines: [
          AppText(
            lines.first,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
          _StatusLine(
            lines.elementAtOrNull(1) ??
                ((exam?.sessions.length ?? 0) > 1
                    ? 'Vedi gli appelli'
                    : "Vedi l'appello"),
            booked: booked,
            open: open,
          ),
        ],
      ),
    );
  }
}

/// "✓ Iscritto, Aula Alfa >", "Iscriviti entro il 2 febbraio >", or in grey
/// "Iscrizioni dal 7 gennaio >": the arrow says that every row opens.
class _StatusLine extends StatelessWidget {
  const _StatusLine(this.line, {required this.booked, required this.open});

  final String line;
  final bool booked;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppText.styleOf(AppTextVariant.bodySmall)
        .copyWith(color: colors.mutedForeground);
    final strong = style.copyWith(
      fontWeight: FontWeight.w600,
      color: booked
          ? colors.foreground
          : open
          ? colors.primaryText
          : null,
    );
    // In the text, so that it stays by the word on more than one line.
    WidgetSpan icon(IconData icon, EdgeInsets padding) => WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: padding,
        child: AppIcon(icon, size: 14, color: strong.color),
      ),
    );
    final comma = booked ? line.indexOf(',') : -1;
    final end = comma < 0 ? line.length : comma;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          if (booked)
            icon(AppIcons.check, const EdgeInsets.only(right: AppSpacing.xs)),
          TextSpan(text: line.substring(0, end), style: strong),
          TextSpan(text: line.substring(end)),
          icon(
            AppIcons.chevronRight,
            const EdgeInsets.only(left: AppSpacing.xs),
          ),
        ],
      ),
    );
  }
}

class _TakenRow extends StatelessWidget {
  const _TakenRow({required this.taken, required this.now});

  final ExamTaken taken;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final result = taken.result;
    final line = takenLine(taken, now: now);
    final details = takenDetails(result, now: now);
    return _Row(
      tile: result.grade.isEmpty
          ? const ValueTile.icon(AppIcons.exam)
          : GradeTile(result.grade, failed: isFailed(result.grade)),
      name: result.course,
      lines: [
        if (line.isNotEmpty)
          AppText(
            line,
            variant: AppTextVariant.bodySmall,
            tone: taken.pending ? null : AppTextTone.muted,
            color: taken.pending ? context.colors.violet.foreground : null,
          ),
        if (details.isNotEmpty)
          AppText(
            details,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.line, required this.onPress});

  final String line;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPress: onPress,
    child: Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Cerca un altro esame',
                    variant: AppTextVariant.bodyStrong,
                  ),
                  AppText(
                    line,
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const AppIcon(AppIcons.chevronRight, size: 18),
          ],
        ),
      ),
    ),
  );
}
