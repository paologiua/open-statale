import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/transcript/widgets/exam_tile.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/transcript.dart';

/// The "libretto": every recorded exam, most recent first.
class TranscriptScreen extends StatelessWidget {
  const TranscriptScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Libretto'),
    body: StudentDataView(
      loading: (_) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          0,
        ),
        children: const [
          AppSkeleton(height: 72, radius: AppRadii.lg),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 360, radius: AppRadii.lg),
        ],
      ),
      builder: (context, student) => _content(context, student.transcript),
    ),
  );

  Widget _content(BuildContext context, Transcript transcript) {
    if (transcript.exams.isEmpty) {
      return const EmptyState(
        icon: AppIcons.exam,
        title: 'Libretto vuoto',
        message: 'Non ci sono ancora esami registrati.',
      );
    }

    final colors = context.colors;
    final exams = [...transcript.exams]
      ..sort((a, b) => _sortKey(b.date).compareTo(_sortKey(a.date)));
    final count = exams.length;
    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          Appear(
            child: AppCard(
              tint: colors.emerald,
              child: Row(
                children: [
                  AppIcon(AppIcons.exam, color: colors.emerald.foreground),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppText(
                      '${count == 1 ? '1 esame' : '$count esami'} · ${formatCfu(transcript.totalCfu)} CFU'
                      '${transcript.weightedAverage > 0 ? ' · media ${formatAverage(transcript.weightedAverage)}' : ''}',
                      variant: AppTextVariant.bodyStrong,
                      color: colors.emerald.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 1,
            child: AppTileGroup(
              label: 'Esami registrati',
              children: [
                for (final (i, exam) in exams.indexed)
                  ExamTile(
                    exam: exam,
                    tint: tintFor(context, i),
                    onPress: () => Navigator.of(context).pushNamed(
                      '/course-info',
                      arguments: CourseRef(
                        name: exam.course,
                        takenOn: exam.day,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "15-02-2026" → "2026-02-15", so dates sort as strings.
  static String _sortKey(String date) {
    final parts = date.split('-');
    return parts.length == 3 ? '${parts[2]}${parts[1]}${parts[0]}' : date;
  }
}
