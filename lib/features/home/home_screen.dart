import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/events_controller.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/events/events_section.dart';
import 'package:open_statale/features/exam_sessions/exams_section.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/home/widgets/exams_to_take.dart';
import 'package:open_statale/features/home/widgets/latest_notices.dart';
import 'package:open_statale/features/home/widgets/today_lessons.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/home/widgets/upcoming_exams.dart';
import 'package:open_statale/features/notices/notices_section.dart';
import 'package:open_statale/features/shared/exam_cards.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// The sections of Home.
enum HomeSection {
  today('Oggi', AppIcons.timetable),
  sessions('Appelli', AppIcons.examSessions),
  notices('Avvisi', AppIcons.notice),
  events('Laboratori', AppIcons.event);

  const HomeSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Home: the greeting on a yellow band, then what changes or has a
/// deadline, the most urgent first. What is about the student is in the
/// profile, and what is about the studies in the Career tab. No links out
/// of the app here.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.onOpenTimetable, this.now});

  /// Switches to the Lezioni tab.
  final VoidCallback? onOpenTimetable;

  /// Overrides the current time, for tests.
  final DateTime? now;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  HomeSection _section = HomeSection.today;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Lessons and countdowns depend on the time, and the app may have been
    // suspended for days.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The exams open at today, where the results start.
  bool _toResults = false;

  void _open(HomeSection section, {bool toResults = false}) => setState(() {
    _section = section;
    _toResults = toResults;
  });

  Future<void> _refresh() => switch (_section) {
    HomeSection.today => _refreshToday(),
    HomeSection.notices => refreshStudent(ref),
    HomeSection.sessions => _refreshSessions(),
    HomeSection.events => ref.refresh(eventsProvider.future),
  };

  Future<void> _refreshToday() async {
    await refreshStudent(ref);
    // After: the exam service answers one request at a time, and is slow.
    if (!mounted) return;
    ref
      ..invalidate(planExamsProvider)
      ..invalidate(examSessionsProvider)
      ..invalidate(examResultsProvider);
    // Slow, and Home has what is saved meanwhile.
    unawaited(ref.read(examAlertsProvider.notifier).refreshOutsidePlan());
  }

  Future<void> _refreshSessions() async {
    ref.invalidate(degreeExamsProvider);
    // The results have their own message when they can't be loaded.
    ref.invalidate(examResultsProvider);
    ref.invalidate(planExamsProvider);
    ref.invalidate(examSessionsProvider);
    unawaited(ref.read(examAlertsProvider.notifier).refreshOutsidePlan());
    await ref.read(planExamsProvider.future);
  }

  @override
  Widget build(BuildContext context) =>
      StudentDataView(loading: (_) => const _HomeSkeleton(), builder: _content);

  Widget _content(BuildContext context, StudentData data) {
    final now = widget.now ?? DateTime.now();
    final name = firstName(data.profile.name);
    // Also from the other sections, or it would be loaded again on each
    // return to the first one.
    final planExams = ref.watch(planExamsProvider);
    final results = resultsToShow(
      data.status,
      // Without them, only those to accept.
      ref.watch(examResultsProvider).value,
      now: now,
    );
    final toTake = examsToTake(
      planExams.value ?? const [],
      data.bookings,
      alerts: ref.watch(examAlertsProvider).value ?? const {},
      now: now,
    );
    return SectionedPage(
      band: IllustratedHero(
        title: name.isEmpty ? 'Ciao!' : 'Ciao,\n$name!',
        appears: true,
        message: homeMessage(
          bookings: data.bookings,
          lessons: ref.watch(lessonsProvider).value ?? const [],
          now: now,
        ),
        drawing: AppDrawing.sittingReading,
        action: HeroButton(
          icon: AppIcons.profile,
          semanticLabel: 'Profilo',
          onPress: () => Navigator.of(context).pushNamed('/profile'),
        ),
      ),
      tabs: [
        for (final s in HomeSection.values)
          SectionTab(
            label: s.label,
            icon: s.icon,
            count: s == HomeSection.notices ? data.notices.length : 0,
          ),
      ],
      index: _section.index,
      onChange: (i) => _open(HomeSection.values[i]),
      onRefresh: _refresh,
      child: _section == HomeSection.today
          ? _today(
              data,
              now,
              results: results,
              toTake: toTake,
              // Hidden if they can't be loaded: their section says it.
              examsLoading: planExams.isLoading && !planExams.hasValue,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              child: switch (_section) {
                HomeSection.sessions => ExamsSection(
                  bookings: data.bookings,
                  pendingResults: [
                    for (final line in data.status.pendingResults)
                      pendingResultParts(line),
                  ],
                  now: now,
                  fromToday: _toResults,
                ),
                HomeSection.events => const EventsSection(),
                _ => NoticesSection(notices: data.notices),
              },
            ),
    );
  }

