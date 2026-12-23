import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/events_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/events/events_section.dart';
import 'package:open_statale/features/exam_sessions/exam_results_section.dart';
import 'package:open_statale/features/exam_sessions/plan_exams_section.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/home/widgets/career_summary.dart';
import 'package:open_statale/features/home/widgets/today_lessons.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/home/widgets/upcoming_exams.dart';
import 'package:open_statale/features/notices/notices_section.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// The sections of Home.
enum HomeSection {
  today('Oggi', AppIcons.timetable),
  sessions('Appelli', AppIcons.examSessions),
  results('Esiti', AppIcons.exam),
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
  const HomeScreen({
    super.key,
    this.onOpenCareer,
    this.onOpenTimetable,
    this.now,
  });

  /// Switches to the Career tab.
  final VoidCallback? onOpenCareer;

  /// Switches to the Lezioni tab.
  final VoidCallback? onOpenTimetable;

  /// Overrides the current time, for tests.
  final DateTime? now;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  HomeSection _section = HomeSection.today;

  void _open(HomeSection section) => setState(() => _section = section);

  Future<void> _refresh() => switch (_section) {
    HomeSection.today || HomeSection.notices => refreshStudent(ref),
    HomeSection.sessions => ref.refresh(planExamsProvider.future),
    HomeSection.results => ref.refresh(examResultsProvider.future),
    HomeSection.events => ref.refresh(eventsProvider.future),
  };

  @override
  Widget build(BuildContext context) =>
      StudentDataView(loading: (_) => const _HomeSkeleton(), builder: _content);

  Widget _content(BuildContext context, StudentData data) {
    final now = widget.now ?? DateTime.now();
    final name = firstName(data.profile.name);
    return SectionedPage(
      bandColor: context.colors.hero,
      band: IllustratedHero(
        title: name.isEmpty ? 'Ciao!' : 'Ciao,\n$name!',
        message: homeMessage(
          bookings: data.bookings,
          lessons: ref.watch(lessonsProvider).value ?? const [],
          now: now,
        ),
        drawing: AppDrawing.sittingReading,
        action: const _ProfileButton(),
        inset: MediaQuery.paddingOf(context).top,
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
          ? _today(data, now)
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              child: switch (_section) {
                HomeSection.sessions => const PlanExamsSection(),
                HomeSection.results => const ExamResultsSection(),
                HomeSection.events => const EventsSection(),
                _ => NoticesSection(notices: data.notices),
              },
            ),
    );
  }

  Widget _today(StudentData data, DateTime now) {
    final todo = [
      if (data.status.hasPendingResults)
        PendingResultsCard(
          status: data.status,
          onPress: () => _open(HomeSection.results),
        ),
      if (data.fees.toPay > 0) FeesDueCard(fees: data.fees),
    ];
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in todo.indexed)
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              i == 0 ? AppSpacing.xl : AppSpacing.md,
              AppSpacing.page,
              0,
            ),
            child: Appear(index: i, child: card),
          ),
        if (data.bookings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 2,
            child: UpcomingExams(bookings: data.bookings, now: now),
          ),
        ],
        inset(TodayLessons(onOpen: widget.onOpenTimetable, now: now)),
        const SizedBox(height: AppSpacing.xl),
        inset(CareerSummary(data: data, onOpen: widget.onOpenCareer)),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context) => AppPressable(
    semanticLabel: 'Profilo',
    onPress: () => Navigator.of(context).pushNamed('/profile'),
    child: Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        shape: BoxShape.circle,
      ),
      child: AppIcon(AppIcons.profile, color: context.colors.ink),
    ),
  );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    children: const [
      IllustratedHero(
        title: 'Ciao!',
        message: 'Un attimo, prendo i tuoi dati.',
        drawing: AppDrawing.sittingReading,
        panel: Padding(
          padding: EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              AppSkeleton(height: 48, radius: AppRadii.md),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: 88, radius: AppRadii.lg),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: 230, radius: AppRadii.lg),
            ],
          ),
        ),
      ),
    ],
  );
}
