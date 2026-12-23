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

/// The exams of the study plan still to take and their sessions, from the
/// exam registration service: open registrations first. A section of Home.
class PlanExamsSection extends ConsumerWidget {
  const PlanExamsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(planExamsProvider),
    loading: (_) => const ListSkeleton(padding: EdgeInsets.zero),
    onRetry: () => ref.invalidate(planExamsProvider),
    data: (context, exams) => _content(context, exams),
  );

  Widget _content(BuildContext context, List<PlanExam> exams) {
    if (exams.isEmpty) {
      return const EmptyState(
        title: 'Nessun esame da sostenere',
        message: 'Non ci sono esami del piano di studi ancora da sostenere.',
      );
    }

    final open = [
      for (final e in exams)
        if (e.canRegister) e,
    ];
    final upcoming = [
      for (final e in exams)
        if (!e.canRegister && e.nextSession() != null) e,
    ]..sort((a, b) => _dayOf(a).compareTo(_dayOf(b)));
    final none = [
      for (final e in exams)
        if (e.nextSession() == null) e,
    ];

    final groups = [
      ('Iscrizioni aperte', open),
      ('Prossimi appelli', upcoming),
      ('Senza appelli', none),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Appear(
          child: AppText(
            'Gli esami del piano di studi che devi ancora sostenere.',
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        ),
        for (final (i, (label, items)) in groups.indexed)
          if (items.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Appear(
              index: i + 1,
              child: AppTileGroup(
                label: label,
                children: [
                  for (final exam in items)
                    _ExamTile(
                      exam: exam,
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
            ),
          ],
      ],
    );
  }

  static DateTime _dayOf(PlanExam exam) =>
      exam.nextSession()?.day ?? DateTime(9999);
}

class _ExamTile extends AppTile {
  _ExamTile({required PlanExam exam, required VoidCallback onPress})
    : super(
        leading: Builder(
          builder: (context) => AppDuotoneTile(
            courseIcon(exam.name),
            tint: courseTint(context, exam.code),
          ),
        ),
        title: courseTitle(exam.name),
        subtitle: switch (exam.nextSession()) {
          final next? => [
            next.date,
            if (next.kind.isNotEmpty) sentenceCase(next.kind),
            if (exam.sessions.length > 1) '${exam.sessions.length} appelli',
          ].join(' · '),
          null => 'Nessun appello disponibile',
        },
        trailing: exam.canRegister
            ? Builder(
                builder: (context) =>
                    AppBadge(label: 'Aperte', tint: context.colors.mint),
              )
            : null,
        showChevron: exam.sessions.isNotEmpty,
        onPress: exam.sessions.isEmpty ? null : onPress,
      );
}
