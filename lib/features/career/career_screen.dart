import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/widgets/credits_card.dart';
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
      CreditsCard(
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
              tint: colors.violet,
            ),
          ),
          BentoTile(
            child: StatCard(
              value: '${career.recordedExamsNumber}',
              label: 'Esami registrati',
              icon: AppIcons.exam,
              tint: colors.mint,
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
              tint: colors.peach,
            ),
          ),
          BentoTile(
            child: StatCard(
              value: career.lastRecordedExam.vote.isEmpty
                  ? '—'
                  : career.lastRecordedExam.vote,
              label: 'Ultimo voto',
              icon: AppIcons.trophy,
              tint: colors.sun,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      AppTileGroup(
        label: 'Approfondisci',
        children: [
          for (final (icon, title, subtitle, tint, route) in [
            (
              AppIcons.exam,
              'Libretto',
              'Voti, date e CFU degli esami',
              colors.mint,
              '/transcript',
            ),
            (
              AppIcons.curriculum,
              'Piano di studi',
              'Tutti gli insegnamenti e i CFU',
              colors.peach,
              '/curriculum',
            ),
            (
              AppIcons.school,
              'Esami del corso di laurea',
              'Tutti gli esami e i loro appelli',
              colors.sky,
              '/degree-exams',
            ),
            (
              AppIcons.average,
              'Statistiche',
              'Grafici di media, voti e crediti',
              colors.violet,
              '/statistics',
            ),
          ])
            AppTile(
              leading: AppIcon.tinted(icon, tint: tint),
              title: title,
              subtitle: subtitle,
              onPress: () => Navigator.of(context).pushNamed(route),
            ),
        ],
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
