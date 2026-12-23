import 'package:flutter/services.dart';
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
import 'package:open_statale/features/home/widgets/home_sections_bar.dart';
import 'package:open_statale/features/home/widgets/today_lessons.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/home/widgets/upcoming_exams.dart';
import 'package:open_statale/features/notices/notices_section.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// Home: the greeting on a yellow band, then what changes or has a
/// deadline, the most urgent first. What is about the student is in the
/// profile, and what is about the studies in the Career tab. No links out
/// of the app here.
///
/// The bar below the band stays on screen while the page scrolls, and
/// switches between today and the other sections of [HomeSection].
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
  final _scroll = ScrollController();
  final _hero = GlobalKey();
  final _bar = GlobalKey();
  HomeSection _section = HomeSection.today;

  /// Keeps the bar at the top when the new section is shorter than the page.
  double _minHeight = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(HomeSection section) {
    if (section == _section) return;
    // With the bar at the top, the new section starts right below it.
    final barTop = _hero.currentContext?.size?.height ?? 0;
    if (_scroll.offset > barTop) _scroll.jumpTo(barTop);
    setState(() {
      _section = section;
      _minHeight =
          _scroll.position.viewportDimension -
          (_bar.currentContext?.size?.height ?? 0);
    });
  }

  Future<void> _refresh() => switch (_section) {
    HomeSection.today || HomeSection.notices => refreshStudent(ref),
    HomeSection.sessions => ref.refresh(planExamsProvider.future),
    HomeSection.results => ref.refresh(examResultsProvider.future),
    HomeSection.events => ref.refresh(eventsProvider.future),
  };

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // Dark status bar icons over the yellow band, in both themes.
    value: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: const Color(0x00000000),
    ),
    child: StudentDataView(
      loading: (_) => const _HomeSkeleton(),
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, StudentData data) {
    final now = widget.now ?? DateTime.now();
    final name = firstName(data.profile.name);
    return Stack(
      children: [
        // Under the status bar, and when the page is pulled down.
        Positioned.fill(
          bottom: MediaQuery.sizeOf(context).height / 2,
          child: ColoredBox(color: context.colors.hero),
        ),
        SafeArea(
          bottom: false,
          child: AppRefresh(
            onRefresh: _refresh,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: IllustratedHero(
                    key: _hero,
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
                ),
                PinnedHeaderSliver(
                  child: HeroPanel(
                    key: _bar,
                    child: HomeSectionsBar(
                      current: _section,
                      onChange: _open,
                      notices: data.notices.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    color: context.colors.background,
                    constraints: BoxConstraints(minHeight: _minHeight),
                    alignment: Alignment.topCenter,
                    child: KeyedSubtree(
                      key: ValueKey(_section),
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
                                HomeSection.sessions =>
                                  const PlanExamsSection(),
                                HomeSection.results =>
                                  const ExamResultsSection(),
                                HomeSection.events => const EventsSection(),
                                _ => NoticesSection(notices: data.notices),
                              },
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // One pixel over the pinned bar: where pixels are not whole, the page
        // scrolling below would show through the seam.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top + 1,
          child: IgnorePointer(child: ColoredBox(color: context.colors.hero)),
        ),
      ],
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
