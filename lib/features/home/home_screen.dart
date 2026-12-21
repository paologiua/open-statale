import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/widgets/booking_tile.dart';
import 'package:open_statale/features/home/widgets/home_hero.dart';
import 'package:open_statale/features/home/widgets/last_grade_tile.dart';
import 'package:open_statale/features/home/widgets/pending_results_card.dart';
import 'package:open_statale/features/home/widgets/today_lessons_card.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// Home: a blue hero band with the key numbers, then a bento of tiles and
/// shortcuts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenCareer, this.onOpenTimetable});

  /// Switches to the Career tab.
  final VoidCallback? onOpenCareer;

  /// Switches to the Lezioni tab.
  final VoidCallback? onOpenTimetable;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // White status bar icons over the blue band.
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: const Color(0x00000000),
    ),
    child: StudentDataView(
      loading: (_) => const _HomeSkeleton(),
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, StudentData data) {
    final colors = context.colors;
    final career = data.career;
    final fees = data.fees;
    final body = <Widget>[
      if (data.status.hasPendingResults) ...[
        PendingResultsCard(status: data.status),
        const SizedBox(height: AppSpacing.md),
      ],
      TodayLessonsCard(onOpen: onOpenTimetable),
      const SizedBox(height: AppSpacing.xl),
      BentoRow(
        tiles: [
          BentoTile(
            child: StatCard(
              value: '${career.recordedExamsNumber}',
              label: 'Esami registrati',
              icon: AppIcons.exam,
              tint: colors.emerald,
              onPress: onOpenCareer,
            ),
          ),
          BentoTile(
            flex: 2,
            child: LastGradeTile(exam: career.lastRecordedExam),
          ),
        ],
      ),
      if (data.bookings.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        AppTileGroup(
          label: 'Prossimi esami',
          children: [
            for (final (i, booking) in data.bookings.indexed)
              BookingTile(
                booking: booking,
                tint: tintFor(context, i),
                onPress: () =>
                    Navigator.of(context).pushNamed('/registrations'),
              ),
          ],
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader('Scorciatoie'),
      QuickActionCard(
        icon: AppIcons.examSessions,
        title: 'Appelli',
        subtitle: 'Date degli esami da sostenere',
        tint: colors.blue,
        onPress: () => Navigator.of(context).pushNamed('/plan-exams'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.exam,
        title: 'Esiti degli esami',
        subtitle: 'Voti pubblicati e prove in itinere',
        tint: colors.emerald,
        onPress: () => Navigator.of(context).pushNamed('/exam-results'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.curriculum,
        title: 'Piano di studi',
        subtitle: '${data.curriculum.length} insegnamenti',
        tint: colors.violet,
        onPress: () => Navigator.of(context).pushNamed('/curriculum'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.school,
        title: 'Esami del corso di laurea',
        subtitle: 'Tutti gli esami e i loro appelli',
        tint: colors.sky,
        onPress: () => Navigator.of(context).pushNamed('/degree-exams'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.personalData,
        title: 'Dati personali',
        subtitle: 'Matricola, iscrizione e contatti',
        tint: colors.sky,
        onPress: () => Navigator.of(context).pushNamed('/personal-data'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.fees,
        title: 'Tasse',
        subtitle: fees.items.isEmpty
            ? 'Nessun pagamento'
            : fees.toPay > 0
            ? 'Da pagare: ${formatEuro(fees.toPay)}'
            : 'Tutto pagato',
        tint: colors.amber,
        onPress: () => Navigator.of(context).pushNamed('/fees'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.notice,
        title: 'Avvisi',
        subtitle: data.notices.length == 1
            ? '1 avviso'
            : '${data.notices.length} avvisi',
        tint: colors.blue,
        onPress: () => Navigator.of(context).pushNamed('/notices'),
      ),
      const SizedBox(height: AppSpacing.md),
      QuickActionCard(
        icon: AppIcons.event,
        title: 'Laboratori e seminari',
        subtitle: 'Attività didattiche ed eventi',
        tint: colors.emerald,
        onPress: () => Navigator.of(context).pushNamed('/events'),
      ),
    ];

    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Appear(
            child: HomeHero(data: data, onOpenCareer: onOpenCareer),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final (i, section) in body.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: section is SizedBox
                  ? section
                  : Appear(index: i + 1, child: section),
            ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        Container(
          height: 300 + MediaQuery.paddingOf(context).top,
          decoration: BoxDecoration(
            gradient: colors.heroGradient,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppRadii.xl + 4),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppSkeleton(height: 130, radius: AppRadii.lg),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: AppSkeleton(height: 130, radius: AppRadii.lg),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              AppSkeleton(height: 72, radius: AppRadii.lg),
              SizedBox(height: AppSpacing.md),
              AppSkeleton(height: 72, radius: AppRadii.lg),
            ],
          ),
        ),
      ],
    );
  }
}
