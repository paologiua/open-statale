import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/student_data.dart';

/// The average and the starting grade of the degree, and what they would
/// become with the grades of the [next] exams.
class AverageCard extends StatefulWidget {
  const AverageCard({super.key, required this.data, required this.next});

  final StudentData data;

  /// The next exams to take, null while they load. Those without CFU don't
  /// count.
  final List<PlanExam>? next;

  @override
  State<AverageCard> createState() => _AverageCardState();
}

class _AverageCardState extends State<AverageCard> {
  static const _grades = [22, 24, 26, 28, 30];

  /// Exams the simulation is about, at most.
  static const _max = 3;

  int _grade = 28;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final weighted = data.hasWeightedAverage;
    final exams = widget.next
        ?.where((e) => planExamCfu(e) > 0)
        .take(_max)
        .toList();
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      weighted ? 'Media ponderata' : 'Media',
                      variant: AppTextVariant.bodyStrong,
                    ),
                    AppText(
                      formatAverage(data.average),
                      variant: AppTextVariant.metricLarge,
                    ),
                  ],
                ),
              ),
              if (weighted)
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Base di laurea',
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                      AppText.title(
                        '${formatAverage(data.transcript.graduationBase)}/110',
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (weighted && exams == null) ...[
            const SizedBox(height: AppSpacing.lg),
            const AppSkeleton(height: 150, radius: AppRadii.md),
          ] else if (exams != null)
            if (averageAfter(data, exams, _grade) case final after?)
              ..._simulation(context, exams.length, after),
        ],
      ),
    );
  }

  List<Widget> _simulation(BuildContext context, int count, double after) {
    final average = formatAverage(after);
    final base = formatAverage(after * 110 / 30);
    final now = formatAverage(widget.data.average);
    return [
      const SizedBox(height: AppSpacing.lg),
      Container(height: 1, color: context.colors.border),
      const SizedBox(height: AppSpacing.lg),
      AppText(
        count == 1
            ? 'E se nel prossimo esame prendi'
            : 'E se nei prossimi $count esami prendi',
        variant: AppTextVariant.bodyStrong,
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          for (final (i, grade) in _grades.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _GradeButton(
                grade: grade,
                selected: grade == _grade,
                onPress: () => setState(() => _grade = grade),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      Semantics(
        liveRegion: true,
        child: AppText(
          average == now
              ? 'La media resta $average e la base $base.'
              : 'La media ${after > widget.data.average ? 'sale' : 'scende'} '
                    'a $average e la base a $base.',
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      const AppText(
        'È una stima: ogni corso ha le sue regole.',
        variant: AppTextVariant.bodySmall,
        tone: AppTextTone.muted,
      ),
    ];
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.grade,
    required this.selected,
    required this.onPress,
  });

  final int grade;
  final bool selected;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      child: AppPressable(
        onPress: onPress,
        child: Container(
          height: AppSpacing.touchTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.primarySoft,
            borderRadius: AppRadii.mdAll,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AppText(
              '$grade',
              variant: AppTextVariant.subtitle,
              color: selected ? colors.onPrimary : colors.onPrimarySoft,
            ),
          ),
        ),
      ),
    );
  }
}
