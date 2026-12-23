import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/home/widgets/career_summary.dart';
import 'package:open_statale/features/home/widgets/home_sections_bar.dart';
import 'package:open_statale/features/home/widgets/today_lessons.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/home/widgets/upcoming_exams.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// Home: the greeting on a yellow band, then what changes or has a
/// deadline, the most urgent first. What is about the student is in the
/// profile, and what is about the studies in the Career tab. No links out
/// of the app here.
class HomeScreen extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) =>
      AnnotatedRegion<SystemUiOverlayStyle>(
        // Dark status bar icons over the yellow band, in both themes.
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: const Color(0x00000000),
        ),
        child: StudentDataView(
          loading: (_) => const _HomeSkeleton(),
          builder: (context, data) => _content(context, ref, data),
        ),
      );

  Widget _content(BuildContext context, WidgetRef ref, StudentData data) {
    final now = this.now ?? DateTime.now();
    final name = firstName(data.profile.name);
    final todo = [
      if (data.status.hasPendingResults)
        PendingResultsCard(status: data.status),
      if (data.fees.toPay > 0) FeesDueCard(fees: data.fees),
    ];
    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: child,
    );

    return Stack(
      children: [
        // Pulling the page down shows more yellow, not the page behind it.
        Positioned.fill(
          bottom: MediaQuery.sizeOf(context).height / 2,
          child: ColoredBox(color: context.colors.hero),
        ),
        StudentRefresh(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              IllustratedHero(
                title: name.isEmpty ? 'Ciao!' : 'Ciao,\n$name!',
                message: homeMessage(
                  bookings: data.bookings,
                  lessons: ref.watch(lessonsProvider).value ?? const [],
                  now: now,
                ),
                drawing: AppDrawing.sittingReading,
                action: const _ProfileButton(),
                panel: HomeSectionsBar(notices: data.notices.length),
              ),
              ColoredBox(
                color: context.colors.background,
                child: Column(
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
                    inset(TodayLessons(onOpen: onOpenTimetable, now: now)),
                    const SizedBox(height: AppSpacing.xl),
                    inset(CareerSummary(data: data, onOpen: onOpenCareer)),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ],
          ),
        ),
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
