import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/features/timetable/widgets/lesson_block.dart';
import 'package:open_statale/features/timetable/widgets/timetable_courses.dart';
import 'package:open_statale/features/timetable/widgets/week_agenda.dart';
import 'package:open_statale/models/timetable.dart';

/// The sections of the timetable.
enum TimetableSection {
  day('Giorno', AppIcons.timetable),
  week('Settimana', AppIcons.week),
  courses('Corsi', AppIcons.curriculum);

  const TimetableSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The "Lezioni" tab: how the day stands on a peach band, then the lessons
/// of a day or of a week, for the courses of the study plan and those the
/// student added, and the choice of the courses. Swiping sideways changes
/// day or week.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key, this.now});

  /// Overrides the current time, for tests.
  final DateTime? now;

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  TimetableSection _section = TimetableSection.day;
  late DateTime _today = _dayOf(_now);
  late DateTime _day = _today;

  DateTime get _now => widget.now ?? DateTime.now();

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  void _open(TimetableSection section) => setState(() => _section = section);

  void _select(DateTime day) => setState(() => _day = _dayOf(day));

  void _move(int days) =>
      _select(DateTime(_day.year, _day.month, _day.day + days));

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The tab stays alive, also overnight while the app is suspended.
    _lifecycle = AppLifecycleListener(onResume: _updateToday);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Follows the calendar. The chosen day moves too if it was today.
  void _updateToday() => setState(() {
    final today = _dayOf(_now);
    if (_day == _today) _day = today;
    _today = today;
  });

  Future<void> _refresh() async {
    // A new day may have started since the tab was opened.
    _updateToday();
    reloadTimetable(ref);
    await ref.read(lessonsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final lessons = ref.watch(lessonsProvider);
    final plan = ref.watch(planTimetableProvider).value;
    final selection = loadedSelection(ref.watch(timetableCoursesProvider));
    final hasCourses = plan == null || selection == null
        ? null
        : selection.visibleIds(plan).isNotEmpty;
    final words = timetableWords(
      lessons.value,
      hasCourses: hasCourses,
      now: _now,
    );

    return SectionedPage(
      band: IllustratedHero(
        color: context.colors.artPeach,
        overline: 'Lezioni',
        title: words.title,
        message: words.message,
        drawing: AppDrawing.strolling,
        drawingWidth: 0.5,
        clearWidth: 0,
        clearHeight: 0.6,
      ),
      tabs: [
        for (final s in TimetableSection.values)
          SectionTab(label: s.label, icon: s.icon),
      ],
      index: _section.index,
      onChange: (i) => _open(TimetableSection.values[i]),
      onRefresh: _refresh,
      child: _section == TimetableSection.courses
          ? const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              child: TimetableCoursesSection(),
            )
          : _calendar(lessons, hasCourses: hasCourses ?? true),
    );
  }

  Widget _calendar(
    AsyncValue<List<Lesson>> lessons, {
    required bool hasCourses,
  }) {
    final all = lessons.value ?? const <Lesson>[];
    final monday = weekStart(_day);
    final byWeek = _section == TimetableSection.week;
    final step = byWeek ? 7 : 1;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 300) return;
        _move(v < 0 ? step : -step);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.lg),
          _WeekBar(
            monday: monday,
            todayOffset: byWeek
                ? weekStart(_today).compareTo(monday)
                : _today.compareTo(_day),
            onPrevious: () => _move(-7),
            onNext: () => _move(7),
            onToday: () => _select(_today),
          ),
          if (!byWeek)
            _DayStrip(
              monday: monday,
              selected: _day,
              today: _today,
              hasLessons: (day) => all.any((l) => l.isOn(day) && !l.cancelled),
              onSelect: _select,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            child: hasCourses
                ? AsyncValueView(
                    value: lessons,
                    loading: (_) => const _AgendaSkeleton(),
                    onRetry: () => reloadTimetable(ref),
                    data: (context, all) => byWeek
                        ? WeekAgenda(
                            key: ValueKey(monday),
                            monday: monday,
                            today: _today,
                            lessons: all,
                          )
                        : _DayLessons(
                            key: ValueKey(_day),
                            day: _day,
                            lessons: lessonsOn(all, _day),
                          ),
                  )
                : StateMessage(
                    title: 'Nessun corso nell\'orario',
                    message:
                        'Non abbiamo trovato lezioni per gli esami del tuo '
                        'piano. Aggiungi i corsi che segui.',
                    actionLabel: 'Scegli i corsi',
                    actionIcon: AppIcons.add,
                    onAction: () => _open(TimetableSection.courses),
                  ),
          ),
        ],
      ),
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
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
      0,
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText(
                  shortWeekday(day),
                  variant: AppTextVariant.caption,
                  color: isSelected ? colors.onPrimary : colors.mutedForeground,
                ),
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
                      ? (isSelected ? colors.onPrimary : colors.primary)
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

class _DayLessons extends StatelessWidget {
  const _DayLessons({super.key, required this.day, required this.lessons});

  final DateTime day;
  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(formatLongDay(day)),
      if (lessons.isEmpty)
        const EmptyState(
          title: 'Nessuna lezione',
          message: 'In questo giorno non hai lezioni.',
        )
      else
        DayAgenda(lessons: lessons),
    ],
  );
}

class _AgendaSkeleton extends StatelessWidget {
  const _AgendaSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: AppSkeleton(width: 180, height: 26),
      ),
      SizedBox(height: AppSpacing.md),
      AppSkeleton(height: 196, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.md),
      AppSkeleton(height: 196, radius: AppRadii.lg),
    ],
  );
}
