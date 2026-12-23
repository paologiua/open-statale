import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/transcript/widgets/grade_row.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/transcript.dart';

/// The "libretto": every recorded exam by year, most recent first. A section
/// of Career.
class TranscriptSection extends StatelessWidget {
  const TranscriptSection({super.key, required this.transcript});

  final Transcript transcript;

  @override
  Widget build(BuildContext context) {
    if (transcript.exams.isEmpty) {
      return const EmptyState(
        title: 'Libretto vuoto',
        message: 'Non ci sono ancora esami registrati.',
      );
    }

    final dated = transcript.exams.where((e) => e.day != null).toList()
      ..sort((a, b) => b.day!.compareTo(a.day!));
    final years = <String, List<RecordedExam>>{};
    for (final exam in dated) {
      (years['${exam.day!.year}'] ??= []).add(exam);
    }
    final undated = transcript.exams.where((e) => e.day == null).toList();
    if (undated.isNotEmpty) years['Senza data'] = undated;

    final count = transcript.exams.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          '${count == 1 ? '1 esame' : '$count esami'} · ${formatCfu(transcript.totalCfu)} CFU'
          '${transcript.weightedAverage > 0 ? ' · media ${formatAverage(transcript.weightedAverage)}' : ''}',
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
        ),
        for (final (i, MapEntry(key: year, value: exams))
            in years.entries.indexed)
          Appear(
            index: i,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(year),
                for (final exam in exams)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: GradeRow(
                      course: exam.course,
                      vote: exam.vote,
                      details: [
                        exam.day == null
                            ? exam.date
                            : formatMonthDay(exam.day!, now: exam.day),
                        '${formatCfu(exam.cfu)} CFU',
                        exam.sector,
                      ],
                      onPress: () => Navigator.of(context).pushNamed(
                        '/course-info',
                        arguments: CourseInfoArgs(
                          CourseRef(name: exam.course, takenOn: exam.day),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
