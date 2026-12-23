import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/widgets/career_band.dart';
import 'package:open_statale/features/career/widgets/career_overview.dart';
import 'package:open_statale/features/curriculum/curriculum_section.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/statistics/statistics_section.dart';
import 'package:open_statale/features/transcript/transcript_section.dart';

/// The sections of the Career tab.
enum CareerSection {
  overview('Panoramica', AppIcons.services),
  transcript('Libretto', AppIcons.exam),
  plan('Piano', AppIcons.curriculum),
  statistics('Grafici', AppIcons.average);

  const CareerSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// What is about the studies: the way to the degree on a lilac band, then
/// the overview, the transcript, the study plan and the charts as sections.
class CareerScreen extends ConsumerStatefulWidget {
  const CareerScreen({super.key, this.now});

  /// Overrides the current time, for tests.
  final DateTime? now;

  @override
  ConsumerState<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends ConsumerState<CareerScreen> {
  CareerSection _section = CareerSection.overview;

  void _open(CareerSection section) => setState(() => _section = section);

  Future<void> _refresh() async {
    if (_section == CareerSection.overview) ref.invalidate(planExamsProvider);
    await refreshStudent(ref);
  }

  @override
  Widget build(BuildContext context) => StudentDataView(
    loading: (_) => const _CareerSkeleton(),
    builder: (context, data) => SectionedPage(
      band: CareerBand(data: data),
      bandColor: context.colors.artLilac,
      tabs: [
        for (final s in CareerSection.values)
          SectionTab(label: s.label, icon: s.icon),
      ],
      index: _section.index,
      onChange: (i) => _open(CareerSection.values[i]),
      onRefresh: _refresh,
      child: _section == CareerSection.overview
          ? CareerOverview(
              data: data,
              onOpenTranscript: () => _open(CareerSection.transcript),
              onOpenPlan: () => _open(CareerSection.plan),
              now: widget.now ?? DateTime.now(),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              child: switch (_section) {
                CareerSection.transcript => TranscriptSection(
                  transcript: data.transcript,
                ),
                CareerSection.plan => CurriculumSection(
                  courses: data.curriculum,
                ),
                _ => StatisticsSection(student: data),
              },
            ),
    ),
  );
}

class _CareerSkeleton extends StatelessWidget {
  const _CareerSkeleton();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.artLilac,
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 270),
      children: [
        HeroPanel(
          behind: context.colors.artLilac,
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.page),
            child: Column(
              children: [
                AppSkeleton(height: 48, radius: AppRadii.md),
                SizedBox(height: AppSpacing.xl),
                AppSkeleton(height: 280, radius: AppRadii.lg),
                SizedBox(height: AppSpacing.xl),
                AppSkeleton(height: 230, radius: AppRadii.lg),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
