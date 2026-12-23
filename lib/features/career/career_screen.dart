import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/widgets/credits_hero.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// Overview of the student's career: credits, average, transcript,
/// study plan, exams of the degree course and statistics.
class CareerScreen extends StatelessWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context) => StudentDataView(
    loading: (_) => const _CareerSkeleton(),
    builder: _content,
  );

  Widget _content(BuildContext context, StudentData data) {
    final colors = context.colors;
    final career = data.career;
    final sections = <Widget>[
      CreditsHero(
        earned: career.totalCfu,
        planned: plannedCfu(data.curriculum),
      ),
      BentoRow(
        tiles: [
          BentoTile(
            child: StatCard(
              value: formatAverage(data.average),
              label: data.hasWeightedAverage
                  ? 'Media ponderata · ${formatAverage(data.transcript.graduationBase)}/110'
                  : 'Media',
              icon: AppIcons.average,
              tint: colors.blue,
            ),
          ),
          BentoTile(
            child: StatCard(
              value: '${career.recordedExamsNumber}',
              label: 'Esami registrati',
              icon: AppIcons.exam,
              tint: colors.emerald,
            ),
          ),
        ],
      ),
      BentoRow(
        tiles: [
          BentoTile(
            child: StatCard(
              value: '${data.curriculum.length}',
              label: 'Insegnamenti nel piano',
              icon: AppIcons.curriculum,
              tint: colors.violet,
            ),
          ),
          BentoTile(
            child: StatCard(
              value: career.lastRecordedExam.vote.isEmpty
                  ? '—'
                  : career.lastRecordedExam.vote,
              label: 'Ultimo voto',
              icon: AppIcons.trophy,
              tint: colors.amber,
            ),
          ),
        ],
      ),
      QuickActionCard(
        icon: AppIcons.exam,
        title: 'Libretto',
        subtitle: 'Voti, date e CFU degli esami',
        tint: colors.emerald,
        onPress: () => Navigator.of(context).pushNamed('/transcript'),
      ),
      QuickActionCard(
        icon: AppIcons.curriculum,
        title: 'Piano di studi',
        subtitle: 'Tutti gli insegnamenti e i CFU',
        tint: colors.violet,
        onPress: () => Navigator.of(context).pushNamed('/curriculum'),
      ),
      QuickActionCard(
        icon: AppIcons.school,
        title: 'Esami del corso di laurea',
        subtitle: 'Tutti gli esami e i loro appelli',
        tint: colors.sky,
        onPress: () => Navigator.of(context).pushNamed('/degree-exams'),
      ),
      QuickActionCard(
        icon: AppIcons.average,
        title: 'Statistiche',
        subtitle: 'Grafici di media, voti e crediti',
        tint: colors.blue,
        onPress: () => Navigator.of(context).pushNamed('/statistics'),
      ),
    ];

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, i) => Appear(index: i, child: sections[i]),
      ),
    );
  }
}

class _CareerSkeleton extends StatelessWidget {
  const _CareerSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.md,
      AppSpacing.page,
      0,
    ),
    children: const [
      AppSkeleton(height: 164, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 120, radius: AppRadii.lg)),
        ],
      ),
    ],
  );
}
