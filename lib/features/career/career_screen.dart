import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/widgets/career_band.dart';
import 'package:open_statale/features/career/widgets/career_overview.dart';
import 'package:open_statale/features/curriculum/curriculum_section.dart';
import 'package:open_statale/features/exam_sessions/degree_exams_section.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/transcript/transcript_section.dart';

/// The sections of the Career tab.
enum CareerSection {
  overview('Panoramica', AppIcons.services),
  transcript('Libretto', AppIcons.exam),
  plan('Piano', AppIcons.curriculum),
  exams('Esami', AppIcons.school);

  const CareerSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// What is about the studies: how far the degree is on a mint band, then
/// the overview, the transcript, the study plan and the exams of the degree
/// course as sections.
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

  Future<void> _refresh() {
    if (_section == CareerSection.exams) {
      return ref.refresh(degreeExamsProvider.future);
    }
    if (_section == CareerSection.overview) ref.invalidate(planExamsProvider);
    return refreshStudent(ref);
  }

  @override
  Widget build(BuildContext context) => StudentDataView(
    loading: (_) => const _CareerSkeleton(),
    builder: (context, data) => SectionedPage(
      band: CareerBand(data: data, inset: MediaQuery.paddingOf(context).top),
      bandColor: context.colors.artMint,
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
              onOpenExams: () => _open(CareerSection.exams),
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
                _ => const DegreeExamsSection(),
              },
            ),
    ),
  );
}

class _CareerSkeleton extends StatelessWidget {
  const _CareerSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    children: [
      IllustratedHero(
        color: context.colors.artMint,
        overline: 'Carriera',
        title: 'Un attimo',
        message: 'Prendo i tuoi dati.',
        drawing: AppDrawing.meditating,
        drawingWidth: 0.66,
        clearWidth: 1,
        clearHeight: 0,
        panel: const Padding(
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
  );
}
