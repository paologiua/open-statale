import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/exam_session.dart';

/// The exams of the degree course not passed yet, from the exam
/// registration service: those of the study plan, then the others.
/// Searchable by name; each opens its sessions. A section of Career.
class DegreeExamsSection extends ConsumerStatefulWidget {
  const DegreeExamsSection({super.key});

  @override
  ConsumerState<DegreeExamsSection> createState() => _DegreeExamsSectionState();
}

class _DegreeExamsSectionState extends ConsumerState<DegreeExamsSection> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AsyncValueView(
    value: ref.watch(degreeExamsProvider),
    loading: (_) => const ListSkeleton(padding: EdgeInsets.zero),
    onRetry: () => ref.invalidate(degreeExamsProvider),
    data: _content,
  );

  Widget _content(
    BuildContext context,
    ({List<PlanExam> plan, List<PlanExam> others}) exams,
  ) {
    if (exams.plan.isEmpty && exams.others.isEmpty) {
      return const EmptyState(
        title: 'Nessun esame da sostenere',
        message: 'Non ci sono esami del corso di laurea ancora da sostenere.',
      );
    }

    final query = _search.text.trim().toLowerCase();
    List<PlanExam> matching(List<PlanExam> list) => [
      for (final exam in list)
        if (query.isEmpty || exam.name.toLowerCase().contains(query)) exam,
    ];
    final groups = [
      ('Nel tuo piano di studi', matching(exams.plan)),
      ('Altri esami del corso', matching(exams.others)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Cerca un esame',
          controller: _search,
          textInputAction: TextInputAction.search,
        ),
        if (groups.every((g) => g.$2.isEmpty)) ...[
          const SizedBox(height: AppSpacing.lg),
          const AppText(
            'Nessun esame trovato.',
            tone: AppTextTone.muted,
            textAlign: TextAlign.center,
          ),
        ],
        for (final (label, list) in groups)
          if (list.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            AppTileGroup(
              label: '$label (${list.length})',
              children: [
                for (final exam in list)
                  AppTile(
                    leading: AppDuotoneTile(
                      courseIcon(exam.name),
                      tint: courseTint(context, exam.code),
                    ),
                    title: courseTitle(exam.name),
                    subtitle: [
                      if (exam.credits.isNotEmpty) '${exam.credits} CFU',
                      exam.code,
                    ].join(' · '),
                    onPress: () => Navigator.of(context).pushNamed(
                      '/exam-sessions',
                      arguments: ExamSessionsArgs(
                        exam,
                        look: CourseLook.row(context, exam.name, exam.code),
                      ),
                    ),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}
