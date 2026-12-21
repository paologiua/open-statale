import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/features/timetable/widgets/lesson_card.dart';
import 'package:open_statale/models/timetable.dart';

/// The "Lezioni" tab: a week at a time, the days on a strip and the lessons
/// of the chosen day below, for the courses of the study plan and those the
/// student added. Swiping sideways changes day.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key, this.today});

  /// Overrides the current day, for tests.
  final DateTime? today;

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  late DateTime _today = _dayOf(widget.today ?? DateTime.now());
  late DateTime _day = _today;

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  void _select(DateTime day) => setState(() => _day = _dayOf(day));

  void _move(int days) =>
      _select(DateTime(_day.year, _day.month, _day.day + days));

  Future<void> _refresh() async {
    // A new day may have started since the tab was opened.
    setState(() => _today = _dayOf(widget.today ?? DateTime.now()));
    ref
      ..invalidate(degreeExamsProvider)
      ..invalidate(lessonsProvider);
    await ref.read(lessonsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final lessons = ref.watch(lessonsProvider);
    final all = lessons.value ?? const <Lesson>[];
    final monday = weekStart(_day);

    return Column(
      children: [
        _WeekBar(
          monday: monday,
          todayOffset: _today.compareTo(_day),
          onPrevious: () => _move(-7),
          onNext: () => _move(7),
          onToday: () => _select(_today),
        ),
        _DayStrip(
          monday: monday,
          selected: _day,
          today: _today,
          hasLessons: (day) => all.any((l) => l.isOn(day) && !l.cancelled),
          onSelect: _select,
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (details) {
              final v = details.primaryVelocity ?? 0;
              if (v.abs() < 300) return;
              _move(v < 0 ? 1 : -1);
            },
            child: AsyncValueView(
              value: lessons,
              loading: (_) => const ListSkeleton(),
              onRetry: () => ref.invalidate(lessonsProvider),
              data: (context, all) => AppRefresh(
                onRefresh: _refresh,
                child: _DayLessons(day: _day, lessons: lessonsOn(all, _day)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.monday,
    required this.todayOffset,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final DateTime monday;

  /// Where today is from the chosen day: negative before it, positive after
  /// it, zero when it is the chosen day. "Oggi" shows on that side.
  final int todayOffset;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: Row(
      children: [
        AppInlineIconButton(
          icon: AppIcons.chevronLeft,
          semanticLabel: 'Settimana precedente',
          onPress: onPrevious,
        ),
        if (todayOffset < 0) _todayButton(),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: AppText(
              formatWeek(monday),
              variant: AppTextVariant.subtitle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        if (todayOffset > 0) _todayButton(),
        AppInlineIconButton(
          icon: AppIcons.chevronRight,
          semanticLabel: 'Settimana successiva',
          onPress: onNext,
        ),
      ],
    ),
  );

  Widget _todayButton() => AppButton(
    label: 'Oggi',
    variant: AppButtonVariant.ghost,
    size: AppButtonSize.sm,
    expand: false,
    onPress: onToday,
  );
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.monday,
    required this.selected,
    required this.today,
    required this.hasLessons,
    required this.onSelect,
  });

  final DateTime monday;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) hasLessons;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page - AppSpacing.xs,
      AppSpacing.xs,
      AppSpacing.page - AppSpacing.xs,
      AppSpacing.sm,
    ),
    child: Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _DayChip(
              day: DateTime(monday.year, monday.month, monday.day + i),
              selected: selected,
              today: today,
              hasLessons: hasLessons,
              onSelect: onSelect,
            ),
          ),
      ],
    ),
  );
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.today,
    required this.hasLessons,
    required this.onSelect,
  });

  final DateTime day;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) hasLessons;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = sameDay(day, selected);
    final isToday = sameDay(day, today);
    final busy = hasLessons(day);
    final foreground = isSelected
        ? colors.onPrimary
        : isToday
        ? colors.primaryText
        : colors.foreground;

    return Semantics(
      selected: isSelected,
      button: true,
      label: [
        formatLongDay(day),
        if (isToday) 'oggi',
        busy ? 'con lezioni' : 'senza lezioni',
      ].join(', '),
      excludeSemantics: true,
      child: AppPressable(
        onPress: () => onSelect(day),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
          constraints: const BoxConstraints(minHeight: 64),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : null,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: isToday && !isSelected
                ? Border.all(color: colors.primaryText, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppText(
                shortWeekday(day),
                variant: AppTextVariant.caption,
                color: isSelected ? colors.onPrimary : colors.mutedForeground,
              ),
              const SizedBox(height: 2),
              AppText(
                '${day.day}',
                variant: AppTextVariant.subtitle,
                color: foreground,
              ),
              const SizedBox(height: 4),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: busy
                      ? (isSelected ? colors.onPrimary : colors.accent)
                      : const Color(0x00000000),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayLessons extends ConsumerWidget {
  const _DayLessons({required this.day, required this.lessons});

  final DateTime day;
  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planTimetableProvider).value;
    final selection = ref.watch(timetableCoursesProvider).value;
    final noCourses =
        plan != null && selection != null && selection.visibleIds(plan).isEmpty;

    final children = <Widget>[
      SectionHeader(formatLongDay(day)),
      if (noCourses)
        StateMessage(
          icon: AppIcons.timetable,
          title: 'Nessun corso nell\'orario',
          message:
              'Non abbiamo trovato lezioni per gli esami del tuo piano. '
              'Aggiungi i corsi che segui.',
          actionLabel: 'Scegli i corsi',
          actionIcon: AppIcons.add,
          onAction: () => Navigator.of(context).pushNamed('/timetable-courses'),
        )
      else if (lessons.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl),
          child: EmptyState(
            title: 'Nessuna lezione',
            message: 'In questo giorno non hai lezioni.',
            icon: AppIcons.timetable,
          ),
        )
      else
        for (final (i, lesson) in lessons.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Appear(
              index: i,
              child: LessonCard(lesson: lesson),
            ),
          ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: listPagePadding.copyWith(top: AppSpacing.sm),
      children: children,
    );
  }
}