  Widget _today(
    StudentData data,
    DateTime now, {
    required List<HomeResult> results,
    required ({bool open, List<ExamToTake> exams}) toTake,
    required bool examsLoading,
  }) {
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: child,
    );
    final lessons = ref.watch(lessonsProvider);
    final lessonsLoading = lessons.isLoading && !lessons.hasValue;
    final next = nextLessons(lessons.value ?? const [], now);
    final examsBlock = [
      if (examsLoading) ...[
        const SizedBox(height: AppSpacing.xl),
        inset(const AppSkeleton(height: 280, radius: AppRadii.lg)),
      ] else if (toTake.exams.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        Appear(
          index: 1,
          child: ExamsToTake(
            exams: toTake.exams,
            open: toTake.open,
            now: now,
            onOpen: () => _open(HomeSection.sessions),
          ),
        ),
      ],
    ];
    // What is due today comes before what can wait.
    // While they load the saved ones tell, or the two would swap places.
    // Only what the student asked to be told about comes before both.
    final alerted = toTake.exams.any((e) => e.alerted);
    final lessonsFirst =
        !alerted &&
        lessonsLeft(
          lessonsLoading
              ? ref.watch(savedLessonsProvider).value ?? const []
              : lessons.value ?? const [],
          now,
        ).isNotEmpty;
    // While something loads its skeleton is there.
    final nothing =
        !TodoCards.isNeeded(results, data.fees) &&
        data.bookings.isEmpty &&
        !lessonsLoading &&
        next.isEmpty &&
        examsBlock.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (nothing)
          StateMessage(
            title: 'Niente in programma',
            message: lessons.hasError
                ? 'Non hai scadenze o esami prenotati.'
                : 'Non hai scadenze, esami prenotati o lezioni in arrivo.',
            actionLabel: 'Vedi gli appelli',
            actionIcon: AppIcons.examSessions,
            onAction: () => _open(HomeSection.sessions),
          ),
        if (TodoCards.isNeeded(results, data.fees)) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            child: TodoCards(
              results: results,
              fees: data.fees,
              now: now,
              onOpenResults: () => _open(HomeSection.sessions, toResults: true),
            ),
          ),
        ],
        if (data.bookings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 1,
            child: UpcomingExams(bookings: data.bookings, now: now),
          ),
        ],
        if (!lessonsFirst) ...examsBlock,
        inset(TodayLessons(onOpen: widget.onOpenTimetable, now: now)),
        if (lessonsFirst) ...examsBlock,
        if (data.notices.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 2,
            child: inset(
              LatestNotices(
                notices: data.notices,
                onOpen: () => _open(HomeSection.notices),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    children: const [
      IllustratedHero(
        // On two lines, as with the name that takes its place.
        title: 'Ciao,\nehm',
        loading: true,
        message: 'Non dirmelo, lo so.',
        drawing: AppDrawing.sittingReading,
        panel: Padding(
          padding: EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              AppSkeleton(height: 48, radius: AppRadii.md),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: 88, radius: AppRadii.lg),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: ExamCards.cardHeight, radius: AppRadii.lg),
            ],
          ),
        ),
      ),
    ],
  );
}
